#!/usr/bin/env python3
"""Build a self-contained AmigaDOS HDF from sibling demo repositories."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import struct
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
SUITE = ROOT.parent.parent
VOLUME = "Fenzie-Demodisk-2026"
DC = "feature/directors-cut"
HUNK_HEADER = b"\x00\x00\x03\xf3"


def run(*args, cwd=None, env=None, capture=False, check=True):
    return subprocess.run([str(x) for x in args], cwd=cwd, env=env, check=check,
                          stdout=subprocess.PIPE if capture else None)


def git(repo, *args, check=True):
    return run("git", "-C", repo, *args, capture=True, check=check)


def find_tool(name, local=None):
    value = os.environ.get(name.upper().replace("-", "_"))
    if value:
        return str(Path(value).expanduser()) if "/" in value else value
    if local and local.is_file():
        return str(local)
    exe = shutil.which(name)
    if not exe:
        raise RuntimeError(f"Required tool not found: {name}")
    return exe


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def snapshot(repo, ref, dest, committed_only):
    """Export a build's source without switching branches or touching sibling outputs."""
    commit = git(repo, "rev-parse", "--verify", ref).stdout.decode().strip()
    active = git(repo, "branch", "--show-current").stdout.decode().strip()
    working = active == ref and not committed_only
    dest.mkdir()
    if working:
        changes = git(repo, "status", "--porcelain", "--untracked-files=normal").stdout.decode()
        files = git(repo, "ls-files", "-z", "--cached", "--others", "--exclude-standard").stdout
        for raw in dict.fromkeys(files.split(b"\0")):
            if not raw:
                continue
            path = Path(os.fsdecode(raw))
            src = repo / path
            if not src.is_file():
                continue
            if src.is_symlink() or path.is_absolute() or ".." in path.parts:
                raise RuntimeError(f"Unsupported source path: {src}")
            target = dest / path
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(src, target)
    else:
        changes = ""
        # git archive contains only files from the chosen local revision.
        archive = git(repo, "archive", "--format=tar", commit).stdout
        subprocess.run(["tar", "-xf", "-", "-C", str(dest)], input=archive, check=True)
    return {"ref": ref, "commit": commit, "working_tree": working,
            "dirty": bool(changes)}


def compile_hunk(source, exe, vasm, vlink, cwd):
    exe.parent.mkdir(parents=True, exist_ok=True)
    obj = exe.with_suffix(".o")
    run(vasm, "-m68000", "-Fhunk", "-linedebug", "-no-opt", "-o", obj, source, cwd=cwd)
    # KS1.x LoadSeg can leave the unstored tail of an initialized HUNK dirty.
    # Keep trailing initialized zero bytes (e.g. the last row of a bitplane).
    run(vlink, "-bamigahunk", "-Bstatic", "-Z", "-o", exe, obj, cwd=cwd)
    if exe.read_bytes()[:4] != HUNK_HEADER:
        raise RuntimeError(f"Not an Amiga HUNK executable: {exe}")


def build_variant(entry, repo, ref, label, work, disk, idx, vasm, vlink, env, committed_only):
    print(f"\n[{idx:02d}] {entry['repo']} / {label}", flush=True)
    source = work / f"{idx:02d}-{label}"
    info = snapshot(repo, ref, source, committed_only)
    (source / "build").mkdir(exist_ok=True)
    if entry.get("prepare"):
        run(sys.executable, entry["prepare"], "--prepare-refined", cwd=source, env=env)
    exe = source / "build" / "Demo"
    compile_hunk("src/main.s", exe, vasm, vlink, source)
    target = disk / "Demos" / f"{idx:02d}" / label
    target.mkdir(parents=True)
    for name in ("Demo", *entry.get("resources", [])):
        shutil.copy2(source / "build" / name, target / name)
    # The executable bit is set for the host-directory edition as well.
    (target/"Demo").chmod(0o755)
    info["files"] = {p.name: {"bytes": p.stat().st_size, "sha256": sha(p)}
                     for p in sorted(target.iterdir())}
    return info


def asm_string(text):
    # Numeric bytes avoid assembler escaping and preserve the original punctuation.
    return "        dc.b " + ",".join(str(x) for x in text.encode("ascii")) + ",0"


