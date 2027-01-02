// Growth on the infected helicopter: vertex colours, two-tone light like the other bodies, wet sheen, a slow beat.
// Alpha of the colour: 1 skin, below 1 a sac that glows from inside.
shader_type spatial;
render_mode cull_back, specular_disabled;

uniform float beat = 0.05;
uniform float band = 0.34;
instance uniform vec4 flash : source_color, instance_index(0) = vec4(1.0, 1.0, 1.0, 0.0);
instance uniform vec4 status : source_color, instance_index(1) = vec4(0.0, 0.0, 0.0, 0.0);
instance uniform float frost : instance_index(2) = 0.0;

varying vec3 at;

void vertex() {
	at = VERTEX;
	VERTEX += NORMAL * beat * (0.5 + 0.5 * sin(TIME * 3.4 - VERTEX.z * 1.1)) * (1.0 + 1.6 * (1.0 - COLOR.a));
}

void fragment() {
	// veins: dark threads where two slow waves meet
	float w = sin(at.x * 7.0 + 2.2 * sin(at.z * 3.1 + at.y * 2.0)) * sin(at.z * 5.3 + 1.7 * sin(at.y * 6.1 + at.x * 2.7));
	float vein = smoothstep(0.10, 0.0, abs(w));
	vec3 paint = pow(COLOR.rgb, vec3(2.2));
	vec3 c = paint * (1.0 - 0.42 * vein * COLOR.a);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.4);
	float g = dot(c, vec3(0.3, 0.59, 0.11));
	c = mix(c, mix(vec3(g), vec3(0.55, 0.82, 1.0), 0.55) * 1.2, frost);
	vec3 e = vec3(1.0, 0.72, 0.6) * fres * 0.22;
	e += paint * (1.0 - COLOR.a) * (0.9 + 0.5 * sin(TIME * 4.0 + at.z * 2.0)) * (1.0 - frost);
	e += status.rgb * status.a * (0.2 + 0.8 * fres);
	ALBEDO = mix(c, flash.rgb, flash.a);
	EMISSION = mix(e, flash.rgb * 1.3, flash.a);
	ROUGHNESS = 1.0;
}

void light() {
	float ndl = dot(NORMAL, LIGHT);
	float lit = smoothstep(-band * 0.35, band, ndl) * 0.85 + 0.15 * clamp(ndl * 0.5 + 0.5, 0.0, 1.0);
	DIFFUSE_LIGHT += lit * ATTENUATION * LIGHT_COLOR / PI;
}
