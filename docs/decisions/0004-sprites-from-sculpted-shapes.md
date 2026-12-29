# 0004: Sprites from sculpted 3D shapes

- **Status:** accepted
- **Context:** The game needs a girl, a dragon, a dark summoner, a chained monster and airships, animated and consistent. Codixel gives poor results when it draws complex subjects freehand, and there were no reference images at the time.
- **Decision:** Sculpt each subject as a 3D shape in a shader, render the poses on the GPU, and let Codixel turn the frames into pixel art (`tools/sprites/`).
- **Alternatives:** Freehand pixel art (weak on complex subjects). Free sprite packs (no matching set, and not our characters). AI image generators (need an account or a large model, and frames do not match each other).
- **Trade-offs:** Every pose is a parameter, so animation is cheap and consistent, but faces and hands stay simple. Replace the sheets one by one if an artist joins. Proportions, eye placement and contrast were later matched to store screenshots of the reference games; the designs stay original (`tools/sprites/README.md`). The game only reads the PNG files and `index.json`.
