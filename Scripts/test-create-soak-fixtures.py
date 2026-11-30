#!/usr/bin/env python3
import contextlib
import io
import json
import os
from pathlib import Path
import runpy
import stat
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

SCRIPT = Path(__file__).with_name("create-soak-fixtures.py")
MODULE = runpy.run_path(str(SCRIPT))
CREATE = MODULE["create_fixture"]
MAIN = MODULE["main"]


class SoakFixtureTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.parent = Path(temp.name)
        patch = mock.patch.object(tempfile, "tempdir", str(self.parent))
        patch.start()
        self.addCleanup(patch.stop)

    def assert_fixture(self, result, expected):
        root = Path(result["root"])
        self.assertEqual(root.parent, self.parent)
        self.assertEqual(stat.S_IMODE(root.stat().st_mode), 0o700)
        self.assertEqual(result["glass_count"], len(expected))
        self.assertEqual(sorted(p.name for p in root.iterdir()),
                         [f"glass-{n:02d}" for n in range(1, len(expected) + 1)])
        self.assertEqual([f["regular_files"] for f in result["folders"]], expected)
        for folder, count in zip(result["folders"], expected):
            directory = root / folder["name"]
            self.assertEqual(stat.S_IMODE(directory.stat().st_mode), 0o700)
            actual = sorted(directory.iterdir())
            self.assertEqual([p.name for p in actual],
                             [f"fixture-{n:03d}.txt" for n in range(1, count + 1)])
            for number, path in enumerate(actual, 1):
                self.assertTrue(stat.S_ISREG(path.lstat().st_mode))
                self.assertEqual(path.read_bytes(),
                                 f"SchneeGlass synthetic fixture {number:03d}\n".encode("ascii"))

    def test_all_uniform_boundaries(self):
        for profile, count in (("empty", 0), ("500", 500), ("501", 501)):
            with self.subTest(profile=profile):
                self.assert_fixture(CREATE(1, profile), [count])

    def test_mixed_and_largest_glass_count(self):
        self.assert_fixture(CREATE(16, "mixed"), [0, 500, 501] * 5 + [0])

    def test_new_roots_never_reuse_previous_data(self):
        first = CREATE(1, "empty")
        marker = Path(first["root"]) / "glass-01" / "unchanged.txt"
        marker.write_text("untouched")
        second = CREATE(1, "empty")
        self.assertNotEqual(first["root"], second["root"])
        self.assertEqual(marker.read_text(), "untouched")
        self.assert_fixture(second, [0])

    def test_invalid_plan_creates_nothing(self):
        for glasses, profile in ((0, "empty"), (2, "empty"), (17, "500"),
                                 (True, "empty"), (1, "mixed"), (4, "unknown")):
            with self.subTest(glasses=glasses, profile=profile), self.assertRaises(ValueError):
                CREATE(glasses, profile)
        self.assertEqual(list(self.parent.iterdir()), [])

    def test_failed_creation_has_no_success_manifest(self):
        stdout, stderr = io.StringIO(), io.StringIO()
        with mock.patch.object(sys, "argv", [str(SCRIPT), "--glasses", "1", "--profile", "500"]), \
                mock.patch.object(Path, "open", side_effect=OSError("private/path")), \
                contextlib.redirect_stdout(stdout), contextlib.redirect_stderr(stderr):
            self.assertEqual(MAIN(), 1)
        self.assertEqual(stdout.getvalue(), "")
        self.assertNotIn("private/path", stderr.getvalue())
        self.assertEqual(len(list(self.parent.iterdir())), 1)

    def test_collision_does_not_overwrite(self):
        original_mkdir = Path.mkdir
        marker = []

        def mkdir_with_collision(directory, *args, **kwargs):
            original_mkdir(directory, *args, **kwargs)
            collision = directory / "fixture-001.txt"
            collision.write_bytes(b"existing")
            marker.append(collision)

        with mock.patch.object(Path, "mkdir", mkdir_with_collision), self.assertRaises(FileExistsError):
            CREATE(1, "500")
        self.assertEqual(len(marker), 1)
        self.assertEqual(marker[0].read_bytes(), b"existing")

    def test_cli_manifest(self):
        result = subprocess.run([sys.executable, str(SCRIPT), "--glasses", "4", "--profile", "empty"],
                                env={**os.environ, "TMPDIR": str(self.parent)},
                                capture_output=True, text=True, timeout=30)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assert_fixture(json.loads(result.stdout), [0] * 4)


if __name__ == "__main__":
    unittest.main()
