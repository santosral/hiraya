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

// An animation with "views" is drawn once for every entry in the sprite's own "views".
function expand(sprite) {
  const result = {};
  for (const [animation, data] of Object.entries(sprite.animations)) {
    const views = data.views ? Object.keys(sprite.views) : [""];
    for (const view of views) result[animation + view] = data;
  }
  return result;
}

// People also get normal maps, so that lamps and fires can light one side. As in render.gd.
const LIT = ["amihan", "kaito", "native", "soldier", "magellan"];
const STEPS = 12;

// One normal for each pixel of the finished sprite, in few steps, so that light falls in flat patches.
// The outline has none of its own and takes the ones next to it.
function toNormals(file, size, sprite) {
  const small = P.resize(P.load(file), size[0], size[1]);
  const out = new P.Buf(size[0], size[1]);
  for (let y = 0; y < size[1]; y++) {
    for (let x = 0; x < size[0]; x++) {
      if (!(sprite.get(x, y) >>> 24)) continue;
      const sum = [0, 0, 0];
      for (let reach = 0; reach < 3 && !sum[2]; reach++) {
        for (let dy = -reach; dy <= reach; dy++) {
          for (let dx = -reach; dx <= reach; dx++) {
            const c = small.get(x + dx, y + dy);
            if (c >>> 24) [c & 255, (c >> 8) & 255, (c >> 16) & 255].forEach((v, i) => (sum[i] += v / 127.5 - 1));
          }
        }
      }
      const long = Math.hypot(...sum) || 1;
      const step = (v) => Math.round((Math.round((v / long / 2 + 0.5) * STEPS) / STEPS) * 255);
      out.pset(x, y, P.rgb(...sum.map(step)));
    }
  }
  return out;
}

fs.mkdirSync(path.join(output, "normals"), { recursive: true });
const index = {};
for (const [name, sprite] of Object.entries(sprites)) {
  // World units per pixel, and where the sculpture's origin sits relative to the image center.
  const unit = sprite.params.view_height / sprite.size[1];
  const origin = sprite.params.view_center.map((v) => Math.round((v / unit) * 100) / 100);
  // Which way the sprite looks: -1 is left, 1 is right.
  const faces = sprite.params.yaw < 0 ? 1 : -1;
  const lit = LIT.includes(sprite.shader) && !name.startsWith("portrait");
  index[name] = { size: sprite.size, unit, origin, faces, lit, animations: {} };
  for (const [animation, data] of Object.entries(expand(sprite))) {
    index[name].animations[animation] = { frames: data.frames, loop: !!data.loop };
    if (!name.startsWith(only)) continue;
    const list = [];
    const normals = [];
    for (let i = 0; i < data.frames; i++) {
      const file = path.join(frames, `${name}-${animation}-${String(i).padStart(2, "0")}.png`);
      list.push(toPixels(file, sprite.size, sprite.outline === undefined ? [28, 18, 38] : sprite.outline));
      if (lit) normals.push(toNormals(file.replace(".png", "-n.png"), sprite.size, list[i]));
    }
    P.save(P.pack(list, { cols: list.length, pad: 0 }), path.join(output, `${name}_${animation}.png`));
    if (lit) P.save(P.pack(normals, { cols: normals.length, pad: 0 }), path.join(output, "normals", `${name}_${animation}.png`));
  }
}
fs.writeFileSync(path.join(output, "index.json"), JSON.stringify(index, null, 1) + "\n");
