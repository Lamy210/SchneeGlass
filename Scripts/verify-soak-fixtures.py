#!/usr/bin/env python3
"""Check the final state of an explicitly selected synthetic S01 fixture, read-only."""
import argparse
from contextlib import contextmanager
import json
import os
from pathlib import Path
import stat
import sys

COUNTS = (1, 4, 8, 16)
PROFILES = {"empty": (0,), "500": (500,), "501": (501,), "mixed": (0, 500, 501)}


@contextmanager
def opened(name, flags, parent=None):
    fd = os.open(name, flags | os.O_NOFOLLOW, dir_fd=parent)
    try:
        yield fd
    finally:
        os.close(fd)


def identity(info):
    return (info.st_dev, info.st_ino, info.st_mode, info.st_size,
            info.st_mtime_ns, info.st_ctime_ns, info.st_nlink)


def check_directory(fd):
    info = os.fstat(fd)
    if not stat.S_ISDIR(info.st_mode) or stat.S_IMODE(info.st_mode) != 0o700 or info.st_uid != os.getuid():
        raise ValueError("Not a private fixture directory")
    return identity(info)


def check_file(parent, name, expected):
    # Refuse nonregular entries before opening; nonblocking/no-follow also protect
    # against a FIFO or symlink substituted between stat and open.
    before = os.stat(name, dir_fd=parent, follow_symlinks=False)
    if not stat.S_ISREG(before.st_mode) or before.st_nlink != 1 or before.st_size != len(expected):
        raise ValueError("Unexpected file metadata")
    with opened(name, os.O_RDONLY | os.O_NONBLOCK, parent) as fd:
        if identity(os.fstat(fd)) != identity(before):
            raise ValueError("File changed during check")
        # At most the expected length plus one byte; never read arbitrary large data.
        with os.fdopen(os.dup(fd), "rb") as stream:
            if stream.read(len(expected) + 1) != expected:
                raise ValueError("Unexpected fixture content")
        if identity(os.fstat(fd)) != identity(before):
            raise ValueError("File changed during check")


def verify_fixture(root, glasses, profile):
    if type(glasses) is not int or glasses not in COUNTS or profile not in PROFILES:
        raise ValueError("Invalid fixture plan")
    if glasses == 1 and profile == "mixed":
        raise ValueError("Mixed fixture requires multiple Glasses")
    root = Path(root)
    if not root.is_absolute() or not root.name.startswith("schneeglass-soak-") or root.name == "schneeglass-soak-":
        raise ValueError("Expected explicit synthetic fixture root")
    counts = PROFILES[profile]
    plan = {f"glass-{i + 1:02d}": counts[i % len(counts)] for i in range(glasses)}
    with opened(root, os.O_RDONLY | os.O_DIRECTORY) as root_fd:
        root_before = check_directory(root_fd)
        if set(os.listdir(root_fd)) != set(plan):
            raise ValueError("Unexpected root entries")
        for folder, count in plan.items():
            with opened(folder, os.O_RDONLY | os.O_DIRECTORY, root_fd) as directory:
                before = check_directory(directory)
                expected = {f"fixture-{n:03d}.txt": f"SchneeGlass synthetic fixture {n:03d}\n".encode("ascii")
                            for n in range(1, count + 1)}
                if set(os.listdir(directory)) != set(expected):
                    raise ValueError("Unexpected folder entries")
                for name, content in expected.items():
                    check_file(directory, name, content)
                if check_directory(directory) != before:
                    raise ValueError("Folder changed during check")
        if check_directory(root_fd) != root_before:
            raise ValueError("Root changed during check")
    return {"schema_version": 1, "profile": profile, "glass_count": glasses,
            "regular_files": sum(plan.values()), "matches_expected": True}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", required=True)
    parser.add_argument("--glasses", type=int, choices=COUNTS, required=True)
    parser.add_argument("--profile", choices=PROFILES, required=True)
    args = parser.parse_args()
    try:
        result = verify_fixture(args.root, args.glasses, args.profile)
        print(json.dumps(result, sort_keys=True, indent=2))
    except (OSError, ValueError):
        print("Fixture verification failed: mismatch or unreadable fixture", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
