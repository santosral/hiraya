shader_type canvas_item;
render_mode unshaded;

// A low bush of arching leaves, about 1 unit high, with its foot at the origin.

#include "sdf.gdshaderinc"

const int LEAF = 1;
const int YOUNG = 2;
const int BLOOM = 3;

uniform float wind = 0.0;

vec2 scene(vec3 p) {
	vec2 d = vec2(100.0, 0.0);
	for (int i = 0; i < 17; i++) {
		float n = float(i);
		float a = n * 2.4;
		vec3 way = vec3(cos(a), 0.0, sin(a));
		float sway = sin(wind * TAU + n) * 0.04;
		float high = 0.95 - 0.035 * n;
		float far = 0.22 + 0.030 * n;
		vec3 mid = way * far + vec3(sway * 0.5, high * 0.8, 0.0);
		vec3 tip = way * (far * 2.3) + vec3(sway, high * 0.55, 0.0);
		float leaf = min(tube(p, vec3(0.0), mid, 0.03, 0.075), tube(p, mid, tip, 0.075, 0.004));
		d = join(d, vec2(leaf, float(i % 4 == 0 ? YOUNG : LEAF)));
		if (i % 6 == 2) {
			d = join(d, vec2(ball(p, mid + vec3(0.0, 0.10, 0.0), 0.075), float(BLOOM)));
		}
	}
	return d;
}

vec3 base_color(int id) {
	switch (id) {
		case LEAF: return vec3(0.20, 0.46, 0.24);
		case YOUNG: return vec3(0.48, 0.66, 0.28);
		default: return vec3(0.94, 0.42, 0.34);
	}
}

float glow(int id) {
	return 0.0;
}

#include "render.gdshaderinc"

void fragment() {
	COLOR = draw(UV);
}
