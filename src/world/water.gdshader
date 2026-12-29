shader_type spatial;

// Pixel-art sea: slow swells, glitter, and foam that rolls up the beach.

#include "coast.gdshaderinc"

uniform vec3 deep : source_color = vec3(0.05, 0.16, 0.30);
uniform vec3 shallow : source_color = vec3(0.16, 0.48, 0.52);
uniform vec3 glint : source_color = vec3(1.0, 0.75, 0.5);
uniform bool has_beach = true;
// How fast the sea streams past, for ships under way.
uniform vec2 drift = vec2(0.0);

const float PIXEL = 0.0875;

varying vec3 at;

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 pixel = floor(at.xz / PIXEL) * PIXEL;
	vec2 moved = pixel + drift * TIME;
	float swell = soft_noise(vec2(moved.x * 0.35 + TIME * 0.25, moved.y * 1.1 - TIME * 0.12));
	swell = swell * 0.65 + soft_noise(vec2(moved.x * 1.1 - TIME * 0.4, moved.y * 3.2)) * 0.35;
	float beach = has_beach ? inland(pixel) : -100.0;
	vec3 color = mix(deep, shallow, smoothstep(-7.0, 1.0, beach));
	color *= 0.72 + 0.16 * floor(swell * 5.0);
	float shine = step(0.80, swell);
	// Foam: a line at the water's edge, and rollers that come in behind it.
	float roll = beach + sin(pixel.y * 0.9) * 0.3 + soft_noise(pixel * 2.4) * 0.5;
	float foam = step(0.90, roll + sin(TIME * 0.9) * 0.3) + step(0.93, sin(roll * 2.1 - TIME * 0.9)) * step(-6.0, beach);
	ALBEDO = mix(color, vec3(0.92, 0.94, 0.96), clamp(foam, 0.0, 1.0) * 0.8);
	EMISSION = glint * shine * 0.28 + ALBEDO * 0.10;
	ROUGHNESS = 0.35;
	SPECULAR = 0.4;
	NORMAL = normalize((VIEW_MATRIX * vec4((swell - 0.5) * 0.35, 1.0, (swell - 0.5) * 0.5, 0.0)).xyz);
}
