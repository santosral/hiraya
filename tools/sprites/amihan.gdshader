shader_type canvas_item;
render_mode unshaded;

#include "sdf.gdshaderinc"
#include "head.gdshaderinc"
#include "amihan.gdshaderinc"

vec2 scene(vec3 p) {
	return amihan_scene(p);
}

vec3 base_color(int id) {
	return amihan_color(id);
}

float glow(int id) {
	// Eyes are flat colors, so light and shade never wash them out.
	if (id == EYE || id == IRIS || id == SHINE) {
		return 1.0;
	}
	return id == MOON ? 1.0 : id == SKIN ? -0.6 : id == SHAWL ? -0.55 : 0.0;
}

#include "render.gdshaderinc"

void fragment() {
	COLOR = draw(UV);
}
