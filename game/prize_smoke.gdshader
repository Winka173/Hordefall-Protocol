shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// One standing sheet of coloured smoke that widens, leans with the wind and
// tears towards the top. One draw for a column higher than any roof.
uniform sampler2D field : repeat_enable, filter_linear_mipmap;
uniform vec3 tint=vec3(.8,.3,.15);
uniform float lean=4.;
uniform float wide=5.;
uniform float tall=16.;
uniform float amount=1.;
uniform float light=1.;   // 1 by day, lower at night
uniform float seed=0.;
void vertex(){
	float h=1.-UV.y;
	float sway=sin(TIME*.7+h*3.+seed)*.5*h+sin(TIME*.37+h*5.+seed*2.)*.4*h;
	VERTEX=vec3((UV.x-.5)*mix(.8,wide,pow(h,.8))+lean*h*h+sway,h*tall,0.);
}
void fragment(){
	float h=1.-UV.y;
	float x=UV.x*2.-1.;
	vec2 flow=vec2(UV.x*.32*(1.+h)+seed,UV.y*.62+TIME*.075);
	float n=texture(field,flow).r*.62+texture(field,flow*vec2(2.1,2.3)+vec2(.3,TIME*.05)).g*.38;
	float body=1.-abs(x)*(.95+.5*n)+(n-.5)*1.1;
	float a=smoothstep(.12,.62,body)*(1.-smoothstep(.35,1.,h+(.5-n)*.5))*smoothstep(0.,.05,h);
	float shade=.62+.55*n-.16*x;
	ALBEDO=tint*shade*mix(1.,light,smoothstep(0.,.22,h));
	ALPHA=clamp(a*amount*.92,0.,1.);
}
