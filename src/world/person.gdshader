shader_type spatial;
render_mode cull_disabled, specular_disabled;

// A flat pixel-art person whose normal map tells lamps and fires which side to light.

uniform sampler2D sheet : source_color, filter_nearest;
uniform sampler2D normals : filter_nearest;
// -1 when the sprite is mirrored.
uniform float side = 1.0;

// Bright side, half light and shadow, never a smooth gradient.
const float STEPS = 4.0;
const float LAMP = 7.0;
const float GLOW = 0.2;
// Beyond this, with the sun included, a lamp adds only a part of its light.
const float BRIGHTEST = 1.5;
// Never brighter than this, or skin and cloth turn white.
const float LIMIT = 1.8;

varying vec3 facing;
varying vec3 bent;

void vertex() {
	// Sprites store their tint as it looks on screen.
	COLOR.rgb = mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92, lessThan(COLOR.rgb, vec3(0.04045)));
	facing = normalize((MODELVIEW_MATRIX * vec4(0.0, 0.0, 1.0, 0.0)).xyz);
}

void fragment() {
	vec4 pixel = texture(sheet, UV) * COLOR;
	ALBEDO = pixel.rgb;
	ALPHA = pixel.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ROUGHNESS = 1.0;
	NORMAL = normalize(facing);
	vec3 bump = texture(normals, UV).xyz * 2.0 - 1.0;
	vec3 right = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(1.0, 0.0, 0.0, 0.0)).xyz);
	vec3 up = cross(NORMAL, right);
	bent = right * bump.x * side + up * bump.y + NORMAL * bump.z;
}

void light() {
	if (LIGHT_IS_DIRECTIONAL) {
		DIFFUSE_LIGHT += max(dot(NORMAL, LIGHT), 0.0) * ATTENUATION * LIGHT_COLOR / PI;
	} else {
		// A lamp counts by its side, not by how far in front of the person it stands.
		vec3 flat_way = LIGHT - NORMAL * dot(LIGHT, NORMAL) * 0.75;
		float turned = max(dot(normalize(bent), normalize(flat_way)), 0.0);
		vec3 lamp = LAMP * ceil(turned * STEPS - 0.9) / STEPS * sqrt(ATTENUATION) * LIGHT_COLOR / PI;
		lamp /= 1.0 + max(lamp.r, max(lamp.g, lamp.b));
		// Several lamps together must not wash out the colors, but a flash beside a fire still shows.
		float lit = max(DIFFUSE_LIGHT.r, max(DIFFUSE_LIGHT.g, DIFFUSE_LIGHT.b));
		float more = max(lamp.r, max(lamp.g, max(lamp.b, 0.001)));
		float share = max(min(more, BRIGHTEST - lit), more * 0.3);
		lamp *= clamp(min(share, LIMIT - lit) / more, 0.0, 1.0);
		DIFFUSE_LIGHT += lamp;
		// Dark hair and blue cloth would swallow the color of a fire. Pale and blue lamps and
		// the outline, which is darker than any cloth, stay as they are.
		vec3 fire = (lamp - min(lamp.g, lamp.b)) * step(lamp.g, lamp.r * 0.6);
		SPECULAR_LIGHT += fire * GLOW * step(0.0145, dot(ALBEDO, vec3(0.3333)));
	}
}
