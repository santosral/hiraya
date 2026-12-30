// Signed distance shapes. A scene value is vec2(distance, material id).

vec2 join(vec2 a, vec2 b) {
	return a.x < b.x ? a : b;
}

vec2 blend(vec2 a, vec2 b, float k) {
	float h = clamp(0.5 + 0.5 * (b.x - a.x) / k, 0.0, 1.0);
	return vec2(mix(b.x, a.x, h) - k * h * (1.0 - h), a.x < b.x ? a.y : b.y);
}

float smooth_min(float a, float b, float k) {
	float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0);
	return mix(b, a, h) - k * h * (1.0 - h);
}

mat2 turn(float a) {
	return mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a)));
}

// Turns a standing figure onto its chest, in the middle of the picture. Faces -x.
vec3 fall_forward(vec3 p, float prone) {
	p -= vec3(0.66, 0.15, 0.0) * prone;
	p.xy = turn(-prone * 1.5) * p.xy;
	return p;
}

// Turns the head of someone who lies on the chest, so that a cheek rests on the ground.
vec3 look_aside(vec3 h, float prone) {
	h.xz = turn(-prone * 1.15) * h.xz;
	return h;
}

// The space of something held in a hand. When its owner falls, it ends up flat on the
// ground at `rest`, beside the body.
vec3 let_go(vec3 p, vec3 hand, vec3 rest, float prone) {
	vec3 q = p - mix(hand, rest, prone);
	q.xz = turn(prone * TAU * 0.25) * q.xz;
	return q + hand;
}

float ball(vec3 p, vec3 center, float r) {
	return length(p - center) - r;
}

float egg(vec3 p, vec3 center, vec3 r) {
	vec3 q = p - center;
	float k0 = length(q / r);
	float k1 = length(q / (r * r));
	return k0 * (k0 - 1.0) / max(k1, 0.0001);
}

// A tube from a to b whose radius goes from ra to rb.
float tube(vec3 p, vec3 a, vec3 b, float ra, float rb) {
	vec3 pa = p - a;
	vec3 ba = b - a;
	float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
	return length(pa - ba * h) - mix(ra, rb, h);
}

float box(vec3 p, vec3 center, vec3 half_size, float r) {
	vec3 q = abs(p - center) - half_size + r;
	return length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0) - r;
}

// A ring around the z axis.
float ring(vec3 p, vec3 center, float radius, float thickness) {
	vec3 q = p - center;
	return length(vec2(length(q.xy) - radius, q.z)) - thickness;
}

// A thin plate between three points.
float plate(vec3 p, vec3 a, vec3 b, vec3 c, float thickness) {
	vec3 ba = b - a, pa = p - a, cb = c - b, pb = p - b, ac = a - c, pc = p - c;
	vec3 n = cross(ba, ac);
	float inside = sign(dot(cross(ba, n), pa)) + sign(dot(cross(cb, n), pb)) + sign(dot(cross(ac, n), pc));
	float d;
	if (inside < 2.0) {
		vec3 e1 = ba * clamp(dot(ba, pa) / dot(ba, ba), 0.0, 1.0) - pa;
		vec3 e2 = cb * clamp(dot(cb, pb) / dot(cb, cb), 0.0, 1.0) - pb;
		vec3 e3 = ac * clamp(dot(ac, pc) / dot(ac, ac), 0.0, 1.0) - pc;
		d = min(min(dot(e1, e1), dot(e2, e2)), dot(e3, e3));
	} else {
		d = dot(n, pa) * dot(n, pa) / dot(n, n);
	}
	return sqrt(d) - thickness;
}
