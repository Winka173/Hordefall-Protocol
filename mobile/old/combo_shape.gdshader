shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, depth_draw_never;
// Every element has a shape of its own that still reads without colour, on
// light ground and at night: solid body, dark edge, a little light around it.
// 1 streak, 2 star, 3 lightning, 5 crystal, 6 drop, 7 flame, 8 strand.
varying vec4 effect;
varying float aspect;
void vertex(){
	effect=INSTANCE_CUSTOM;
	aspect=length(MODEL_MATRIX[0].xyz)/max(.001,length(MODEL_MATRIX[1].xyz));
}
float h(float x){return fract(sin(x*91.7)*4375.5);}
void fragment(){
	float t=effect.x;
	float seed=effect.z;
	float x=UV.x;
	vec2 p=UV*2.-1.;
	float a=abs(p.y);
	vec3 tint=COLOR.rgb;
	vec3 body=tint;
	float cover=0.;
	vec3 glow=vec3(0.);
	float fade=1.-smoothstep(.5,1.,t);
	if(effect.y<1.5){
		float w=.16+.6*x;
		float core=1.-smoothstep(.12*w,.5*w,a);
		cover=(1.-smoothstep(.45*w,.85*w,a))*smoothstep(0.,.5,x)*(1.-smoothstep(.93,1.,x));
		body=mix(tint,mix(tint,vec3(1.),.68),core);
		glow=tint*(1.-smoothstep(0.,1.,a))*.3*x*(1.-smoothstep(.85,1.,x));
	}else if(effect.y<2.5){
		// Uneven rays, never a disc.
		float r=length(p);
		float turn=(atan(p.y,p.x+.0001)/6.28318+.5)*9.;
		float ray=1.-abs(fract(turn+seed)*2.-1.);
		float far=.2+.75*h(floor(turn+seed)+floor(seed*50.))*ray*ray;
		cover=(1.-smoothstep(far*.55,far,r))*.95;
		body=mix(tint,vec3(1.),1.-smoothstep(.05,.45,r));
		glow=tint*exp(-5.*r*r)*.5*(1.-smoothstep(.75,1.,r));
	}else if(effect.y<3.5){
		// Straight pieces with sharp corners, a new path every few frames.
		float beat=floor(t*5.)+floor(seed*97.);
		float cell=x*max(2.,aspect*1.5);
		float bend=mix(h(floor(cell)+beat*7.),h(floor(cell)+1.+beat*7.),fract(cell))*2.-1.;
		float ends=smoothstep(0.,.12,x)*(1.-smoothstep(.88,1.,x));
		float v=abs(p.y-bend*.55*ends);
		cover=max(1.-smoothstep(.15,.2,v),.45*(1.-smoothstep(.2,.36,v)));
		body=mix(tint*vec3(.55,.5,.95),tint,1.-smoothstep(.17,.24,v));
		body=mix(body,vec3(1.),1.-smoothstep(.045,.12,v));
		glow=tint*(1.-smoothstep(.1,.75,v))*.45*(1.-smoothstep(.8,1.,a));
	}else if(effect.y<5.5){
		// A long crystal: two facets, a bright ridge, a cold dark edge.
		float w=x<.3?x/.3:(1.-x)/.7;
		cover=1.-smoothstep(w-.1,w,a);
		body=p.y>0.?mix(tint,vec3(1.),.72):tint*vec3(.55,.76,.92);
		body=mix(body,vec3(1.),1.-smoothstep(.03,.1,abs(p.y-.12*w)));
		body=mix(body,tint*vec3(.2,.37,.5),smoothstep(w*.72,w*.95,a)*.75);
		fade=1.-smoothstep(.8,1.,t);
	}else if(effect.y<6.5){
		// A drop: thin tail, fat head, dark rim, one wet spark.
		float head=length(vec2((x-.68)/.32,p.y/.86));
		float tail=x<.68?a/max(.01,.86*pow(x/.68,1.7)):9.;
		float d=min(head,tail);
		cover=1.-smoothstep(.86,1.,d);
		body=mix(tint,tint*vec3(.32,.3,.12),smoothstep(.55,.88,d));
		body=mix(body,vec3(.98,1.,.82),1.-smoothstep(.1,.24,length(vec2((x-.74)*2.6,p.y+.3))));
		fade=1.-smoothstep(.75,1.,t);
	}else if(effect.y<7.5){
		// A flame that leans and splits at the tip.
		float sway=sin(x*5.+seed*40.-t*11.)*.34*x*x;
		float w=pow(1.-x,.72)*smoothstep(-.12,.2,x)*.8*(1.-.55*t);
		float notch=.24*sin(x*17.+seed*70.-t*16.)*x;
		float d=abs(p.y-sway)+notch*sign(p.y-sway);
		cover=1.-smoothstep(w*.8,w,d);
		float heat=clamp(1.02-d/max(w,.01)*.95-x*.8,0.,1.);
		body=mix(tint*tint*vec3(.62,.45,.5),tint,smoothstep(0.,.3,heat));
		body=mix(body,mix(tint,vec3(1.,1.,.45),.62),smoothstep(.3,.62,heat));
		body=mix(body,vec3(1.,.97,.78),smoothstep(.62,.95,heat));
		glow=tint*(1.-smoothstep(0.,1.,length(p*vec2(.9,1.))))*.16;
		fade=1.-smoothstep(.6,1.,t);
	}else{
		// A wet strand, thick at both ends.
		float w=.3+.6*pow(abs(p.x),3.);
		cover=1.-smoothstep(w*.85,w,a);
		body=mix(tint,tint*vec3(.32,.3,.12),smoothstep(w*.35,w*.8,a));
		body=mix(body,vec3(.98,1.,.82),(1.-smoothstep(.03,.12,abs(p.y+.12)))*.8);
	}
	cover*=fade*min(1.,effect.w);
	ALBEDO=body*cover+glow*fade*effect.w;
	ALPHA=cover;
}
