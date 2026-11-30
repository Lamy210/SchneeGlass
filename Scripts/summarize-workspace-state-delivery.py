#!/usr/bin/env python3
"""Summarize reviewed workspace-state-delivery message bodies, not raw logs."""
import argparse
from decimal import Decimal
import json
import re
import sys

STATES = ("loading", "empty", "ready", "unavailable", "failed")
MAX_RECORDS = 100_000
MAX_LINE = 256
RECORD = re.compile(
    r"state=(loading|empty|ready|unavailable|failed) "
    r"elapsed_ms=([0-9]{1,12}(?:\.[0-9]{1,12})?)"
)


def summarize(stream, expected_records):
    if type(expected_records) is not int or not 1 <= expected_records <= MAX_RECORDS:
        raise ValueError("Invalid expected record count")
    groups = {state: [] for state in STATES}
    count = 0
    while True:
        line = stream.readline(MAX_LINE + 1)
        if not line:
            break
        if len(line) > MAX_LINE or not line.endswith("\n"):
            raise ValueError("Incomplete record")
        match = RECORD.fullmatch(line[:-1])
        if match is None:
            raise ValueError("Invalid diagnostic message")
        if count >= expected_records:
            raise ValueError("Record count mismatch")
        state, elapsed = match.groups()
        groups[state].append(Decimal(elapsed))
        count += 1
    if count != expected_records:
        raise ValueError("Record count mismatch")

    def stats(values):
        ordered = sorted(values)
        n = len(ordered)
        if not n:
            return dict(count=0, min_ms=None, p50_ms=None, p95_ms=None, max_ms=None)
        return dict(count=n, min_ms=float(ordered[0]),
                    p50_ms=float(ordered[(n * 50 + 99) // 100 - 1]),
                    p95_ms=float(ordered[(n * 95 + 99) // 100 - 1]),
                    max_ms=float(ordered[-1]))

    return {"schema_version": 1, "record_count": count,
            "groups": {state: stats(groups[state]) for state in STATES}}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--expected-records", type=int, required=True)
    args = parser.parse_args()
    try:
        result = summarize(sys.stdin, args.expected_records)
        print(json.dumps(result, indent=2, sort_keys=True, allow_nan=False))
    except (ValueError, OSError, UnicodeError):
        print("Workspace state delivery summary failed: invalid or incomplete messages",
              file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
