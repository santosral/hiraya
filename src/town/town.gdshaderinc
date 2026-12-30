// The ground plan shared by the earth and the water of Cainta. Matches TownMap.RIVER.

float bank_shift(float z) {
	return 0.16 * sin(z * 0.9) + 0.10 * sin(z * 2.3 + 1.0);
}

// How far a point is from the water. Below zero is in the river.
float dry(vec2 at) {
	return abs(at.x + bank_shift(at.y)) - 4.45;
}

float town_cell(vec2 at) {
	return fract(sin(dot(floor(at), vec2(127.1, 311.7))) * 43758.5453);
}

float town_noise(vec2 at) {
	vec2 part = smoothstep(0.0, 1.0, fract(at));
	return mix(mix(town_cell(at), town_cell(at + vec2(1.0, 0.0)), part.x),
			mix(town_cell(at + vec2(0.0, 1.0)), town_cell(at + vec2(1.0, 1.0)), part.x), part.y);
}

// Sunlight that falls through moving leaves: 0 in the shade, 1 in the sun.
float dapple(vec2 at, float time) {
	vec2 wind = vec2(sin(time * 0.5), cos(time * 0.37)) * 0.16;
	float leaves = town_noise(at * 0.55 + wind) * 0.6 + town_noise(at * 1.7 - wind * 1.6 + 5.0) * 0.4;
	return smoothstep(0.40, 0.50, leaves);
}
