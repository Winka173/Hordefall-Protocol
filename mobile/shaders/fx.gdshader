// Every spark, flame, puff and ring of a fight, drawn from one quad.
// custom: x age 0..1, y kind, z seed, w how additive (1 light, 0 smoke)
shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
varying vec4 cu;

void vertex() {
	cu = INSTANCE_CUSTOM;
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float age = cu.x;
	int kind = int(cu.y + 0.5);
	float seed = cu.z;
	float a = 0.0;
	vec3 col = COLOR.rgb;
	float n = texture(noise, UV * 0.55 + vec2(seed, seed * 1.7)).r;
	if (kind == 0) { // soft glow
		a = pow(max(0.0, 1.0 - r), 2.2) * (1.0 - age);
	} else if (kind == 1) { // ring that thins as it grows
		float w = mix(0.22, 0.03, age);
		a = smoothstep(w, 0.0, abs(r - (1.0 - w))) * (1.0 - age * age);
	} else if (kind == 2) { // streak: bright core along x
		float core = smoothstep(0.5, 0.0, abs(p.y)) * smoothstep(1.0, 0.2, abs(p.x));
		a = core * (1.0 - age);
		col = mix(col, vec3(1.0), core * 0.6);
	} else if (kind == 3) { // smoke: eaten by noise as it ages
		float body = smoothstep(1.0, 0.15, r + (n - 0.5) * 1.1);
		a = body * smoothstep(1.0, 0.25, age) * smoothstep(0.0, 0.12, age);
		col *= 0.55 + 0.6 * n;
	} else if (kind == 4) { // flame: hot core, torn edge, cools with age
		float body = smoothstep(1.0, 0.0, r * 1.15 + (n - 0.45) * 1.25 + age * 0.55);
		a = body;
		col = mix(col * vec3(1.0, 0.35, 0.12), mix(col, vec3(1.0, 0.95, 0.7), 0.6), smoothstep(0.25, 0.9, body) * (1.0 - age));
	} else if (kind == 5) { // shard: a sharp diamond
		float d = abs(p.x) * 2.6 + abs(p.y);
		a = smoothstep(1.0, 0.82, d) * (1.0 - smoothstep(0.7, 1.0, age));
		col = mix(col, vec3(1.0), smoothstep(0.55, 0.0, d) * 0.8);
	} else if (kind == 6) { // blob: thick drop with a bright rim
		float body = smoothstep(0.95, 0.8, r + (n - 0.5) * 0.25);
		a = body * (1.0 - smoothstep(0.75, 1.0, age));
		col = mix(col * 0.55, col * 1.35, smoothstep(0.35, 0.9, r));
	} else if (kind == 7) { // star flash
		float s = max(smoothstep(0.16, 0.0, abs(p.x)) * (1.0 - abs(p.y)), smoothstep(0.16, 0.0, abs(p.y)) * (1.0 - abs(p.x)));
		a = (s + pow(max(0.0, 1.0 - r), 3.0)) * (1.0 - age);
		col = mix(col, vec3(1.0), 0.5);
	} else if (kind == 8) { // crackle: thin jagged arcs
		float ang = atan(p.y, p.x);
		float j = texture(noise, vec2(ang * 0.8 + seed * 9.0, r * 0.9 - TIME * 3.0)).r;
		a = smoothstep(0.1, 0.0, abs(j - 0.5 - (r - 0.5) * 0.25)) * smoothstep(1.0, 0.55, r) * (1.0 - age);
		col = mix(col, vec3(1.0), 0.55);
	} else if (kind == 9) { // disc on the ground: warning zones, pools
		float edge = smoothstep(1.0, 0.93, r);
		float rim = smoothstep(0.12, 0.0, abs(r - 0.93));
		a = edge * (0.28 + 0.2 * n) + rim * 0.9;
		a *= smoothstep(0.0, 0.08, age) * (1.0 - smoothstep(0.85, 1.0, age));
	} else if (kind == 11) { // splat that stays on the ground: a torn pool with drops thrown around it
		float ang = atan(p.y, p.x) / 6.28318;
		float lobes = texture(noise, vec2(ang + seed * 7.0, seed * 3.0)).r;
		float body = smoothstep(0.0, 0.07, 0.24 + lobes * 0.66 - r + (n - 0.5) * 0.2);
		float drops = smoothstep(0.6, 0.68, texture(noise, UV * 2.6 + vec2(seed * 5.0, seed)).r) * smoothstep(1.0, 0.7, r);
		a = max(body, drops * 0.85) * (1.0 - age);
		col *= 0.55 + 0.55 * n;
	} else { // 10: filled disc that fills from the centre (telegraph), seed = fill 0..1
		float edge = smoothstep(1.0, 0.95, r);
		float rim = smoothstep(0.1, 0.0, abs(r - 0.95));
		float fill = step(r, seed);
		a = edge * (0.16 + 0.34 * fill) + rim;
	}
	float alpha = clamp(a * COLOR.a, 0.0, 1.0);
	ALBEDO = col * alpha * mix(1.0, 1.9, cu.w);
	ALPHA = alpha * (1.0 - cu.w);
}
