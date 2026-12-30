# Hiraya: The Fall of Tondo

An HD-2D role-playing game prototype: pixel-art characters in a lit 3D world. It is set in the Philippines around 1571 and made with Godot 4.6.

![Amihan and Kaito cross the bamboo bridge in Cainta](docs/images/cainta.jpg)

## The story so far

The armada of Magellan attacks Tondo at night. Amihan, a summoner, calls the white dragon Langit to defend her home and loses. A swordsman named Kaito saves her, and the two walk through the burned fields to Cainta, a walled river town.

The characters and the story are invented. The people and places borrow names from history, but this is not a history lesson. [Decision 0009](docs/decisions/0009-cainta-of-1571.md) says what in Cainta comes from sources and what is a guess, and [decision 0011](docs/decisions/0011-clothing-from-the-boxer-codex.md) checks the clothing against the Boxer Codex.

## What you can play

1. The opening film and the duel on the beach
2. The rescue
3. The road to Cainta, with random battles
4. The town of Cainta

It takes about 15 minutes. All voices have subtitles.

| Action | Keyboard | Gamepad |
|---|---|---|
| Walk | Arrow keys or WASD | Left stick or D-pad |
| Run | Hold Shift | Hold B |
| Choose, talk, open a door | Enter or Space | A |
| Go back | Escape | B |
| Pause, skip a film | Escape | Start |

## Run it

You need Windows, [Godot 4.6.3](https://godotengine.org/download/archive/4.6.3-stable/) (the standard build, not .NET) and a graphics card that supports Vulkan or Direct3D 12.

1. Clone the repository.
2. Open `project.godot` in Godot. The first import takes a minute.
3. Press F5.

There is no download yet. To export a Windows build, use **Project > Export > Windows** in Godot.

## Work on it

You also need Git Bash and [uv](https://docs.astral.sh/uv/). Run these from the repository root, once:

```bash
uv sync --group voice
git config core.hooksPath .githooks
```

The tools look for Godot in `%LOCALAPPDATA%\Programs\Godot\4.6.3`. If yours is elsewhere, put the full path of its console version in the `GODOT` variable. Then:

| Task | Command |
|---|---|
| Check format, lint, import and tests | `.venv/Scripts/python.exe tools/verify.py` |
| Let a bot play the town in a minute (or `--from road`) | `.venv/Scripts/python.exe tools/playtest.py --from town --skip --fast` |
| Let a bot play the whole exported game in 10 minutes | `.venv/Scripts/python.exe tools/playtest.py --build` |
| Format the code | `.venv/Scripts/gdformat.exe src tests` |

Python only runs the tools. The game itself is all GDScript.

| Folder | What is in it |
|---|---|
| `src/`, `data/` | The game: scenes and scripts, and its fighters, actions and dialogue |
| `tests/` | Rules in `unit/`, scenes and input in `scene/` |
| `assets/` | Sprites, textures, music, sounds, voices and fonts |
| `tools/` | Checks, the playtest, and the makers of sprites, sounds and voices |
| `docs/` | Specs, decisions, reviews, lore and the error log |

Start with [the spec of the current chapter](docs/specs/road-to-cainta.md). [CLAUDE.md](CLAUDE.md) holds the rules for code, commits and assets, and people follow them too.

## Credits and licence

The code is under the [MIT licence](LICENSE). Music, sounds, voices and fonts come from free sources, listed in [assets/CREDITS.md](assets/CREDITS.md). *Final Fantasy Resonance* and *Octopath Traveler* are references for style only; nothing from them is in this repository.
