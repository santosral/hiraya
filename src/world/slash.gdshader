shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

// A crescent of darkness that flies toward +x: black inside, violet along the cutting edge.

uniform vec3 glow : source_color = vec3(0.72, 0.28, 1.0);
uniform float fade = 1.0;

const vec2 PIXELS = vec2(72.0, 120.0);

void fragment() {
	vec2 at = (floor(UV * PIXELS) + 0.5) / PIXELS;
	vec2 p = vec2(at.x - 0.5, (at.y - 0.5)) * vec2(1.2, 2.0);
	float outer = 1.0 - length(p - vec2(-0.55, 0.0)) / 1.05;
	float inner = length(p - vec2(-0.92, 0.0)) / 1.18 - 1.0;
	float ragged = sin(at.y * 60.0 + TIME * 40.0) * 0.012 + sin(at.y * 23.0 - TIME * 25.0) * 0.018;
	float body = min(outer, inner + ragged);
	// Shreds trail behind the crescent.
	float trail = step(0.55, fract(at.y * 14.0 + sin(at.y * 30.0) * 0.3)) * step(-0.16, inner) * step(0.0, outer);
	float alpha = max(step(0.0, body), trail * 0.75);
	vec3 color = outer < 0.05 ? vec3(1.0, 0.86, 1.0) * 1.6 : outer < 0.12 ? glow * 1.7 : vec3(0.05, 0.0, 0.09);
	ALBEDO = body < 0.0 ? glow * 0.55 : color;
	ALPHA = alpha * step(1.0 - fade, fract(sin(dot(floor(UV * PIXELS), vec2(12.98, 78.23))) * 43758.5));
}
