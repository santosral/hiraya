shader_type canvas_item;
render_mode unshaded;

// A cumulus cloud: a cluster of puffs with a flat base.

#include "sdf.gdshaderinc"

uniform float seed = 0.0;

float random(float n) {
	return fract(sin(n * 91.7 + seed * 17.3) * 43758.5);
}

vec2 scene(vec3 p) {
	float d = 100.0;
	for (int i = 0; i < 46; i++) {
		float n = float(i);
		float x = (random(n) - 0.5) * 5.4;
		float dome = 1.0 - pow(abs(x) / 3.1, 2.0);
		float r = 0.14 + 0.42 * random(n + 20.0) * dome;
		vec3 center = vec3(x, random(n + 40.0) * 1.1 * dome * dome, (random(n + 60.0) - 0.5) * 1.2);
		d = smooth_min(d, ball(p, center, r), 0.07);
	}
	d += 0.05 * sin(p.x * 11.0 + seed) * sin(p.y * 13.0) * sin(p.z * 9.0);
	d += 0.025 * sin(p.x * 23.0) * sin(p.y * 27.0 + seed);
	return vec2(max(d, -p.y - 0.12) * 0.8, 1.0);
}

vec3 base_color(int id) {
	return vec3(0.95, 0.80, 0.78);
}

float glow(int id) {
	return 0.0;
}

#include "render.gdshaderinc"

void fragment() {
	COLOR = draw(UV);
}
