# 0010: Sprites drawn from every side, with light on them

- **Status:** accepted. Extends 0004.
- **Context:** On the map, characters had one view toward the camera and one away from it, mirrored for left and right. Walking straight up, down or sideways looked like sliding, hair moved the same whether they walked or stood, and lamps beside them had no effect.
- **What we know of the references:** The makers of *Final Fantasy Resonance* turn 3D models into pixel images, redraw sprites to fit the camera angle, and blend them in with light, depth of field and bloom ([80.lv interview](https://80.lv/articles/interview-how-final-fantasy-resonance-turns-hd-2d-pixel-art-into-a-cinematic-experience)). We found no official word on directions, frame counts or hair in either game, so those are our own choices.
- **Decision:**
  - Draw five views (front, back, side and two diagonals) and mirror three of them, which gives eight. Our sprites are already sculpted in 3D, so a view is a number, not a new drawing.
  - Bake hair and cloth into the frames, with short animations for starting and stopping.
  - Render a normal map with every frame and light sprites with a small shader.
  - Build sword sounds from the CC0 recordings we already credit, instead of pure synthesis.
- **Alternatives:** Hair as a moving chain at run time (smooth motion on pixel art looks foreign, and it would need its own drawing for every pose). Real 3D characters with a pixel filter (pixels crawl when the camera moves). Paid sound packs (the owner wants free ones).
- **Trade-offs:** About three times as many frames for the two heroes. Mirroring swaps the hand that holds the staff, as many classic games do.
