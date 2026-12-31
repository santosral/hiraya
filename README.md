# Hiraya: The Fall of Tondo

An HD-2D role-playing game prototype: pixel-art characters in a lit 3D world. It is set in the Philippines around 1571 and made with Godot 4.6.

![Amihan and Kaito cross the bamboo bridge in Cainta](docs/images/cainta.jpg)

## Screenshots

| | |
|---|---|
| ![Amihan stands in a circle of light and calls the dragon Langit](docs/images/summoning.jpg) | ![Amihan faces Magellan on the burning beach, with the battle menu open](docs/images/duel.jpg) |
| The summoning | The duel with Magellan |
| ![A ball of white fire hits a musketeer on the road](docs/images/road-battle.jpg) | ![Amihan and Kaito talk to the innkeeper in a bamboo room](docs/images/guest-house.jpg) |
| A battle on the road | The guest house in Cainta |

## Story

The armada of Magellan attacks Tondo at sunset. Amihan, a young summoner, calls the white dragon Langit to defend her home, but they are defeated. A swordsman named Kaito saves her, and the two walk through the burned fields to Cainta, a walled river town.

The events are fiction. The real Magellan died in 1521, fifty years before this story. [Decision 0009](docs/decisions/0009-cainta-of-1571.md) says what in Cainta comes from sources and what is a guess, and [decision 0011](docs/decisions/0011-clothing-from-the-boxer-codex.md) checks the clothing against the Boxer Codex. The [lore](docs/lore.md) has the world and its characters.

## Features

- **A story told in film scenes**, with voices and subtitles. Every film can be skipped.
- **Turn-based battles.** Faster fighters act more often, and the order is shown at the top. Basic attacks restore MP, and most strong ones spend it.
- **A duel** in which Amihan summons Langit against Magellan.
- **A party of two on the road.** Amihan heals and throws white fire, and Kaito fights with his cracked sword. Random battles start as you walk, and HP and MP refill after each one.
- **A peaceful town** with people to talk to and two houses to enter.

It takes about 15 minutes to play.

## Controls

| Action | Keyboard | Gamepad |
|---|---|---|
| Walk | Arrow keys or WASD | Left stick or D-pad |
| Run | Hold Shift | Hold B |
| Choose, talk, open a door | Enter or Space | A |
| Go back | Escape | B |
| Pause, skip a film | Escape | Start |

The mouse works in menus.

## Run it

There is no download yet, so the game runs from its source. You need Windows, [Godot 4.6.3](https://godotengine.org/download/archive/4.6.3-stable/) (the standard build, not .NET) and a graphics card that supports Vulkan or Direct3D 12.

1. Clone the repository.
2. Open `project.godot` in Godot. The first import takes a minute.
3. Press F5.

To export a Windows build, install the export templates with **Editor > Manage Export Templates**, then use **Project > Export > Windows**.

## How the HD-2D look works

| Part | How it is made | Where |
|---|---|---|
| Characters | Sculpted as 3D shapes in shaders, then turned into pixel-art frames | [`tools/sprites/`](tools/sprites/README.md) |
| Eight directions | Five drawn views, three of them mirrored | [Decision 0010](docs/decisions/0010-sprites-drawn-from-every-side.md) |
| Light on flat sprites | A normal map tells lamps and fires which side to light, in a few hard steps | [`person.gdshader`](src/world/person.gdshader) |
| Miniature look | The camera blurs what is near and far | [`camera_rig.gd`](src/world/camera_rig.gd) |
| Glow, fog and shadows | Godot's Forward+ renderer | [`scenery.gd`](src/world/scenery.gd), [`weather.gd`](src/world/weather.gd) |

## Development

You also need Git Bash and [uv](https://docs.astral.sh/uv/). Run these from the repository root, once:

```bash
uv sync
git config core.hooksPath .githooks
```

The tools look for Godot in `%LOCALAPPDATA%\Programs\Godot\4.6.3`. If yours is elsewhere, put the full path of its console version in the `GODOT` variable. Then:

| Task | Command |
|---|---|
| Check format, lint, import and tests | `.venv/Scripts/python.exe tools/verify.py` |
| Let a bot play the town in a minute (or `--from road`) | `.venv/Scripts/python.exe tools/playtest.py --from town --skip --fast` |
| Let a bot play the whole exported game in 10 minutes | `.venv/Scripts/python.exe tools/playtest.py --build` |
| Format the code | `.venv/Scripts/gdformat.exe src tests` |

The game is written in GDScript, and Python only runs the tools. To make new assets, you also need Node 24 for sprites, and ffmpeg and `uv sync --group voice` (a large download) for sounds and voices.

| Folder | What is in it |
|---|---|
| `src/`, `data/` | The game: scenes and scripts, and its fighters, actions and dialogue |
| `tests/` | Rules in `unit/`, scenes and input in `scene/` |
| `assets/` | Sprites, textures, music, sounds, voices and fonts |
| `tools/` | Checks, the playtest, and the makers of sprites, sounds and voices |
| `docs/` | Specs, decisions, reviews, lore and the error log |

Start with [the spec of the current chapter](docs/specs/road-to-cainta.md). [The workflow](docs/workflow.md) shows how a change gets from idea to game. [CLAUDE.md](CLAUDE.md) holds the rules for code, commits and assets, and people follow them too.

## Status

This is a prototype. The fall of Tondo and the road to Cainta can be played from start to finish, and the story stops in the town. There is no saving, and the game is in English only.

## Credits

The sprites were made for this project, and so were many of the sounds and the music of Cainta. The voices are synthetic, made with Kokoro. The other music and sounds are CC0, and the fonts are under the SIL Open Font License. [assets/CREDITS.md](assets/CREDITS.md) lists every source.

*Final Fantasy Resonance* and *Octopath Traveler* are references for style only. Nothing from them is in this repository.

## Licence

The code is under the [MIT licence](LICENSE). The licence for the original art, story and characters is not decided yet, so please ask before you reuse them.
