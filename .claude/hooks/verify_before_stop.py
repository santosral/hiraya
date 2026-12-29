"""Send Claude back to work when it stops with code that does not pass tools/verify.py."""

import hashlib
import json
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(os.environ["CLAUDE_PROJECT_DIR"])
STAMP = ROOT / "artifacts" / "verified"
# Everything git tracks except files no check reads.
WATCHED = [".", ":!docs", ":!*.md", ":!.claude/skills"]


def fingerprint() -> str:
    """Identify the current content of everything verify checks."""
    listing = subprocess.run(
        ["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard", "--", *WATCHED],
        cwd=ROOT,
        capture_output=True,
        check=True,
    ).stdout.split(b"\0")
    digest = hashlib.sha256()
    for name in sorted(set(filter(None, listing))):
        path = ROOT / os.fsdecode(name)
        digest.update(name + (path.read_bytes() if path.is_file() else b""))
    return digest.hexdigest()


def main() -> int:
    current = fingerprint()
    if STAMP.exists() and STAMP.read_text() == current:
        return 0
    result = subprocess.run(
        [sys.executable, "tools/verify.py"],
        cwd=ROOT,
        capture_output=True,
        encoding="utf-8",
        errors="replace",
    )
    if result.returncode == 0:
        STAMP.parent.mkdir(exist_ok=True)
        # Files that changed during the run were not checked, so leave them for the next stop.
        if fingerprint() == current:
            STAMP.write_text(current)
        return 0
    # Block once per stop, so a problem Claude cannot fix does not trap the session.
    if json.load(sys.stdin).get("stop_hook_active"):
        return 0
    print(f"tools/verify.py fails. Fix it before stopping.\n{result.stdout[-4000:]}", file=sys.stderr)
    return 2


if __name__ == "__main__":
    sys.exit(main())
