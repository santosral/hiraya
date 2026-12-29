"""Run every project check. Exits 0 only when all of them pass."""

import os
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SCRIPTS = Path(sys.executable).parent
GODOT = os.environ.get("GODOT") or str(
    Path(os.environ["LOCALAPPDATA"])
    / "Programs/Godot/4.6.3/Godot_v4.6.3-stable_win64_console.exe"
)
# Godot can exit 0 after a script error, so its output is checked too.
GODOT_ERROR = re.compile(r"SCRIPT ERROR|Parse Error|^\W*ERROR:", re.MULTILINE)


def run(name: str, command: list[str], timeout: int, is_godot: bool = False) -> bool:
    try:
        result = subprocess.run(
            command,
            cwd=ROOT,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            encoding="utf-8",
            errors="replace",
            timeout=timeout,
        )
    except subprocess.TimeoutExpired:
        print(f"FAIL {name}: timed out after {timeout}s")
        return False
    passed = result.returncode == 0
    if is_godot and GODOT_ERROR.search(result.stdout):
        passed = False
    if name == "tests" and (
        "All tests passed!" not in result.stdout or "Leaked instance" in result.stdout
    ):
        passed = False
    print(f"{'PASS' if passed else 'FAIL'} {name}")
    if not passed:
        print(re.sub(r"(?m)^Loading resource: .*\n", "", result.stdout))
    return passed


def main() -> int:
    # A pipe on Windows defaults to cp1252, which cannot hold all tool output.
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    sources = [
        str(path.relative_to(ROOT))
        for folder in ("src", "tests", "tools")
        for path in sorted((ROOT / folder).rglob("*.gd"))
    ]
    godot = [GODOT, "--headless", "--path", str(ROOT)]
    results = [
        run("format", [str(SCRIPTS / "gdformat.exe"), "--check", *sources], 60),
        run("lint", [str(SCRIPTS / "gdlint.exe"), *sources], 60),
        run("lint tools", [str(SCRIPTS / "ruff.exe"), "check", "tools", ".claude/hooks"], 60),
        run("import", [*godot, "--import"], 180, is_godot=True),
        run("tests", [*godot, "--verbose", "-s", "res://addons/gut/gut_cmdln.gd"], 180, is_godot=True),
    ]
    return 0 if all(results) else 1


if __name__ == "__main__":
    sys.exit(main())
