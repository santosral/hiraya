// Langit, the white dragon of the sky. Body along x, head toward -x, about 7 units long.
// `upright` lifts her chest to hover with spread arms and wings.

const int PEARL = 20;
const int BELLY = 21;
const int MEMBRANE = 22;
const int HORN = 23;
const int DRAGON_EYE = 24;
const int MOUTH = 25;
const int SPINE = 26;
const int PLATE = 27;
const int HEART = 28;

uniform float flap = 0.0;
uniform float flap_size = 1.0;
uniform float fold = 0.0;
uniform float jaw = 0.0;
uniform float stand = 0.0;
uniform float neck_up = 0.0;
uniform float tail_phase = 0.0;
uniform float dragon_breath = 0.0;
uniform float upright = 0.0;

const float LIFT = 1.05;

vec3 langit_color(int id) {
	switch (id) {
		case PEARL: return vec3(0.88, 0.90, 0.98);
		case BELLY: return vec3(0.62, 0.70, 0.90);
		case MEMBRANE: return vec3(0.46, 0.58, 0.92);
		case HORN: return vec3(0.96, 0.76, 0.32);
		case DRAGON_EYE: return vec3(0.25, 0.80, 1.0);
		case MOUTH: return vec3(0.80, 0.96, 1.0);
		case PLATE: return vec3(0.94, 0.72, 0.30);
		case HEART: return vec3(0.70, 0.95, 1.0);
		default: return vec3(0.42, 0.50, 0.80);
	}
}

// A point on the wing. u runs out from the shoulder, x along the body.
vec3 wing_point(vec3 shoulder, float u, float x, float inner, float outer) {
	const float ELBOW = 1.1;
	vec3 point = shoulder + vec3(x, 0.0, 0.0);
	point += vec3(0.0, sin(inner), cos(inner)) * min(u, ELBOW);
	point += vec3(0.0, sin(outer), cos(outer)) * max(u - ELBOW, 0.0);
	return point;
}

vec2 wing(vec3 p) {
	vec3 shoulder = vec3(-0.55, 0.42, 0.26);
	if (length(p - shoulder) > 6.2) {
		return vec2(length(p - shoulder) - 5.8, float(MEMBRANE));
	}
	float beat = flap * TAU;
	float inner = mix(0.25 + sin(beat) * 0.75 * flap_size, 1.2, fold);
	float outer = mix(0.05 + sin(beat - 0.9) * 0.95 * flap_size, 1.75, fold);
	float reach = mix(1.0, 0.42, fold);
	float back = mix(0.0, 0.75, fold);
	vec3 elbow = wing_point(shoulder, 1.1 * mix(1.0, 0.8, fold), -0.32 + back * 0.6, inner, outer);
	vec3 wrist = wing_point(shoulder, 2.25 * reach, -0.62 + back * 0.4, inner, outer);
	vec3 tip1 = wing_point(shoulder, 5.3 * reach, 0.2 + back * 2.6, inner, outer);
	vec3 tip2 = wing_point(shoulder, 4.7 * reach, 1.35 + back * 2.3, inner, outer);
	vec3 tip3 = wing_point(shoulder, 3.5 * reach, 2.15 + back * 1.8, inner, outer);
	vec3 tip4 = wing_point(shoulder, 1.9 * reach, 2.3 + back * 1.2, inner, outer);
	vec3 root = shoulder + vec3(1.55, -0.12, -0.05);

	float skin = plate(p, wrist, tip1, tip2, 0.018);
	skin = min(skin, plate(p, wrist, tip2, tip3, 0.018));
	skin = min(skin, plate(p, wrist, tip3, tip4, 0.018));
	skin = min(skin, plate(p, wrist, tip4, elbow, 0.018));
	skin = min(skin, plate(p, elbow, tip4, root, 0.018));
	skin = min(skin, plate(p, shoulder, elbow, root, 0.018));
	// Scalloped trailing edge between the fingers.
	skin = max(skin, -ball(p, (tip1 + tip2) * 0.5 + vec3(0.32, 0.0, 0.0), 0.42));
	skin = max(skin, -ball(p, (tip2 + tip3) * 0.5 + vec3(0.42, 0.0, 0.0), 0.5));
	skin = max(skin, -ball(p, (tip3 + tip4) * 0.5 + vec3(0.5, 0.0, 0.0), 0.62));
	vec2 d = vec2(skin, float(MEMBRANE));

	float bone = tube(p, shoulder, elbow, 0.17, 0.12);
	bone = min(bone, tube(p, elbow, wrist, 0.12, 0.09));
	bone = min(bone, tube(p, wrist, tip1, 0.075, 0.025));
	bone = min(bone, tube(p, wrist, tip2, 0.06, 0.02));
	bone = min(bone, tube(p, wrist, tip3, 0.06, 0.02));
	bone = min(bone, tube(p, wrist, tip4, 0.06, 0.02));
	d = join(d, vec2(bone, float(PEARL)));
	return join(d, vec2(tube(p, wrist, wrist + vec3(-0.28, 0.12, 0.0), 0.06, 0.01), float(HORN)));
}

