"""Rejects a commit that only works together with files that are not in it.

The checks run on the working folder, so they pass even when a new script was forgotten.
Also rejects staged GDScript that is not formatted.
"""

import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CLASS = re.compile(r"^class_name (\w+)", re.MULTILINE)
CODE = (".gd", ".tres", ".tscn", ".gdshader", ".gdshaderinc")


def git(*arguments: str) -> str:
    return subprocess.run(
        ["git", *arguments], cwd=ROOT, check=True, capture_output=True, encoding="utf-8"
    ).stdout


def missing(staged: dict[str, str], forgotten: list[str]) -> list[str]:
    """Names every use of a forgotten file in the staged ones."""
    names = {f"res://{path}": path for path in forgotten}
    for path in forgotten:
        if path.endswith(".gd"):
            for name in CLASS.findall((ROOT / path).read_text(encoding="utf-8")):
                names[name] = path
    return [
        f"{user} uses {name}, but {path} is not in the commit"
        for user, text in staged.items()
        for name, path in names.items()
        if re.search(rf"(?<!\w){re.escape(name)}(?!\w)", text)
    ]


def main() -> int:
    changed = git("diff", "--cached", "--name-only", "--diff-filter=ACMR").splitlines()
    staged = {path: git("show", f":{path}") for path in changed if path.endswith(CODE)}
    forgotten = git("ls-files", "--others", "--exclude-standard").splitlines()
    problems = missing(staged, forgotten)
    for path, text in staged.items():
        if path.startswith(("src/", "tests/")) and path.endswith(".gd"):
            formatter = Path(sys.executable).parent / "gdformat.exe"
            # With "-" the formatter ignores --check and always succeeds, so compare its output.
            result = subprocess.run([formatter, "-"], input=text, capture_output=True, encoding="utf-8")
            if result.returncode != 0 or result.stdout.rstrip() != text.rstrip():
                problems.append(f"{path} is not formatted")
    print("\n".join(problems))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
