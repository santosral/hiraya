shader_type canvas_item;
render_mode unshaded;

// A knight of the Iron Armada, with a sword or a machina musket. Faces +x.

#include "sdf.gdshaderinc"
#include "head.gdshaderinc"
#include "body.gdshaderinc"

const int SKIN = 1;
const int HAIR = 2;
const int LASH = 3;
const int WHITE = 4;
const int IRIS = 5;
const int STEEL = 6;
const int IRON = 7;
const int CLOTH = 8;
const int YELLOW = 9;
const int EMBER = 10;
const int LEATHER = 11;
const int BRASS = 12;

// 1 sword, 2 musket.
uniform int weapon = 1;

vec2 wear(vec2 d, float shape, int id) {
	return join(d, vec2(shape, float(id)));
}

vec2 scene(vec3 world) {
	Body b = pose_body(to_rig(world, true));
	vec3 p = b.p;
	vec3 h = head_space(b);
	vec3 hm = vec3(h.xy, abs(h.z));
	vec2 d = vec2(100.0, 0.0);
	float around = atan(p.z, p.x);

	// Tall boots and puffed breeches striped red and yellow.
	d = wear(d, body_legs(b, 0.080, 0.062), LEATHER);
	d = wear(d, body_feet(b, 1.12), IRON);
	d = wear(d, min(egg(p, b.near_knee, vec3(0.075, 0.07, 0.075)), egg(p, b.far_knee, vec3(0.075, 0.07, 0.075))), STEEL);
	vec3 near_puff = mix(vec3(0.0, 0.62, -0.075), b.near_knee, 0.42);
	vec3 far_puff = mix(vec3(0.0, 0.62, 0.075), b.far_knee, 0.42);
	float puffs = min(egg(p, near_puff, vec3(0.125, 0.135, 0.115)), egg(p, far_puff, vec3(0.125, 0.135, 0.115)));
	bool stripe = sin(around * 14.0) > 0.0;
	d = wear(d, puffs, stripe ? YELLOW : CLOTH);

	// Breastplate with an ember core, and a pack that feeds it.
	d = wear(d, smooth_min(body_torso(b, 1.10), egg(p, vec3(-0.05, 0.90 + b.bob, 0.0), vec3(0.150, 0.150, 0.155)), 0.05), STEEL);
	d = wear(d, egg(p, vec3(0.0, 0.70, 0.0), vec3(0.165, 0.05, 0.165)), LEATHER);
	d = wear(d, egg(p, vec3(-0.195, 0.90 + b.bob, -0.045), vec3(0.030, 0.048, 0.048)), EMBER);
	d = wear(d, box(p, vec3(0.20, 0.90 + b.bob, 0.0), vec3(0.065, 0.13, 0.11), 0.03), IRON);
	d = wear(d, box(p, vec3(0.20, 0.90 + b.bob, 0.0), vec3(0.070, 0.022, 0.115), 0.005), EMBER);
	d = wear(d, tube(p, vec3(0.20, 1.0 + b.bob, -0.06), vec3(0.24, 1.16 + b.bob, -0.06), 0.03, 0.026), BRASS);

	// Sleeves, steel shoulders and gauntlets.
	d = wear(d, body_upper_arms(b, 0.072), stripe ? YELLOW : CLOTH);
	d = wear(d, min(egg(p, b.near_shoulder, vec3(0.105, 0.075, 0.095)), egg(p, b.far_shoulder, vec3(0.105, 0.075, 0.095))), STEEL);
	d = wear(d, body_forearms(b, 0.062), STEEL);
	d = wear(d, body_hands(b), IRON);
	d = wear(d, egg(p, vec3(0.0, 1.06 + b.bob, 0.0), vec3(0.125, 0.045, 0.13)), WHITE);

	// The shared face under a morion helmet: a bowl, a tall crest and a brim that sweeps up.
	int eye = head_eye(h);
	d = wear(d, head_face(h), eye == EYE_LASH ? LASH : eye == EYE_WHITE ? WHITE : eye == EYE_IRIS ? IRIS : SKIN);
	d = wear(d, max(head_hair(h, b.sway), h.y - 0.05), HAIR);
	float bowl = max(egg(h, vec3(0.02, 0.055, 0.0), vec3(0.225, 0.235, 0.225)), 0.045 - h.y);
	d = wear(d, bowl, STEEL);
	vec3 crest = h - vec3(0.02, 0.10, 0.0);
	d = wear(d, max(max(length(crest.xy * vec2(0.9, 1.0)) - 0.265, abs(h.z) - 0.018), 0.10 - h.y), BRASS);
	float rise = 0.055 + 0.95 * h.x * h.x;
	float brim = max(length(h.xz * vec2(0.80, 1.05) - vec2(0.02, 0.0)) - 0.27, abs(h.y - rise) - 0.016);
	d = wear(d, brim * 0.7, IRON);

	p = weapon_space(b);
	if (weapon == 1) {
		vec3 way = aim(weapon_angle);
		vec3 edge = vec3(way.y, -way.x, 0.0);
		vec3 hand = b.near_hand;
		d = wear(d, tube(p, hand - way * 0.10, hand + way * 0.05, 0.022, 0.022), LEATHER);
		d = wear(d, tube(p, hand + way * 0.06 - edge * 0.10, hand + way * 0.06 + edge * 0.10, 0.022, 0.022), BRASS);
		d = wear(d, tube(p, hand + way * 0.08, hand + way * 0.84, 0.040, 0.020), WHITE);
	} else if (weapon == 2) {
		vec3 way = aim(weapon_angle);
		vec3 up = vec3(way.y, -way.x, 0.0);
		vec3 grip = b.near_hand + up * 0.02;
		d = wear(d, tube(p, grip - way * 0.26 - up * 0.06, grip, 0.045, 0.032), LEATHER);
		d = wear(d, tube(p, grip, grip + way * 0.36, 0.034, 0.030), LEATHER);
		d = wear(d, tube(p, grip + up * 0.035, grip + way * 0.62 + up * 0.035, 0.026, 0.026), IRON);
		d = wear(d, tube(p, grip + way * 0.58 + up * 0.035, grip + way * 0.66 + up * 0.035, 0.036, 0.042), BRASS);
		d = wear(d, tube(p, grip + way * 0.10 + up * 0.07, grip + way * 0.28 + up * 0.07, 0.024, 0.024), EMBER);
	}
	return vec2(above_ground(b, d.x), d.y);
}

vec3 base_color(int id) {
	switch (id) {
		case SKIN: return vec3(0.90, 0.66, 0.52);
		case HAIR: return vec3(0.30, 0.18, 0.12);
		case LASH: return vec3(0.10, 0.06, 0.10);
		case WHITE: return vec3(0.96, 0.96, 0.98);
		case IRIS: return vec3(0.36, 0.42, 0.50);
		case STEEL: return vec3(0.60, 0.66, 0.76);
		case IRON: return vec3(0.30, 0.31, 0.40);
		case CLOTH: return vec3(0.66, 0.10, 0.14);
		case YELLOW: return vec3(0.92, 0.66, 0.18);
		case EMBER: return vec3(1.0, 0.52, 0.16);
		case LEATHER: return vec3(0.36, 0.21, 0.15);
		default: return vec3(0.82, 0.60, 0.26);
	}
}

float glow(int id) {
	return id == LASH || id == IRIS || id == EMBER ? 1.0 : id == SKIN ? -0.6 : 0.0;
}

#include "render.gdshaderinc"

void fragment() {
	COLOR = draw(UV);
}
