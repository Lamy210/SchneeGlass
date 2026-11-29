#!/usr/bin/env python3
"""Synthetic fixtures for the normalized snapshot-refresh message contract."""
import io
import json
import pathlib
import runpy
import subprocess
import sys
import unittest

SCRIPT = pathlib.Path(__file__).with_name("summarize-snapshot-refresh.py")
SUMMARY = runpy.run_path(str(SCRIPT))["summarize"]


def row(trigger="manual", outcome="success", elapsed="1"):
    return f"trigger={trigger} outcome={outcome} elapsed_ms={elapsed}\n"


class SnapshotRefreshSummaryTests(unittest.TestCase):
    def test_groups_and_nearest_rank(self):
        body = "".join(row(elapsed=str(n)) for n in range(20, 0, -1))
        body += row("filesystemEvent", "success", "0.125")
        body += row(outcome="failure", elapsed="999")
        body += row(outcome="identityMismatch", elapsed="7")
        body += row("filesystemEvent", "discarded", "3")
        result = SUMMARY(io.StringIO(body), 24)
        self.assertEqual(result["record_count"], 24)
        manual = result["groups"]["manual"]
        self.assertEqual(manual["success"], {
            "count": 20, "min_ms": 1, "p50_ms": 10, "p95_ms": 19, "max_ms": 20})
        self.assertEqual(manual["failure"]["p95_ms"], 999)
        self.assertEqual(manual["identityMismatch"]["count"], 1)
        self.assertEqual(manual["discarded"]["count"], 0)
        self.assertIsNone(manual["discarded"]["p50_ms"])
        events = result["groups"]["filesystemEvent"]
        self.assertEqual(events["success"]["p50_ms"], 0.125)
        self.assertEqual(events["discarded"]["count"], 1)

    def test_rejects_incomplete_extra_or_invalid_input(self):
        for body, count in (("", 1), (row(), 2), (row() * 2, 1),
                            (row().rstrip("\n"), 1), (row() + "\n", 1),
                            (row(), 0), (row(), 100001)):
            with self.subTest(body=body, count=count), self.assertRaises(ValueError):
                SUMMARY(io.StringIO(body), count)

    def test_rejects_noncanonical_and_private_messages(self):
        for token in ("NaN", "inf", "-1", "1e3", "/private/path", "1,2",
                      "1" * 300, "1.1234567890123"):
            with self.subTest(token=token), self.assertRaises(ValueError):
                SUMMARY(io.StringIO(row(elapsed=token)), 1)
        for body in (row("unknown"), row(outcome="unknown"), "PID=123 " + row(),
                     row().rstrip("\n") + " path=/private\n"):
            with self.subTest(body=body), self.assertRaises(ValueError):
                SUMMARY(io.StringIO(body), 1)

    def test_cli_reports_no_partial_json_or_private_input(self):
        args = [sys.executable, str(SCRIPT), "--expected-records", "2"]
        result = subprocess.run(args, input=row() + "secret-folder-name\n",
                                capture_output=True, text=True, timeout=10)
        self.assertEqual(result.returncode, 1)
        self.assertEqual(result.stdout, "")
        self.assertNotIn("secret-folder-name", result.stderr)
        result = subprocess.run(args, input=row() * 2, capture_output=True,
                                text=True, timeout=10)
        self.assertEqual(result.returncode, 0)
        self.assertEqual(json.loads(result.stdout)["record_count"], 2)


if __name__ == "__main__":
    unittest.main()
