shader_type canvas_item;
render_mode unshaded;

// A bangka: a slim outrigger boat with a lashed bamboo float and a rolled sail. Bow toward -x, keel at y = 0.

#include "sdf.gdshaderinc"

const int WOOD = 1;
const int RIM = 2;
const int BAMBOO = 3;
const int CLOTH = 4;
const int ROPE = 5;
const int INSIDE = 6;

vec2 fit(vec2 d, float shape, int id) {
	return join(d, vec2(shape, float(id)));
}

vec2 scene(vec3 p) {
	vec2 d = vec2(100.0, 0.0);
	// A dugout hull that curls up at both ends.
	float along = p.x / 2.7;
	float keel = 0.62 * pow(abs(along), 3.0);
	float wide = 0.40 * sqrt(max(1.0 - along * along, 0.0)) + 0.03;
	float height = (p.y - keel) / 0.52;
	float side = wide * smoothstep(-0.25, 0.75, height);
	float rim = 0.52 * (1.0 - 0.82 * pow(abs(along), 6.0));
	float hull = max(abs(p.z) - side, max(p.y - keel - rim, max(keel - p.y, abs(p.x) - 2.7)));
	float bowl = max(abs(p.z) - side + 0.09, 0.12 - (p.y - keel));
	hull = max(hull, -bowl);
	bool painted = p.y - keel > rim - 0.15;
	d = fit(d, hull * 0.55, abs(p.z) < side - 0.06 ? INSIDE : painted ? RIM : WOOD);
	for (int i = 0; i < 2; i++) {
		float x = i == 0 ? -1.05 : 1.05;
		d = fit(d, tube(p, vec3(x, 0.62, -0.5), vec3(x, 0.60, 0.5), 0.05, 0.05), BAMBOO);
		d = fit(d, tube(p, vec3(x, 0.60, 0.5), vec3(x, 0.16, 1.25), 0.05, 0.045), BAMBOO);
		d = fit(d, ball(p, vec3(x, 0.17, 1.25), 0.11), ROPE);
	}
	// The float, bent up at the tips.
	d = fit(d, tube(p, vec3(-1.6, 0.12, 1.25), vec3(1.6, 0.12, 1.25), 0.075, 0.075), BAMBOO);
	d = fit(d, tube(p, vec3(-1.6, 0.12, 1.25), vec3(-2.1, 0.30, 1.2), 0.075, 0.04), BAMBOO);
	d = fit(d, tube(p, vec3(1.6, 0.12, 1.25), vec3(2.1, 0.30, 1.2), 0.075, 0.04), BAMBOO);
	// A mast with its sail rolled around a slanted yard.
	d = fit(d, tube(p, vec3(-0.35, 0.2, 0.0), vec3(-0.35, 2.5, 0.0), 0.055, 0.035), WOOD);
	d = fit(d, tube(p, vec3(-1.35, 1.25, 0.06), vec3(1.0, 2.15, 0.06), 0.13, 0.09), CLOTH);
	for (int i = 0; i < 4; i++) {
		vec3 tie = mix(vec3(-1.1, 1.35, 0.06), vec3(0.8, 2.07, 0.06), float(i) / 3.0);
		d = fit(d, ball(p, tie, 0.145), ROPE);
	}
	return d;
}

vec3 base_color(int id) {
	switch (id) {
		case WOOD: return vec3(0.42, 0.24, 0.15);
		case RIM: return vec3(0.68, 0.18, 0.14);
		case BAMBOO: return vec3(0.80, 0.64, 0.34);
		case CLOTH: return vec3(0.90, 0.80, 0.60);
		case ROPE: return vec3(0.52, 0.38, 0.24);
		default: return vec3(0.24, 0.13, 0.10);
	}
}

float glow(int id) {
	return 0.0;
}

#include "render.gdshaderinc"

void fragment() {
	COLOR = draw(UV);
}
