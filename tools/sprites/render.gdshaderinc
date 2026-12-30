// Ray marching and pixel-art shading. Include after defining:
//   vec2 scene(vec3 p), vec3 base_color(int id), float glow(int id)
// A glow above 0 draws a flat color. One below 0 softens the shading, for skin.

uniform vec2 target_size = vec2(96.0);
uniform vec2 view_center = vec2(0.0);
uniform float view_height = 2.0;
uniform float yaw = 0.0;
uniform float pitch = 0.12;
uniform vec3 light = vec3(-0.55, 0.75, 0.6);
uniform float hurt = 0.0;
// Lifts the dark tones, for things that light shines through.
uniform float softness = 0.0;

// Draws which way each surface faces, as seen by the camera, instead of its color.
uniform bool shows_normals = false;

const int TONES = 6;

vec3 to_model(vec3 v) {
	v.yz = turn(-pitch) * v.yz;
	v.xz = turn(yaw) * v.xz;
	return v;
}

vec3 surface_normal(vec3 p) {
	vec2 e = vec2(0.004, -0.004);
	return normalize(e.xyy * scene(p + e.xyy).x + e.yyx * scene(p + e.yyx).x
			+ e.yxy * scene(p + e.yxy).x + e.xxx * scene(p + e.xxx).x);
}

float shadow(vec3 p, vec3 dir) {
	float lit = 1.0;
	float t = 0.06;
	for (int i = 0; i < 24; i++) {
		float d = scene(p + dir * t).x;
		lit = min(lit, 9.0 * d / t);
		t += clamp(d, 0.03, 0.4);
		if (lit < 0.02) {
			break;
		}
	}
	return clamp(lit, 0.0, 1.0);
}

float occlusion(vec3 p, vec3 n) {
	float total = 0.0;
	float weight = 1.0;
	for (int i = 1; i <= 4; i++) {
		float h = 0.05 * float(i);
		total += (h - scene(p + n * h).x) * weight;
		weight *= 0.75;
	}
	return clamp(1.0 - 2.6 * total, 0.0, 1.0);
}

// Flat tones with a thin dithered strip where two of them meet.
float band(float value, vec2 pixel) {
	float level = clamp(value, 0.0, 0.999) * float(TONES);
	float whole = floor(level);
	float part = level - whole;
	float checker = mod(floor(pixel.x) + floor(pixel.y), 2.0);
	if (part > 0.86 && checker > 0.5) {
		whole += 1.0;
	}
	return min(whole, float(TONES - 1)) / float(TONES - 1);
}

// Dark tones turn toward violet and light tones toward warm yellow.
vec3 tone(vec3 base, float v) {
	vec3 dark = base * vec3(0.17, 0.12, 0.27) + vec3(0.02, 0.01, 0.05);
	// Dark materials keep dark highlights, or black hair would turn gray.
	float shine = mix(0.16, 0.42, smoothstep(0.15, 0.45, max(base.r, max(base.g, base.b))));
	vec3 bright = mix(base * 1.35, vec3(1.0, 0.95, 0.82), shine);
	return v < 0.55 ? mix(dark, base, v / 0.55) : mix(base, bright, (v - 0.55) / 0.45);
}

vec4 draw(vec2 uv) {
	vec2 q = (uv - 0.5) * vec2(target_size.x / target_size.y, -1.0) * view_height + view_center;
	vec3 origin = to_model(vec3(q, 12.0));
	vec3 dir = to_model(vec3(0.0, 0.0, -1.0));
	float t = 0.0;
	vec2 hit = vec2(1.0, 0.0);
	for (int i = 0; i < 160; i++) {
		hit = scene(origin + dir * t);
		if (hit.x < 0.002 || t > 24.0) {
			break;
		}
		t += hit.x * 0.8;
	}
	if (hit.x > 0.012) {
		return vec4(0.0);
	}
	vec3 p = origin + dir * t;
	vec3 n = surface_normal(p);
	if (shows_normals) {
		vec3 seen = n;
		seen.xz = turn(-yaw) * seen.xz;
		seen.yz = turn(pitch) * seen.yz;
		return vec4(seen * 0.5 + 0.5, 1.0);
	}
	vec3 l = normalize(to_model(light));
	int id = int(hit.y + 0.5);
	vec3 base = mix(base_color(id), vec3(1.0, 0.35, 0.3), hurt * 0.55);
	if (glow(id) > 0.0) {
		return vec4(min(base * glow(id), vec3(1.0)), 1.0);
	}
	float diffuse = dot(n, l) * 0.5 + 0.5;
	float lit = diffuse * diffuse * mix(0.35, 1.0, shadow(p + n * 0.02, l));
	float facing = 1.0 - abs(dot(n, dir));
	float rim = pow(facing, 3.0) * max(n.y, 0.0) * 0.35;
	float value = (0.12 + 0.95 * lit) * mix(0.45, 1.0, occlusion(p, n)) + rim;
	// More contrast: small sprites need deep shadows and clear highlights to read.
	value = clamp((value - 0.42) * 1.35 + 0.45, 0.0, 1.0);
	value = mix(value, 0.62 + 0.3 * value, max(softness, -glow(id)));
	return vec4(tone(base, band(value, uv * target_size)), 1.0);
}
