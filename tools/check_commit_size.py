"""Reject commits that change too many hand-written lines."""

import subprocess
import sys

LIMIT = 200
EXCLUDED = [
    "addons/",
    ".claude/skills/codixel/",
    "docs/",
    "assets/",
    "uv.lock",
    "*.uid",
    "*.import",
    "*.tscn",
]


def main() -> int:
    pathspec = ["."] + [f":(exclude){path}" for path in EXCLUDED]
    output = subprocess.run(
        ["git", "diff", "--cached", "--numstat", "--", *pathspec],
        capture_output=True,
        text=True,
        check=True,
    ).stdout
    changed = 0
    for line in output.splitlines():
        added, deleted, _ = line.split("\t", 2)
        if added != "-":
            changed += int(added) + int(deleted)
    if changed > LIMIT:
        print(f"Commit changes {changed} lines; the limit is {LIMIT}. Split it by behavior.")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
