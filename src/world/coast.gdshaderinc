// The shape of Tondo's beach, shared by the ground and the water. Matches TondoStage.coast().

const float SEA_LEVEL = -0.35;

// How far inland a point is. Below zero is open sea.
float inland(vec2 at) {
	return at.x + 9.5 - max(-at.y - 2.0, 0.0) * 1.1 - sin(at.y * 0.5) * 0.5;
}

float ground_height(vec2 at) {
	return -0.26 * clamp(2.6 - inland(at), 0.0, 6.0);
}

float cell_noise(vec2 at) {
	return fract(sin(dot(floor(at), vec2(127.1, 311.7))) * 43758.5453);
}

float soft_noise(vec2 at) {
	vec2 part = smoothstep(0.0, 1.0, fract(at));
	return mix(mix(cell_noise(at), cell_noise(at + vec2(1.0, 0.0)), part.x),
			mix(cell_noise(at + vec2(0.0, 1.0)), cell_noise(at + vec2(1.0, 1.0)), part.x), part.y);
}
