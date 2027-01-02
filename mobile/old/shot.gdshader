shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
varying vec4 effect;
void vertex(){
	effect=INSTANCE_CUSTOM;
}
void fragment(){
	float t=effect.x;
	float kind=effect.y;
	float seed=effect.z;
	vec2 p=UV*2.-1.;
	float a=abs(p.y);
	float fire=0.;
	float aura=0.;
	if(kind<.5){
		// White-hot core and irregular side vents, aligned with the barrel.
		vec2 d=p+vec2(.43,0.);
		float r=length(d);
		float phi=atan(d.y,d.x+.00001);
		float star=pow(max(0.,cos(phi*5.+seed*6.28+t*1.95)),7.);
		float jet=max(0.,1.-abs(d.x-.24)*.88)*smoothstep(-.39,.07,d.x);
		float size=.215+.48*star+.23*jet;
		fire=(1.-smoothstep(.12,size,r))+.98*jet*(1.-smoothstep(.012,.25,a));
		aura=exp(-3.6*r*r)*.82;
	}else if(kind<1.5){
		float taper=.23+.73*UV.x;
		fire=(1.-smoothstep(.03,.23*taper,a))*(.18+.82*UV.x);
		aura=(1.-smoothstep(.01,taper,a))*.44;
	}else if(kind<2.5){
		float r=length(p);
		float shards=pow(.5+.5*sin(atan(p.y,p.x+.0001)*7.+seed*40.),8.);
		fire=1.-smoothstep(.06,.34+.48*shards,r);
		aura=.72*exp(-4.8*r*r);
	}else if(kind<3.5){
		float jag=sin(UV.x*49.+seed*17.)*.21+sin(UV.x*87.-t*4.)*.12+sin(UV.x*19.)*.32;
		float v=abs(p.y+jag*sin(UV.x*3.14159));
		fire=1.-smoothstep(.02,.118,v);
		aura=(1.-smoothstep(.02,.6,v))*.52;
	}else{
		float ring=abs(length(p)-.33-.54*t);
		fire=1.-smoothstep(0.,.067,ring);
		aura=.42*(1.-smoothstep(.0,.24,ring));
	}
	float fade=(1.-smoothstep(.12,1.,t))*(1.-smoothstep(.84,1.,max(abs(p.x),a)));
	ALBEDO=COLOR.rgb*(aura+fire)+vec3(1.,.92,.76)*pow(max(0.,fire),3.)*.71;
	ALPHA=effect.w*fade;
}