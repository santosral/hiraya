// The body every human character shares, from the neck down. The head is in head.gdshaderinc.
// In rig space a character faces -x, the near side is at -z and the feet are at the origin.

uniform float walk = 0.0;
uniform float stride = 0.0;
// How far apart the feet are, for a fighting pose.
uniform float stance = 0.12;
uniform float lean = 0.0;
uniform float kneel = 0.0;
// 1 lies flat on the chest.
uniform float prone = 0.0;
uniform float breath = 0.0;
uniform float wind = 0.0;
uniform float gust = 0.12;
// Angles of the arms: 0 hangs down, a quarter turn points forward, a half turn points up.
uniform float near_arm = 0.25;
uniform float near_elbow = 0.35;
uniform float far_arm = 0.15;
uniform float far_elbow = 0.5;
// Angle of what the near hand holds, measured like the arms.
uniform float weapon_angle = 1.9;

struct Body {
	vec3 p;
	float ground;
	float bob;
	float sway;
	vec3 near_foot;
	vec3 far_foot;
	vec3 near_knee;
	vec3 far_knee;
	vec3 near_shoulder;
	vec3 far_shoulder;
	vec3 near_bend;
	vec3 far_bend;
	vec3 near_hand;
	vec3 far_hand;
	vec3 head;
};

vec3 to_rig(vec3 p, bool faces_right) {
	return vec3(faces_right ? -p.x : p.x, p.y, -p.z);
}

// The direction of an arm or a weapon at an angle.
vec3 aim(float angle) {
	return vec3(-sin(angle), -cos(angle), 0.0);
}

Body pose_body(vec3 p) {
	Body b;
	b.ground = -p.y;
	p = fall_forward(p, prone);
	p.y += kneel * 0.30;
	p.xy = turn(-lean * smoothstep(0.0, 1.0, p.y)) * p.xy;
	b.p = p;
	b.bob = breath * 0.018;
	b.sway = sin(wind * TAU) * 0.05;
	float swing = sin(walk * TAU) * stride;
	float lift = cos(walk * TAU) * stride;
	b.near_foot = vec3(-0.02 - swing * 0.28 + stance, 0.07 + max(lift, 0.0) * 0.14, -0.09);
	b.far_foot = vec3(-0.02 + swing * 0.28 - stance, 0.07 + max(-lift, 0.0) * 0.14, 0.09);
	// Kneeling drops the hips, so the feet move up in body space.
	b.near_foot += vec3(0.16, 0.30, 0.0) * kneel;
	b.far_foot += vec3(-0.10, 0.30, 0.0) * kneel;
	vec3 near_hip = vec3(0.0, 0.62, -0.075);
	vec3 far_hip = vec3(0.0, 0.62, 0.075);
	b.near_knee = (near_hip + b.near_foot) * 0.5 + vec3(-0.05 - max(lift, 0.0) * 0.12 - kneel * 0.10, 0.02, 0.0);
	b.far_knee = (far_hip + b.far_foot) * 0.5 + vec3(-0.05 - max(-lift, 0.0) * 0.12 - kneel * 0.12, -kneel * 0.05, 0.0);
	b.near_shoulder = vec3(0.0, 1.0 + b.bob, -0.155);
	b.far_shoulder = vec3(0.0, 1.0 + b.bob, 0.155);
	float near_angle = near_arm + swing * 0.5;
	float far_angle = far_arm - swing * 0.7;
	b.near_bend = b.near_shoulder + aim(near_angle) * 0.19 + vec3(0.0, 0.0, -0.05);
	b.near_hand = b.near_bend + aim(near_angle + near_elbow) * 0.19 + vec3(0.0, 0.0, -0.01);
	b.far_bend = b.far_shoulder + aim(far_angle) * 0.19 + vec3(0.0, 0.0, 0.05);
	b.far_hand = b.far_bend + aim(far_angle + far_elbow) * 0.19 + vec3(0.0, 0.0, 0.01);
	b.head = vec3(-0.03, 1.30 + head_bob(breath), 0.0);
	return b;
}

// Where the head and what the near hand holds are, for `head_*` and weapons.
vec3 head_space(Body b) {
	return look_aside(b.p - b.head, prone);
}

vec3 weapon_space(Body b) {
	return let_go(b.p, b.near_hand, vec3(-0.05, 0.62, -0.78), prone);
}

// Keeps what a kneeling or falling character wears from sinking into the ground.
float above_ground(Body b, float d) {
	return kneel + prone > 0.01 ? max(d, b.ground) : d;
}

float body_legs(Body b, float thigh, float ankle) {
	vec3 p = b.p;
	float d = tube(p, vec3(0.0, 0.62, -0.075), b.near_knee, thigh, mix(thigh, ankle, 0.55));
	d = min(d, tube(p, b.near_knee, b.near_foot, mix(thigh, ankle, 0.55), ankle));
	d = min(d, tube(p, vec3(0.0, 0.62, 0.075), b.far_knee, thigh, mix(thigh, ankle, 0.55)));
	return min(d, tube(p, b.far_knee, b.far_foot, mix(thigh, ankle, 0.55), ankle));
}

float body_feet(Body b, float size) {
	vec3 r = vec3(0.11, 0.055, 0.06) * size;
	vec3 toe = vec3(-0.05, -0.02, 0.0);
	return min(egg(b.p, b.near_foot + toe, r), egg(b.p, b.far_foot + toe, r));
}

float body_torso(Body b, float width) {
	float chest = tube(b.p, vec3(0.0, 0.70, 0.0), vec3(0.0, 0.98 + b.bob, 0.0), 0.115 * width, 0.140 * width);
	return smooth_min(chest, tube(b.p, b.near_shoulder, b.far_shoulder, 0.055 * width, 0.055 * width), 0.06);
}

float body_upper_arms(Body b, float thick) {
	return min(tube(b.p, b.near_shoulder, b.near_bend, thick, thick * 0.92),
			tube(b.p, b.far_shoulder, b.far_bend, thick, thick * 0.92));
}

float body_forearms(Body b, float thick) {
	return min(tube(b.p, b.near_bend, b.near_hand, thick, thick * 0.85),
			tube(b.p, b.far_bend, b.far_hand, thick, thick * 0.85));
}

float body_hands(Body b) {
	return min(ball(b.p, b.near_hand, 0.052), ball(b.p, b.far_hand, 0.052));
}

float body_neck(Body b) {
	return tube(b.p, vec3(0.0, 1.04, 0.0), b.head, 0.052, 0.052);
}
