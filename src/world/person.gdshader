shader_type spatial;
render_mode cull_disabled, specular_disabled;

// A flat pixel-art person whose normal map tells lamps and fires which side to light.

uniform sampler2D sheet : source_color, filter_nearest;
uniform sampler2D normals : filter_nearest;
// -1 when the sprite is mirrored.
uniform float side = 1.0;

// Bright side, half light and shadow, never a smooth gradient.
const float STEPS = 4.0;
const float LAMP = 4.0;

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
		float turned = max(dot(normalize(bent), LIGHT), 0.0);
		vec3 lamp = LAMP * ceil(turned * STEPS - 0.35) / STEPS * ATTENUATION * LIGHT_COLOR / PI;
		// Close to a fire the bright side is bright, but never white.
		DIFFUSE_LIGHT += lamp / (1.0 + max(lamp.r, max(lamp.g, lamp.b)));
	}
}
