shader_type canvas_item;

void fragment() {
	vec2 from_center = (UV - 0.5) * vec2(1.05, 1.2);
	COLOR = vec4(0.04, 0.0, 0.08, smoothstep(0.36, 0.86, length(from_center)) * 0.72);
}
