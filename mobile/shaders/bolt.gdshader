// Tracers and lightning: bright ribbons, colour in the vertices.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

void fragment() {
	float core = smoothstep(0.5, 0.0, abs(UV.y - 0.5));
	float tip = smoothstep(0.0, 0.25, UV.x) ;
	ALBEDO = mix(COLOR.rgb, vec3(1.0), core * core * 0.75) * core * tip * 2.0 * COLOR.a;
}
