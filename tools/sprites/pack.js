"use strict";
// Turns rendered frames into pixel-art sprite sheets with Codixel.
// Usage: node pack.js <frames folder> <output folder> [sprite name]
const fs = require("fs");
const path = require("path");
const P = require("../../.claude/skills/codixel/core/pixel.js");

const [frames, output, only = ""] = process.argv.slice(2);
const sprites = JSON.parse(fs.readFileSync(path.join(__dirname, "sprites.json"), "utf8"));

function toPixels(file, size, outline) {
  const small = P.resize(P.load(file), size[0], size[1], { mode: true });
  const clean = P.smoothEdge(P.cleanup(small, { tol: 20 }));
  if (!outline) return clean;
  // The outline grows the image by one pixel on each side; crop back to keep the frame size.
  return P.crop(P.outline(clean, P.rgb(...outline)), 1, 1, size[0], size[1]);
}

const index = {};
for (const [name, sprite] of Object.entries(sprites)) {
  // World units per pixel, and where the sculpture's origin sits relative to the image center.
  const unit = sprite.params.view_height / sprite.size[1];
  const origin = sprite.params.view_center.map((v) => Math.round((v / unit) * 100) / 100);
  // Which way the sprite looks: -1 is left, 1 is right.
  const faces = sprite.params.yaw < 0 ? 1 : -1;
  index[name] = { size: sprite.size, unit, origin, faces, animations: {} };
  for (const [animation, data] of Object.entries(sprite.animations)) {
    index[name].animations[animation] = { frames: data.frames, loop: !!data.loop };
    if (!name.startsWith(only)) continue;
    const list = [];
    for (let i = 0; i < data.frames; i++) {
      const file = path.join(frames, `${name}-${animation}-${String(i).padStart(2, "0")}.png`);
      list.push(toPixels(file, sprite.size, sprite.outline === undefined ? [28, 18, 38] : sprite.outline));
    }
    P.save(P.pack(list, { cols: list.length, pad: 0 }), path.join(output, `${name}_${animation}.png`));
  }
}
fs.writeFileSync(path.join(output, "index.json"), JSON.stringify(index, null, 1) + "\n");
