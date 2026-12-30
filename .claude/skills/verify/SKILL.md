---
name: verify
description: Prove that the game works - runs every check, plays the exported build with the bot, and looks at the screenshots. Use before calling any change done, and whenever the user says /verify.
---

# Verify

1. Run `.venv/Scripts/python.exe tools/verify.py` (format, lint, import, tests, leaks). Each scene test has its own process.
2. Let the bot play what the change touches: `.venv/Scripts/python.exe tools/playtest.py --from town --skip --fast`, or `--from road`, or neither for the first battle. Leave out `--skip` when a film changed. It fails on errors, or below 60 FPS.
   At the end of a goal, run `tools/playtest.py --build` once instead: the exported game, from the title, in real time, about 10 minutes.
3. Look at the screenshots in `artifacts/playtest/` with the Read tool: at least one of each stage, and everything the change touched. Check for text that is cut off or hard to read, characters that overlap the interface, and wrong poses.
4. For a new or changed character sprite, run `tools/compare_sprites.py`, look at `artifacts/compare.png`, and check the points under Style in `tools/sprites/README.md`.
5. Report each result as it is. Paste the PASS and FAIL lines. When something fails, fix the cause and start again at step 1. Never weaken a check.
6. List what only the owner can judge: sound, feel and fun.
