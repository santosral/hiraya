// The head every human character shares: face, eye and fringe. Proportions are in README.md.
// `h` is relative to the head's center, which sits at y = 1.30 on a standing character.
// It faces -x with the near side at -z. Turn it half around for a character that faces +x.

// 1 for a character that looks into the camera: the face is even, and both eyes show.
uniform float frontal = 0.0;

const int EYE_NONE = 0;
const int EYE_LASH = 1;
const int EYE_WHITE = 2;
const int EYE_IRIS = 3;

// The head rises by a whole pixel of a battle sprite, so the eye never loses a row.
float head_bob(float breath) {
	return floor(breath + 0.5) * 2.45 / 112.0;
}

// Straight cheeks end in a rounded, U-shaped chin.
float head_face(vec3 h) {
	return tube(h, vec3(-0.02, -0.005, 0.0), vec3(-0.070, -0.066, mix(-0.050, 0.0, frontal)), 0.162, 0.116);
}

// Only the near eye shows, as is usual for small side-view heroes. It is painted on the
// face: a dark lash line, a colored iris below it and white toward the ear. It sits at the
// edge of the visible face, against the hair, and leaves the cheek in front of it bare.
// Its edges avoid half pixels, because those shrink differently for each facing.
int head_eye(vec3 h) {
	float around = atan(-h.z, -h.x);
	float side = mix(around - 0.94, abs(around) - 0.46, frontal);
	if (side < -0.22 || side > 0.30 || h.y > 0.022 || h.y < -0.086) {
		return EYE_NONE;
	}
	if (h.y > -0.022) {
		return EYE_LASH;
	}
	return side > 0.12 ? EYE_WHITE : side < -0.09 || h.y > -0.045 ? EYE_LASH : EYE_IRIS;
}

// Bends space so that hair falls in waves, stronger the further it hangs from the head.
vec3 head_wave(vec3 h, float sway) {
	float far = smoothstep(0.12, 0.75, length(h));
	float turnings = h.y * 12.0 - h.x * 8.0 + sway * 20.0;
	return h + vec3(sin(turnings), 0.35 * cos(turnings + 0.8), cos(turnings * 0.9)) * (0.006 + 0.034 * far);
}

// A cap of wavy hair. The face shows through a narrow gap under a spiky fringe, and
// loose spikes break the outline.
float head_hair(vec3 h, float sway) {
	h = head_wave(h, sway);
	float strands = sin(atan(h.z, h.x + 0.02) * 13.0 + h.y * 16.0) * 0.013;
	float cap = strands + egg(h, vec3(0.03, 0.045, 0.0), vec3(0.222, 0.212, 0.220));
	float opening = egg(h, vec3(-0.175, -0.125, mix(-0.095, 0.0, frontal)), vec3(0.150, 0.165, mix(0.150, 0.185, frontal)));
	cap = max(cap, -opening);
	// Fringe: pointed locks that end at different heights above the eye.
	for (int i = 0; i < 5; i++) {
		float a = mix(-0.35, -0.84, frontal) + 0.42 * float(i);
		vec3 out_way = vec3(-cos(a), 0.0, -sin(a));
		float low = i % 2 == 0 ? -0.035 : 0.015;
		cap = min(cap, tube(h, out_way * 0.150 + vec3(0.02, 0.13, 0.0), out_way * 0.222 + vec3(-0.012, low, 0.0), 0.052, 0.005));
	}
	// Spikes that stand out from the crown and the back of the head.
	for (int i = 0; i < 8; i++) {
		float a = 0.55 + 0.36 * float(i);
		float side = (float(i % 3) - 1.0) * 0.085;
		float reach = i % 2 == 0 ? 0.272 : 0.250;
		vec3 up_way = vec3(-cos(a), sin(a), 0.0);
		// Each spike leans back, the way the hair is combed.
		cap = min(cap, tube(h, up_way * 0.16 + vec3(0.02, 0.04, side), up_way * reach + vec3(0.055, 0.035, side * 1.3), 0.050, 0.003));
	}
	for (int i = 0; i < 4; i++) {
		float side = (float(i % 3) - 1.0) * 0.11;
		float down = 0.055 * float(i);
		cap = min(cap, tube(h, vec3(0.15, 0.04 - down, side), vec3(0.305 - 0.02 * float(i % 2), -0.02 - down * 1.5 + sway * 0.4, side * 1.2), 0.055, 0.003));
	}
	vec3 aside = vec3(0.10, 0.0, 0.115) * frontal;
	// Locks hang in front of the face and before the near ear, with tips that flick out.
	cap = smooth_min(cap, tube(h, vec3(-0.150, 0.07, 0.085) + aside, vec3(-0.200, -0.110 + sway * 0.4, 0.060) + aside, 0.060, 0.022), 0.02);
	cap = min(cap, tube(h, vec3(-0.200, -0.110 + sway * 0.4, 0.060) + aside, vec3(-0.245, -0.175 + sway * 0.5, 0.050) + aside, 0.024, 0.004));
	cap = smooth_min(cap, tube(h, vec3(0.020, 0.08, -0.180), vec3(0.015, -0.150 + sway * 0.4, -0.200), 0.055, 0.028), 0.02);
	return min(cap, tube(h, vec3(0.015, -0.150 + sway * 0.4, -0.200), vec3(-0.035, -0.235 + sway * 0.5, -0.205), 0.030, 0.004));
}

// Pointed, wavy ends for long hair: they fan out from `from` around the way to `to`.
float head_tips(vec3 w, vec3 from, vec3 to, float thick) {
	float tips = 100.0;
	vec3 way = to - from;
	vec3 across = normalize(vec3(-way.y, way.x, 0.0001));
	for (int i = 0; i < 5; i++) {
		float fan = (float(i) - 2.0) * 0.5;
		float reach = i % 2 == 0 ? 1.0 : 0.78;
		vec3 start = from + across * fan * thick * 0.7;
		vec3 mid = start + way * reach * 0.55 + across * fan * 0.13;
		vec3 end = start + way * reach + across * (fan * 0.20 + 0.05) + vec3(0.0, 0.0, fan * 0.05);
		tips = min(tips, tube(w, start, mid, thick * 0.62, thick * 0.40));
		tips = min(tips, tube(w, mid, end, thick * 0.40, 0.003));
	}
	return tips;
}
