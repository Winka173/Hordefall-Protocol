// The ring under the hero: it lies on the road, over the blood and under everyone's feet. The notch shows where the gun points.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled;

uniform vec4 col : source_color = vec4(0.5, 0.9, 1.0, 1.0);
uniform float beat = 0.0;     // 1 right after a swap, falls to 0

varying vec2 p;

void vertex() {
	p = VERTEX.xz;
}

void fragment() {
	float d = length(p);
	float off = abs(d - 0.74 - beat * 0.16);
	float ring = smoothstep(0.07, 0.045, off);
	float dark = smoothstep(0.15, 0.08, off);
	float pool = 1.0 - smoothstep(0.1, 0.98, d);
	float notch = smoothstep(0.17, 0.13, abs(p.x) / max(0.02, 1.12 - p.y) * 0.6) * smoothstep(0.80, 0.84, p.y) * smoothstep(1.0, 0.96, p.y);
	float line = max(ring, notch);
	vec3 c = mix(col.rgb, vec3(1.0), line * 0.18);
	ALBEDO = mix(c, vec3(0.03, 0.04, 0.05), dark * (1.0 - line) * 0.7);
	ALPHA = max(line, max(dark * 0.45, pool * (0.5 + 0.35 * beat))) * col.a;
}
