// The head every human character shares: face, eye and fringe. Proportions are in README.md.
// `h` is relative to the head's center, which sits at y = 1.30 on a standing character.
// It faces -x with the near side at -z. Turn it half around for a character that faces +x.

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
	return tube(h, vec3(-0.02, -0.005, 0.0), vec3(-0.070, -0.066, -0.050), 0.162, 0.116);
}

// Only the near eye shows, as is usual for small side-view heroes. It is painted on the
// face: a dark lash line, a colored iris below it and white toward the ear.
// Its edges avoid half pixels, because those shrink differently for each facing.
int head_eye(vec3 h) {
	float side = atan(-h.z, -h.x) - 0.70;
	if (side < -0.19 || side > 0.23 || h.y > 0.015 || h.y < -0.086) {
		return EYE_NONE;
	}
	if (h.y > -0.022) {
		return EYE_LASH;
	}
	return side > 0.10 ? EYE_WHITE : side < -0.08 || h.y > -0.045 ? EYE_LASH : EYE_IRIS;
}

// A cap of hair. The face shows through a narrow gap with a jagged fringe above it.
float head_hair(vec3 h, float sway) {
	float strands = sin(atan(h.z, h.x + 0.02) * 13.0 + h.y * 9.0) * 0.011;
	float cap = strands + egg(h, vec3(0.03, 0.045, 0.0), vec3(0.225, 0.215, 0.222));
	float opening = egg(h, vec3(-0.175, -0.125, -0.095), vec3(0.150, 0.165, 0.150));
	opening += sin(atan(-h.z, -h.x) * 15.0) * 0.014;
	cap = max(cap, -opening);
	// Locks hang in front of the face and before the near ear.
	cap = smooth_min(cap, tube(h, vec3(-0.150, 0.07, 0.085), vec3(-0.205, -0.150 + sway * 0.4, 0.060), 0.060, 0.008), 0.02);
	return smooth_min(cap, tube(h, vec3(0.000, 0.08, -0.180), vec3(-0.020, -0.215 + sway * 0.4, -0.200), 0.055, 0.012), 0.02);
}
