shader_type spatial;
render_mode specular_disabled;

// A slow river seen from above: broken reflections, drifting flecks of light, and foam at the banks.

#include "town.gdshaderinc"

uniform vec3 deep : source_color = vec3(0.05, 0.20, 0.26);
uniform vec3 shallow : source_color = vec3(0.16, 0.42, 0.40);
uniform vec3 sky : source_color = vec3(0.62, 0.78, 0.84);
uniform vec3 glint : source_color = vec3(1.0, 0.94, 0.78);

const float PIXEL = 0.0437;

varying vec3 at;

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 pixel = floor(at.xz / PIXEL) * PIXEL;
	// It flows toward the camera, faster in the middle.
	float edge = -dry(pixel);
	vec2 flow = pixel - vec2(0.0, TIME * 0.42);
	float bend = town_noise(vec2(pixel.x * 1.3, flow.y * 0.8)) - 0.5;
	float ripple = town_noise(vec2(flow.x * 2.4 + bend * 2.2, flow.y * 5.5 + TIME * 0.25));
	ripple = ripple * 0.6 + town_noise(vec2(flow.x * 5.0 - TIME * 0.3, flow.y * 11.0 + bend * 3.0)) * 0.4;
	vec3 color = mix(shallow, deep, smoothstep(0.1, 2.2, edge));
	color *= 0.74 + 0.13 * floor(ripple * 5.0);
	// Pieces of bright sky lie between the ripples, in patches where the leaves let light in.
	float open = town_noise(pixel * 0.42 + vec2(0.0, TIME * 0.03)) * 0.7 + town_noise(flow * 0.9) * 0.3;
	float shard = step(0.60, ripple) * step(0.40, open);
	color = mix(color, sky, shard * 0.42);
	// Glints blink on and off, each at its own time.
	vec2 cell = floor(flow / vec2(0.175, 0.0874));
	float seed = town_cell(cell * vec2(1.0, 1.7));
	float blink = 0.5 + 0.5 * sin(TIME * (1.6 + seed * 3.0) + seed * 60.0);
	float spark = step(0.90, seed) * step(0.55, blink) * step(0.42, open) * step(0.42, ripple);
	float foam = step(edge + 0.10 * sin(TIME * 1.1 + pixel.y * 3.0) + ripple * 0.22, 0.24);
	color = mix(color, vec3(0.86, 0.92, 0.88), foam * 0.6);
	color *= mix(0.72, 1.10, dapple(pixel, TIME));
	ALBEDO = color;
	EMISSION = glint * spark * 1.5 + sky * shard * 0.10;
	ROUGHNESS = 1.0;
}
