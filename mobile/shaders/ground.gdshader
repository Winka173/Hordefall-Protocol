// Stage floor. A small map painted by arena.gd says what lies where (r road, g grass, b dirt, a paving),
// a second one holds marks (r paint lines, g scorch or blood, b wet or acid glow). Painted tiles give the grain.
shader_type spatial;
render_mode specular_disabled;

uniform sampler2D splat : filter_linear, repeat_disable;
uniform sampler2D marks : filter_linear, repeat_disable;
uniform sampler2D t_road : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D t_grass : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D t_dirt : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D t_pave : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform vec4 area = vec4(-16.0, -100.0, 32.0, 120.0); // x, z, width, depth in metres
uniform vec3 paint_col : source_color = vec3(0.86, 0.8, 0.62);
uniform vec3 glow_col : source_color = vec3(0.6, 0.95, 0.2);
uniform vec3 grade : source_color = vec3(1.0);
uniform float tile = 0.16;

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

vec3 layer(sampler2D t, vec2 p) {
	// two scales fight the repeat
	vec3 a = texture(t, p).rgb;
	vec3 b = texture(t, p * 0.37 + vec2(0.31, 0.17)).rgb;
	return mix(a, b, 0.35);
}

void fragment() {
	vec2 uv = (wpos.xz - area.xy) / area.zw;
	float n1 = texture(noise, wpos.xz * 0.045).r;
	float n2 = texture(noise, wpos.xz * 0.21 + vec2(0.4)).r;
	vec2 wob = (vec2(n1, n2) - 0.5) * 0.012;
	vec4 s = texture(splat, uv + wob);
	vec4 m = texture(marks, uv);
	vec2 p = wpos.xz * tile;
	vec3 road = layer(t_road, p);
	vec3 grass = layer(t_grass, p * 1.3);
	vec3 dirt = layer(t_dirt, p * 1.1);
	vec3 pave = layer(t_pave, p * 1.6);
	// sharpen the borders with noise so edges look worn, not blurred
	float k = n2 * 0.5 - 0.25;
	float wr = smoothstep(0.42, 0.58, s.r + k);
	float wg = smoothstep(0.42, 0.58, s.g + k);
	float wp = smoothstep(0.42, 0.58, s.a + k);
	vec3 c = dirt;
	c = mix(c, grass, wg);
	c = mix(c, pave, wp);
	c = mix(c, road, wr);
	// big soft patches: sun-bleached and damp
	c *= 0.86 + 0.28 * n1;
	// painted lines, worn through
	float line = m.r * smoothstep(0.25, 0.6, n2 + 0.25);
	c = mix(c, paint_col, line * 0.8);
	// scorch and old blood
	c = mix(c, c * vec3(0.24, 0.2, 0.2), m.g * (0.65 + 0.35 * n2));
	c *= grade;
	ALBEDO = c;
	ROUGHNESS = mix(0.95, 0.35, m.b * 0.7);
	EMISSION = glow_col * m.b * (0.55 + 0.25 * sin(TIME * 2.0 + n1 * 20.0));
}
