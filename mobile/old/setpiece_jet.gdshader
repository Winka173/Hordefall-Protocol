shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
// A column that streams along UV.y: a whirl of fire, steam, exhaust, water.
uniform sampler2D field: repeat_enable, filter_linear_mipmap;
uniform vec3 core=vec3(1.,.9,.6);
uniform vec3 skin=vec3(1.,.4,.06);
uniform vec3 rim=vec3(.35,.05,.02);
uniform float speed=1.;
uniform float spin=0.;
uniform float twist=0.;
uniform float cut=.4;    // higher is more torn
uniform float bend=0.;   // metres it falls off at its end
uniform float sway=0.;
uniform float front=1.;
uniform float fade=1.;
uniform float day=1.;
void vertex(){
	VERTEX.x+=bend*UV.y*UV.y+sway*UV.y*sin(TIME*3.1+UV.y*4.);
	VERTEX.z+=sway*UV.y*cos(TIME*2.3+UV.y*3.);
}
void fragment(){
	float a=texture(field,vec2(UV.x*2.+UV.y*twist-TIME*spin,UV.y*.8-TIME*speed)).r;
	float b=texture(field,vec2(UV.x*4.+UV.y*twist*2.-TIME*spin*1.7,UV.y*2.1-TIME*speed*1.6)).g;
	float n=a*.62+b*.5;
	float face=abs(dot(normalize(NORMAL),normalize(VIEW)));
	float thick=n+.26*(1.-UV.y)-.2*(1.-face);
	float body=smoothstep(cut,cut+.16,thick)*smoothstep(.02,.4,face);
	body*=smoothstep(1.,.62,UV.y+.25*n)*smoothstep(front,front-.14,UV.y);
	float hot=smoothstep(cut+.04,cut+.42,thick);
	ALBEDO=mix(rim,mix(skin,core,smoothstep(.45,.95,hot)),smoothstep(0.,.45,hot))*day;
	ALPHA=clamp(body*fade,0.,1.);
}
