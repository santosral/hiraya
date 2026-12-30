shader_type spatial;

// A trodden street between gardens and grass, in the shade of bamboo. The banks slope into the river.

#include "town.gdshaderinc"

uniform sampler2D dirt : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D grass : source_color, filter_nearest_mipmap, repeat_enable;
uniform float tile = 1.4;

varying vec3 at;

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y -= 1.1 * smoothstep(0.35, -0.7, dry(at.xz));
}

void fragment() {
	vec2 pixel = floor(at.xz * 64.0 / tile) * tile / 64.0;
	vec3 soil = mix(texture(dirt, at.xz / tile), texture(dirt, at.zx / (tile * 2.7) + 0.37), 0.5).rgb * vec3(0.86, 0.72, 0.58);
	vec3 field = mix(texture(grass, at.xz / tile), texture(grass, at.zx / (tile * 2.3) + 0.21), 0.4).rgb;
	field *= 0.92 + 0.12 * floor(town_noise(pixel * 0.5) * 3.0);
	float ragged = town_noise(pixel * 2.4) * 0.6 + town_noise(pixel * 9.0) * 0.25;
	// The street, and lanes that lead up to the houses.
	float street = abs(pixel.y - 1.1 - 0.35 * sin(pixel.x * 0.4)) - 1.55;
	float lanes = max(abs(mod(pixel.x + 1.6, 8.6) - 4.3) - 0.75, max(pixel.y - 1.0, -4.6 - pixel.y));
	float path = min(street, lanes) + ragged * 0.8;
	vec3 color = mix(field, soil, step(path, 0.35));
	// Grass grows into the edge of the path in tufts.
	color = mix(color, soil * 0.80, step(abs(path - 0.42), 0.07));
	color *= 1.0 - 0.10 * step(0.72, town_noise(pixel * 5.0)) * step(path, 0.35);
	float bank = dry(pixel) + town_noise(pixel * 2.0) * 0.4;
	color = mix(color, soil * 0.74, step(bank, 0.75));
	color = mix(color, soil * 0.46, step(bank, 0.35));
	float sun = dapple(pixel, TIME);
	ALBEDO = color * mix(vec3(0.58, 0.64, 0.80), vec3(1.12, 1.06, 0.94), sun);
	ROUGHNESS = 1.0;
}
