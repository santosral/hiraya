shader_type canvas_item;
render_mode unshaded;

// A dense clump of tall bamboo, about 8 units high, with its foot at the origin.

#include "sdf.gdshaderinc"

const int STEM = 1;
const int JOINT = 2;
const int LEAF = 3;
const int YOUNG = 4;

uniform float wind = 0.0;

const int STEMS = 9;

vec2 scene(vec3 p) {
	vec2 d = vec2(100.0, 0.0);
	for (int i = 0; i < STEMS; i++) {
		float n = float(i);
		float a = n * 2.4;
		vec3 way = vec3(cos(a), 0.0, sin(a));
		float tall = 6.2 + 1.5 * fract(n * 0.618);
		float sway = sin(wind * TAU + n) * 0.10;
		vec3 foot = way * (0.12 + 0.05 * n);
		vec3 mid = foot + way * 0.25 + vec3(0.0, tall * 0.55, 0.0);
		vec3 top = foot + way * (0.95 + 0.4 * fract(n * 0.37)) + vec3(sway, tall, 0.0);
		vec3 before = foot;
		for (int k = 1; k <= 5; k++) {
			float t = float(k) / 5.0;
			vec3 here = mix(mix(foot, mid, t), mix(mid, top, t), t);
			float joint = step(0.90, fract(p.y * 1.9 + n * 0.3));
			d = join(d, vec2(tube(p, before, here, mix(0.105, 0.03, t - 0.2), mix(0.105, 0.03, t)) - joint * 0.012, float(joint > 0.5 ? JOINT : i % 3 == 0 ? YOUNG : STEM)));
			if (k >= 2) {
				// Sprays of narrow leaves hang from the joints. Far away, a ball around them will do.
				float near = length(p - here) - 1.05;
				if (near > 0.15) {
					d.x = min(d.x, near);
				} else {
					for (int s = 0; s < 4; s++) {
						float b = a + float(s) * 1.6 + float(k) * 1.3;
						vec3 out_way = vec3(cos(b), 0.0, sin(b));
						vec3 across = vec3(-out_way.z, 0.0, out_way.x);
						vec3 twig = here + out_way * 0.40 + vec3(sway, 0.12, 0.0);
						d = join(d, vec2(tube(p, here, twig, 0.022, 0.016), float(STEM)));
						for (int l = 0; l < 4; l++) {
							float fan = float(l) - 1.5;
							vec3 root = mix(here, twig, 0.45 + 0.18 * float(l));
							vec3 tip = root + out_way * (0.34 - 0.05 * abs(fan)) + across * fan * 0.17 + vec3(sway, -0.30 - 0.07 * float((l + s) % 3), 0.0);
							vec3 belly = mix(root, tip, 0.4) + vec3(0.0, 0.06, 0.0);
							float leaf = min(tube(p, root, belly, 0.012, 0.060), tube(p, belly, tip, 0.060, 0.003));
							d = join(d, vec2(leaf, float((l + s + k) % 4 == 0 ? YOUNG : LEAF)));
						}
					}
				}
			}
			before = here;
		}
	}
	return d;
}

vec3 base_color(int id) {
	switch (id) {
		case STEM: return vec3(0.42, 0.56, 0.24);
		case JOINT: return vec3(0.70, 0.70, 0.40);
		case LEAF: return vec3(0.22, 0.44, 0.20);
		default: return vec3(0.52, 0.64, 0.26);
	}
}

float glow(int id) {
	return 0.0;
}

#include "render.gdshaderinc"

void fragment() {
	COLOR = draw(UV);
}
