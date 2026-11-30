#!/usr/bin/env python3
"""Synthetic fixtures for the workspace state delivery summary contract."""
import io
import json
import pathlib
import runpy
import subprocess
import sys
import unittest

SCRIPT = pathlib.Path(__file__).with_name("summarize-workspace-state-delivery.py")
SUMMARY = runpy.run_path(str(SCRIPT))["summarize"]


def row(state="ready", elapsed="1"):
    return f"state={state} elapsed_ms={elapsed}\n"


class WorkspaceDeliverySummaryTests(unittest.TestCase):
    def test_groups_and_nearest_rank(self):
        body = "".join(row(elapsed=str(n)) for n in range(20, 0, -1))
        body += row("empty", "0") + row("failed", "0.125") + row("unavailable", "30")
        result = SUMMARY(io.StringIO(body), 23)
        self.assertEqual(result["record_count"], 23)
        self.assertEqual(result["schema_version"], 1)
        groups = result["groups"]
        self.assertEqual(set(groups), {"loading", "empty", "ready", "unavailable", "failed"})
        self.assertEqual(groups["ready"], dict(count=20, min_ms=1, p50_ms=10, p95_ms=19, max_ms=20))
        self.assertEqual(groups["failed"]["p50_ms"], 0.125)
        self.assertEqual(groups["empty"]["p95_ms"], 0)
        self.assertEqual(groups["unavailable"]["max_ms"], 30)
        self.assertEqual(groups["loading"], dict(count=0, min_ms=None, p50_ms=None, p95_ms=None, max_ms=None))

    def test_rejects_invalid_input(self):
        for body, count in (("", 1), (row(), 2), (row() * 2, 1), (row(elapsed="12").rstrip(), 1),
                            (row() + "\n", 1), (row(), 0), (row(), True), (row(), 100001),
                            (row("unknown"), 1), ("trigger=manual outcome=success elapsed_ms=1\n", 1)):
            with self.subTest(count=count, body=body), self.assertRaises(ValueError):
                SUMMARY(io.StringIO(body), count)
        for token in ("NaN", "inf", "-1", "1e3", "1,2", "1" * 300, "1.1234567890123", "1 path=secret"):
            with self.subTest(token=token), self.assertRaises(ValueError):
                SUMMARY(io.StringIO(row(elapsed=token)), 1)

    def test_stops_at_first_excess_record(self):
        class BoundedInput(io.StringIO):
            calls = 0

            def readline(self, size=-1):
                self.calls += 1
                if self.calls > 2:
                    raise AssertionError("Continued reading after excess record")
                return super().readline(size)

        stream = BoundedInput(row() * 3)
        with self.assertRaisesRegex(ValueError, "Record count mismatch"):
            SUMMARY(stream, 1)
        self.assertEqual(stream.calls, 2)

    def test_cli_fails_closed_and_omits_private_data(self):
        args = [sys.executable, str(SCRIPT), "--expected-records", "2"]
        result = subprocess.run(args, input=row() + "private-folder-name\n",
                                capture_output=True, text=True, timeout=10)
        self.assertEqual(result.returncode, 1)
        self.assertEqual(result.stdout, "")
        self.assertNotIn("private-folder-name", result.stderr)
        result = subprocess.run(args, input=row() * 2, capture_output=True,
                                text=True, timeout=10)
        self.assertEqual(result.returncode, 0)
        self.assertEqual(json.loads(result.stdout)["record_count"], 2)


if __name__ == "__main__":
    unittest.main()
