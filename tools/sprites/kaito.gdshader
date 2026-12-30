shader_type canvas_item;
render_mode unshaded;

// Kaito, a masterless swordsman in a faded indigo kimono and a sash woven in Tondo. Faces -x.

#include "sdf.gdshaderinc"
#include "head.gdshaderinc"
#include "body.gdshaderinc"

const int SKIN = 1;
const int HAIR = 2;
const int LASH = 3;
const int WHITE = 4;
const int IRIS = 5;
const int KIMONO = 6;
const int COLLAR = 7;
const int HAKAMA = 8;
const int SASH = 9;
const int GOLD = 10;
const int LACQUER = 11;
const int STEEL = 12;
const int EDGE = 13;
const int CRACK = 14;
const int BARO = 15;
const int TAPIS = 16;
const int DARK_HAIR = 17;
const int TAN = 18;

uniform bool drawn = true;
// He carries Amihan in his arms.
uniform bool carries = false;

vec2 wear(vec2 d, float shape, int id) {
	return join(d, vec2(shape, float(id)));
}

// A slightly curved blade with the crack that Magellan's greatsword left in it.
vec2 katana(vec2 d, vec3 p, vec3 hand, vec3 way) {
	vec3 edge = vec3(way.y, -way.x, 0.0);
	vec3 guard = hand + way * 0.08;
	float u = dot(p - guard, way);
	float v = dot(p - guard, edge) + 0.055 * (u / 0.86) * (u / 0.86);
	d = wear(d, tube(p, hand - way * 0.15, guard, 0.026, 0.026), sin(u * 95.0) > 0.0 ? LACQUER : COLLAR);
	d = wear(d, tube(p, guard - edge * 0.055, guard + edge * 0.055, 0.026, 0.026), GOLD);
	float blade = max(max(abs(v) - 0.030, -u), u - 0.88 - v * 1.2);
	float jag = abs(u - 0.47 - v * 1.4 - 0.018 * sin(v * 160.0));
	blade = max(blade, -(length(vec2(u - 0.49, v - 0.034)) - 0.020));
	int metal = jag < 0.012 ? CRACK : v > 0.002 ? EDGE : STEEL;
	return wear(d, max(blade, abs(p.z - guard.z) - 0.016) * 0.7, metal);
}

// Amihan, lying in his arms with her head on the far side.
vec2 amihan(vec2 d, vec3 p, float sway) {
	vec3 hips = vec3(-0.27, 0.86, -0.12);
	d = wear(d, tube(p, vec3(-0.27, 0.90, 0.20), hips, 0.120, 0.110), BARO);
	d = wear(d, tube(p, hips, vec3(-0.33, 0.90, -0.42), 0.125, 0.130), abs(p.z + 0.30) < 0.03 ? GOLD : TAPIS);
	d = wear(d, tube(p, vec3(-0.33, 0.88, -0.44), vec3(-0.36, 0.60, -0.55 + sway), 0.060, 0.045), TAN);
	vec3 face = p - vec3(-0.26, 1.02, 0.36);
	bool closed_eye = abs(face.y - 0.005) < 0.016 && face.x < -0.03 && face.z < -0.045 && face.z > -0.135;
	d = wear(d, ball(face, vec3(0.0), 0.150), closed_eye ? LASH : TAN);
	d = wear(d, egg(p, vec3(-0.23, 1.05, 0.42), vec3(0.185, 0.185, 0.170)), DARK_HAIR);
	return wear(d, tube(p, vec3(-0.22, 1.00, 0.50), vec3(-0.18, 0.55 + sway, 0.52), 0.120, 0.020), DARK_HAIR);
}