vec3 neck_point(float t) {
	vec3 start = vec3(-0.95, 0.12, 0.0);
	vec3 bend = mix(vec3(-1.7, 0.35, 0.0), vec3(-1.55, 0.75, 0.0), neck_up);
	vec3 end = mix(vec3(-2.35, 0.62, 0.0), vec3(-1.75, 1.75, 0.0), neck_up);
	// Hovering, the body points up, so the neck bends back toward the front.
	bend = mix(bend, vec3(-1.75, 0.30, 0.0), upright);
	end = mix(end, vec3(-2.05, -0.55, 0.0), upright);
	return mix(mix(start, bend, t), mix(bend, end, t), t);
}

vec3 tail_point(float t) {
	float wave = sin(tail_phase * TAU - t * 3.2) * 0.32 * t;
	return vec3(1.0 + t * 3.0, -0.05 - 0.35 * t * mix(1.0, 2.2, stand) + wave, wave * 0.8);
}

vec2 langit_head(vec3 p) {
	vec3 h = p - neck_point(1.0);
	h.xy = turn(mix(mix(0.12, 0.05, neck_up), -LIFT, upright)) * h.xy;
	vec3 m = vec3(h.xy, abs(h.z));
	float skull = egg(h, vec3(-0.12, 0.05, 0.0), vec3(0.36, 0.25, 0.23));
	skull = smooth_min(skull, tube(h, vec3(-0.25, 0.03, 0.0), vec3(-0.85, -0.02, 0.0), 0.17, 0.10), 0.1);
	skull = smooth_min(skull, egg(m, vec3(-0.27, 0.17, 0.12), vec3(0.18, 0.06, 0.07)), 0.05);
	skull = smooth_min(skull, egg(m, vec3(-0.84, 0.05, 0.05), vec3(0.08, 0.06, 0.05)), 0.04);
	vec2 d = vec2(skull, float(PEARL));
	vec3 j = h - vec3(-0.05, -0.1, 0.0);
	j.xy = turn(-jaw * 0.65) * j.xy;
	float lower = tube(j, vec3(0.0, 0.0, 0.0), vec3(-0.72, -0.05, 0.0), 0.13, 0.06);
	d = blend(d, vec2(lower, float(BELLY)), 0.03);
	d = join(d, vec2(tube(h, vec3(0.05, -0.08, 0.0), vec3(-0.45, -0.11 - jaw * 0.12, 0.0), 0.09, 0.05), float(MOUTH)));
	for (int i = 0; i < 3; i++) {
		float x = -0.42 - 0.17 * float(i);
		d = join(d, vec2(tube(m, vec3(x, -0.06, 0.09 - 0.01 * float(i)), vec3(x - 0.02, -0.17, 0.09 - 0.01 * float(i)), 0.03, 0.005), float(HORN)));
	}
	d = join(d, vec2(egg(m, vec3(-0.30, 0.115, 0.18), vec3(0.075, 0.04, 0.05)), float(DRAGON_EYE)));
	// A crown of swept horns, a brow blade and a mane of spikes along the jaw.
	d = join(d, vec2(min(tube(m, vec3(0.05, 0.2, 0.13), vec3(0.55, 0.42, 0.24), 0.10, 0.06),
			tube(m, vec3(0.55, 0.42, 0.24), vec3(1.10, 0.34, 0.32), 0.06, 0.01)), float(HORN)));
	d = join(d, vec2(tube(m, vec3(0.10, 0.08, 0.20), vec3(0.72, 0.10, 0.46), 0.075, 0.01), float(HORN)));
	d = join(d, vec2(tube(h, vec3(-0.34, 0.20, 0.0), vec3(0.10, 0.52, 0.0), 0.055, 0.01), float(PLATE)));
	d = join(d, vec2(tube(m, vec3(0.06, -0.10, 0.16), vec3(0.42, -0.26, 0.30), 0.06, 0.01), float(PEARL)));
	return join(d, vec2(tube(m, vec3(0.12, -0.02, 0.18), vec3(0.42, -0.02, 0.36), 0.06, 0.01), float(SPINE)));
}

