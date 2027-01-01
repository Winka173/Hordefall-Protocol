// Painted characters and props: two-tone light over the painted texture, warm rim, hit flash,
// element tint, frost and dissolve. One shader for heroes, infected and scenery.
shader_type spatial;
render_mode cull_back, specular_disabled;

uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 tint : source_color = vec3(1.0);
uniform vec3 rim_col : source_color = vec3(1.0, 0.9, 0.72);
uniform float rim_amt = 0.5;
uniform float band = 0.3;
uniform float lift = 1.0;
instance uniform vec4 flash : source_color, instance_index(0) = vec4(1.0, 1.0, 1.0, 0.0);
instance uniform vec4 status : source_color, instance_index(1) = vec4(0.0, 0.0, 0.0, 0.0);
instance uniform float frost : instance_index(2) = 0.0;
instance uniform float fade : instance_index(3) = 0.0;
instance uniform float ghost : instance_index(4) = 0.0;

varying vec3 wpos;

float hash(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 c = texture(tex, UV).rgb * tint * lift;
	float g = dot(c, vec3(0.3, 0.59, 0.11));
	c = mix(c, mix(vec3(g), vec3(0.55, 0.82, 1.0), 0.55) * 1.2, frost);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.6);
	vec3 e = rim_col * fres * rim_amt * (1.0 + frost);
	float pulse = 0.55 + 0.45 * sin(TIME * 14.0 + wpos.y * 11.0);
	e += status.rgb * status.a * (0.22 + 0.9 * fres) * pulse;
	c = mix(c, status.rgb, status.a * 0.22);
	ALBEDO = mix(c, flash.rgb, flash.a);
	EMISSION = mix(e, flash.rgb * 1.4, flash.a);
	ROUGHNESS = 1.0;
	if (fade > 0.001) {
		float n = hash(floor(wpos * 28.0));
		float edge = fade * 1.15 - n;
		if (edge > 0.0) discard;
		EMISSION += vec3(1.0, 0.45, 0.1) * smoothstep(-0.12, 0.0, edge) * 3.0;
	}
	if (ghost > 0.001) {
		ALBEDO = mix(ALBEDO, vec3(0.1, 0.5, 0.6), ghost * 0.7);
		EMISSION += vec3(0.2, 0.9, 1.0) * fres * ghost * 1.5;
	}
}

void light() {
	float ndl = dot(NORMAL, LIGHT);
	float lit = smoothstep(-band * 0.35, band, ndl);
	lit = lit * 0.85 + 0.15 * clamp(ndl * 0.5 + 0.5, 0.0, 1.0);
	DIFFUSE_LIGHT += lit * ATTENUATION * LIGHT_COLOR / PI;
}
