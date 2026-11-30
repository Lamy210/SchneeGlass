#!/usr/bin/env python3
import io
import json
import pathlib
import runpy
import subprocess
import sys
import unittest

SCRIPT = pathlib.Path(__file__).with_name("summarize-physical-footprint.py")
MODULE = runpy.run_path(str(SCRIPT))
HEADER = MODULE["HEADER"]
SUMMARY = MODULE["summarize"]


def body(rows):
    return HEADER + "".join(f"{i},{t},{v}\n" for i, (t, v) in enumerate(rows, 1))


class FootprintSummaryTests(unittest.TestCase):
    def test_statistics_and_windows(self):
        rows = [(i * 60, i + 1) for i in range(20)]
        result = SUMMARY(io.StringIO(body(rows)), 20, 60, 1140)
        self.assertEqual(result["observed_span_seconds"], 1140)
        self.assertEqual(result["window_sample_count"], 4)
        self.assertEqual(result["physical_footprint_bytes"], {
            "min": 1, "p50_nearest_rank": 10, "p95_nearest_rank": 19, "max": 20,
            "first_window_p50": 2, "last_window_p50": 18, "last_minus_first_p50": 16})

    def test_exact_bytes_and_single_sample(self):
        maximum = 2**64 - 1
        result = SUMMARY(io.StringIO(body([(0, maximum)])), 1, 5, 0)
        self.assertEqual(result["physical_footprint_bytes"]["p50_nearest_rank"], maximum)
        self.assertIsNone(result["physical_footprint_bytes"]["last_minus_first_p50"])
        self.assertIsNone(result["max_observation_gap_seconds"])

    def test_duration_and_gap_boundaries(self):
        raw = body([("0.001", 9), ("10.001", 8), ("20.002", 7)])
        result = SUMMARY(io.StringIO(raw), 3, 5, 20)
        self.assertEqual(result["gaps_over_twice_nominal_wait"], 1)
        self.assertEqual(result["max_observation_gap_seconds"], 10.001)
        self.assertEqual(result["physical_footprint_bytes"]["last_minus_first_p50"], -2)
        with self.assertRaisesRegex(ValueError, "duration"):
            SUMMARY(io.StringIO(body([(0, 1), ("4.999", 2)])), 2, 5, 5)

    def test_rejects_invalid_input(self):
        good = body([(0, 123)])
        for raw, count in (("", 1), (HEADER, 1), (good, 2), (good + "2,5,2\n", 1),
                           (good.rstrip("\n"), 1), (HEADER + "2,0,1\n", 1),
                           (body([(5, 1), (4, 1)]), 2), (good, 0), (good, True),
                           (good, 10001), (good.replace("bytes", "kib"), 1)):
            with self.subTest(raw=raw, count=count), self.assertRaises(ValueError):
                SUMMARY(io.StringIO(raw), count, 5, 0)
        for value in ("-1", "1.5", "NaN", "1e6", str(2**64), "1" * 300, "private/path"):
            with self.subTest(value=value), self.assertRaises(ValueError):
                SUMMARY(io.StringIO(body([(0, value)])), 1, 5, 0)
        for interval, minimum in ((4, 0), (3601, 0), (True, 0), (5, -1), (5, True)):
            with self.subTest(interval=interval, minimum=minimum), self.assertRaises(ValueError):
                SUMMARY(io.StringIO(good), 1, interval, minimum)

    def test_excess_record_stops_reading(self):
        class Bounded(io.StringIO):
            calls = 0

            def readline(self, size=-1):
                self.calls += 1
                if self.calls > 3:
                    raise AssertionError("Read after excess record")
                return super().readline(size)

        stream = Bounded(body([(0, 1), (5, 2), (10, 3)]))
        with self.assertRaisesRegex(ValueError, "Sample count"):
            SUMMARY(stream, 1, 5, 0)
        self.assertEqual(stream.calls, 3)

    def test_cli_no_partial_output_or_private_data(self):
        args = [sys.executable, str(SCRIPT), "--expected-samples", "1", "--interval", "5",
                "--minimum-observed-seconds", "0"]
        failed = subprocess.run(args, input=body([(0, "private-name")]), capture_output=True,
                                text=True, timeout=10)
        self.assertEqual(failed.returncode, 1)
        self.assertEqual(failed.stdout, "")
        self.assertNotIn("private-name", failed.stderr)
        success = subprocess.run(args, input=body([(0, 123)]), capture_output=True,
                                 text=True, timeout=10)
        self.assertEqual(success.returncode, 0)
        self.assertEqual(json.loads(success.stdout)["sample_count"], 1)


if __name__ == "__main__":
    unittest.main()
