# Error log

Failures worth learning from, newest first. Raw failures are in `artifacts/errors.jsonl`, which is local only.

**Status** is one of:

- **open:** not solved yet
- **guarded:** a check, pin or hook now prevents or catches it
- **documented:** written down, because a guard is not worth it

## 2026-12-30: Kokoro crashed on import

- **Error:** `module 'torch.jit' has no attribute 'script'`
- **Cause:** Kokoro does not limit its PyTorch version, so uv chose 2.16, which removed that function.
- **Fix:** pinned PyTorch 2.8 and Transformers 4.x.
- **Status:** guarded by `pyproject.toml` and `uv.lock`

## 2026-12-30: `unzip` not found

- **Error:** `unzip: command not found`
- **Cause:** Git Bash on this PC does not include it.
- **Fix:** use `/c/Windows/System32/tar.exe -xf`, which also opens zip files.
- **Status:** documented
