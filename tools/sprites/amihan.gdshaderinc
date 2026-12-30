// Amihan, a babaylan of Tondo, in a baro and a woven tapis. Feet at the origin, facing -x, about 1.6 units tall.

const int SKIN = 1;
const int HAIR = 2;
const int BARO = 3;
const int TAPIS = 4;
const int WEAVE = 5;
const int GOLD = 6;
const int WOOD = 7;
const int EYE = 8;
const int MOON = 9;
const int SHINE = 10;
const int SHAWL = 11;
const int IRIS = 12;

uniform float walk = 0.0;
uniform float stride = 0.0;
uniform float raise = 0.0;
uniform float lean = 0.0;
uniform float breath = 0.0;
uniform float wind = 0.0;
uniform float gust = 0.15;
uniform float kneel = 0.0;
// How far apart her feet are, for a fighting pose.
uniform float stance = 0.0;
// 1 lies flat on the chest, with the staff beside her.
uniform float prone = 0.0;
uniform bool has_staff = true;

vec3 amihan_color(int id) {
	switch (id) {
		case SKIN: return vec3(0.86, 0.58, 0.39);
		case HAIR: return vec3(0.20, 0.12, 0.24);
		case BARO: return vec3(0.80, 0.13, 0.17);
		case TAPIS: return vec3(0.20, 0.15, 0.38);
		case WEAVE: return vec3(0.86, 0.24, 0.20);
		case GOLD: return vec3(0.97, 0.72, 0.22);
		case WOOD: return vec3(0.45, 0.25, 0.14);
		case IRIS: return vec3(0.62, 0.32, 0.10);
		case SHINE: return vec3(1.0, 1.0, 1.0);
		case SHAWL: return vec3(0.95, 0.93, 0.88);
		case EYE: return vec3(0.10, 0.06, 0.12);
		default: return vec3(0.86, 0.97, 1.0);
	}
}

