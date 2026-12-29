shader_type spatial;

// Sand that slopes into the sea and turns to grass further inland.

#include "coast.gdshaderinc"

uniform sampler2D sand : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D grass : source_color, filter_nearest_mipmap, repeat_enable;
uniform float tile = 1.4;

varying vec3 at;

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += ground_height(at.xz);
}

void fragment() {
	vec2 pixel = floor(at.xz * 64.0 / tile) * tile / 64.0;
	float depth = inland(pixel);
	// Two sizes of the same sand hide its repeating pattern.
	vec3 color = mix(texture(sand, at.xz / tile), texture(sand, at.zx / (tile * 2.7) + 0.37), 0.5).rgb;
	color *= 0.90 + 0.05 * floor(soft_noise(pixel * 0.45) * 3.0);
	float edge = depth + soft_noise(pixel * 0.8) * 3.5 + soft_noise(pixel * 6.0) * 1.2;
	// A trodden path crosses the village.
	float path = abs(pixel.y + 5.5 + sin(pixel.x * 0.35) * 0.8) + soft_noise(pixel * 3.0) * 0.7;
	color = mix(color, texture(grass, at.xz / tile).rgb, step(17.5, edge) * step(1.5, path));
	// Wet sand along the water.
	color *= mix(0.62, 1.0, step(1.75, depth + soft_noise(pixel * 2.0) * 0.4));
	ALBEDO = color;
	ROUGHNESS = 1.0;
}
