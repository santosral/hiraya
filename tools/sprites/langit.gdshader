shader_type canvas_item;
render_mode unshaded;

#include "sdf.gdshaderinc"
#include "head.gdshaderinc"
#include "amihan.gdshaderinc"
#include "langit.gdshaderinc"

uniform bool has_rider = false;

vec2 scene(vec3 p) {
	vec2 d = langit_scene(p);
	if (has_rider) {
		// Seated behind the neck, with the legs hidden by the saddle.
		vec3 seat = p - vec3(-0.85, -0.02, 0.0);
		vec2 rider = amihan_scene(seat);
		d = join(d, vec2(max(rider.x, 0.42 - seat.y), rider.y));
		d = join(d, vec2(egg(p, vec3(-0.75, 0.56, 0.0), vec3(0.42, 0.12, 0.3)), float(WOOD)));
	}
	return d;
}

vec3 base_color(int id) {
	return id < 20 ? amihan_color(id) : langit_color(id);
}

float glow(int id) {
	// Eyes are flat colors, so light and shade never wash them out.
	if (id == EYE || id == IRIS || id == SHINE) {
		return 1.0;
	}
	return id == MOON || id == DRAGON_EYE || id == HEART ? 1.0 : (id == MOUTH && jaw > 0.3 ? 1.0 : id == SKIN ? -0.6 : id == PEARL || id == SHAWL || id == MEMBRANE ? -0.35 : 0.0);
}

#include "render.gdshaderinc"

void fragment() {
	COLOR = draw(UV);
}
