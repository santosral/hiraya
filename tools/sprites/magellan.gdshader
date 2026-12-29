shader_type canvas_item;
render_mode unshaded;

// Magellan, the Dark Knight. Faces +x, bareheaded, with his sword at his waist or in his hand.

#include "sdf.gdshaderinc"
#include "head.gdshaderinc"
#include "body.gdshaderinc"

const int SKIN = 1;
const int HAIR = 2;
const int LASH = 3;
const int WHITE = 4;
const int IRIS = 5;
const int PLATE = 6;
const int TRIM = 7;
const int CAPE = 8;
const int LINING = 9;
const int CORE = 10;
const int BLADE = 11;
const int MAIL = 12;
const int EDGE = 13;

uniform bool drawn = true;
// How strongly darkness burns along the blade.
uniform float dark_edge = 0.0;

vec2 wear(vec2 d, float shape, int id) {
	return join(d, vec2(shape, float(id)));
}

// A black greatsword, forged from the anchor of the ship he drowned with.
vec2 sword(vec2 d, vec3 p, vec3 hand, vec3 way, float size) {
	vec3 edge = vec3(way.y, -way.x, 0.0);
	vec3 guard = hand + way * 0.09;
	// Blade space: u runs to the tip, v from the notched back to the cutting edge.
	float u = dot(p - guard, way) / size;
	float v = dot(p - guard, edge) / size;
	float thick = abs(p.z - guard.z);

	// The grip ends in the anchor's ring, and its arms and flukes are the guard.
	d = wear(d, tube(p, hand - way * 0.20, guard, 0.028, 0.028) + 0.005 * sin(u * 90.0), LINING);
	d = wear(d, ring(p, hand - way * 0.27, 0.062, 0.020), TRIM);
	for (float side = -1.0; side < 2.0; side += 2.0) {
		vec3 bend = guard + edge * side * 0.17 + way * 0.01;
		vec3 tip = guard + edge * side * 0.25 + way * 0.15;
		d = wear(d, min(tube(p, guard, bend, 0.042, 0.034), tube(p, bend, tip, 0.034, 0.010)), TRIM);
		d = wear(d, tube(p, tip - way * 0.05, tip - way * 0.06 - edge * side * 0.08, 0.030, 0.006), TRIM);
	}

	// A broad blade that widens toward a hooked tip, with two notches in its back.
	float front = 0.100 + 0.055 * smoothstep(0.45, 0.95, u);
	float back = 0.105 - 0.015 * smoothstep(0.0, 0.6, u);
	back -= 0.055 * max(1.0 - abs(u - 0.42) / 0.05, 0.0) + 0.055 * max(1.0 - abs(u - 0.66) / 0.05, 0.0);
	float point = 1.16 - 0.95 * (0.155 - v) * step(v, 0.155);
	float flat_blade = max(max(v - front, -back - v), max(-u, (u - point) * 0.72));
	bool rift = abs(v) < 0.013 && u > 0.08 && u < 0.86;
	bool rune = abs(v) < 0.055 && (abs(u - 0.24) < 0.014 || abs(u - 0.54) < 0.014 || abs(u - 0.78) < 0.014);
	int metal = rift || rune ? CORE : flat_blade > -0.022 ? EDGE : BLADE;
	d = wear(d, max(flat_blade * size, thick - 0.022) * 0.6, metal);
	if (dark_edge > 0.0) {
		float flame = 0.030 + 0.030 * abs(sin(u * 17.0 + wind * TAU * 2.0));
		vec3 from = guard + (way * 0.12 + edge * 0.10) * size;
		vec3 to = guard + (way * 1.10 + edge * 0.16) * size;
		d = wear(d, tube(p, from, to, flame * dark_edge * 0.6, flame * dark_edge), CORE);
	}
	return d;
}

