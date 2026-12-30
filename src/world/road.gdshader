shader_type spatial;

// A dirt road through fields. Closer to Tondo the grass is burned black.

#include "road.gdshaderinc"

uniform sampler2D dirt : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D grass : source_color, filter_nearest_mipmap, repeat_enable;
uniform float tile = 1.4;
// How far along the road the middle of the scene is.
uniform float shift = 0.0;

varying vec3 at;

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz + vec3(shift, 0.0, 0.0);
	VERTEX.y += road_height(at.xz);
}

void fragment() {
	vec2 pixel = floor(at.xz * 64.0 / tile) * tile / 64.0;
	vec3 soil = mix(texture(dirt, at.xz / tile), texture(dirt, at.zx / (tile * 2.7) + 0.37), 0.5).rgb;
	vec3 field = mix(texture(grass, at.xz / tile), texture(grass, at.zx / (tile * 2.3) + 0.21), 0.4).rgb;
	field *= 0.86 + 0.09 * floor(road_noise(pixel * 0.4) * 3.0);
	// Scorched ground: ash gray in the middle, brown and black around it.
	float burned = road_noise(pixel * 0.22 + 7.0) + road_noise(pixel * 1.3) * 0.22 - smoothstep(20.0, 84.0, pixel.x) * 0.75;
	field = mix(field, field * vec3(0.55, 0.42, 0.34), step(0.42, burned));
	field = mix(field, field * vec3(0.26, 0.22, 0.26) + 0.018 * floor(road_noise(pixel * 5.0) * 3.0), step(0.58, burned));
	// Furrows of the rice fields in front of the road.
	float row = step(0.62, fract(pixel.y * 1.4 + 0.12 * sin(pixel.x * 0.6)));
	field *= 1.0 - 0.28 * row * step(3.1, pixel.y + road_noise(pixel * 1.5) * 0.8);
	float ragged = road_noise(pixel * 2.6) * 0.55 + road_noise(pixel * 9.0) * 0.18;
	float side = abs(pixel.y - road_z(pixel.x));
	// The last stretch turns up to the gate.
	float lane = max(abs(pixel.x - 94.0), pixel.y - road_z(94.0));
	float road = min(side, lane) + ragged;
	vec3 color = mix(field, soil * vec3(0.92, 0.80, 0.70), step(road, 1.55));
	// Two ruts from carts.
	color *= 1.0 - 0.16 * step(road, 1.4) * step(abs(abs(side - 0.55) - 0.05), 0.07);
	float bank = dry(pixel) + road_noise(pixel * 2.0) * 0.5;
	color = mix(color, soil * 0.78, step(bank, 1.1));
	color = mix(color, soil * 0.5, step(bank, 0.35));
	ALBEDO = color;
	ROUGHNESS = 1.0;
}
