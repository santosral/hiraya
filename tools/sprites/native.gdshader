shader_type canvas_item;
render_mode unshaded;

// The people of Tondo and Cainta: warriors, villagers and their leaders. They face -x.

#include "sdf.gdshaderinc"
#include "head.gdshaderinc"
#include "body.gdshaderinc"

const int SKIN = 1;
const int HAIR = 2;
const int LASH = 3;
const int WHITE = 4;
const int IRIS = 5;
const int CLOTH = 6;
const int TRIM = 7;
const int GOLD = 8;
const int INK = 9;
const int WOOD = 10;
const int STEEL = 11;
const int DARK = 12;
const int STRAW = 13;

const int WARRIOR = 0;
const int VILLAGER = 1;
const int RAJA = 2;
// A man in a short collarless jacket, as Morga describes for Luzon.
const int TOWNSMAN = 3;

uniform int role = 0;
// 0 nothing, 1 kampilan, 2 bow, 3 spear, 4 hammer, 5 tray.
uniform int weapon = 0;
uniform int dye = 0;
uniform float draw_bow = 0.0;
uniform bool tattooed = true;
// Gold chains and a gold edge on the head cloth.
uniform bool noble = false;
uniform bool old = false;
// Hair in a knot, with a flower.
uniform bool knot = false;
// A wide hat of woven palm.
uniform bool hat = false;
// A child has the same head on a shorter body.
uniform float height = 1.0;

vec2 wear(vec2 d, float shape, int id) {
	return join(d, vec2(shape, float(id)));
}

vec2 kampilan(vec2 d, vec3 p, vec3 hand) {
	vec3 way = aim(weapon_angle);
	vec3 edge = vec3(way.y, -way.x, 0.0);
	d = wear(d, tube(p, hand - way * 0.13, hand + way * 0.05, 0.026, 0.03), WOOD);
	d = wear(d, tube(p, hand + way * 0.06 - edge * 0.07, hand + way * 0.06 + edge * 0.07, 0.024, 0.024), GOLD);
	// The blade widens toward a slanted tip.
	vec3 tip = hand + way * 0.72;
	float blade = plate(p, hand + way * 0.08 - edge * 0.025, hand + way * 0.08 + edge * 0.025, tip - edge * 0.07, 0.014);
	blade = min(blade, plate(p, hand + way * 0.08 + edge * 0.025, tip - edge * 0.07, tip + way * -0.10 + edge * 0.055, 0.014));
	return wear(d, blade, STEEL);
}

vec2 bow(vec2 d, vec3 p, vec3 hand, vec3 string_hand) {
	vec3 way = aim(weapon_angle);
	vec3 side = vec3(way.y, -way.x, 0.0);
	vec3 top = hand + side * 0.42 - way * 0.16;
	vec3 low = hand - side * 0.42 - way * 0.16;
	float wood = min(tube(p, hand, hand + side * 0.24 + way * 0.0, 0.028, 0.024), tube(p, hand + side * 0.24, top, 0.024, 0.012));
	wood = min(wood, min(tube(p, hand, hand - side * 0.24, 0.028, 0.024), tube(p, hand - side * 0.24, low, 0.024, 0.012)));
	d = wear(d, wood - 0.008, WOOD);
	vec3 pull = mix((top + low) * 0.5, string_hand, draw_bow);
	d = wear(d, min(tube(p, top, pull, 0.009, 0.009), tube(p, low, pull, 0.009, 0.009)), WHITE);
	if (draw_bow > 0.1) {
		d = wear(d, tube(p, pull, hand + way * 0.14, 0.012, 0.012), WOOD);
		d = wear(d, tube(p, hand + way * 0.12, hand + way * 0.24, 0.03, 0.004), STEEL);
	}
	return d;
}

vec2 spear(vec2 d, vec3 p, vec3 hand) {
	vec3 way = aim(weapon_angle);
	d = wear(d, tube(p, hand - way * 0.72, hand + way * 0.95, 0.034, 0.032), WOOD);
	d = wear(d, egg(p, hand + way * 0.93, vec3(0.046)), GOLD);
	return wear(d, tube(p, hand + way * 0.96, hand + way * 1.22, 0.058, 0.004), STEEL);
}

