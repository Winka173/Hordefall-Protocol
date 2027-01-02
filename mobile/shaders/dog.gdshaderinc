// The dog has no skeleton: its legs, tail, spine and head are turned here, each round its own joint.
// Measured on art/chars/ally_dog.glb (0.9 high, 1.0 long, nose to +Z, standing 17 degrees askew).
// gait: x = phase of the stride, y = 0 standing .. 1 at a run, z = 0 .. 1 bite, w = clock for breath and tail
instance uniform vec4 gait : instance_index(6) = vec4(0.0);

vec3 about_x(vec3 v, vec2 joint, float a, float w) {      // joint = (y, z); a positive turn carries the foot forward
	vec2 d = v.yz - joint;
	float s = sin(a * w);
	float c = cos(a * w);
	v.yz = joint + vec2(d.x * c + d.y * s, d.y * c - d.x * s);
	return v;
}

vec3 dog(vec3 v) {
	// straighten it first
	v = vec3(v.x * 0.954 + v.z * 0.299 + 0.022, v.y, v.z * 0.954 - v.x * 0.299);
	vec3 o = v;
	float p = gait.x;
	float run = gait.y;
	float right = step(0.0, o.x);
	// a gallop: the front pair lands almost together, half a stride after the hind pair
	float fa = p + right * 0.7;
	float ra = p + PI + right * 0.6;
	float front = smoothstep(0.08, 0.14, o.z) * smoothstep(0.36, 0.28, o.y);
	// low down the tail hangs free between the hocks; higher up only its back edge belongs to it
	float root = mix(-0.25, -0.35, smoothstep(0.24, 0.36, o.y));
	float tail = (1.0 - smoothstep(0.046, 0.058, abs(o.x))) * smoothstep(root, root - 0.04, o.z) * smoothstep(0.56, 0.44, o.y);
	float hind = smoothstep(-0.10, -0.22, o.z) * smoothstep(0.46, 0.30, o.y) * (1.0 - tail);
	// knees first, then the whole leg from the hip
	v = about_x(v, vec2(0.17, 0.20), -max(0.0, cos(fa)) * 1.5 * run, smoothstep(0.20, 0.13, o.y) * front);
	v = about_x(v, vec2(0.20, -0.35), -max(0.0, cos(ra)) * 1.1 * run, smoothstep(0.23, 0.15, o.y) * hind);
	v = about_x(v, vec2(0.36, 0.18), (sin(fa) * 0.85 + 0.1) * run, front);
	v = about_x(v, vec2(0.42, -0.26), (sin(ra) * 0.8 + 0.15) * run, hind);
	// the tail streams behind at a run and wags when it stands
	v = about_x(v, vec2(0.50, -0.38), -1.15 * run - 0.15, tail);
	v.x += tail * (0.50 - o.y) * sin(gait.w * mix(9.0, 14.0, run)) * mix(0.35, 0.12, run);
	// the back bends with the stride, the chest and the rump rise in turn
	float along = o.z / 0.5;
	v.y += run * (0.035 * sin(p * 2.0 + 0.6) + 0.06 * sin(p + 0.4) * along);
	v.z *= 1.0 + run * 0.06 * sin(p + 1.2);
	// neck and head: level at a run, a slow look round when it stands, thrust out in a bite
	float head = smoothstep(0.56, 0.70, o.y) * smoothstep(0.02, 0.20, o.z);
	v = about_x(v, vec2(0.58, 0.14), -0.40 * run - 0.45 * gait.z + 0.04 * sin(gait.w * 2.0), head);
	v.z += gait.z * (0.10 * head + 0.07);
	v.x += (1.0 - run) * head * 0.03 * sin(gait.w * 0.9);
	v.y += (1.0 - run) * 0.006 * sin(gait.w * 2.4) * smoothstep(0.3, 0.5, o.y);
	return v;
}
