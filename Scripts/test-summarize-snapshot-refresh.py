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
MODULE = runpy.run_path(str(SCRIPT))
SUMMARY = MODULE["summarize"]
SUMMARY_NDJSON = MODULE["summarize_ndjson"]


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


def log_record(message=None, **overrides):
    record = {
        "subsystem": "io.github.lamy210.schneeglass",
        "category": "snapshot-refresh",
        "processID": 123,
        "eventMessage": row().rstrip("\n") if message is None else message,
        "processImagePath": "/private/synthetic/path",
    }
    record.update(overrides)
    return json.dumps(record) + "\n"


class NDJSONSummaryTests(unittest.TestCase):
    def test_matches_message_summary_without_metadata(self):
        messages = row() + row("filesystemEvent", "failure", "2.5")
        raw = "".join(log_record(line) for line in messages.splitlines())
        result = SUMMARY_NDJSON(io.StringIO(raw), 2, 123)
        self.assertEqual(result, SUMMARY(io.StringIO(messages), 2))
        self.assertNotIn("private", json.dumps(result))

    def test_rejects_mixed_origin_and_malformed_records(self):
        cases = [
            log_record(processID=456), log_record(processID=True),
            log_record(subsystem="other"), log_record(category="other"),
            log_record(message="private path"), log_record(message="NaN"),
            log_record().rstrip("\n"), "[]\n", "{}\n", "{\n",
            log_record().replace('"processID": 123', '"processID": 123, "processID": 123'),
            log_record().replace('"processID": 123', '"processID": NaN'),
            log_record(processImagePath="x" * 65_536),
            log_record() + log_record(),
        ]
        for raw in cases:
            with self.subTest(raw=raw[:80]), self.assertRaises(ValueError):
                SUMMARY_NDJSON(io.StringIO(raw), 1, 123)

    def test_stops_reading_at_first_excess_record(self):
        class BoundedInput(io.StringIO):
            def __init__(self, body):
                super().__init__(body)
                self.calls = 0

            def readline(self, size=-1):
                self.calls += 1
                if self.calls > 2:
                    raise AssertionError("Read continued after excess record")
                return super().readline(size)

        stream = BoundedInput(log_record() * 3)
        with self.assertRaisesRegex(ValueError, "Record count mismatch"):
            SUMMARY_NDJSON(stream, 1, 123)
        self.assertEqual(stream.calls, 2)

    def test_rejects_count_or_pid_mismatch(self):
        for count, pid in ((2, 123), (0, 123), (1, None), (1, True), (1, -1)):
            with self.subTest(count=count, pid=pid), self.assertRaises(ValueError):
                SUMMARY_NDJSON(io.StringIO(log_record()), count, pid)

    def test_cli_does_not_emit_partial_summary_or_raw_metadata(self):
        args = [sys.executable, str(SCRIPT), "--source", "ndjson",
                "--pid", "123", "--expected-records", "2"]
        raw = log_record() + log_record(processID=456, processImagePath="secret-path")
        result = subprocess.run(args, input=raw, capture_output=True,
                                text=True, timeout=10)
        self.assertEqual(result.returncode, 1)
        self.assertEqual(result.stdout, "")
        self.assertNotIn("secret-path", result.stderr)
        result = subprocess.run(args, input=log_record() * 2, capture_output=True,
                                text=True, timeout=10)
        self.assertEqual(result.returncode, 0)
        self.assertEqual(json.loads(result.stdout)["record_count"], 2)


if __name__ == "__main__":
    unittest.main()
