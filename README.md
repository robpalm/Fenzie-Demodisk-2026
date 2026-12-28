# Fenzie-Demodisk-2026

**The Amiga years, 1987–1988 — restored and collected in 2026 by Fenzie.**

A bootable Amiga hardfile containing the 13 restored productions in
chronological order. Each has a Refined version; productions with a local
`feature/directors-cut` branch also have a Director's Cut selection. The
original demo repositories, their assets, and their historical binaries
remain the source of truth.

## Run

In VS Code, choose **Copperline / Demodisk / A500 / KS1.3**. The pre-launch
task rebuilds the entire collection, then boots the HDF. Choose
**Existing HDF** to skip the build and boot the existing image.

The initial supported configuration is a PAL A500, Kickstart 1.3 and
512 KiB Chip + 512 KiB slow RAM. The Copperline profile uses Full overscan
so Megademo Director’s Cut can display its 352-pixel Part 2 lettering.
All 18 initially included variants have been launched from
the image with this configuration. The menu closes its console while a
demo is running to free memory and prevent keyboard input from leaking
back into the menu. The two large collections also started with only
512 KiB Chip after this change; the full 512 KiB-only matrix is not yet
verified.

The AmigaDOS menu accepts a number followed by Return. For example, `02`
starts Refined Test The Sprite, and `02D` starts Director's Cut. An asterisk
marks all Director's Cut choices. Use each production's usual exit controls
to return to the menu. Q exits to DOS.

## Build

The collection repository sits alongside the demo repositories:

```text
projects/
  Fenzie-Demodisk-2026/
  TYO-MightyCopperlist/
  Outrunners-TestTheSprite/
  ...
```

With Python 3, vasm, vlink, xdftool and xdms installed, run:

```sh
python3 tools/build-demodisk.py
```

Or choose **Fenzie: Build Demodisk** (the default VS Code build task).

The build:

1. Reads the explicit, chronologically ordered `demos.json` catalog.
2. Exports each local repository's `main` and, if present,
   `feature/directors-cut` to an isolated temporary build directory. It uses
   the current working tree when the chosen branch is checked out, including
   pending source edits; otherwise it reads the local Git commit. It never
   switches a sibling project’s branch or writes to its build folder.
3. Runs each demo's own resource-preparation script where needed and then
   assembles and links its own entry point with vasm/vlink. Linking uses
   `-Z` to retain initialized trailing zero bytes: Kickstart 1.x hardfile
   LoadSeg may otherwise leave stale memory in the last rows of bitplanes.
4. Copies each HUNK executable and its adjacent runtime data packs to its
   own directory. No files conflict between versions.
5. Generates the selection table and builds the small collection launcher.
6. Builds and readback-verifies a fresh 16 MiB OFS partition HDF from scratch.
   Publishing occurs only after success, not by modifying an older image.

Use `--committed-only` to exclude pending working-tree edits. The build
never fetches or pushes repositories. `--projects PATH` overrides the
sibling-repository directory. All variant refs, commits, working-tree flags
and SHA-256 checksums of the actual outputs are recorded in the image's
`Manifest.json`.

## Edit the menu

The editable ASCII layout is `assets/menu.txt`. Its `{{DEMOS}}` placeholder
is replaced by the dates and titles from the catalog, with stars for
Director's Cut versions. The final ASCII file is `Menu.txt` at the HDF root
and in the ordinary build folder; the launcher reads it each time the menu
is displayed. Native console colours are expressed using the template's
readable tags: `[white]`, `[orange]`, `[blue]`, `[black]`, `[black-bg]`,
`[blue-bg]`, `[reset]`, and `[clear]`. The builder translates them into
AmigaDOS console control codes. The logo occupies six text rows without
a separator line. The six RGB12 colours in `assets/logo-colors.txt` are
taken from The Mighty Copperlist's palette; the build writes them to
`Logo.rgb`. A temporary graphics.library user Copper list gives each
Topaz 8 console row its own colour (using the orange pen so the white
window border is unchanged). The original palette is restored below the
logo, and the Copper list is detached and freed before running any demo
or quitting. Missing or invalid colour data falls back to native ANSI text.

To change only the logo, decoration or instructions:

```sh
python3 tools/build-demodisk.py --menu-only
```

Or choose **Fenzie: Refresh ASCII Menu** in VS Code. This refreshes only
the separate text and logo palette files in the existing collection; no demos or launcher
are recompiled. Adjust the dates, titles or order in `demos.json` and do
a full build to change the numbered selections themselves.

## Output

```text
build/
  Fenzie-Demodisk-2026.hdf    bootable OFS partition hardfile
  disk/
    Menu                   68000 AmigaDOS launcher
    Menu.txt               plain ASCII menu
    Logo.rgb               six editable RGB12 colour values (binary)
    Manifest.json          exact build provenance
    S/Startup-Sequence    starts Menu
    Demos/01/Refined/Demo
    Demos/02/Refined/Demo
    Demos/02/Directors/Demo
    ...
```

The launcher uses DOS Lock/CurrentDir, LoadSeg and UnLoadSeg to start
one of the restored demos in its own directory, then unload it when it
returns. Its console is closed before loading the demo and opened fresh
on return, so music-disk function keys do not affect the next selection. No commercial Workbench files or ROMs are included. The
Copperline configuration mounts the bare partition hardfile through
its virtual hard-drive controller; other emulators can mount it as an
OFS hardfile with 16 surfaces and 32 sectors per track, 512-byte sectors.

The displayed dates are the working chronology, not claims about exact
development days. Approximate months and seasons remain approximate;
the two same-day party demos are ordered by title/number.

## Tests

```sh
python3 -B -m unittest discover -s tests -q
```

Original graphics, music, and historic material remain credited to
their respective creators. No new licence is asserted for those assets.
