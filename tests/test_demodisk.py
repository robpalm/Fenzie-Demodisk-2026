"""Tests for collection layout and non-destructive source selection."""
import importlib.util
import json
import re
from pathlib import Path
import subprocess
import struct
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("demodisk", ROOT/"tools/build-demodisk.py")
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)


class DemodiskTests(unittest.TestCase):
    def test_manifest_order_and_packs(self):
        demos = json.loads((ROOT/"demos.json").read_text())["demos"]
        self.assertEqual(len(demos), 13)
        self.assertEqual(len({d["repo"] for d in demos}), 13)
        self.assertEqual(demos[0]["repo"], "TYO-MightyCopperlist")
        self.assertEqual(demos[-1]["repo"], "Defjam-RSI-Megademo")
        self.assertEqual(sorted(x for d in demos for x in d.get("resources", [])),
                         ["megademo.dat", "musicmix.dat", "whittaker.dat"])
        self.assertEqual([d["repo"] for d in demos if d["date"]=="15 May 1988"],
                         ["TYO-Arvika-Demo1", "TYO-Arvika-Demo2"])

    def test_editable_text_and_generated_path_table(self):
        demos = [
            {"date": "1987", "title": "One", "versions": {"Refined": {}}},
            {"date": "1988", "title": "Two", "versions": {"Refined": {}, "Directors": {}}}
        ]
        text = m.menu_text(demos).decode("ascii")
        self.assertNotIn("{{DEMOS}}", text)
        self.assertIn("\x1b[33m", text)
        plain = re.sub(r"\x1b\[[0-9;]*m", "", text)
        self.assertIn("01   1987", plain)
        self.assertIn("02 * 1988", plain)
        self.assertTrue(plain.endswith("Select: "))
        data = m.menu_data(demos)
        self.assertIn("DemoCount equ 2", data)
        self.assertIn("dc.l 0", data)
        self.assertIn("dc.l Path02D", data)
        self.assertNotIn("Path01D:", data)

    def test_disk_readme_is_editable_and_fits_one_console_page(self):
        text = m.readme_text().decode("ascii")
        self.assertTrue(text.startswith("\x1b[42m\x0c"))
        plain = re.sub(r"\x1b\[[0-9;]*m", "", text).replace("\x0c", "")
        rows = plain.splitlines()
        self.assertLessEqual(len(rows), 24)  # 26 console rows, including prompt and spacer
        self.assertTrue(all(len(row) <= 60 for row in rows))
        self.assertTrue(plain.strip())  # the prose itself is intentionally editable
        self.assertIn("R Readme.", (ROOT/"assets/menu.txt").read_text())

    def test_six_logo_colors_and_rows(self):
        palette=struct.unpack(">6H", m.logo_palette())
        self.assertEqual(len(set(palette)), 6)
        self.assertTrue(all(0<=c<=0xfff for c in palette))
        text=(ROOT/"assets/menu.txt").read_text().splitlines()
        self.assertTrue(any("D E M O D I S K" in row for row in text[6:]))
        self.assertIn("[orange]", text[0])
        source=(ROOT/"src/logo-copper.s").read_text()
        self.assertIn("#$dff186", source)
        self.assertIn("#9,d4", source)

    def test_link_keeps_initialized_hunk_tail(self):
        with tempfile.TemporaryDirectory() as td:
            folder = Path(td)
            exe = folder/"Demo"
            def run(*args, **kwargs):
                if args[0] == "vlink":
                    exe.write_bytes(m.HUNK_HEADER)
            with patch.object(m, "run", side_effect=run) as commands:
                m.compile_hunk("src/main.s", exe, "vasm", "vlink", folder)
            self.assertIn("-Z", commands.call_args_list[-1].args)

    def test_full_overscan_profile_preserves_wide_demo_artwork(self):
        profile = (ROOT/".vscode/copperline-a500.toml").read_text()
        self.assertRegex(profile, r'(?m)^overscan\s*=\s*"full"$')

    def test_snapshot_preserves_active_branch_and_dirty_files(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td); repo = root/"repo"; repo.mkdir()
            def git(*args):
                return subprocess.run(["git","-C",str(repo),*args],check=True,
                                      stdout=subprocess.PIPE, stderr=subprocess.PIPE).stdout
            git("init","-b","main")
            git("config","user.name","Test")
            git("config","user.email","test@example.invalid")
            (repo/"src.s").write_text("main")
            git("add","src.s"); git("commit","-m","initial")
            git("switch","-c","feature/directors-cut")
            (repo/"src.s").write_text("dc committed")
            git("add","src.s"); git("commit","-m","director")
            (repo/"src.s").write_text("dc working tree")
            (repo/"new.i").write_text("new table")
            status = git("status","--porcelain")
            a=m.snapshot(repo,"main",root/"main-export",False)
            b=m.snapshot(repo,"feature/directors-cut",root/"working-export",False)
            c=m.snapshot(repo,"feature/directors-cut",root/"committed-export",True)
            self.assertEqual((root/"main-export/src.s").read_text(),"main")
            self.assertEqual((root/"working-export/src.s").read_text(),"dc working tree")
            self.assertEqual((root/"working-export/new.i").read_text(),"new table")
            self.assertEqual((root/"committed-export/src.s").read_text(),"dc committed")
            self.assertFalse(a["dirty"]); self.assertTrue(b["dirty"]); self.assertFalse(c["dirty"])
            self.assertEqual(git("branch","--show-current").strip(),b"feature/directors-cut")
            self.assertEqual(git("status","--porcelain"),status)


if __name__ == "__main__":
    unittest.main()
