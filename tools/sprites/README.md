# Sprite pipeline

Characters are sculpted as 3D shapes in shaders, rendered on the GPU at four times their final size, then turned into pixel art with Codixel. To change a design, edit its `.gdshader`. To change poses or frame counts, edit `sprites.json`.

    GODOT="$LOCALAPPDATA/Programs/Godot/4.6.3/Godot_v4.6.3-stable_win64_console.exe"
    NODE="$LOCALAPPDATA/Programs/nodejs/node-v24.24.0-win-x64/node.exe"
    mkdir -p artifacts/frames
    "$GODOT" --path tools/sprites -- "$(pwd -W)/artifacts/frames"
    "$NODE" tools/sprites/pack.js artifacts/frames assets/sprites
    "$NODE" tools/sprites/textures.js assets/textures

Add a sprite name as the last argument of the first two programs to rebuild only sprites whose name starts with it.

An animation with `"views": true` is drawn once for every entry in the sprite's `"views"`: front, back, side and two diagonals. The game mirrors three of them, which gives eight directions. `"frontal": 1` evens out the face for the front view.

People also get a normal map in `assets/sprites/normals/`. `src/world/person.gdshader` uses it to light the side that faces a lamp or a fire, in flat steps. Sunlight falls evenly, because the sculpture already has its own shading.

## One base for every character

`head.gdshaderinc` holds the face, eye and fringe, so all human characters look like one cast. A new character uses it and the camera numbers of `amihan` in `sprites.json` (mirror `yaw` when facing right), with the head's center at y = 1.30. `body.gdshaderinc` holds the legs, torso, arms and poses. Give them their own hair, costume, colors and accessories on top. Do not tune an eye for one character: change the base.

## Style

Measured from store screenshots of *Final Fantasy Resonance* and *Octopath Traveler II*. Follow these proportions with original designs: never trace a sprite, or copy a character's hair, costume or colors.

- **Body:** 3 to 3.5 heads tall for heroes. Feet apart, as if ready to fight.
- **Face:** small, about 40% of the head's width, with straight cheeks and a rounded, U-shaped chin. Neither a ball nor a point.
- **Hair placement:** it frames the face. A lock hangs in front of it, another falls behind the eye, and the fringe reaches the lashes. No bare forehead.
- **Eye:** only the near eye shows, at the edge of the visible face: right against the near hair lock, 50 to 90% of the way back, with bare cheek in front of it. Never in the middle. It is about 4 pixels wide and 5 tall, right under the fringe, with a dark lash line on top and toward the nose, a colored iris below and white toward the ear.
- **Hair:** wavy and a bit spiky, never a smooth cap or straight curtains. Pointed fringe locks end at different heights, small spikes break the outline, and long hair fans out into several pointed tips.
- **Costume:** two or three small bright details, such as trim, a jewel or a cape.
- **Contrast:** near-black shadows and outline, clear highlights, strong colors.

Keep reference images in `artifacts/references/`, which git ignores. Put crops of single characters in `artifacts/references/characters/`, and of their heads, from hair top to chin, in `artifacts/references/heads/`. After every change to a character, run `.venv/Scripts/python.exe tools/compare_sprites.py <sheet names>`, look at `artifacts/compare.png`, and check each point above before committing.
