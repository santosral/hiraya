shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never;

// A beam of light along x. `power` opens and closes it, `reach` is how far it has come.

uniform vec3 core : source_color = vec3(1.0, 1.0, 1.0);
uniform vec3 edge : source_color = vec3(0.35, 0.65, 1.0);
uniform float power = 1.0;
uniform float reach = 1.0;
uniform vec2 pixels = vec2(200.0, 24.0);

void fragment() {
	vec2 at = floor(UV * pixels) / pixels;
	float wobble = sin(at.x * pixels.x * 0.35 - TIME * 60.0) * 0.06 + sin(at.x * pixels.x * 0.13 - TIME * 38.0) * 0.07;
	float mouth = smoothstep(0.0, 0.06, at.x);
	float width = (0.62 + wobble) * power * mix(0.35, 1.0, mouth);
	float off = abs(at.y - 0.5) * 2.0 / max(width, 0.001);
	float level = step(off, 1.0) * 0.35 + step(off, 0.72) * 0.35 + step(off, 0.42) * 0.6;
	ALBEDO = mix(edge, core, step(off, 0.72)) * (0.8 + level);
	ALPHA = level * step(at.x, reach);
}
