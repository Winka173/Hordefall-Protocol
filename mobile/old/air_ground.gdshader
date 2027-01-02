shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform, fog_disabled;
#include "res://old/air_pools.gdshaderinc"
// Contact shadows, blood, tracks, soot, coals and drain covers in one draw.
// The middle column carries birth and life, zero life means it stays.
uniform sampler2D field : repeat_enable, filter_linear_mipmap;
uniform float clock;
uniform vec3 tone=vec3(1.);
varying flat vec4 spec; // kind, seed, age share, alpha
varying flat vec3 tint;
varying flat vec2 half_;
varying vec2 at;
varying vec2 world;
void vertex(){
	mat4 m=MODEL_MATRIX;
	vec2 c=VERTEX.xz*2.;
	at=c;
	vec3 p=m[3].xyz+m[0].xyz*VERTEX.x+m[2].xyz*VERTEX.z;
	float life=m[1].y;
	float age=clock-m[1].x;
	float t=life>0.?age/life:0.;
	half_=vec2(length(m[0].xyz),length(m[2].xyz))*.5;
	if(t>=1.)p=m[3].xyz;
	world=p.xz;
	spec=vec4(INSTANCE_CUSTOM.x,INSTANCE_CUSTOM.y,t,COLOR.a);
	tint=COLOR.rgb;
	vec3 eye=(VIEW_MATRIX*vec4(p,1.)).xyz;
	eye.z+=INSTANCE_CUSTOM.x<1.5?.05:.09;
	VERTEX=eye;
}
void fragment(){
	float kind=spec.x;
	float seed=spec.y;
	float a=0.;
	vec3 color=tint*tone;
	vec3 glow=vec3(0.);
	float n=texture(field,world*.21+seed).r;
	float n2=texture(field,world*.83-seed).g;
	if(kind<.5){
		// Soft skirt around a box. The body itself hides the middle.
		vec2 q=abs(at)*half_-half_+vec2(.52);
		float d=length(max(q,vec2(0.)))/.52;
		a=(1.-d);
		a=a*a*(3.-2.*a)*.62;
		color=vec3(.012,.012,.02);
	}else if(kind<1.5){
		float d=length(at);
		a=(1.-smoothstep(.1,1.,d));
		a*=.62;
		color=vec3(.012,.012,.02);
	}else if(kind<2.5){
		float phi=atan(at.y,at.x);
		float d=length(at);
		float spikes=pow(.5+.5*sin(phi*7.+seed*50.),4.)*.34+pow(.5+.5*sin(phi*11.-seed*90.),6.)*.26;
		float rim=.44+spikes+(n-.5)*.7;
		a=1.-smoothstep(rim-.14,rim,d);
		float drops=step(.68,n2)*smoothstep(.98,.6,d)*step(rim,d);
		a=max(a,drops*.8);
		float wet=1.-smoothstep(.0,.35,spec.z);
		color=mix(vec3(.075,.020,.014),tint*tint*1.5,wet*.8+.2)*tone*(.72+.5*n2);
		color+=vec3(.5,.42,.40)*tone*wet*smoothstep(.62,.74,n2)*a*.08;
	}else if(kind<3.5){
		// One boot: sole and heel, broken by the ground.
		vec2 q=at;
		float sole=length((q-vec2(0.,.28))*vec2(1.65,1.35))-.62;
		float heel=length((q+vec2(0.,.56))*vec2(1.9,2.1))-.62;
		a=1.-smoothstep(-.12,.08,min(sole,heel));
		a*=(.55+.45*step(.35,fract(q.y*3.4)))*smoothstep(.2,.55,n2+.2);
	}else if(kind<4.5){
		float phi=atan(at.y,at.x);
		float d=length(at);
		float rim=.62+.26*sin(phi*3.+seed*20.)*n+(n2-.5)*.7;
		a=1.-smoothstep(rim-.5,rim,d);
		a*=.75+.5*n;
	}else if(kind<5.5){
		float d=length(at);
		a=(1.-smoothstep(.35,.95,d+(n-.5)*.7));
		float hot=smoothstep(.52,.76,n2+.22*sin(clock*1.3+world.x*5.+seed*9.)*n)*a*(1.-spec.z);
		glow=mix(vec3(.85,.14,.02),vec3(1.,.62,.18),hot)*hot*1.1;
		color=vec3(.05,.04,.04);
		a*=.8;
	}else if(kind<6.5){
		// Drain cover with slots, seen under the steam.
		float d=length(at);
		float plate=1.-smoothstep(.86,.9,d);
		float slot=step(abs(fract(at.x*3.5)-.5),.16)*step(abs(at.y),.55)*step(d,.72);
		a=plate*.93;
		color=mix(vec3(.20,.19,.20),vec3(.03),max(slot,step(.76,d)*step(d,.80)))*tone*(.75+.5*n2);
	}else{
		// Skid and scuff strokes along the length.
		a=(1.-smoothstep(.5,1.,abs(at.x)))*(1.-smoothstep(.6,1.,abs(at.y)))*smoothstep(.35,.6,n2);
	}
	a*=spec.w*(1.-smoothstep(.72,1.,spec.z));
	a=clamp(a,0.,1.);
	if(kind>1.5)color+=tint*pooled(world)*.5;
	ALBEDO=color*a+glow*spec.w;
	ALPHA=a;
}