vec2 langit_scene(vec3 p) {
	p.xy = turn(upright * LIFT) * p.xy;
	vec3 m = vec3(p.xy, abs(p.z));
	float swell = dragon_breath * 0.03;
	float body = egg(p, vec3(-0.42, 0.05, 0.0), vec3(1.0, 0.66 + swell, 0.58 + swell));
	body = smooth_min(body, egg(p, vec3(0.65, 0.0, 0.0), vec3(0.75, 0.42, 0.38)), 0.3);
	vec3 previous = neck_point(0.0);
	float spikes = 100.0;
	for (int i = 1; i <= 6; i++) {
		float t = float(i) / 6.0;
		vec3 next = neck_point(t);
		body = smooth_min(body, tube(p, previous, next, mix(0.40, 0.19, t - 0.166), mix(0.40, 0.19, t)), 0.12);
		vec3 base = mix(previous, next, 0.5) + vec3(0.05, mix(0.34, 0.16, t), 0.0);
		spikes = min(spikes, tube(p, base, base + vec3(0.22, 0.24, 0.0), 0.07, 0.008));
		previous = next;
	}
	previous = tail_point(0.0);
	for (int i = 1; i <= 9; i++) {
		float t = float(i) / 9.0;
		vec3 next = tail_point(t);
		body = smooth_min(body, tube(p, previous, next, mix(0.34, 0.05, t - 0.11), mix(0.34, 0.05, t)), 0.1);
		vec3 base = previous + vec3(0.0, mix(0.32, 0.06, t), 0.0);
		spikes = min(spikes, tube(p, base, base + vec3(0.2, 0.2, 0.0) * (1.2 - t), 0.06 * (1.3 - t), 0.006));
		previous = next;
	}
	for (int i = 0; i < 3; i++) {
		vec3 base = vec3(0.35 + float(i) * 0.3, 0.42 - float(i) * 0.05, 0.0);
		spikes = min(spikes, tube(p, base, base + vec3(0.22, 0.26, 0.0), 0.08, 0.008));
	}
	bool under = p.y < neck_point(clamp((-p.x - 0.95) / 1.0, 0.0, 1.0)).y - 0.12 && p.x < 1.3 && abs(p.z) < 0.34;
	float plates = under ? 0.012 * sin(p.x * 26.0 + p.y * 14.0) : 0.0;
	vec2 d = vec2(body + plates, under ? float(BELLY) : float(PEARL));

	// Hind and front legs: tucked in flight, planted when standing.
	vec3 hip = vec3(0.75, -0.12, 0.34);
	vec3 knee = mix(vec3(1.15, -0.42, 0.44), vec3(0.45, -0.62, 0.56), stand);
	vec3 ankle = mix(vec3(1.65, -0.36, 0.42), vec3(0.95, -0.98, 0.54), stand);
	vec3 toe = mix(vec3(1.98, -0.42, 0.42), vec3(0.62, -1.28, 0.56), stand);
	knee = mix(knee, vec3(0.95, -0.62, 0.50), upright);
	ankle = mix(ankle, vec3(1.55, -0.40, 0.50), upright);
	toe = mix(toe, vec3(1.95, -0.72, 0.52), upright);
	float leg = tube(m, hip, knee, 0.30, 0.19);
	leg = smooth_min(leg, tube(m, knee, ankle, 0.17, 0.10), 0.05);
	leg = smooth_min(leg, tube(m, ankle, toe, 0.10, 0.12), 0.05);
	vec3 front = vec3(-0.75, -0.18, 0.34);
	vec3 front_knee = mix(vec3(-0.45, -0.58, 0.44), vec3(-0.55, -0.72, 0.5), stand);
	vec3 front_toe = mix(vec3(-0.05, -0.62, 0.42), vec3(-0.85, -1.28, 0.5), stand);
	front_knee = mix(front_knee, vec3(-0.35, -0.80, 0.72), upright);
	front_toe = mix(front_toe, vec3(-0.75, -1.25, 0.62), upright);
	leg = min(leg, tube(m, front, front_knee, 0.21, 0.13));
	leg = min(leg, tube(m, front_knee, front_toe, 0.13, 0.11));
	d = blend(d, vec2(leg, float(PEARL)), 0.06);
	vec3 claw_way = mix(vec3(0.2, -0.05, 0.0), vec3(-0.22, -0.03, 0.0), stand);
	for (int i = -1; i <= 1; i++) {
		vec3 side = vec3(0.0, 0.0, float(i) * 0.09);
		d = join(d, vec2(tube(m, toe + side, toe + side * 1.5 + claw_way, 0.05, 0.01), float(HORN)));
		d = join(d, vec2(tube(m, front_toe + side, front_toe + side * 1.5 + claw_way, 0.05, 0.01), float(HORN)));
	}
	d = join(d, vec2(spikes, float(HORN)));
	// Golden plates guard the chest and shoulders, with her heart glowing between them.
	d = join(d, vec2(tube(m, vec3(-1.02, -0.30, 0.16), vec3(-0.40, -0.56, 0.30), 0.07, 0.04), float(PLATE)));
	d = join(d, vec2(tube(m, vec3(-0.72, 0.40, 0.42), vec3(-0.10, 0.52, 0.52), 0.09, 0.02), float(PLATE)));
	d = join(d, vec2(egg(p, vec3(-1.02, -0.36, 0.0), vec3(0.13, 0.13, 0.10)), float(HEART)));
	d = join(d, langit_head(p));
	return join(d, wing(m));
}
