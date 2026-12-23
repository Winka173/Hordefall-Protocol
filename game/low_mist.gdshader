shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform bool night;
varying vec2 ground;
void vertex(){
	ground=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment(){
	vec2 uv=ground*vec2(.13,.31);
	vec2 drift=vec2(TIME*.042,-TIME*.014);
	float roll=texture(grain,(uv+drift)/256.).r;
	float curl=texture(grain,(uv*2.37+drift*1.73+roll*.88)/256.).r;
	float veil=smoothstep(.26,.94,roll*.64+curl*.36);
	float fringe=smoothstep(.10,.60,length((SCREEN_UV-.5)*vec2(1.18,1.)));
	ALBEDO=mix(night?vec3(.27,.36,.48):vec3(.43,.49,.49),vec3(.053,.075,.104),fringe*.82);
	ALPHA=(.038+.25*veil)*fringe+.055*veil;
}
