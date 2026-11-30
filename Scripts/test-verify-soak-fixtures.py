#!/usr/bin/env python3
import json
import os
from pathlib import Path
import runpy
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

HERE = Path(__file__).parent
SCRIPT = HERE / "verify-soak-fixtures.py"
CREATE = runpy.run_path(str(HERE / "create-soak-fixtures.py"))["create_fixture"]
VERIFY = runpy.run_path(str(SCRIPT))["verify_fixture"]


class VerifySoakFixtureTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.parent = Path(temp.name)
        patch = mock.patch.object(tempfile, "tempdir", str(self.parent))
        patch.start()
        self.addCleanup(patch.stop)

    def fixture(self, profile="500", glasses=1):
        return Path(CREATE(glasses, profile)["root"])

    def test_success_boundary_and_mixed(self):
        for profile, glasses, count in (("empty", 1, 0), ("500", 1, 500),
                                       ("501", 1, 501), ("mixed", 16, 5005)):
            with self.subTest(profile=profile):
                root = self.fixture(profile, glasses)
                self.assertEqual(VERIFY(root, glasses, profile), {
                    "schema_version": 1, "profile": profile, "glass_count": glasses,
                    "regular_files": count, "matches_expected": True})

    def test_missing_extra_renamed_and_wrong_plan(self):
        for change in ("missing", "extra", "rename", "wrong-plan"):
            with self.subTest(change=change):
                root = self.fixture()
                folder = root / "glass-01"
                target = folder / "fixture-001.txt"
                if change == "missing":
                    target.unlink()
                elif change == "extra":
                    (folder / ".DS_Store").touch()
                elif change == "rename":
                    target.rename(folder / "renamed.txt")
                with self.assertRaises(ValueError):
                    VERIFY(root, 1, "501" if change == "wrong-plan" else "500")

    def test_same_size_corruption_is_detected_without_mutating(self):
        root = self.fixture()
        target = root / "glass-01" / "fixture-001.txt"
        damaged = b"X" + target.read_bytes()[1:]
        target.write_bytes(damaged)
        with self.assertRaises(ValueError):
            VERIFY(root, 1, "500")
        self.assertEqual(target.read_bytes(), damaged)

    def test_rejects_symlink_hardlink_fifo_and_directory(self):
        for kind in ("symlink", "hardlink", "fifo", "directory"):
            with self.subTest(kind=kind):
                root = self.fixture()
                target = root / "glass-01" / "fixture-001.txt"
                outside = self.parent / (kind + "-outside")
                outside.write_bytes(target.read_bytes())
                target.unlink()
                if kind == "symlink":
                    target.symlink_to(outside)
                elif kind == "hardlink":
                    os.link(outside, target)
                elif kind == "fifo":
                    os.mkfifo(target)
                else:
                    target.mkdir()
                with self.assertRaises((OSError, ValueError)):
                    VERIFY(root, 1, "500")
                self.assertEqual(outside.read_bytes(), b"SchneeGlass synthetic fixture 001\n")

    def test_rejects_root_and_folder_symlinks(self):
        root = self.fixture("empty")
        alias = self.parent / "schneeglass-soak-alias"
        alias.symlink_to(root, target_is_directory=True)
        with self.assertRaises(OSError):
            VERIFY(alias, 1, "empty")
        folder = root / "glass-01"
        folder.rename(self.parent / "outside-folder")
        folder.symlink_to(self.parent / "outside-folder", target_is_directory=True)
        with self.assertRaises(OSError):
            VERIFY(root, 1, "empty")

    def test_rejects_nonprivate_and_invalid_plan(self):
        root = self.fixture("empty")
        root.chmod(0o755)
        with self.assertRaises(ValueError):
            VERIFY(root, 1, "empty")
        root.chmod(0o700)
        for glasses, profile in ((True, "empty"), (2, "empty"), (1, "mixed"), (1, "unknown")):
            with self.subTest(glasses=glasses, profile=profile), self.assertRaises(ValueError):
                VERIFY(root, glasses, profile)
        with self.assertRaises(ValueError):
            VERIFY(self.parent, 1, "empty")

    def test_cli_aggregate_only_and_failure_no_output(self):
        root = self.fixture("empty")
        args = [sys.executable, str(SCRIPT), "--root", str(root), "--glasses", "1", "--profile", "empty"]
        success = subprocess.run(args, capture_output=True, text=True, timeout=10)
        self.assertEqual(success.returncode, 0, success.stderr)
        self.assertEqual(json.loads(success.stdout)["regular_files"], 0)
        self.assertNotIn(str(root), success.stdout)
        (root / "glass-01" / "private-name").touch()
        failure = subprocess.run(args, capture_output=True, text=True, timeout=10)
        self.assertEqual(failure.returncode, 1)
        self.assertEqual(failure.stdout, "")
        self.assertNotIn("private-name", failure.stderr)
        self.assertNotIn(str(root), failure.stderr)


if __name__ == "__main__":
    unittest.main()
