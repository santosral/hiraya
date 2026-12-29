"""Append each failed tool call to a local log for later triage."""

import json
import os
import sys
from datetime import datetime, timezone
from pathlib import Path


def main() -> None:
    sys.stdin.reconfigure(encoding="utf-8", errors="replace")
    event = json.load(sys.stdin)
    if event.get("is_interrupt"):
        return
    tool_input = event.get("tool_input", {})
    entry = {
        "time": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "session": event.get("session_id"),
        "tool": event.get("tool_name"),
        "target": str(tool_input.get("command") or tool_input.get("file_path") or "")[:500],
        "error": str(event.get("error", ""))[:2000],
    }
    log = Path(os.environ["CLAUDE_PROJECT_DIR"]) / "artifacts" / "errors.jsonl"
    log.parent.mkdir(exist_ok=True)
    with log.open("a", encoding="utf-8") as file:
        file.write(json.dumps(entry, ensure_ascii=False) + "\n")


if __name__ == "__main__":
    main()
