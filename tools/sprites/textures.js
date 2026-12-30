"use strict";
// Draws seamless 64x64 building textures and small effect sprites with Codixel.
// Usage: node textures.js <output folder>
const path = require("path");
const P = require("../../.claude/skills/codixel/core/pixel.js");

const output = process.argv[2];
const SIZE = 64;
const wrap = (v) => ((v % SIZE) + SIZE) % SIZE;

// Smooth noise that repeats every SIZE pixels.
const noise = P.tile((x, y) => P.fbm(x * 0.12, y * 0.12), SIZE);

// Rows of blocks, each row shifted by half a block.
function blocks(width, height, gap) {
  return (x, y) => {
    const row = Math.floor(wrap(y) / height);
    const shifted = wrap(x + (row % 2) * (width / 2));
    const column = Math.floor(shifted / width);
    const dx = Math.min(shifted % width, width - (shifted % width));
    const dy = Math.min(wrap(y) % height, height - (wrap(y) % height));
    const tone = P.rng(row * 31 + column * 7 + 5)();
    return { height: Math.min(Math.min(dx, dy) / gap, 1), tone };
  };
}

function texture(name, shape, ramp) {
  const buf = new P.Buf(SIZE, SIZE);
  for (let y = 0; y < SIZE; y++) {
    for (let x = 0; x < SIZE; x++) {
      const here = shape(x, y);
      const slope = here.height - shape(x + 1, y + 1).height;
      const value = 0.2 + 0.42 * here.height + 0.22 * here.tone - 0.35 * slope + 0.25 * (noise(x, y) - 0.5);
      buf.pset(x, y, ramp[P.band(value, ramp.length, x, y, 0.12)]);
    }
  }
  P.save(buf, path.join(output, `${name}.png`));
}

texture("ashlar", blocks(32, 16, 2.2), P.hueRamp(7, { hue: 36, sat: 0.17, shift: 40, light: [0.16, 0.72] }));
texture("timber", blocks(64, 8, 1.4), P.hueRamp(7, { hue: 22, sat: 0.32, shift: 30, light: [0.08, 0.42] }));

// Overlapping rows of palm thatch, with ragged ends.
function thatch(x, y) {
  const column = Math.floor(wrap(x) / 4);
  const shifted = wrap(y + Math.floor(P.rng(column * 13 + 3)() * 6));
  const row = Math.floor(shifted / 16);
  const strand = Math.abs((wrap(x) % 4) - 1.5) / 2;
  return { height: 1 - (shifted % 16) / 16 * 0.9 - strand * 0.2, tone: P.rng(column * 7 + row * 41)() };
}

// Upright bamboo poles with joints.
function poles(x, y) {
  const column = Math.floor(wrap(x) / 8);
  const offset = Math.abs((wrap(x) % 8) - 3.5) / 4;
  const joint = wrap(y + column * 11) % 32 < 2 ? 0.45 : 0;
  return { height: Math.sqrt(1 - offset * offset * 0.98) - joint, tone: P.rng(column * 17 + 9)() };
}

// Soft ripples for sand, and tufts for grass.
const ripples = P.tile((x, y) => P.fbm(x * 0.05, y * 0.16 + 40), SIZE);
const tufts = P.tile((x, y) => P.fbm(x * 0.28 + 9, y * 0.14), SIZE);

texture("nipa", thatch, P.hueRamp(7, { hue: 38, sat: 0.36, shift: 30, light: [0.12, 0.66] }));
texture("bamboo", poles, P.hueRamp(7, { hue: 44, sat: 0.38, shift: 40, light: [0.14, 0.7] }));
texture("sand", (x, y) => ({ height: ripples(x, y), tone: 0.6 }), P.hueRamp(6, { hue: 36, sat: 0.36, shift: 24, light: [0.42, 0.8] }));
texture("grass", (x, y) => ({ height: tufts(x, y), tone: tufts(y, x) }), P.hueRamp(6, { hue: 98, sat: 0.34, shift: 40, light: [0.12, 0.5] }));

// Cloth with stripes and steps. Our own geometry, not the pattern of any living people.
function weave(x, y) {
  const row = wrap(y) % 32;
  const step = Math.abs((wrap(x) % 16) - 7.5);
  const thread = (x + y) % 2 === 0 ? 0.06 : 0;
  if (row < 3 || (row >= 20 && row < 22)) return { height: 0.95 - thread, tone: 0.9 };
  if (row >= 5 && row < 18) return { height: Math.abs(row - 11.5) + step < 7 ? 0.75 - thread : 0.2 + thread, tone: 0.4 };
  return { height: 0.4 + thread, tone: 0.3 };
}
texture("weave", weave, P.hueRamp(6, { hue: 24, sat: 0.5, shift: 70, light: [0.16, 0.78] }));

// A round puff for smoke, fire and dust. White, so particles can tint it.
const puff = new P.Buf(24, 24);
for (let y = 0; y < 24; y++) {
  for (let x = 0; x < 24; x++) {
    const d = Math.hypot(x - 11.5, y - 11.5) / 11.5 + (P.fbm(x * 0.3, y * 0.3) - 0.5) * 0.5;
    if (d < 0.86) {
      const tone = P.band(1 - d * 0.8, 4, x, y, 0.15) / 3;
      const c = Math.round(150 + 105 * tone);
      puff.pset(x, y, P.rgb(c, c, c));
    }
  }
}
P.save(puff, path.join(output, "puff.png"));
