shader_type canvas_item;
render_mode unshaded;

// A machina galleon of the Iron Armada. Bow toward +x, about 10 units long, waterline at y = 0.

#include "sdf.gdshaderinc"

const int IRON = 1;
const int PLATING = 2;
const int SAIL = 3;
const int CROSS = 4;
const int BRASS = 5;
const int EMBER = 6;
const int WOOD = 7;
const int DARK = 8;

uniform float burn = 0.0;
uniform float ruin = 0.0;

vec2 wear(vec2 d, float shape, int id) {
	return join(d, vec2(shape, float(id)));
}

// A curved sail with a red saltire, held by iron ribs.
vec2 sail(vec2 d, vec3 p, vec3 center, vec2 size) {
	vec3 q = p - center;
	q.x -= 0.35 - 0.30 * (q.z * q.z) / (size.x * size.x) - 0.15 * q.y * q.y / (size.y * size.y);
	float torn = ruin * (0.35 + 0.3 * sin(q.z * 5.0 + q.y * 3.0));
	float cloth = max(box(q, vec3(0.0), vec3(0.04, size.y, size.x), 0.02), torn - 0.25 - abs(q.y + 0.2) * 0.4);
	float arm = min(abs(q.y / size.y - q.z / size.x), abs(q.y / size.y + q.z / size.x));
	d = wear(d, cloth * 0.7, arm < 0.17 ? CROSS : SAIL);
	d = wear(d, tube(p, center + vec3(0.12, size.y, -size.x - 0.1), center + vec3(0.12, size.y, size.x + 0.1), 0.06, 0.06), IRON);
	return wear(d, tube(p, center + vec3(0.12, -size.y, -size.x - 0.1), center + vec3(0.12, -size.y, size.x + 0.1), 0.06, 0.06), IRON);
}

