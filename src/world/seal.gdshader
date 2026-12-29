shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never;

// Amihan's summoning circle: a sun with eight rays inside rings of woven diamonds.

uniform vec3 color : source_color = vec3(0.75, 0.90, 1.0);
uniform vec3 gold : source_color = vec3(1.0, 0.80, 0.40);
uniform float open = 1.0;

const float PIXELS = 150.0;

float line(float value, float target, float width) {
	return step(abs(value - target), width);
}

void fragment() {
	vec2 p = (floor(UV * PIXELS) + 0.5) / PIXELS * 2.0 - 1.0;
	float r = length(p) / max(open, 0.001);
	float a = atan(p.y, p.x);
	float turn_out = a + TIME * 0.5;
	float turn_in = a - TIME * 0.8;
	float mark = line(r, 0.97, 0.018) + line(r, 0.70, 0.014) + line(r, 0.30, 0.014);
	float wave = abs(fract(turn_out * 12.0 / TAU) - 0.5) * 2.0;
	mark += line(r, 0.77 + 0.13 * wave, 0.016) + line(r, 0.90 - 0.13 * wave, 0.016);
	float ray = abs(fract(turn_in * 8.0 / TAU) - 0.5) * 2.0;
	float sun = step(r, 0.34 + 0.32 * ray) * step(0.30, r);
	mark += sun * 0.8 + step(r, 0.16) * 0.8;
	float inside = step(r, 1.0);
	ALBEDO = mix(color, gold, clamp(sun + step(r, 0.16), 0.0, 1.0)) * 1.5;
	ALPHA = clamp(mark, 0.0, 1.0) * inside * 0.9 + inside * 0.10;
}