def menu_text(entries):
    rows = []
    for idx, entry in enumerate(entries, 1):
        star = "*" if "Directors" in entry["versions"] else " "
        rows.append(f"[orange]   {idx:02d} {star} [white]{entry['date']:<12} {entry['title']}")
    template = (ROOT/"assets/menu.txt").read_text()
    if template.count("{{DEMOS}}") != 1:
        raise RuntimeError("The menu template needs exactly one {{DEMOS}} placeholder")
    text = template.replace("{{DEMOS}}", "\n".join(rows)).rstrip("\n")+" "
    return console_text(text)


def readme_text():
    return console_text((ROOT/"assets/readme.txt").read_text())


def console_text(text):
    # Native Amiga console SGR codes; use human-editable tags in the source.
    colors = {"[white]": "\x1b[31m", "[orange]": "\x1b[33m",
              "[blue]": "\x1b[30m", "[black]": "\x1b[32m",
              "[black-bg]": "\x1b[42m", "[blue-bg]": "\x1b[40m",
              "[reset]": "\x1b[0m", "[clear]": "\x0c"}
    for tag, code in colors.items():
        text = text.replace(tag, code)
    return text.encode("ascii")


def logo_palette():
    colors = [int(line.strip(),16) for line in (ROOT/"assets/logo-colors.txt").read_text().splitlines()
              if line.strip() and not line.lstrip().startswith("#")]
    if len(colors) != 6 or any(not 0<=c<=0xfff for c in colors):
        raise RuntimeError("logo-colors.txt needs six 12-bit RGB hex values")
    return struct.pack(">6H", *colors)


def menu_data(entries):
    lines = ["        ; generated by tools/build-demodisk.py",
             "DemoCount equ " + str(len(entries)),
             "RefinedPaths:"]
    lines += [f"        dc.l Path{i:02d}R" for i in range(1, len(entries)+1)]
    lines += ["DirectorPaths:"]
    lines += [f"        dc.l Path{i:02d}D" if "Directors" in e["versions"] else "        dc.l 0"
              for i,e in enumerate(entries,1)]
    for i,e in enumerate(entries,1):
        lines += [f"Path{i:02d}R:", asm_string(f"{VOLUME}:Demos/{i:02d}/Refined")]
        if "Directors" in e["versions"]:
            lines += [f"Path{i:02d}D:", asm_string(f"{VOLUME}:Demos/{i:02d}/Directors")]
    lines += ["        even"]
    return "\n".join(lines)+"\n"


def make_hdf(xdftool, path, disk):
    # A bare OFS partition hardfile: usable with KS1.3 without a disk-resident FFS handler.
    run(xdftool, path, "create", "chs=64,16,32", "+", "format", VOLUME, "ofs")
    for item in sorted(disk.iterdir()):
        run(xdftool, path, "write", item, item.name)
    # Verify each file by reading the image, not just the staging folder.
    with tempfile.TemporaryDirectory() as td:
        check = Path(td)/"copy"
        for item in sorted(p for p in disk.rglob("*") if p.is_file()):
            name = item.relative_to(disk).as_posix()
            run(xdftool, path, "read", name, check, capture=True)
            if sha(check) != sha(item):
                raise RuntimeError(f"HDF verification failed: {name}")
            check.unlink()


