---
name: verify
description: Prove that the game works - runs every check, plays the exported build with the bot, and looks at the screenshots. Use before calling any change done, and whenever the user says /verify.
---

# Verify

1. Run `.venv/Scripts/python.exe tools/verify.py` (format, lint, import, tests, leaks). About 25 seconds.
2. Run `.venv/Scripts/python.exe tools/playtest.py --build`. It exports the game, then a bot plays it from title to victory and back through real input events. It fails on errors, or below 60 FPS. About 2.5 minutes, and it opens a window. For a change that does not touch the cinematic, add `--skip`.
3. Look at the screenshots in `artifacts/playtest/` with the Read tool: at least one of each stage, and everything the change touched. Check for text that is cut off or hard to read, characters that overlap the interface, and wrong poses.
4. For a new or changed character sprite, run `tools/compare_sprites.py`, look at `artifacts/compare.png`, and check the points under Style in `tools/sprites/README.md`.
5. Report each result as it is. Paste the PASS and FAIL lines. When something fails, fix the cause and start again at step 1. Never weaken a check.
6. List what only the owner can judge: sound, feel and fun.