vec2 scene(vec3 p) {
	vec3 m = vec3(p.xy, abs(p.z));
	vec2 d = vec2(100.0, 0.0);

	// Iron hull: a deep curve that rises to a ram at the bow and a tall castle at the stern.
	float sheer = 0.030 * p.x * p.x + 0.10 * smoothstep(2.0, 4.6, p.x);
	float wide = 0.95 * smoothstep(4.9, 1.6, p.x) * smoothstep(-5.6, -3.2, p.x) + 0.10;
	float hull = max(m.z - wide * (0.72 + 0.30 * smoothstep(-0.6, 0.9, p.y)), max(p.y - 0.95 - sheer, -p.y - 0.55));
	hull = max(hull, max(p.x - 4.7 - p.y * 0.35, -p.x - 4.4));
	float seams = 0.014 * step(0.93, fract(p.x * 1.6 + floor(p.y * 3.0) * 0.5)) + 0.014 * step(0.90, fract(p.y * 3.0));
	bool belt = abs(p.y - 0.95 - sheer + 0.10) < 0.07;
	bool port = fract(p.x * 1.15) < 0.32 && abs(p.y - 0.42) < 0.10 && abs(p.x) < 3.4;
	d = wear(d, (hull + seams) * 0.7, belt ? BRASS : port ? EMBER : p.y > 0.62 + sheer * 0.6 ? PLATING : IRON);
	d = wear(d, tube(p, vec3(4.4, 0.55, 0.0), vec3(5.7, 0.30, 0.0), 0.34, 0.05), BRASS);
	d = wear(d, tube(p, vec3(4.2, 1.45, 0.0), vec3(5.9, 2.35, 0.0), 0.09, 0.04), IRON);

	// Stern castle with lit windows and a lantern.
	d = wear(d, box(p, vec3(-3.45, 1.75, 0.0), vec3(1.0, 0.62, 0.86), 0.08), PLATING);
	d = wear(d, box(p, vec3(-3.65, 2.55, 0.0), vec3(0.75, 0.32, 0.72), 0.08), PLATING);
	d = wear(d, box(p, vec3(-3.45, 2.32, 0.0), vec3(1.08, 0.05, 0.94), 0.03), BRASS);
	d = wear(d, box(p, vec3(-3.65, 2.90, 0.0), vec3(0.82, 0.05, 0.80), 0.03), BRASS);
	for (int i = 0; i < 3; i++) {
		d = wear(d, box(m, vec3(-4.0 + 0.55 * float(i), 1.80, 0.86), vec3(0.15, 0.22, 0.03), 0.02), EMBER);
	}
	d = wear(d, ball(p, vec3(-4.55, 3.15, 0.0), 0.17), EMBER);

	// Two funnels feed the ember engine.
	for (int i = 0; i < 2; i++) {
		vec3 foot = vec3(-1.75 + 0.75 * float(i), 0.9, 0.0);
		vec3 top = foot + vec3(-0.25, 1.75 - 0.25 * float(i), 0.0);
		d = wear(d, tube(p, foot, top, 0.27, 0.21), IRON);
		d = wear(d, tube(p, top - vec3(0.0, 0.12, 0.0), top, 0.27, 0.27), BRASS);
		d = wear(d, ball(p, top + vec3(0.0, 0.22, 0.0), 0.19 + 0.03 * sin(burn * TAU + float(i) * 2.0)), EMBER);
	}

	// Deck turrets with twin barrels, and a row of cannons.
	for (int i = 0; i < 2; i++) {
		vec3 base = vec3(0.35 + 2.75 * float(i), 1.18 + 0.25 * float(i), 0.0);
		d = wear(d, egg(p, base, vec3(0.44, 0.34, 0.46)), PLATING);
		d = wear(d, tube(m, base + vec3(0.2, 0.08, 0.15), base + vec3(1.05, 0.26, 0.15), 0.09, 0.075), IRON);
		d = wear(d, tube(m, base + vec3(0.98, 0.245, 0.15), base + vec3(1.08, 0.27, 0.15), 0.11, 0.11), BRASS);
	}
	for (int i = 0; i < 5; i++) {
		float x = -2.6 + 1.15 * float(i);
		d = wear(d, tube(m, vec3(x, 0.42, 0.7), vec3(x + 0.12, 0.46, 1.32), 0.11, 0.13), IRON);
	}

	// Two masts. A ruined ship loses the front one.
	float drop = ruin * 0.9;
	d = wear(d, tube(p, vec3(-0.45, 0.9, 0.0), vec3(-0.45, 5.0, 0.0), 0.10, 0.05), WOOD);
	d = sail(d, p, vec3(-0.45, 3.15, 0.0), vec2(1.35, 0.95));
	d = sail(d, p, vec3(-0.45, 4.55, 0.0), vec2(0.85, 0.32));
	vec3 f = p - vec3(1.95, 1.0, 0.0);
	f.xy = turn(drop) * f.xy;
	f += vec3(1.95, 1.0, 0.0);
	d = wear(d, tube(f, vec3(1.95, 0.9, 0.0), vec3(1.95, 4.3, 0.0), 0.09, 0.05), WOOD);
	d = sail(d, f, vec3(1.95, 2.95, 0.0), vec2(1.10, 0.80));

	// Holes blown into the hull.
	float hole = min(ball(p, vec3(0.9, 0.7, 1.0), ruin * 0.75), ball(p, vec3(-2.3, 1.3, 1.0), ruin * 0.65));
	if (ruin > 0.0 && -hole > d.x) {
		d = vec2(-hole, float(hole < -0.18 ? EMBER : DARK));
	}
	return vec2(max(d.x, -p.y - 0.25), d.y);
}

vec3 base_color(int id) {
	switch (id) {
		case IRON: return vec3(0.26, 0.27, 0.36);
		case PLATING: return vec3(0.44, 0.47, 0.58);
		case SAIL: return vec3(0.88, 0.82, 0.70);
		case CROSS: return vec3(0.74, 0.12, 0.14);
		case BRASS: return vec3(0.84, 0.60, 0.26);
		case EMBER: return vec3(1.0, 0.55, 0.18);
		case WOOD: return vec3(0.42, 0.26, 0.18);
		default: return vec3(0.12, 0.07, 0.09);
	}
}

float glow(int id) {
	return id == EMBER ? 1.0 : 0.0;
}

#include "render.gdshaderinc"

void fragment() {
	COLOR = draw(UV);
}