def build(args):
    entries = json.loads((ROOT/"demos.json").read_text())["demos"]
    vasm = find_tool("vasmm68k_mot", SUITE/"tools/bin/vasmm68k_mot")
    vlink = find_tool("vlink", SUITE/"tools/bin/vlink")
    xdftool = find_tool("xdftool")
    env = dict(os.environ, VASM=vasm, XDFTOOL=xdftool)
    env["PATH"] = os.pathsep.join([str(SUITE/"tools/bin"), str(SUITE/"converters"),
                                  env.get("PATH","")])
    env["XDMS"] = find_tool("xdms", SUITE/"converters/xdms")
    out = ROOT/"build"
    out.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="demodisk-", dir=out) as td:
        tmp = Path(td)
        disk = tmp/"disk"
        work = tmp/"sources"
        disk.mkdir(); work.mkdir()
        catalog = []
        for idx, entry in enumerate(entries, 1):
            repo = args.projects / entry["repo"]
            if not (repo/".git").exists():
                raise RuntimeError(f"Missing sibling repository: {repo}")
            e = dict(entry, versions={})
            e["versions"]["Refined"] = build_variant(entry, repo, "main", "Refined",
                work, disk, idx, vasm, vlink, env, args.committed_only)
            if git(repo, "show-ref", "--verify", "--quiet", f"refs/heads/{DC}", check=False).returncode == 0:
                e["versions"]["Directors"] = build_variant(entry, repo, DC, "Directors",
                    work, disk, idx, vasm, vlink, env, args.committed_only)
            catalog.append(e)
        (disk/"Menu.txt").write_bytes(menu_text(catalog))
        (disk/"Readme.txt").write_bytes(readme_text())
        (disk/"Logo.rgb").write_bytes(logo_palette())
        (disk/"S").mkdir()
        (disk/"S/Startup-Sequence").write_bytes(b"SYS:Menu\n")
        generated = ROOT/"build/menu-data.i"
        generated.write_text(menu_data(catalog))
        menu = tmp/"Menu"
        compile_hunk("src/main.s", menu, vasm, vlink, ROOT)
        shutil.copy2(menu, disk/"Menu")
        (disk/"Menu").chmod(0o755)
        manifest = {"volume": VOLUME, "demos": catalog}
        (disk/"Manifest.json").write_text(json.dumps(manifest, indent=2)+"\n")
        hdf = tmp/(VOLUME+".hdf")
        make_hdf(xdftool, hdf, disk)
        # Publish only on complete success. Never append to an old image.
        destination = out/"disk"
        previous = out/"disk.previous"
        if previous.exists():
            shutil.rmtree(previous)
        if destination.exists():
            destination.rename(previous)
        try:
            disk.rename(destination)
            os.replace(hdf, out/hdf.name)
        except BaseException:
            if destination.exists():
                shutil.rmtree(destination)
            if previous.exists():
                previous.rename(destination)
            raise
        if previous.exists():
            shutil.rmtree(previous)
        print(f"\nBuilt {len(catalog)} demos / {sum(len(e['versions']) for e in catalog)} versions: {out/hdf.name}")


def refresh_menu():
    """Update the external text only; the assembled launcher and demos stay put."""
    out = ROOT/"build"
    disk = out/"disk"
    hdf = out/(VOLUME+".hdf")
    manifest = json.loads((disk/"Manifest.json").read_text())
    content = menu_text(manifest["demos"])
    xdftool = find_tool("xdftool")
    with tempfile.TemporaryDirectory(prefix="menu-", dir=out) as td:
        tmp = Path(td)
        files = {"Menu.txt": content, "Readme.txt": readme_text(), "Logo.rgb": logo_palette()}
        new_hdf = tmp/hdf.name
        shutil.copy2(hdf, new_hdf)
        for name,value in files.items():
            item=tmp/name
            item.write_bytes(value)
            if (disk/name).exists():
                run(xdftool, new_hdf, "delete", name)
            run(xdftool, new_hdf, "write", item, name)
            check=tmp/"check"
            run(xdftool, new_hdf, "read", name, check, capture=True)
            if check.read_bytes()!=value:
                raise RuntimeError(f"HDF menu verification failed: {name}")
            check.unlink()
        os.replace(new_hdf, hdf)
        for name in files:
            os.replace(tmp/name, disk/name)
    print("Updated the editable menu without rebuilding any binaries.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--projects", type=Path, default=ROOT.parent)
    parser.add_argument("--committed-only", action="store_true",
                        help="ignore local uncommitted changes, even on active branches")
    parser.add_argument("--menu-only", action="store_true", help="refresh menu, readme and palette in the existing disk and HDF; do not build any demo")
    args = parser.parse_args()
    args.projects = args.projects.resolve()
    try:
        if args.menu_only:
            refresh_menu()
        else:
            build(args)
    except (OSError, RuntimeError, subprocess.CalledProcessError) as err:
        parser.exit(1, f"build-demodisk: {err}\n")


if __name__ == "__main__":
    main()
