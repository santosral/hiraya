shader_type canvas_item;
render_mode unshaded;

// A hen that scratches and pecks. Faces -x.

#include "sdf.gdshaderinc"

const int FEATHER = 1;
const int WING = 2;
const int COMB = 3;
const int BEAK = 4;
const int EYE = 5;

uniform float peck = 0.0;

vec2 scene(vec3 p) {
	vec2 d = vec2(egg(p, vec3(0.02, 0.26, 0.0), vec3(0.19, 0.15, 0.13)), float(FEATHER));
	d = blend(d, vec2(tube(p, vec3(0.14, 0.30, 0.0), vec3(0.30, 0.46, 0.0), 0.08, 0.025), float(WING)), 0.03);
	d = join(d, vec2(egg(p, vec3(0.05, 0.27, -0.11), vec3(0.13, 0.085, 0.04)), float(WING)));
	vec3 head = mix(vec3(-0.20, 0.50, 0.0), vec3(-0.36, 0.10, 0.0), peck);
	d = blend(d, vec2(tube(p, vec3(-0.12, 0.30, 0.0), head, 0.085, 0.060), float(FEATHER)), 0.03);
	d = join(d, vec2(ball(p, head, 0.072), float(FEATHER)));
	d = join(d, vec2(egg(p, head + vec3(0.01, 0.075, 0.0), vec3(0.06, 0.035, 0.018)), float(COMB)));
	d = join(d, vec2(tube(p, head + vec3(-0.06, 0.0, 0.0), head + vec3(-0.12, -0.02, 0.0), 0.025, 0.006), float(BEAK)));
	d = join(d, vec2(ball(p, head + vec3(-0.035, 0.02, -0.058), 0.018), float(EYE)));
	for (int side = -1; side <= 1; side += 2) {
		vec3 foot = vec3(0.0, 0.015, 0.05 * float(side));
		d = join(d, vec2(min(tube(p, vec3(0.02, 0.16, 0.05 * float(side)), foot, 0.016, 0.014), tube(p, foot, foot + vec3(-0.08, 0.0, 0.0), 0.014, 0.010)), float(BEAK)));
	}
	return d;
}

vec3 base_color(int id) {
	switch (id) {
		case FEATHER: return vec3(0.74, 0.38, 0.18);
		case WING: return vec3(0.40, 0.18, 0.14);
		case COMB: return vec3(0.84, 0.14, 0.14);
		case BEAK: return vec3(0.88, 0.66, 0.26);
		default: return vec3(0.06, 0.04, 0.06);
	}
}

float glow(int id) {
	return 0.0;
}

#include "render.gdshaderinc"

void fragment() {
	COLOR = draw(UV);
}