vec2 amihan_scene(vec3 p) {
	// Mirrored so that the staff is in the far hand and leaves the face clear.
	p.z = -p.z;
	float ground = -p.y;
	p = fall_forward(p, prone);
	p.y += kneel * 0.34;
	p.xy = turn(-lean * smoothstep(0.0, 1.0, p.y)) * p.xy;
	float swing = sin(walk * TAU) * stride;
	float bob = breath * 0.018;
	float sway = sin(wind * TAU) * 0.05;
	vec2 d = vec2(100.0, 0.0);

	// Bare legs with gold anklets.
	vec3 left_foot = vec3(-0.02 - swing * 0.26 - stance, 0.07 + max(cos(walk * TAU), 0.0) * stride * 0.10, 0.09);
	vec3 right_foot = vec3(-0.02 + swing * 0.26 + stance, 0.07 + max(-cos(walk * TAU), 0.0) * stride * 0.10, -0.09);
	for (int i = 0; i < 2; i++) {
		vec3 foot = i == 0 ? left_foot : right_foot;
		d = join(d, vec2(tube(p, vec3(0.0, 0.55, i == 0 ? 0.08 : -0.08), foot, 0.078, 0.046), float(SKIN)));
		d = join(d, vec2(egg(p, foot + vec3(-0.05, -0.02, 0.0), vec3(0.10, 0.050, 0.055)), float(SKIN)));
		d = join(d, vec2(egg(p, foot + vec3(0.0, 0.08, 0.0), vec3(0.070, 0.022, 0.070)), float(GOLD)));
	}

	// Tapis: a wrapped skirt with a band of woven diamonds between two stripes.
	float around = atan(p.z, p.x);
	float folds = sin(around * 7.0 + 0.6) * 0.012 * smoothstep(0.8, 0.3, p.y);
	vec3 hem = vec3(0.03 + gust * 0.10 + sway * 0.4, 0.29, 0.0);
	float skirt = tube(p, vec3(0.0, 0.76, 0.0), hem, 0.135, 0.215 + stance * 0.40 + stride * 0.06) + folds;
	skirt = max(skirt, 0.26 - p.y) * 0.8;
	float diamond = abs(fract(around * 1.75) - 0.5) * 0.19 + abs(p.y - 0.485);
	int cloth = p.y < 0.305 ? GOLD : abs(p.y - 0.385) < 0.018 || abs(p.y - 0.585) < 0.016 ? WEAVE
			: diamond < 0.030 ? GOLD : diamond < 0.062 ? WEAVE : TAPIS;
	d = join(d, vec2(skirt, float(cloth)));

	// Baro: a fitted jacket with a gold front edge, a belt, and gold chains over it.
	d = blend(d, vec2(tube(p, vec3(0.0, 0.76, 0.0), vec3(0.0, 0.99 + bob, 0.0), 0.115, 0.135), p.x < -0.075 && abs(p.z - 0.01) < 0.030 ? float(GOLD) : float(BARO)), 0.02);
	d = join(d, vec2(egg(p, vec3(0.0, 0.765, 0.0), vec3(0.146, 0.042, 0.146)), float(GOLD)));
	d = join(d, vec2(tube(p, vec3(0.10, 0.76, -0.10), vec3(0.17 + gust * 0.4, 0.46 + sway, -0.12), 0.026, 0.044), p.y < 0.50 ? float(GOLD) : float(WEAVE)));
	d = join(d, vec2(egg(p, vec3(-0.015, 1.035 + bob, 0.0), vec3(0.135, 0.040, 0.145)), float(GOLD)));
	d = join(d, vec2(ball(p, vec3(-0.150, 0.945 + bob, 0.0), 0.040), float(GOLD)));

	// Her shawl flies behind her, with woven stripes near its end.
	float drape = sin(p.z * 26.0) * 0.012 * smoothstep(1.0, 0.6, p.y);
	vec3 shawl_end = vec3(0.34 + gust * 0.85, 0.44 + gust * 0.35 + sway, 0.0);
	shawl_end = mix(shawl_end, vec3(0.10, 0.36, -0.12), prone);
	vec3 cp = vec3(p.xy, p.z * 0.62);
	float along = dot(p - vec3(0.09, 0.99 + bob, 0.0), normalize(shawl_end - vec3(0.09, 0.99 + bob, 0.0)));
	float reach = length(shawl_end - vec3(0.09, 0.99 + bob, 0.0));
	int stripe = along > reach + 0.075 ? GOLD : abs(along - reach + 0.01) < 0.028 ? WEAVE : SHAWL;
	d = join(d, vec2((tube(cp, vec3(0.09, 0.99 + bob, 0.0), shawl_end, 0.070, 0.145) + drape) * 0.8, float(stripe)));

	// Arms with short sleeves and gold bangles. The near arm carries the staff.
	vec3 near_shoulder = vec3(0.0, 1.0 + bob, 0.15);
	vec3 far_shoulder = vec3(0.0, 1.0 + bob, -0.15);
	vec3 near_elbow = near_shoulder + mix(vec3(-0.08, -0.18, 0.08), vec3(-0.2, 0.06, 0.06), raise);
	vec3 near_hand = near_elbow + mix(vec3(-0.17, -0.04, 0.02), vec3(-0.12, 0.2, -0.02), raise);
	vec3 far_elbow = far_shoulder + vec3(0.04 + swing * 0.1 - raise * 0.18, -0.18 + raise * 0.1, -0.06);
	vec3 far_hand = far_elbow + vec3(-0.08 + swing * 0.12 - raise * 0.12, -0.13 + raise * 0.12, 0.0);
	for (int i = 0; i < 2; i++) {
		vec3 shoulder = i == 0 ? near_shoulder : far_shoulder;
		vec3 elbow = i == 0 ? near_elbow : far_elbow;
		vec3 hand = i == 0 ? near_hand : far_hand;
		d = join(d, vec2(tube(p, shoulder, elbow, 0.066, 0.068), float(BARO)));
		d = join(d, vec2(egg(p, elbow, vec3(0.074, 0.034, 0.074)), float(GOLD)));
		d = join(d, vec2(tube(p, elbow, hand, 0.050, 0.044), float(SKIN)));
		d = join(d, vec2(ball(p, mix(elbow, hand, 0.72), 0.060), float(GOLD)));
		d = join(d, vec2(ball(p, hand, 0.050), float(SKIN)));
	}

	// Head.
	vec3 head = vec3(-0.03, 1.30 + head_bob(breath), 0.0);
	vec3 h = look_aside(p - head, prone);
	d = join(d, vec2(tube(p, vec3(0.0, 1.05, 0.0), head, 0.05, 0.05), float(SKIN)));
	int eye = head_eye(h);
	int part = eye == EYE_LASH ? EYE : eye == EYE_WHITE ? SHINE : eye == EYE_IRIS ? IRIS : SKIN;
	d = join(d, vec2(head_face(h), float(part)));
	vec3 mirrored = vec3(h.xy, abs(h.z));

	// Hair: the shared cap with a long wind-blown tail.
	float cap = head_hair(h, sway);
	vec3 h1 = vec3(0.17, 0.02, 0.0);
	vec3 h2 = vec3(0.27 + gust * 0.8, -0.22 + gust * 0.35 + sway, 0.02);
	vec3 h3 = vec3(0.33 + gust * 1.9, -0.60 + gust * 1.0 - sway * 1.6, 0.0);
	vec3 w = head_wave(h, sway);
	float tail = tube(w, h1, h2, 0.15, 0.125);
	tail = smooth_min(tail, head_tips(w, h2, h3, 0.13), 0.03);
	tail += sin(atan(h.z, h.y) * 9.0 + h.x * 14.0) * 0.008;
	d = join(d, vec2(smooth_min(cap, tail, 0.05), float(HAIR)));
	// A gold comb and sampaguita flowers.
	d = join(d, vec2(tube(mirrored, vec3(0.02, 0.2, 0.0), vec3(0.02, 0.09, 0.215), 0.024, 0.024), float(GOLD)));
	d = join(d, vec2(ball(h, vec3(0.075, 0.105, -0.205), 0.050), float(SHAWL)));
	d = join(d, vec2(ball(h, vec3(0.135, 0.045, -0.200), 0.044), float(SHAWL)));
	d = join(d, vec2(ball(h, vec3(0.085, 0.105, -0.250), 0.020), float(GOLD)));
	d = join(d, vec2(egg(h, vec3(0.19, 0.06, 0.0), vec3(0.06, 0.08, 0.1)), float(GOLD)));

	// A carved staff: a horned crescent holds a moonstone, with feathers tied below.
	if (has_staff) {
		p = let_go(p, near_hand, vec3(-0.07, 0.70, -0.74), prone);
		vec3 up = normalize(mix(vec3(-0.10, 1.0, 0.0), vec3(-0.38, 1.0, 0.0), raise));
		vec3 top = near_hand + up * 0.62;
		d = join(d, vec2(tube(p, near_hand - up * 0.72, top, 0.036, 0.036) + 0.006 * sin(dot(p, up) * 46.0), float(WOOD)));
		vec3 s = p - (top + up * 0.13);
		float crescent = max(ring(s, vec3(0.0), 0.13, 0.03), -ball(s, vec3(-0.02, 0.15, 0.0), 0.11));
		d = join(d, vec2(crescent, float(GOLD)));
		d = join(d, vec2(ball(s, vec3(0.0), 0.070), float(MOON)));
		vec3 knot = top - up * 0.05;
		d = join(d, vec2(egg(p, knot, vec3(0.052, 0.030, 0.052)), float(WEAVE)));
		d = join(d, vec2(tube(p, knot, knot + vec3(0.10 + gust * 0.3, -0.18 + sway, 0.02), 0.022, 0.030), float(SHAWL)));
		d = join(d, vec2(tube(p, knot, knot + vec3(0.03 + gust * 0.2, -0.21 + sway, -0.03), 0.020, 0.026), float(BARO)));
	}
	return vec2(max(d.x, ground * step(0.01, kneel + prone)), d.y);
}
