shader_type spatial;
render_mode cull_disabled, specular_disabled, depth_draw_never, shadows_disabled;
// Falling and churned water. UV.y runs with the current, COLOR.r is how much of
// it is white, COLOR.g how fast it goes.
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec4 kind;
void vertex(){kind=COLOR;}
void fragment(){
	float t=TIME*mix(.4,1.9,kind.g);
	float a=texture(grain,vec2(UV.x*.12+.13*kind.b,UV.y*.019-t*.022)).r;
	float b=texture(grain,vec2(UV.x*.05+.5,UV.y*.028-t*.034+.3)).r;
	float white=smoothstep(.70-.34*kind.r,.92-.30*kind.r,a*.62+b*.48);
	ALBEDO=mix(vec3(.20,.34,.36),vec3(.80,.87,.85),white);
	float side=smoothstep(0.,.10+.14*b,min(UV.x,1.-UV.x));
	ALPHA=side*(1.-smoothstep(.35,1.,UV.y)*kind.a)*smoothstep(0.,.02+.2*(1.-kind.r),UV.y)*((kind.r>.45?.42:.0)+.55*white);
}
