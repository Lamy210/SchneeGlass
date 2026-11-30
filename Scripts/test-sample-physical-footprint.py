#!/usr/bin/env python3
"""Compile the native probe and observe only a disposable child in macOS CI."""
import csv
import pathlib
import subprocess
import tempfile
import unittest

SOURCE = pathlib.Path(__file__).with_name("sample-physical-footprint.c")


class PhysicalFootprintTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temp = tempfile.TemporaryDirectory()
        cls.addClassCleanup(cls.temp.cleanup)
        root = pathlib.Path(cls.temp.name)
        cls.probe = root / "probe"
        cls.child_binary = root / "SchneeGlass"
        cls.other_binary = root / "Other"
        flags = ["xcrun", "clang", "-std=c11", "-Wall", "-Wextra", "-Werror"]
        subprocess.run(flags + [str(SOURCE), "-o", str(cls.probe)], check=True, timeout=30)
        source = root / "child.c"
        source.write_text('#include <stdio.h>\nint main(void) { puts("ready"); fflush(stdout); return getchar() == EOF; }\n')
        for binary in (cls.child_binary, cls.other_binary):
            subprocess.run(flags + [str(source), "-o", str(binary)], check=True, timeout=30)

    def probe_args(self, pid, interval=5, samples=1):
        return [str(self.probe), "--pid", str(pid), "--interval", str(interval), "--samples", str(samples)]

    def run_probe(self, pid, interval=5, samples=1):
        return subprocess.run(self.probe_args(pid, interval, samples), capture_output=True,
                              text=True, timeout=15)

    def child(self, binary):
        child = subprocess.Popen([str(binary)], stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                 stderr=subprocess.DEVNULL, text=True)
        self.addCleanup(child.wait, timeout=5)
        self.addCleanup(child.stdout.close)
        self.addCleanup(child.stdin.close)
        self.assertEqual(child.stdout.readline(), "ready\n")
        return child

    def test_valid_sample(self):
        child = self.child(self.child_binary)
        result = self.run_probe(child.pid)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stderr, "")
        rows = list(csv.reader(result.stdout.splitlines()))
        self.assertEqual(rows[0], ["sample", "elapsed_seconds", "physical_footprint_bytes"])
        self.assertEqual(len(rows), 2)
        self.assertEqual(rows[1][0], "1")
        self.assertGreaterEqual(float(rows[1][1]), 0)
        self.assertGreater(int(rows[1][2]), 0)
        self.assertNotIn(str(self.child_binary), result.stdout + result.stderr)

    def test_rejects_other_executable(self):
        child = self.child(self.other_binary)
        result = self.run_probe(child.pid)
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(len(result.stdout.splitlines()), 1)
        self.assertNotIn(str(self.other_binary), result.stdout + result.stderr)

    def test_invalid_arguments(self):
        for pid, interval, samples in ((0, 5, 1), ("+1", 5, 1), ("1x", 5, 1),
                                       ("999999999999999", 5, 1), (1, 4, 1), (1, 3601, 1),
                                       (1, 5, 0), (1, 5, 10001)):
            with self.subTest(pid=pid, interval=interval, samples=samples):
                result = self.run_probe(pid, interval, samples)
                self.assertNotEqual(result.returncode, 0)
                self.assertEqual(result.stdout, "")

    def test_stops_when_target_exits(self):
        child = self.child(self.child_binary)
        with subprocess.Popen(self.probe_args(child.pid, samples=2), stdout=subprocess.PIPE,
                              stderr=subprocess.PIPE, text=True) as probe:
            header = probe.stdout.readline()
            first = probe.stdout.readline()
            child.stdin.close()
            child.wait(timeout=5)
            rest, errors = probe.communicate(timeout=15)
        self.assertTrue(header.startswith("sample,"))
        self.assertTrue(first.startswith("1,"))
        self.assertNotEqual(probe.returncode, 0)
        self.assertEqual(rest, "")
        self.assertNotIn(str(self.child_binary), errors)


if __name__ == "__main__":
    unittest.main()
