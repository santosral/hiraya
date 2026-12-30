"""Let the bot play the whole game in a window. Exits 0 only when it gets through cleanly.

--skip   skip the films
--fast   play at four times the speed (films keep the pace of their voices)
--from   start at the road or in the town: --from town
--build  export the Windows build first and play that instead of the project
"""

import argparse
import re
import shutil
import subprocess
import sys

from verify import GODOT, GODOT_ERROR, ROOT

MINIMUM_FPS = 60
LONGEST_FREEZE_MS = 500
BUILD = ROOT / "build" / "Hiraya.exe"
SHOTS = ROOT / "artifacts" / "playtest"


def run(command: list[str], timeout: int) -> tuple[int, str]:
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
        return 1, f"timed out after {timeout}s"
    return result.returncode, result.stdout


def export() -> bool:
    BUILD.parent.mkdir(exist_ok=True)
    BUILD.unlink(missing_ok=True)
    # Godot keeps converted data here even after the script behind it has changed.
    shutil.rmtree(ROOT / ".godot" / "exported", ignore_errors=True)
    code, output = run(
        [GODOT, "--headless", "--path", str(ROOT), "--export-release", "Windows", str(BUILD)], 240
    )
    passed = code == 0 and BUILD.exists() and not GODOT_ERROR.search(output)
    print(f"{'PASS' if passed else 'FAIL'} export")
    if not passed:
        print(output)
    return passed


def main() -> int:
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--skip", action="store_true")
    parser.add_argument("--build", action="store_true")
    parser.add_argument("--fast", action="store_true")
    parser.add_argument("--from", dest="start", choices=["road", "town"])
    options = parser.parse_args()
    game = [GODOT, "--path", str(ROOT)]
    if options.build:
        if not export():
            return 1
        # The console wrapper passes on the game's output.
        game = [str(BUILD.with_name("Hiraya.console.exe"))]
    SHOTS.mkdir(parents=True, exist_ok=True)
    for shot in SHOTS.glob("*.jpg"):
        try:
            shot.unlink()
        except OSError:
            print(f"Close {shot}: it is open in another program")
            return 1
    bot = ["--", "--bot", f"--shots={SHOTS.as_posix()}"]
    bot += ["--skip"] if options.skip else []
    bot += ["--fast"] if options.fast else []
    bot += [f"--from={options.start}"] if options.start else []
    # Longer than the bot's own TIME_LIMIT, so that the bot can say where it got stuck.
    code, output = run([*game, *bot], 1080)
    problems = []
    if code != 0 or "bot: PASS" not in output:
        problems.append("the bot did not finish")
    if GODOT_ERROR.search(output):
        problems.append("the game printed errors")
    slow = [
        line for line in output.splitlines()
        if (match := re.search(r"ran at (\d+) fps", line)) and int(match[1]) < MINIMUM_FPS
    ]
    problems += slow
    problems += [
        line for line in output.splitlines()
        if (match := re.search(r"slowest frame (\d+) ms", line)) and int(match[1]) > LONGEST_FREEZE_MS
    ]
    print("\n".join(line for line in output.splitlines() if line.startswith("bot:")))
    print(f"{'FAIL' if problems else 'PASS'} playtest {'; '.join(problems)}")
    if problems:
        print(output)
    print(f"Look at the screenshots in {SHOTS}")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
