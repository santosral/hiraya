shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never;

// Morning light that falls through the leaves.

uniform vec3 color : source_color = vec3(1.0, 0.92, 0.70);
uniform float strength = 0.13;
uniform float seed = 0.0;

void fragment() {
	float across = floor(UV.x * 26.0) / 26.0;
	float streaks = 0.55 + 0.45 * sin(across * 21.0 + seed + sin(TIME * 0.25 + seed) * 1.4);
	float edge = smoothstep(0.0, 0.25, UV.x) * smoothstep(1.0, 0.75, UV.x);
	float fade = smoothstep(0.0, 0.30, UV.y) * smoothstep(1.0, 0.35, UV.y);
	ALBEDO = color;
	ALPHA = strength * streaks * edge * fade * (0.8 + 0.2 * sin(TIME * 0.4 + seed));
}
