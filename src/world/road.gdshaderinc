// The shape of the road to Cainta, shared by its ground and its river. Matches RoadMap.

float road_z(float x) {
	return (1.5 * sin(x * 0.10) + 0.8 * sin(x * 0.23 + 1.0)) * smoothstep(0.0, 8.0, x);
}

float river_z(float x) {
	return -7.6 + 0.6 * sin(x * 0.17) - 34.0 * smoothstep(76.0, 90.0, x);
}

// How far a point is from the water. Below zero is in the river.
float dry(vec2 at) {
	float near_bank = at.y - river_z(at.x);
	float far_bank = river_z(at.x) - 13.0 - at.y;
	return max(near_bank, far_bank);
}

float road_height(vec2 at) {
	return -0.9 * smoothstep(0.6, -1.8, dry(at));
}

float road_cell(vec2 at) {
	return fract(sin(dot(floor(at), vec2(127.1, 311.7))) * 43758.5453);
}

float road_noise(vec2 at) {
	vec2 part = smoothstep(0.0, 1.0, fract(at));
	return mix(mix(road_cell(at), road_cell(at + vec2(1.0, 0.0)), part.x),
			mix(road_cell(at + vec2(0.0, 1.0)), road_cell(at + vec2(1.0, 1.0)), part.x), part.y);
}
