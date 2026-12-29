shader_type sky;

// A banded sky with a low sun, in the style of a pixel-art gradient.

uniform vec3 top : source_color = vec3(0.16, 0.18, 0.42);
uniform vec3 middle : source_color = vec3(0.86, 0.42, 0.42);
uniform vec3 horizon : source_color = vec3(1.0, 0.78, 0.46);
uniform vec3 below : source_color = vec3(0.45, 0.24, 0.38);
uniform vec3 sun_direction = vec3(-0.5, 0.06, -1.0);
uniform float sun_strength = 1.0;

void sky() {
	const float BANDS = 26.0;
	float h = floor(EYEDIR.y * BANDS * 2.0) / (BANDS * 2.0);
	vec3 color = h > 0.0
			? mix(mix(horizon, middle, smoothstep(0.0, 0.16, h)), top, smoothstep(0.1, 0.55, h))
			: mix(horizon, below, smoothstep(0.0, 0.18, -h));
	float near_sun = max(dot(normalize(EYEDIR), normalize(sun_direction)), 0.0);
	float halo = floor(pow(near_sun, 24.0) * 8.0) / 8.0;
	color += vec3(1.0, 0.55, 0.25) * halo * 0.55 * sun_strength;
	color = mix(color, vec3(1.6, 1.35, 0.95), step(0.9975, near_sun) * step(0.01, sun_strength));
	COLOR = color;
}
