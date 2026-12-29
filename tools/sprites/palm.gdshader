shader_type canvas_item;
render_mode unshaded;

// A coconut palm, about 6 units tall, with its foot at the origin.

#include "sdf.gdshaderinc"

const int TRUNK = 1;
const int LEAF = 2;
const int NUT = 3;
const int YOUNG = 4;

uniform float wind = 0.0;

vec2 scene(vec3 p) {
	float sway = sin(wind * TAU) * 0.10;
	vec3 foot = vec3(0.0);
	vec3 bend = vec3(0.35, 2.3, 0.0);
	vec3 top = vec3(1.0 + sway, 4.7, 0.0);
	vec2 d = vec2(100.0, 0.0);
	vec3 previous = foot;
	for (int i = 1; i <= 6; i++) {
		float t = float(i) / 6.0;
		vec3 next = mix(mix(foot, bend, t), mix(bend, top, t), t);
		d = join(d, vec2(tube(p, previous, next, mix(0.24, 0.13, t - 0.16), mix(0.24, 0.13, t)) + 0.02 * sin(p.y * 16.0), float(TRUNK)));
		previous = next;
	}
	for (int i = 0; i < 9; i++) {
		float a = float(i) * TAU / 9.0 + 0.3;
		vec3 way = vec3(cos(a), 0.0, sin(a));
		vec3 across = vec3(-way.z, 0.0, way.x);
		float high = 0.55 + 0.35 * sin(float(i) * 2.4);
		vec3 mid = top + way * 1.05 + vec3(sway * 0.5, high, 0.0);
		vec3 tip = top + way * 2.1 + vec3(sway * 1.6, high - 1.35, 0.0);
		vec3 q = p;
		float leaf = 100.0;
		for (int side = -1; side <= 1; side += 2) {
			vec3 hang = across * float(side) * 0.34 - vec3(0.0, 0.32, 0.0);
			leaf = min(leaf, plate(q, top, mid, mid + hang, 0.02));
			leaf = min(leaf, plate(q, mid, tip, mid + hang, 0.02));
		}
		// Cuts between the leaflets.
		float along = dot(p - top, way);
		leaf = max(leaf, 0.05 - abs(fract(along * 4.2) - 0.5) * 0.5 - (0.06 - abs(dot(p - mix(top, mid, 0.5), across))) * step(abs(dot(p - top, across)), 0.09) * 4.0);
		d = join(d, vec2(leaf * 0.7, float(i % 3 == 0 ? YOUNG : LEAF)));
		d = join(d, vec2(min(tube(p, top, mid, 0.045, 0.035), tube(p, mid, tip, 0.035, 0.01)), float(YOUNG)));
	}
	for (int i = 0; i < 4; i++) {
		float a = float(i) * TAU / 4.0 + 0.9;
		d = join(d, vec2(ball(p, top + vec3(cos(a) * 0.2, -0.16, sin(a) * 0.2), 0.16), float(NUT)));
	}
	return d;
}

vec3 base_color(int id) {
	switch (id) {
		case TRUNK: return vec3(0.52, 0.36, 0.26);
		case LEAF: return vec3(0.20, 0.44, 0.20);
		case NUT: return vec3(0.52, 0.40, 0.16);
		default: return vec3(0.42, 0.60, 0.22);
	}
}

float glow(int id) {
	return 0.0;
}

#include "render.gdshaderinc"

void fragment() {
	COLOR = draw(UV);
}