vec2 hammer(vec2 d, vec3 p, vec3 hand) {
	vec3 way = aim(weapon_angle);
	vec3 side = vec3(way.y, -way.x, 0.0);
	d = wear(d, tube(p, hand - way * 0.10, hand + way * 0.34, 0.024, 0.024), WOOD);
	return wear(d, tube(p, hand + way * 0.32 - side * 0.08, hand + way * 0.32 + side * 0.08, 0.056, 0.056), STEEL);
}

// A flat tray of woven bamboo, held in both hands.
vec2 tray(vec2 d, vec3 p, vec3 hand) {
	vec3 q = p - hand - vec3(-0.12, 0.02, 0.10);
	d = wear(d, max(length(q.xz) - 0.25, abs(q.y) - 0.022), WOOD);
	d = wear(d, ring(q.xzy, vec3(0.0, 0.0, 0.02), 0.24, 0.022), GOLD);
	for (int i = 0; i < 4; i++) {
		float a = float(i) * 1.7;
		d = wear(d, egg(q, vec3(cos(a) * 0.11, 0.05, sin(a) * 0.11), vec3(0.08, 0.05, 0.05)), i % 2 == 0 ? WHITE : TRIM);
	}
	return d;
}

vec2 scene(vec3 world) {
	// Everything below the chin gets shorter, and the head keeps its shape.
	const float CHIN = 1.10;
	world.y = world.y > CHIN * height ? world.y + CHIN * (1.0 - height) : world.y / height;
	Body b = pose_body(to_rig(world, false));
	vec3 p = b.p;
	vec3 h = head_space(b);
	vec3 hm = vec3(h.xy, abs(h.z));
	bool bare = role == WARRIOR;
	bool has_ink = bare && tattooed;
	vec2 d = vec2(100.0, 0.0);

	// Bare legs and feet. Only the men wear anklets: see docs/decisions/0011.
	d = wear(d, body_legs(b, 0.078, 0.048), SKIN);
	d = wear(d, body_feet(b, 0.95), SKIN);
	if (role != VILLAGER) {
		d = wear(d, min(egg(p, b.near_foot + vec3(0.0, 0.07, 0.0), vec3(0.068, 0.02, 0.068)),
				egg(p, b.far_foot + vec3(0.0, 0.07, 0.0), vec3(0.068, 0.02, 0.068))), GOLD);
	}

	// Torso and arms. A warrior's skin carries bands of tattoos.
	float around = atan(p.z, p.x);
	float mark = p.y - abs(p.z) * 0.35;
	bool inked = has_ink && (abs(mark - 0.93) < 0.016 || abs(mark - 0.87) < 0.016);
	d = join(d, vec2(body_torso(b, bare ? 1.04 : 0.98), float(bare ? (inked ? INK : SKIN) : CLOTH)));
	float along = min(length(p - b.near_shoulder), length(p - b.far_shoulder));
	bool band = abs(along - 0.10) < 0.015 || abs(along - 0.155) < 0.015;
	d = wear(d, body_upper_arms(b, 0.058), bare ? (band && tattooed ? INK : SKIN) : CLOTH);
	d = wear(d, body_forearms(b, role == VILLAGER ? 0.056 : 0.050), role == VILLAGER ? CLOTH : SKIN);
	d = wear(d, body_hands(b), SKIN);
	d = wear(d, body_neck(b), SKIN);

	float folds = sin(around * 9.0) * 0.012;
	if (role == VILLAGER) {
		// A wrapped skirt with woven bands.
		float skirt = tube(p, vec3(0.0, 0.74, 0.0), vec3(0.02, 0.27, 0.0), 0.125, 0.205 + stance * 0.3 + stride * 0.12) + folds;
		skirt = max(skirt, 0.24 - p.y) * 0.8;
		float weave = abs(fract(p.y * 6.0) - 0.5);
		d = wear(d, skirt, p.y < 0.33 ? GOLD : weave < 0.13 ? TRIM : DARK);
		d = wear(d, egg(p, vec3(0.0, 0.74, 0.0), vec3(0.135, 0.04, 0.135)), GOLD);
	} else {
		// Bahag: a wrapped cloth with a long flap in front and behind.
		float wrap = smooth_min(egg(p, vec3(0.0, 0.62, 0.0), vec3(0.150, 0.085, 0.150)), egg(p, vec3(0.0, 0.70, 0.0), vec3(0.142, 0.045, 0.142)), 0.03);
		d = wear(d, wrap, p.y > 0.68 ? TRIM : CLOTH);
		float swing = b.sway + sin(walk * TAU) * stride * 0.10;
		vec3 flap = vec3(p.xy, p.z * 0.55);
		float front = tube(flap, vec3(-0.12, 0.62, 0.0), vec3(-0.17 - swing, 0.33, 0.0), 0.035, 0.05);
		front = min(front, tube(flap, vec3(0.12, 0.62, 0.0), vec3(mix(0.19 + gust * 0.3 + b.sway, 0.12, prone), 0.36, 0.0), 0.035, 0.045));
		d = wear(d, front, p.y < 0.36 ? GOLD : p.y < 0.40 ? TRIM : CLOTH);
	}
	if (role == TOWNSMAN) {
		// Open in front, with a woven edge, and it ends slightly below the waist.
		float jacket = tube(p, vec3(0.0, 0.92, 0.0), vec3(0.01, 0.58, 0.0), 0.130, 0.172 + stance * 0.12) + folds * 0.7;
		jacket = max(jacket, 0.565 - p.y) * 0.8;
		bool edge = p.y < 0.60 || (p.x < 0.0 && abs(p.z + 0.02) < 0.028);
		d = wear(d, jacket, edge ? (noble ? GOLD : TRIM) : CLOTH);
		if (noble) {
			d = wear(d, egg(p, vec3(-0.03, 1.02 + b.bob, 0.0), vec3(0.150, 0.045, 0.160)), GOLD);
			d = wear(d, egg(p, vec3(-0.055, 0.95 + b.bob, 0.0), vec3(0.120, 0.022, 0.120)), GOLD);
			d = wear(d, ball(p, vec3(-0.160, 0.88 + b.bob, 0.0), 0.045), GOLD);
			d = wear(d, egg(p, vec3(0.0, 0.70, 0.0), vec3(0.172, 0.040, 0.172)), DARK);
		}
	}
	if (role == RAJA) {
		// A long sleeveless coat edged with gold, a cape and heavy gold chains.
		float coat = tube(p, vec3(0.0, 0.92, 0.0), vec3(0.03, 0.42, 0.0), 0.135, 0.215 + stance * 0.25) + folds;
		coat = max(coat, 0.38 - p.y) * 0.8;
		float open = abs(p.z) - 0.045;
		d = wear(d, max(coat, -max(p.x, open)), p.y < 0.44 || (p.x < 0.0 && open < 0.035) ? GOLD : CLOTH);
		float drape = sin(p.z * 26.0) * 0.012 * smoothstep(1.0, 0.5, p.y);
		vec3 cp = vec3(p.xy, p.z * 0.62);
		vec3 hem = vec3(0.30 + gust * 0.7, 0.34 + gust * 0.3 + b.sway, 0.0);
		d = wear(d, (tube(cp, vec3(0.08, 1.0 + b.bob, 0.0), hem, 0.08, 0.16) + drape) * 0.8, p.y < hem.y - 0.07 ? GOLD : TRIM);
		d = wear(d, egg(p, vec3(-0.03, 1.02 + b.bob, 0.0), vec3(0.155, 0.045, 0.165)), GOLD);
		d = wear(d, ball(p, vec3(-0.150, 0.92 + b.bob, 0.0), 0.05), GOLD);
	}
	d = wear(d, min(egg(p, b.near_hand - aim(near_arm + near_elbow) * 0.06, vec3(0.062)), egg(p, b.far_hand - aim(far_arm + far_elbow) * 0.06, vec3(0.062))), GOLD);
	d = wear(d, egg(p, vec3(0.0, 1.05 + b.bob, 0.0), vec3(0.10, 0.028, 0.11)), GOLD);

	// Head: hair, then a putong tied at the back.
	int eye = head_eye(h);
	d = wear(d, head_face(h), eye == EYE_LASH ? LASH : eye == EYE_WHITE ? WHITE : eye == EYE_IRIS ? IRIS : SKIN);
	float hair = head_hair(h, b.sway);
	vec3 end = knot ? vec3(0.17, 0.10, 0.0) : role == VILLAGER ? vec3(0.24 + gust * 0.9, -0.52 + gust * 0.5 + b.sway, 0.0) : vec3(0.24 + gust * 0.5, -0.26 + gust * 0.2 + b.sway, 0.0);
	hair = smooth_min(hair, tube(head_wave(h, b.sway), vec3(0.13, 0.0, 0.0), end, 0.13, 0.035) + sin(atan(h.z, h.y) * 9.0) * 0.008, 0.05);
	d = wear(d, hair, HAIR);
	if (knot) {
		d = wear(d, ball(h, vec3(0.20, 0.17, 0.0), 0.115) + sin(h.y * 60.0) * 0.004, HAIR);
		d = wear(d, tube(h, vec3(0.16, 0.24, -0.10), vec3(0.24, 0.12, 0.12), 0.016, 0.016), GOLD);
	}
	if (hat) {
		vec3 q = h - vec3(0.02, 0.13, 0.0);
		float slope = (length(q.xz) * 0.62 + q.y - 0.24) * 0.8;
		d = wear(d, max(max(slope, -slope - 0.045), length(q.xz) - 0.37), fract(length(q.xz) * 9.0) < 0.22 ? WOOD : STRAW);
	} else if (role == VILLAGER) {
		d = wear(d, ball(h, vec3(0.03, 0.13, -0.19), 0.045), WHITE);
	} else {
		float cloth = max(egg(h, vec3(0.03, 0.06, 0.0), vec3(0.243, 0.225, 0.243)), abs(h.y - 0.105 - h.x * 0.12) - 0.042);
		d = wear(d, cloth, role == RAJA || (noble && h.y > 0.125 + h.x * 0.12) ? GOLD : TRIM);
		d = wear(d, tube(h, vec3(0.24, 0.12, 0.0), vec3(0.36 + gust * 0.5, 0.0 + b.sway, 0.0), 0.045, 0.02), role == RAJA ? GOLD : TRIM);
		if (role == RAJA) {
			for (int i = -1; i <= 1; i++) {
				vec3 root = vec3(0.02 + float(i) * 0.07, 0.20, -0.06);
				d = wear(d, tube(h, root, root + vec3(0.02 + float(i) * 0.05, 0.19 - 0.05 * abs(float(i)), 0.0), 0.034, 0.008), i == 0 ? TRIM : WHITE);
			}
		}
	}

	p = weapon_space(b);
	if (weapon == 1) {
		d = kampilan(d, p, b.near_hand);
	} else if (weapon == 2) {
		d = bow(d, p + (b.far_hand - b.near_hand) * prone, b.far_hand, b.near_hand);
	}
	if (weapon == 3) {
		d = spear(d, p, b.near_hand);
	} else if (weapon == 4) {
		d = hammer(d, p, b.near_hand);
	} else if (weapon == 5) {
		d = tray(d, p, b.near_hand);
	}
	return vec2(above_ground(b, d.x) * height, d.y);
}

