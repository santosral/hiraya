# Movement, light and sound

**Status:** built. The owner has still to judge the last point. Requested by the owner on 2026-12-30, after the town of `road-to-cainta.md`.

## Intent

Make walking feel alive and make sword fights sound real. The references are *Final Fantasy Resonance* and *Octopath Traveler*, for style only. What is known about how they do it, and what we chose, is in `docs/decisions/0010-sprites-drawn-from-every-side.md`.

## Rules

### Movement
- Amihan and Kaito are drawn from eight directions, so they face where they walk on the 3D ground.
- Feet do not slide: the walk animation keeps the pace of the real speed, also with a half-pressed stick.
- Hair, shawl, sash and sleeves react. They trail behind a walk, swing forward when it stops, and settle.
- Holding a button runs. Kaito keeps up.
- When she stops, she keeps looking the way she went.

### Light
- A light in the world brightens the side of a character that faces it: the camp fire, the smithy. Sunlight falls evenly, because the pixels already have their own shading.
- The pixels stay sharp and flat bands of color stay visible.

### Sound
- Sword sounds are made from real recordings of metal, free to use and credited. Quick cuts, heavy cuts and Magellan's greatsword sound different.
- The same sound never plays twice in a row for repeated hits and steps.
- Steps sound like the ground: earth, grass, wood.
- All music has about the same loudness.

## Build order

Each step has its test first, then `/verify` and `/code-review`.

1. Eight directions, pace, start and stop, running
2. Light on characters
3. Swords, steps and loudness
4. Playtest of the exported build, judgement and a recording

## Acceptance criteria

### Movement
- [x] Each of the eight directions shows its own view, and standing still keeps it (`test_gait.gd`)
- [x] One step covers the same ground at every speed, within 10% (`test_gait.gd`)
- [x] Hair and cloth swing on after she stops, then settle (`test_gait.gd`, picture series)
- [x] Running works with keyboard and gamepad, and Kaito stays close (`test_road.gd`, with simulated input; no real gamepad was used)
- [x] No battle starts in town when running either (`test_calm.gd`)

### Light
- [x] Every human who appears in the world has a normal map (`test_sprite_actor.gd`)
- [x] The camp fire and the smithy light the near side only (before and after images)
- [x] 60 FPS or more in every part (`tools/playtest.py --build`: 74 or more)

### Sound
- [x] Every sword sound comes from a recording and is credited (`tools/make_blades.py`, `assets/CREDITS.md`)
- [x] Repeated hits and steps vary (`test_audio.gd`)
- [x] Steps on the bridge sound like wood (`test_audio.gd`)
- [x] All music is within 2 dB of the same loudness (measured with ebur128: 0.8 dB apart)

### For the owner to judge
- [ ] How walking and running feel, whether the swords sound real, and the music

## Out of scope

Jumping, dodging, moving during battles, new places and new story.
