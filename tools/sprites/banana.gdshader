shader_type canvas_item;
render_mode unshaded;

// A young banana plant, about 2.8 units high, with its foot at the origin.

#include "sdf.gdshaderinc"

const int STEM = 1;
const int LEAF = 2;
const int RIB = 3;
const int FRUIT = 4;

uniform float wind = 0.0;

vec2 scene(vec3 p) {
	float sway = sin(wind * TAU) * 0.05;
	vec3 top = vec3(sway * 0.4, 1.45, 0.0);
	vec2 d = vec2(tube(p, vec3(0.0), top, 0.17, 0.10) + 0.008 * sin(p.y * 24.0), float(STEM));
	for (int i = 0; i < 8; i++) {
		float n = float(i);
		float a = n * 2.4 + 0.4;
		vec3 way = vec3(cos(a), 0.0, sin(a));
		vec3 across = vec3(-way.z, 0.0, way.x);
		float high = 1.05 - 0.09 * n;
		vec3 mid = top + way * 0.55 + vec3(sway, high, 0.0);
		vec3 tip = top + way * 1.25 + vec3(sway * 2.0, high - 0.55, 0.0);
		for (int side = -1; side <= 1; side += 2) {
			vec3 hang = across * float(side) * 0.27 - vec3(0.0, 0.10, 0.0);
			float leaf = min(plate(p, top + way * 0.12 + vec3(0.0, 0.2, 0.0), mid, mid + hang, 0.018), plate(p, mid, tip, mid + hang, 0.018));
			// Wind tears the edges between the veins.
			float cut_at = abs(fract(dot(p - top, way) * 5.0) - 0.5);
			leaf = max(leaf, (0.05 - cut_at) * step(0.13, abs(dot(p - top, across))));
			d = join(d, vec2(leaf * 0.7, float(LEAF)));
		}
		d = join(d, vec2(min(tube(p, top, mid, 0.035, 0.028), tube(p, mid, tip, 0.028, 0.008)), float(RIB)));
	}
	for (int i = 0; i < 6; i++) {
		float a = float(i) * 1.05;
		vec3 at = vec3(-0.20 + 0.09 * cos(a), 1.12 + 0.05 * float(i % 3), -0.12 + 0.09 * sin(a));
		d = join(d, vec2(tube(p, at, at + vec3(-0.05, 0.13, -0.02), 0.045, 0.025), float(FRUIT)));
	}
	return d;
}

vec3 base_color(int id) {
	switch (id) {
		case STEM: return vec3(0.52, 0.50, 0.26);
		case LEAF: return vec3(0.28, 0.54, 0.22);
		case RIB: return vec3(0.66, 0.74, 0.34);
		default: return vec3(0.86, 0.74, 0.24);
	}
}

float glow(int id) {
	return 0.0;
}

#include "render.gdshaderinc"

void fragment() {
	COLOR = draw(UV);
}
