shader_type spatial;
render_mode unshaded, cull_back, blend_mix, depth_draw_never;
uniform vec4 tint : source_color;
uniform bool dust;
void fragment() {
	float side = clamp(dot(NORMAL,VIEW),0.0,1.0);
	float soot = clamp(NORMAL.y*.32+side*.45+.28,0.,1.);
	if (dust) {
		ALBEDO = tint.rgb * (.45 + .94*soot);
		ALPHA = .35 + .48*side;
	} else {
		float fire = clamp(.31 + .65*side - .28*NORMAL.y,0.,1.);
		ALBEDO = mix(vec3(.72,.14,.021),tint.rgb,fire);
		ALBEDO = mix(ALBEDO,vec3(1.,.964,.69),.55*smoothstep(.67,1.,fire));
		ALPHA = .53+.46*side;
	}
}
