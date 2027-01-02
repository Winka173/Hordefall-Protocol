shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform, fog_disabled;
#include "res://old/air_pools.gdshaderinc"
// Everything that floats, in one draw. A puff is written once when it is born:
// columns hold velocity / birth, life, size / end size, drag, lift / origin.
// Kinds from 10 up never die, they wrap around the view with the wind.
uniform sampler2D field : repeat_enable, filter_linear_mipmap;
uniform float clock;
uniform vec3 wind;
uniform vec3 drift;
global uniform float sky_dark;
uniform vec3 focus;
uniform vec3 look;     // centre of the wrapped box
uniform vec3 tone=vec3(1.);
uniform float murk=1.; // scales ambient kinds
uniform ivec2 spare=ivec2(-1);
varying flat vec4 kindof; // kind, seed, heat, alpha
varying flat vec3 tint;
varying flat vec2 aged;
varying vec2 at;
varying vec2 screen;
const vec3 BOX=vec3(31.,5.4,29.);
void vertex(){
	mat4 m=MODEL_MATRIX;
	float kind=INSTANCE_CUSTOM.x;
	float seed=INSTANCE_CUSTOM.y;
	float alpha=COLOR.a;
	vec2 c=VERTEX.xy*2.;
	at=c;
	vec3 p;
	float size=0.;
	float t=0.;
	float age=0.;
	float spin=0.;
	vec2 squash=vec2(1.);
	if(kind<9.5){
		age=clock-m[1].x;
		t=age/max(.01,m[1].y);
		if(t>=0. && t<1.){
			float drag=max(.05,m[2].y);
			float run=(1.-exp(-drag*age))/drag;
			p=m[3].xyz+m[0].xyz*run+wind*INSTANCE_CUSTOM.w*(age-run)+vec3(0.,m[2].z*age*age*.5,0.);
			p.y=max(p.y,.05);
			size=mix(m[1].z,m[2].x,1.-pow(1.-t,2.2));
			spin=seed*6.28+(seed-.5)*1.1*age;
			if(kind>3.5 && kind<4.5){spin=seed*6.28+age*(3.+4.*seed);squash.y=.25+.75*abs(sin(age*5.+seed*9.));p.xz+=vec2(sin(age*2.+seed*20.),cos(age*1.7+seed*9.))*.3;}
			if(kind>2.5 && kind<3.5)p+=vec3(sin(age*4.+seed*30.),sin(age*3.+seed*11.)*.4,cos(age*3.4+seed*17.))*.22*min(1.,age);
			// A startled crow beats away from the noise.
			if(kind>5.5 && kind<6.5){spin=atan(m[0].x,-m[0].z*.65);squash.x=1.;}
		}
	}else{
		float fall=m[1].y;
		vec3 base=m[0].xyz*BOX;
		base+=drift*m[2].y;
		base.y-=clock*fall;
		base+=vec3(sin(clock*.7+seed*40.),sin(clock*.9+seed*70.)*.35,cos(clock*.6+seed*90.))*m[1].z;
		vec3 low=look-BOX*.5;
		p=low+mod(base-low,BOX);
		p.y=mod(base.y,BOX.y)+.1;
		size=m[1].x;
		// Fade where the box wraps instead of popping.
		vec2 rim=abs(p.xz-look.xz)/(BOX.xz*.5);
		alpha*=(1.-smoothstep(.86,1.,max(rim.x,rim.y)))*smoothstep(.0,.5,p.y)*(1.-smoothstep(BOX.y*.8,BOX.y,p.y));
		alpha*=murk;
		spin=seed*6.28+clock*m[2].x;
		if(kind>13.5 && kind<14.5){alpha*=smoothstep(.25,.55,sky_dark)*smoothstep(.2,.8,sin(clock*(.9+seed)+seed*50.));p.y=.4+p.y*.35;}
		if(kind>10.5 && kind<12.5)squash.y=.22+.78*abs(sin(clock*(2.+seed*3.)+seed*30.));
		// Flies circle their own spot: the base column is then a place.
		if(kind>14.5){
			vec3 q=vec3(sin(clock*(5.+seed*3.)+seed*60.),sin(clock*(3.7+seed*2.)+seed*25.)*.5,cos(clock*(4.3+seed*4.)+seed*33.));
			p=m[0].xyz+q*(.25+.5*seed);
			alpha=COLOR.a;
		}
	}
	if(INSTANCE_ID>=spare.x && INSTANCE_ID<spare.y)size=0.;
	tint=COLOR.rgb;
	kindof=vec4(kind,seed,INSTANCE_CUSTOM.z,alpha);
	aged=vec2(t,age);
	c*=squash;
	c=vec2(c.x*cos(spin)-c.y*sin(spin),c.x*sin(spin)+c.y*cos(spin));
	vec3 eye=(VIEW_MATRIX*vec4(p,1.)).xyz;
	screen=eye.xy+c*size*.5-(VIEW_MATRIX*vec4(focus,1.)).xy;
	eye.xy+=c*size*.5;
	// Lifting along the view keeps the picture and hides the cut against walls.
	eye.z+=kind<2.5?size*.42:.12;
	VERTEX=eye;
	if(kind<2.5 || kind>8.5)tint*=tone;
	if(kind<2.5)tint+=COLOR.rgb*pooled(p.xz)*.42;
	else if(kind>8.5 && kind<13.5)tint+=COLOR.rgb*pooled(p.xz)*.6;
}
void fragment(){
	float kind=kindof.x;
	float seed=kindof.y;
	float t=aged.x;
	float a=0.;
	vec3 color=tint;
	float r=length(at);
	float add=0.;
	if(kind<2.5){
		vec2 uv=at*.11+vec2(seed*13.7,seed*5.3);
		float n=texture(field,uv+vec2(0.,aged.y*.006)).r;
		float n2=texture(field,uv*2.3-vec2(aged.y*.011,seed)).g;
		float body=n*.62+n2*.38;
		float shape=1.-r+(body-.5)*(kind<.5?1.5:1.25);
		a=smoothstep(.05,kind<.5?.85:.62,shape)*smoothstep(1.,.72,r);
		// Birth is quick, the end thins from the holes outward.
		a*=smoothstep(0.,.14,aged.y)*(1.-smoothstep(.45,1.,t+(.5-body)*.35));
		float light=.62+.46*(body-.35)+.26*dot(at,vec2(-.5,.72));
		color*=light;
		if(kind>.5 && kind<1.5)color+=vec3(.9,.30,.05)*kindof.z*(1.-smoothstep(.0,.28,t))*smoothstep(.4,.9,body+.2);
		// Smoke stays off the hero. Dust keeps clear of the body but not of the feet.
		// Steam with heat is the breath of a gun: thin, and born an arm's length away.
		if(kind<.5)a*=.10+.90*smoothstep(.34,1.05,length(vec2(screen.x,screen.y>0.?screen.y*.75:screen.y*1.5)));
		else if(kind>1.5 && kindof.z>.5)a*=.12+.88*smoothstep(.32,.8,length(screen));
		else a*=.06+.94*smoothstep(.75,2.,length(screen*vec2(1.,.8)));
	}else if(kind<3.5){
		a=pow(max(0.,1.-r),1.6)*(1.-t*t);
		color*=1.4-.8*t;
		add=1.;
	}else if(kind<4.5){
		a=step(max(abs(at.x),abs(at.y)*1.35),.8-.25*seed)*(1.-smoothstep(.8,1.,t));
		color*=.7+.3*sin(aged.y*5.+seed*9.);
	}else if(kind<5.5){
		a=1.-smoothstep(.45,1.,r);
		a*=1.-smoothstep(.6,1.,t);
	}else if(kind<6.5){
		// Crow from above. Still birds have folded wings and peck.
		float up=smoothstep(.02,.1,t);
		float flap=sin(aged.y*19.+seed*30.);
		vec2 q=at;
		float torso=length(q*vec2(3.6,1.7))-.62;
		float head=length((q-vec2(0.,.5))*vec2(4.6,4.2))-.7;
		float beak=max(abs(q.x)*3.2+(q.y-.62)*1.6-.3,.55-q.y);
		float tail=max(abs(q.x)*2.4-.22+(q.y+.45)*.4,max(q.y+.3,-q.y-.86));
		float span=mix(.42,.96*(.62+.38*abs(flap)),up);
		float wing=max(abs(q.x)-span,abs(q.y-.12+abs(q.x)*(.24+.3*flap*up))-.26*(1.-abs(q.x)*.7));
		float d=min(min(torso,head),min(min(beak,tail),wing));
		a=1.-smoothstep(-.03,.06,d);
		a*=1.-smoothstep(.8,1.,t);
		color*=.8+.5*smoothstep(.0,.5,q.y+.3*q.x);
	}else if(kind<11.5){
		// 10 dust speck, 11 leaf
		if(kind<10.5)a=pow(max(0.,1.-r),1.4);
		else{
			a=1.-smoothstep(.5,.62,abs(at.x)*1.7+at.y*at.y*.7);
			color*=.75+.4*step(0.,at.x)-.3*step(abs(at.x),.06);
		}
	}else if(kind<12.5){
		a=step(max(abs(at.x),abs(at.y)*1.4),.78);
		color*=.86-.2*step(.55,fract(at.y*3.1))*step(abs(at.x),.6);
	}else if(kind<13.5){
		a=1.-smoothstep(.2,.95,r+.3*sin(atan(at.y,at.x)*3.+seed*20.));
	}else if(kind<14.5){
		a=pow(max(0.,1.-r),2.2)+smoothstep(.22,.1,r);
		add=1.;
	}else{
		// A fly: dark body, two pale wings that blur.
		float trunk=1.-smoothstep(.30,.42,length(at*vec2(1.7,1.)));
		float wing=(1.-smoothstep(.36,.5,length((vec2(abs(at.x),at.y)-vec2(.46,.12))*vec2(1.,1.5))))*(.45+.3*sin(clock*37.+seed*60.));
		color=mix(vec3(.62,.66,.7)*tone,tint,step(wing,trunk));
		a=max(trunk,wing);
	}
	a=clamp(a*kindof.w,0.,1.);
	if(a<.004)discard;
	ALBEDO=color*a;
	ALPHA=a*(1.-add);
}
