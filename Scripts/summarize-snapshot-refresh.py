#!/usr/bin/env python3
"""Aggregate reviewed snapshot-refresh message bodies, never raw unified-log metadata."""
import argparse
import io
from decimal import Decimal
import json
import re
import sys

TRIGGERS = ("manual", "filesystemEvent")
OUTCOMES = ("success", "identityMismatch", "failure", "discarded")
MAX_LINE = 256
MAX_RECORDS = 100_000
MAX_NDJSON_LINE = 65_536
SUBSYSTEM = "io.github.lamy210.schneeglass"
CATEGORY = "snapshot-refresh"
RECORD = re.compile(
    r"trigger=(manual|filesystemEvent) "
    r"outcome=(success|identityMismatch|failure|discarded) "
    r"elapsed_ms=([0-9]{1,12}(?:\.[0-9]{1,12})?)"
)


def require(condition, message):
    if not condition:
        raise ValueError(message)


def nearest_rank(ordered, percentile):
    # Integer arithmetic: ceil(n * p / 100), using a one-based rank.
    return ordered[(len(ordered) * percentile + 99) // 100 - 1]


def summarize(stream, expected_records):
    require(type(expected_records) is int and 1 <= expected_records <= MAX_RECORDS,
            "Invalid expected record count")
    groups = {(trigger, outcome): [] for trigger in TRIGGERS for outcome in OUTCOMES}
    count = 0
    while True:
        line = stream.readline(MAX_LINE + 1)
        if not line:
            break
        require(len(line) <= MAX_LINE and line.endswith("\n"), "Incomplete record")
        match = RECORD.fullmatch(line[:-1])
        require(match is not None, "Invalid diagnostic message")
        count += 1
        require(count <= expected_records, "Record count mismatch")
        trigger, outcome, elapsed = match.groups()
        groups[(trigger, outcome)].append(Decimal(elapsed))
    require(count == expected_records, "Record count mismatch")

    def stats(values):
        ordered = sorted(values)
        if not ordered:
            return {"count": 0, "min_ms": None, "p50_ms": None, "p95_ms": None,
                    "max_ms": None}
        return {"count": len(ordered), "min_ms": float(ordered[0]),
                "p50_ms": float(nearest_rank(ordered, 50)),
                "p95_ms": float(nearest_rank(ordered, 95)),
                "max_ms": float(ordered[-1])}

    return {
        "schema_version": 1,
        "record_count": count,
        "groups": {
            trigger: {outcome: stats(groups[(trigger, outcome)]) for outcome in OUTCOMES}
            for trigger in TRIGGERS
        },
    }


def unique_object(pairs):
    result = {}
    for key, value in pairs:
        require(key not in result, "Duplicate JSON key")
        result[key] = value
    return result


def reject_constant(_):
    raise ValueError("Nonstandard JSON constant")


def summarize_ndjson(stream, expected_records, pid):
    """Accept only already-filtered, complete NDJSON records for one reviewed PID."""
    require(type(pid) is int and 1 <= pid <= 2_147_483_647, "Invalid PID")
    require(type(expected_records) is int and 1 <= expected_records <= MAX_RECORDS,
            "Invalid expected record count")
    messages = []
    while True:
        line = stream.readline(MAX_NDJSON_LINE + 1)
        if not line:
            break
        require(len(line) <= MAX_NDJSON_LINE and line.endswith("\n"),
                "Incomplete NDJSON record")
        record = json.loads(line, object_pairs_hook=unique_object,
                            parse_constant=reject_constant)
        require(type(record) is dict, "Invalid NDJSON object")
        require(record.get("subsystem") == SUBSYSTEM
                and record.get("category") == CATEGORY
                and type(record.get("processID")) is int
                and record["processID"] == pid, "Unexpected log origin")
        message = record.get("eventMessage")
        require(type(message) is str and len(message) < MAX_LINE
                and RECORD.fullmatch(message) is not None, "Invalid diagnostic message")
        require(len(messages) < expected_records, "Record count mismatch")
        messages.append(message + "\n")
    # Reuse the same strict message parser and statistical implementation.
    return summarize(io.StringIO("".join(messages)), expected_records)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--expected-records", type=int, required=True)
    parser.add_argument("--source", choices=("messages", "ndjson"), default="messages")
    parser.add_argument("--pid", type=int, help="required for already-filtered NDJSON")
    args = parser.parse_args()
    try:
        if args.source == "ndjson":
            result = summarize_ndjson(sys.stdin, args.expected_records, args.pid)
        else:
            require(args.pid is None, "PID is only supported for NDJSON")
            result = summarize(sys.stdin, args.expected_records)
        print(json.dumps(result, indent=2, sort_keys=True, allow_nan=False))
    except (ValueError, OSError, UnicodeError, RecursionError):
        # Raw input may contain sensitive paths. Never echo it or the exception.
        print("Snapshot refresh summary failed: invalid or incomplete messages",
              file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
