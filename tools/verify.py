"""Run every project check. Exits 0 only when all of them pass."""

import os
import re
import subprocess
import sys
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SCRIPTS = Path(sys.executable).parent
GODOT = os.environ.get("GODOT") or str(
    Path(os.environ["LOCALAPPDATA"])
    / "Programs/Godot/4.6.3/Godot_v4.6.3-stable_win64_console.exe"
)
# Godot can exit 0 after a script error, so its output is checked too.
GODOT_ERROR = re.compile(r"SCRIPT ERROR|Parse Error|^\W*ERROR:", re.MULTILINE)


# Each test process keeps about one core busy.
PROCESSES = 8


def run(name: str, command: list[str], timeout: int, is_godot: bool = False) -> bool:
    started = time.monotonic()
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
    if name.startswith("tests") and (
        "All tests passed!" not in result.stdout or "Leaked instance" in result.stdout
    ):
        passed = False
    print(f"{'PASS' if passed else 'FAIL'} {name} ({time.monotonic() - started:.0f} s)")
    if not passed:
        print(re.sub(r"(?m)^Loading resource: .*\n", "", result.stdout))
    return passed


def run_tests(godot: list[str]) -> bool:
    """Every scene test gets its own process, because they mostly wait. Unit tests share one."""
    gut = [*godot, "--verbose", "-s", "res://addons/gut/gut_cmdln.gd"]
    scenes = sorted((ROOT / "tests/scene").glob("test_*.gd"))
    # Not -gtest: it adds a file to the folders in .gutconfig.json, so every process would run everything.
    jobs = [("tests unit", "-gdir=res://tests/unit")]
    jobs += [(f"tests {path.stem}", f"-gselect={path.name}") for path in scenes]
    with ThreadPoolExecutor(PROCESSES) as pool:
        return all(list(pool.map(lambda job: run(job[0], [*gut, job[1]], 180, is_godot=True), jobs)))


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
        run_tests(godot),
    ]
    return 0 if all(results) else 1


if __name__ == "__main__":
    sys.exit(main())