vec3 base_color(int id) {
	switch (id) {
		case SKIN: return vec3(0.76, 0.47, 0.29);
		case HAIR: return old ? vec3(0.62, 0.62, 0.68) : vec3(0.17, 0.12, 0.17);
		case LASH: return vec3(0.10, 0.06, 0.10);
		case WHITE: return vec3(0.98, 0.96, 0.92);
		case IRIS: return vec3(0.42, 0.22, 0.10);
		case STRAW: return vec3(0.80, 0.62, 0.34);
		case CLOTH: return dye == 3 ? vec3(0.20, 0.21, 0.30) : dye == 4 ? vec3(0.30, 0.50, 0.38) : dye == 5 ? vec3(0.50, 0.26, 0.54) : dye == 0 ? vec3(0.74, 0.13, 0.14) : dye == 1 ? vec3(0.16, 0.28, 0.58) : vec3(0.86, 0.78, 0.60);
		case TRIM: return dye == 3 ? vec3(0.80, 0.34, 0.22) : dye == 4 ? vec3(0.92, 0.80, 0.52) : dye == 5 ? vec3(0.92, 0.70, 0.30) : dye == 1 ? vec3(0.90, 0.62, 0.20) : dye == 2 ? vec3(0.70, 0.16, 0.16) : vec3(0.60, 0.08, 0.12);
		case GOLD: return vec3(0.95, 0.70, 0.22);
		case INK: return vec3(0.33, 0.24, 0.30);
		case WOOD: return vec3(0.46, 0.27, 0.15);
		case STEEL: return vec3(0.76, 0.80, 0.86);
		default: return vec3(0.24, 0.15, 0.26);
	}
}

float glow(int id) {
	return id == LASH || id == WHITE || id == IRIS ? 1.0 : id == SKIN ? -0.45 : 0.0;
}

#include "render.gdshaderinc"

void fragment() {
	COLOR = draw(UV);
}
