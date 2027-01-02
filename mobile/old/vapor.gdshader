shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D field: repeat_enable, filter_linear_mipmap;
varying vec4 life;
varying vec3 tint;
void vertex(){
	life=INSTANCE_CUSTOM;
	tint=COLOR.rgb;
	float s=length(MODEL_MATRIX[0].xyz);
	mat4 m=MODELVIEW_MATRIX;
	m[0].xyz=vec3(s,0.,0.);
	m[1].xyz=vec3(0.,s*.82,0.);
	m[2].xyz=vec3(0.,0.,1.);
	MODELVIEW_MATRIX=m;
}
void fragment(){
	float t=life.x;
	vec2 p=UV*2.-1.;
	vec2 uv=UV*.17+vec2(life.y,life.y*13.7)+vec2(.02,.045)*t;
	float a=texture(field,uv).r;
	float b=texture(field,uv*2.3+a*.04).g;
	float n=.62*a+.38*b-.5;
	float d=.7-length(p)+1.25*n;
	float mask=1.-smoothstep(.72,.98,length(p));
	// The upper left catches the light, the underside stays in shade.
	float lit=clamp(.5-.3*p.y-.16*p.x+.9*n,0.,1.);
	ALBEDO=tint*mix(.52,1.12,lit);
	ALPHA=life.z*mask*smoothstep(-.04,.42,d)*smoothstep(0.,.14,t)*(1.-smoothstep(.45,1.,t));
}