vec2 scene(vec3 world) {
	Body b = pose_body(to_rig(world, false));
	vec3 p = b.p;
	vec3 h = head_space(b);
	vec2 d = vec2(100.0, 0.0);
	float around = atan(p.z, p.x);

	// Straw sandals over white split-toe socks.
	d = wear(d, body_legs(b, 0.075, 0.050), COLLAR);
	d = wear(d, body_feet(b, 1.05), p.y < 0.035 ? LACQUER : COLLAR);

	// Hakama: wide pleated trousers that end above the ankle.
	for (int i = 0; i < 2; i++) {
		vec3 hip = vec3(0.0, 0.66, i == 0 ? -0.07 : 0.07);
		vec3 knee = i == 0 ? b.near_knee : b.far_knee;
		vec3 foot = i == 0 ? b.near_foot : b.far_foot;
		vec3 hem = mix(knee, foot, 0.62) + vec3(0.02, 0.0, 0.0);
		float pleat = sin(atan(p.z - hem.z, p.x - hem.x) * 6.0) * 0.012;
		float leg = min(tube(p, hip, knee, 0.110, 0.135), tube(p, knee, hem, 0.135, 0.165)) + pleat;
		vec3 down = normalize(foot - knee);
		d = wear(d, max(leg, dot(p - hem, down) - 0.05) * 0.8, HAKAMA);
	}

	// Kimono: crossed over the chest, with a pale collar and wide sleeves.
	float cross_over = abs(p.z * 0.9 + (p.y - 0.80) * 0.42 - 0.035);
	bool chest = p.x < -0.02 && p.y > 0.80;
	d = wear(d, body_torso(b, 1.06), chest && cross_over < 0.030 ? COLLAR : KIMONO);
	d = wear(d, egg(p, vec3(0.0, 1.055 + b.bob, 0.0), vec3(0.105, 0.040, 0.115)), COLLAR);
	d = wear(d, max(tube(p, vec3(0.0, 0.72, 0.0), vec3(0.01, 0.56, 0.0), 0.140, 0.185), 0.55 - p.y) * 0.8, KIMONO);
	d = wear(d, body_upper_arms(b, 0.078), KIMONO);
	for (int i = 0; i < 2; i++) {
		vec3 bend = i == 0 ? b.near_bend : b.far_bend;
		vec3 hand = i == 0 ? b.near_hand : b.far_hand;
		vec3 cuff = mix(bend, hand, 0.62);
		vec3 hang = cuff + vec3(0.03 + gust * 0.25, -0.15 + abs(b.sway) * 0.4, 0.0);
		float sleeve = smooth_min(tube(p, bend, cuff, 0.080, 0.078), tube(p, cuff, hang, 0.066, 0.050), 0.05);
		d = wear(d, sleeve, length(p - hang) < 0.068 ? COLLAR : KIMONO);
		d = wear(d, tube(p, cuff, hand, 0.044, 0.042), SKIN);
	}
	d = wear(d, body_hands(b), SKIN);

	// The sash is his one gift from Tondo: red with gold diamonds, and a loose end.
	float diamond = abs(fract(around * 1.9) - 0.5) * 0.17 + abs(p.y - 0.735);
	float belt = tube(p, vec3(0.0, 0.70, 0.0), vec3(0.0, 0.77, 0.0), 0.150, 0.146);
	d = wear(d, max(belt, abs(p.y - 0.735) - 0.055), diamond < 0.045 ? GOLD : SASH);
	vec3 loose = vec3(0.28 + gust * 0.6, 0.44 + gust * 0.3 + b.sway, -0.10);
	loose = mix(loose, vec3(0.17, 0.46, -0.16), prone);
	d = wear(d, tube(p, vec3(0.13, 0.74, -0.08), loose, 0.030, 0.050), length(p - loose) < 0.075 ? GOLD : SASH);

	// The scabbard, with the hilt above it when the blade is put away.
	vec3 mouth = vec3(-0.17, 0.78, -0.19);
	vec3 back = normalize(mix(vec3(0.92, -0.34, -0.06), vec3(0.10, -1.0, -0.10), prone));
	d = wear(d, tube(p, mouth, mouth + back * 0.80, 0.030, 0.024), dot(p - mouth, back) > 0.74 ? GOLD : LACQUER);
	if (!drawn) {
		d = wear(d, ball(p, mouth, 0.046), GOLD);
		d = wear(d, tube(p, mouth, mouth - back * 0.20, 0.028, 0.026), sin(dot(p, back) * 95.0) > 0.0 ? LACQUER : COLLAR);
	}

	// The shared face and fringe, with a high, windblown tail tied in red.
	int eye = head_eye(h);
	d = wear(d, body_neck(b), SKIN);
	d = wear(d, head_face(h), eye == EYE_LASH ? LASH : eye == EYE_WHITE ? WHITE : eye == EYE_IRIS ? IRIS : SKIN);
	d = wear(d, head_hair(h, b.sway), HAIR);
	vec3 w = head_wave(h, b.sway);
	vec3 root = vec3(0.16, 0.20, 0.0);
	vec3 mid = vec3(0.33 + gust * 0.35, 0.17 + b.sway * 0.5, 0.0);
	vec3 end = vec3(0.44 + gust * 1.0, -0.24 + gust * 0.7 - b.sway * 1.4, 0.0);
	d = wear(d, smooth_min(tube(w, root, mid, 0.060, 0.090), head_tips(w, mid, end, 0.105), 0.03), HAIR);
	d = wear(d, egg(h, root + vec3(0.02, 0.0, 0.0), vec3(0.050, 0.085, 0.085)), SASH);

	if (carries) {
		d = amihan(d, p, b.sway);
	} else if (drawn) {
		d = katana(d, weapon_space(b), b.near_hand, aim(weapon_angle));
	}
	return vec2(above_ground(b, d.x), d.y);
}

vec3 base_color(int id) {
	switch (id) {
		case SKIN: return vec3(0.88, 0.66, 0.50);
		case HAIR: return vec3(0.09, 0.12, 0.27);
		case LASH: return vec3(0.07, 0.06, 0.12);
		case WHITE: return vec3(0.98, 0.97, 0.95);
		case IRIS: return vec3(0.22, 0.45, 0.62);
		case KIMONO: return vec3(0.25, 0.38, 0.62);
		case COLLAR: return vec3(0.88, 0.86, 0.80);
		case HAKAMA: return vec3(0.20, 0.20, 0.29);
		case SASH: return vec3(0.78, 0.15, 0.17);
		case GOLD: return vec3(0.95, 0.72, 0.24);
		case LACQUER: return vec3(0.16, 0.10, 0.12);
		case STEEL: return vec3(0.48, 0.54, 0.66);
		case EDGE: return vec3(0.90, 0.95, 1.0);
		case CRACK: return vec3(0.16, 0.07, 0.22);
		case BARO: return vec3(0.80, 0.13, 0.17);
		case TAPIS: return vec3(0.20, 0.15, 0.38);
		case TAN: return vec3(0.86, 0.58, 0.39);
		default: return vec3(0.20, 0.12, 0.24);
	}
}

float glow(int id) {
	return id == LASH || id == WHITE || id == IRIS || id == EDGE || id == CRACK ? 1.0 : id == SKIN || id == TAN ? -0.6 : 0.0;
}

#include "render.gdshaderinc"

void fragment() {
	COLOR = draw(UV);
}
