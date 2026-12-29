# Sprite pipeline

Characters are sculpted as 3D shapes in shaders, rendered on the GPU at four times their final size, then turned into pixel art with Codixel. To change a design, edit its `.gdshader`. To change poses or frame counts, edit `sprites.json`.

    GODOT="$LOCALAPPDATA/Programs/Godot/4.6.3/Godot_v4.6.3-stable_win64_console.exe"
    NODE="$LOCALAPPDATA/Programs/nodejs/node-v24.24.0-win-x64/node.exe"
    mkdir -p artifacts/frames
    "$GODOT" --path tools/sprites -- "$(pwd -W)/artifacts/frames"
    "$NODE" tools/sprites/pack.js artifacts/frames assets/sprites
    "$NODE" tools/sprites/textures.js assets/textures

Add a sprite name as the last argument of the first two programs to rebuild only sprites whose name starts with it.

## One base for every character

`head.gdshaderinc` holds the face, eye and fringe, so all human characters look like one cast. A new character uses it and the camera numbers of `amihan` in `sprites.json` (mirror `yaw` when facing right), with the head's center at y = 1.30. Give them their own hair, costume, colors and accessories on top. Do not tune an eye for one character: change the base.

## Style

Measured from store screenshots of *Final Fantasy Resonance* and *Octopath Traveler II*. Follow these proportions with original designs: never trace a sprite, or copy a character's hair, costume or colors.

- **Body:** 3 to 3.5 heads tall for heroes. Feet apart, as if ready to fight.
- **Face:** small, about 40% of the head's width, with straight cheeks and a rounded, U-shaped chin. Neither a ball nor a point.
- **Hair placement:** it frames the face. A lock hangs in front of it, another falls behind the eye, and the fringe reaches the lashes. No bare forehead.
- **Eye:** only the near eye shows. It is about 4 pixels wide and 5 tall, right under the fringe and close to the rear lock, with a dark lash line on top, a colored iris below and white toward the ear.
- **Hair:** separate strands with highlights and loose tips, not a smooth cap.
- **Costume:** two or three small bright details, such as trim, a jewel or a cape.
- **Contrast:** near-black shadows and outline, clear highlights, strong colors.

Keep reference images in `artifacts/references/`, which git ignores. Put crops of single characters in `artifacts/references/characters/`, and of their heads, from hair top to chin, in `artifacts/references/heads/`. After every change to a character, run `.venv/Scripts/python.exe tools/compare_sprites.py <sheet names>`, look at `artifacts/compare.png`, and check each point above before committing.
