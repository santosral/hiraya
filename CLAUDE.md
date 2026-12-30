# Hiraya

HD-2D game prototype: pixel-art characters in a lit 3D world. A short cinematic leads into one turn-based battle.

- What to build: `docs/specs/prototype.md`. Work from its checklist and tick an item only after its check passes.
- Why things are the way they are: `docs/decisions/`.
- Known failures and their guards: `docs/error-log.md`.

## Stack

Versions are pinned on purpose. Do not upgrade one without a decision record.

- Godot 4.6.3 (standard build, not .NET), Forward+ renderer, statically typed GDScript
- GUT 9.6.1 for tests, gdtoolkit 4.5.0 for formatting and linting
- Python 3.12 through uv for tools; Kokoro 0.9.4 for voices; ffmpeg 9.1 for audio and video
- Node 24 only runs Codixel's image helper

Godot 4.7 and later APIs do not exist here. Check the 4.6 docs (https://docs.godotengine.org/en/4.6/) when unsure of a class, method or signal.

## Commands

Run from the repository root in Git Bash.

- Check everything: `.venv/Scripts/python.exe tools/verify.py`
- Let the bot play only what you changed, about a minute: `.venv/Scripts/python.exe tools/playtest.py --from town --skip --fast` (`--from road` for the trail and its battles)
- Let the bot play the whole exported game in real time, about 10 minutes: `.venv/Scripts/python.exe tools/playtest.py --build`. Once at the end of a goal, not after each change. Data can break only in the export, so do not skip it.
- Format: `.venv/Scripts/gdformat.exe src tests`
- One test file: `"$GODOT" --headless --path . -s res://addons/gut/gut_cmdln.gd -gselect=test_input.gd`
- Fresh clone: `uv sync --group voice`, then `git config core.hooksPath .githooks`

Tool locations, if they are not on PATH:

- Godot: `$LOCALAPPDATA/Programs/Godot/4.6.3/Godot_v4.6.3-stable_win64_console.exe`
- Node: `$LOCALAPPDATA/Programs/nodejs/node-v24.24.0-win-x64/node.exe`

## Layout

- `src/`: game scenes and scripts
- `data/`: fighters and actions as `.tres` files
- `tests/unit/`: rules with no scene tree; `tests/scene/`: scenes and input
- `assets/`: art, audio and fonts
- `tools/`: Python tooling
- `artifacts/`: local logs, screenshots and videos, not committed
- `addons/` and `.claude/skills/codixel/`: third-party code, do not edit

## Code

- Give every variable, parameter and return value a static type. Untyped declarations are errors.
- Keep battle rules in plain `RefCounted` classes that never touch nodes, so they can be unit tested. Scenes display the results.
- Define characters, skills and items as custom `Resource` files, not as constants in scripts.
- Pass a seeded `RandomNumberGenerator` into anything random.
- Signals go up, method calls go down. Use an autoload only for state that outlives a scene.
- Read input through named actions, never raw key codes.
- Tests wait on signals or conditions, not fixed delays. They let a battle finish, because Godot leaks what a paused `await` holds when its node is freed.

## Done means

The `/verify` skill runs all of this.

1. `tools/verify.py` exits 0. Never weaken, skip or delete a check to get there.
2. New behavior has a test that failed before the change.
3. For visual changes, you ran the scene in a window, took a screenshot and looked at it.

Headless Godot renders nothing, so screenshots and `--write-movie` need a window. You cannot judge sound, feel or fun; list those for the user to check.

## Commits

- Conventional Commits, title only: `feat: add turn order queue`. No scope, body or co-author.
- One behavior per commit, tests included. Keep it as small as it can be while `verify` still passes.
- Commit refactors, formatting and dependency changes separately from behavior.
- Join `verify` and `git commit` with `&&`, so that a failed check cannot be committed.
- Git hooks reject bad titles, commits over 200 hand-written lines, unformatted scripts, and commits that need a file you did not add. Fix or split the commit; do not use `--no-verify`.

## Decisions and errors

- Choosing between real alternatives (tool, version, architecture, scope)? Add a record in `docs/decisions/`, following its README.
- A hook appends failed tool calls to `artifacts/errors.jsonl`. Before finishing a session, triage new entries into `docs/error-log.md` and ignore harmless ones, such as a search with no matches.
- When a failure could happen again, prefer an automatic guard (test, lint rule, hook) over a new rule in this file.

## Assets

- Use original characters, names, story and music. Resonance and Octopath are references for style only: follow the proportions in `tools/sprites/README.md`, and keep reference images in `artifacts/references/`, never in the repository.
- Third-party assets must be CC0 or similarly free. Record source, author and licence in `assets/CREDITS.md` in the same commit.
- Voice tools must be free and open source. Do not use ElevenLabs. Never clone a real person's voice.

## Skills

Use these without being asked. Subagents too.

| When | Use |
|---|---|
| Before a new Godot system | the matching `godot-prompter:*` skill, then say which pattern you chose, what you rejected and why |
| Movement, camera, input | `player-controller`, `camera-system`, `input-handling` |
| Animation, shaders, light | `animation-system`, `shader-basics`, `3d-essentials`, `rendering-pipeline` |
| Sound, interface, effects | `audio-system`, `hud-system`, `particles-vfx` |
| An engine bug, or slow frames | `godot-debugging`, `godot-optimization` |
| Pixel art | `codixel` |
| Before a commit that changes the game | `/verify` |
| After each part of a goal | `/code-review high`, then fix the findings and review the fixes |

- GodotPrompter: this file wins where they disagree, and its Godot 4.7+ and C# advice does not apply. Extending a system that exists needs no skill.
- Codixel asks the user to approve each step. In an unattended run, use placeholders and list the art that needs review.
- Search the web for references and engine behavior you are unsure of. Never put the project's or the owner's name in a request.