vec2 scene(vec3 world) {
	Body b = pose_body(to_rig(world, true));
	vec3 p = b.p;
	vec3 h = p - b.head;
	vec3 hm = vec3(h.xy, abs(h.z));
	vec2 d = vec2(100.0, 0.0);
	float around = atan(p.z, p.x);

	// Greaves with pointed knees.
	d = wear(d, body_legs(b, 0.090, 0.070), PLATE);
	d = wear(d, body_feet(b, 1.22), PLATE);
	vec3 spike = vec3(-0.09, 0.07, 0.0);
	d = wear(d, min(tube(p, b.near_knee, b.near_knee + spike, 0.075, 0.012), tube(p, b.far_knee, b.far_knee + spike, 0.075, 0.012)), TRIM);
	d = wear(d, min(egg(p, b.near_foot + vec3(0.0, 0.09, 0.0), vec3(0.085, 0.024, 0.085)), egg(p, b.far_foot + vec3(0.0, 0.09, 0.0), vec3(0.085, 0.024, 0.085))), TRIM);

	// Tassets over the hips and a torn crimson cloth.
	float skirt = tube(p, vec3(0.0, 0.74, 0.0), vec3(0.0, 0.50, 0.0), 0.140, 0.205 + stance * 0.3) + abs(sin(around * 5.0)) * 0.016;
	d = wear(d, max(skirt, 0.47 - p.y - 0.03 * sin(around * 5.0)) * 0.8, p.y < 0.525 ? TRIM : PLATE);
	vec3 flap = vec3(p.xy, p.z * 0.6);
	d = wear(d, tube(flap, vec3(-0.15, 0.62, 0.0), vec3(-0.20 - b.sway, 0.24, 0.0), 0.035, 0.055), LINING);

	// Breastplate with a dark core in the chest.
	d = wear(d, smooth_min(body_torso(b, 1.16), egg(p, vec3(-0.05, 0.92 + b.bob, 0.0), vec3(0.165, 0.150, 0.175)), 0.05), PLATE);
	d = wear(d, egg(p, vec3(0.0, 0.73, 0.0), vec3(0.165, 0.040, 0.165)), TRIM);
	d = wear(d, tube(p, vec3(-0.195, 0.80 + b.bob, -0.02), vec3(-0.205, 1.00 + b.bob, -0.10), 0.018, 0.018), TRIM);
	d = wear(d, ball(p, vec3(-0.200, 0.92 + b.bob, -0.05), 0.042), CORE);

	// Layered shoulders that end in spikes, gauntlets with cuffs.
	d = wear(d, body_upper_arms(b, 0.072), MAIL);
	for (int i = 0; i < 2; i++) {
		vec3 s = i == 0 ? b.near_shoulder : b.far_shoulder;
		float out_z = i == 0 ? -1.0 : 1.0;
		d = wear(d, egg(p, s + vec3(0.0, 0.015, out_z * 0.03), vec3(0.130, 0.085, 0.115)), PLATE);
		d = wear(d, max(abs(egg(p, s + vec3(0.0, 0.0, out_z * 0.03), vec3(0.138, 0.094, 0.122))) - 0.004, abs(p.y - s.y + 0.03) - 0.016), TRIM);
		d = wear(d, tube(p, s + vec3(0.02, 0.05, out_z * 0.05), s + vec3(0.10, 0.23, out_z * 0.13), 0.05, 0.006), PLATE);
	}
	d = wear(d, body_forearms(b, 0.072), PLATE);
	d = wear(d, body_hands(b), MAIL);

	// A long torn cape.
	float drape = sin(p.z * 24.0) * 0.014 * smoothstep(1.0, 0.4, p.y);
	vec3 hem = vec3(0.36 + gust * 0.9, 0.16 + gust * 0.5 + b.sway, 0.0);
	vec3 cp = vec3(p.xy, p.z * 0.58);
	float cape = tube(cp, vec3(0.10, 1.02 + b.bob, 0.0), hem, 0.085, 0.200) + drape;
	cape = max(cape, -ball(p, hem + vec3(0.03, -0.15, -0.16), 0.11));
	cape = max(cape, -ball(p, hem + vec3(0.13, -0.08, 0.10), 0.10));
	d = wear(d, cape * 0.8, p.x < 0.12 ? LINING : CAPE);
	d = wear(d, egg(p, vec3(0.03, 1.06 + b.bob, 0.0), vec3(0.150, 0.055, 0.165)), CAPE);

	// The shared face with a beard, long hair and a horned crown-helm.
	int eye = head_eye(h);
	d = wear(d, body_neck(b), SKIN);
	d = wear(d, head_face(h), eye == EYE_LASH ? LASH : eye == EYE_WHITE ? WHITE : eye == EYE_IRIS ? IRIS : SKIN);
	// Long hair, bleached by the sea: a lock over each shoulder and a wavy mane.
	float hair = head_hair(h, b.sway);
	vec3 w = head_wave(h, b.sway);
	vec3 wm = vec3(w.xy, abs(w.z));
	vec3 m1 = vec3(0.17, -0.05, 0.0);
	vec3 m2 = vec3(0.27 + gust * 0.45, -0.42 + gust * 0.20 + b.sway, 0.0);
	vec3 m3 = vec3(0.34 + gust * 1.30, -0.86 + gust * 0.75 - b.sway * 1.6, 0.0);
	float mane = smooth_min(tube(w, m1, m2, 0.165, 0.135), head_tips(w, m2, m3, 0.150), 0.03);
	mane = min(mane, tube(wm, vec3(0.02, -0.05, 0.185), vec3(0.00, -0.47 + b.sway * 0.5, 0.195), 0.050, 0.012));
	mane += sin(atan(h.z, h.x - 0.20) * 10.0 + h.y * 5.0) * 0.010;
	d = wear(d, smooth_min(hair, mane, 0.04), HAIR);

	// The sword.
	if (drawn) {
		d = sword(d, p, b.near_hand, aim(weapon_angle), 1.18);
	} else {
		d = sword(d, p, vec3(-0.27, 0.83, -0.36), normalize(vec3(0.88, -0.46, 0.0)), 0.95);
	}
	return vec2(above_ground(b, d.x), d.y);
}

vec3 base_color(int id) {
	switch (id) {
		case SKIN: return vec3(0.74, 0.58, 0.60);
		case HAIR: return vec3(0.52, 0.51, 0.62);
		case LASH: return vec3(0.12, 0.04, 0.12);
		case WHITE: return vec3(1.0, 0.94, 0.94);
		case IRIS: return vec3(1.0, 0.18, 0.22);
		case PLATE: return vec3(0.22, 0.20, 0.31);
		case TRIM: return vec3(0.72, 0.52, 0.30);
		case CAPE: return vec3(0.56, 0.06, 0.13);
		case LINING: return vec3(0.38, 0.04, 0.12);
		case CORE: return vec3(0.72, 0.26, 1.0);
		case BLADE: return vec3(0.09, 0.08, 0.14);
		case EDGE: return vec3(0.52, 0.48, 0.70);
		default: return vec3(0.14, 0.12, 0.19);
	}
}

float glow(int id) {
	return id == LASH || id == WHITE || id == IRIS || id == CORE ? 1.0 : id == SKIN ? -0.6 : 0.0;
}

#include "render.gdshaderinc"

void fragment() {
	COLOR = draw(UV);
}
