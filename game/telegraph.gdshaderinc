// One body for every combat mark. No rings: a blow is a star of cracks, a rush
// is a torn strip, lasting harm is a ragged spill. The drawn edge is the edge
// of the hit test. Motion follows "left", so a paused or restored attack shows
// the same picture.
uniform vec2 turn=vec2(1.,0.); // planned maps lie turned, see area.gd
uniform sampler2D scars : filter_nearest, repeat_disable, hint_default_black;
uniform float cell=.1875;
uniform sampler2D relief : filter_linear, repeat_disable, hint_default_black; // hills and pits, see terrain.gd
uniform float raised=0.;
uniform int shape;       // LEAVE, LANE, STAY, BOOST, SPAWN, TRACE, FAN, SWEEP
uniform vec2 origin;
uniform vec2 axis=vec2(1.,0.);
uniform float radius=1.;
uniform float span;      // strip or trace length behind the origin, or signed arc of a sweep
uniform float left=1.;   // seconds until it lands
uniform float ran=-99.;  // how far a body, a shot or a beam has come
uniform float live;      // 1 while the ground itself is hurting
uniform vec3 tint : source_color;
uniform int glyph;
uniform int owner;
uniform vec2 rim_at[64]; // outline, one point per direction
uniform int cracks;
uniform vec4 crack[14];  // heading, length, seed or head start
varying vec2 ground;

float raw(ivec2 c){
	float v=round(texelFetch(scars,clamp(c,ivec2(0),textureSize(scars,0)-1),0).r*255.);
	return (v<192.?-v:256.-v)*.004;
}
void vertex(){
	vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	vec2 at=vec2(w.x*turn.x+w.z*turn.y,w.z*turn.x-w.x*turn.y)/cell+.5*vec2(textureSize(scars,0)-1);
	ivec2 c=ivec2(floor(at));
	vec2 f=fract(at);
	if(textureSize(scars,0).x>200 && all(greaterThan(at,vec2(1.))) && all(lessThan(at,vec2(textureSize(scars,0)-2))))
		w.y+=mix(mix(raw(c),raw(c+ivec2(1,0)),f.x),mix(raw(c+ivec2(0,1)),raw(c+ivec2(1,1)),f.x),f.y);
	if(raised>0.)w.y+=textureLod(relief,(at+.5)/vec2(textureSize(relief,0)),0.).r;
	ground=w.xz-origin;
	VERTEX=(VIEW_MATRIX*vec4(w,1.)).xyz;
	// The camera is orthographic. Lifting along the view keeps the drawing in
	// place and clears floorboards, kerbs and crater rims.
	VERTEX.z+=.24;
}
float band(float d,float lo,float hi,float px){
	return smoothstep(lo-px,lo+px,d)*(1.-smoothstep(hi-px,hi+px,d));
}
float seg(vec2 p,vec2 a,vec2 b){
	vec2 d=b-a;
	return length(p-a-d*clamp(dot(p-a,d)/dot(d,d),0.,1.));
}
float saw(float x){
	return abs(fract(x)-.5)*2.;
}
// Sideways wander of a crack, in straight pieces.
float wander(float x,float seed){
	return (saw(x*1.13+seed)-.5)*.26+(saw(x*2.71+seed*3.7)-.5)*.13;
}
// Half width of a rush. telegraph.gd torn() must match.
float torn(float x,float side){
	return .91*(.76+.24*saw(x*.83+(side<0.?.37:0.)));
}
// A small sign tells burning ground from toxic ground without its colour.
float sign_at(vec2 p){
	p.y/=.8;
	float d=9.;
	if(glyph==3){ // toxin: three claw cuts
		for(int i=0;i<3;i++){
			float x=float(i)*.24-.24;
			d=min(d,seg(p,vec2(x+.1,-.3),vec2(x-.1,.3)));
		}
	}else if(glyph==4||glyph==5){ // fire: open tongue
		d=min(seg(p,vec2(-.2,.27),vec2(0.,-.4)),min(seg(p,vec2(.2,.27),vec2(0.,-.4)),seg(p,vec2(-.2,.27),vec2(.2,.27))));
	}
	return d;
}
void fragment(){
	vec2 p=ground;
	vec2 q=vec2(dot(p,axis),dot(p,vec2(-axis.y,axis.x)));
	float px=length(fwidth(p))*.62;
	float r=length(p);
	float now=(1.-smoothstep(.16,.30,left))*step(0.,left);   // last instant
	float clock=clamp(1.-left/1.5,0.,1.);    // same growth, same time left
	vec3 ink=vec3(.035,.02,.025);
	vec3 col=tint;
	float a=0.;
	float dark=0.;
	if(shape<=2||shape==7){
		float at=(atan(p.y,p.x)/6.2831853+1.)*64.;
		int i=int(floor(at))%64;
		float edge=mix(length(rim_at[i]),length(rim_at[(i+1)%64]),fract(at));
		float d=9.;
		for(int k=-4;k<=4;k++)d=min(d,seg(p,rim_at[(i+k+64)%64],rim_at[(i+k+65)%64]));
		if(r<edge)d=-d;
		float rest=1.;
		float hot=0.;     // glowing lines
		float split=0.;   // dark lips around them
		float spread=1.-smoothstep(-px,px,r-edge*clock);
		if(shape==1){
			float half_width=torn(q.x,q.y);
			float strip=max((abs(q.y)-half_width)*.93,max(q.x,-q.x-span-.7+.35*abs(q.y)));
			d=min(d,strip);
			// The strip behind the body is already safe.
			rest=smoothstep(ran-1.05,ran-.75,q.x);
			float front=smoothstep(0.,1.,clock)*(span+radius)-span;
			spread=1.-smoothstep(front-px,front+px,q.x+.4*abs(q.y));
			// Broken arrowheads run the way the body will run.
			float f=fract((q.x+abs(q.y)*.75+left*3.1)/1.15);
			float gap=saw(q.x*1.9+q.y*2.3);
			hot=band(f,.0,.30,px)*(1.-smoothstep(.46,.52,abs(q.y)))*smoothstep(.12,.18,gap)*step(q.x,radius*.5);
			split=band(f,-.06,.36,px)*(1.-smoothstep(.52,.58,abs(q.y)))*step(q.x,radius*.5);
		}else if(shape==2){
			// Curdled veins that creep: this ground stays dangerous.
			vec2 s=p*1.9+vec2(sin(p.y*2.3+live*left*.9),cos(p.x*2.1-live*left*.7))*.75;
			float vein=min(abs(sin(s.x+.6*sin(s.y*1.7))),abs(sin(s.y*1.1+.7*sin(s.x*1.3+2.))));
			hot=(1.-smoothstep(.10,.30,vein))*(.46+.12*live);
		}else if(shape==7){
			// Chips run the way the beam will swing. The bright side is where it starts.
			float swing=atan(q.y,q.x)*sign(span)+abs(span)*.5;
			float fine=px*2.2/max(r,.7);
			rest=smoothstep(ran-.14,ran-.03,swing);
			spread=1.-smoothstep(-.02,.02,swing-abs(span)*clock);
			float f=fract(swing*2.2+saw(r*.52)*.42+left*1.4);
			float far=smoothstep(1.1,1.5,r)*smoothstep(.16,.24,saw(r*.52+.25));
			hot=band(f,.0,.24,fine)*far;
			split=band(f,-.05,.30,fine)*far;
			float lead=abs(swing-max(ran,0.))*r;
			hot=max(hot,1.-smoothstep(.09,.15,lead));
			split=max(split,1.-smoothstep(.17,.24,lead));
		}
		if(shape!=2){
			for(int k=0;k<cracks;k++){
				vec4 c=crack[k];
				float along=dot(p,c.xy);
				if(along<0.||along>c.z)continue;
				float across=dot(p,vec2(-c.y,c.x));
				float run=along/c.z;
				float off=across-wander(along,c.w)*smoothstep(0.,.5,along);
				float twig=max(0.,along-c.z*(.36+.2*fract(c.w*5.1)))*(fract(c.w*3.3)<.5?-.62:.62);
				float near=abs(off);
				if(run<.86)near=min(near,abs(off-twig)+max(0.,run-.74)*1.4);
				float wide=(.024+.085*(1.-run)*(.45+.55*clock))*clamp(radius*.42,.62,1.);
				float grown=.18+.82*clock;
				float shown=1.-smoothstep(grown-.03,grown+.03,run);
				hot=max(hot,(1.-smoothstep(wide-px,wide+px,near))*mix(.20,1.,shown));
				split=max(split,(1.-smoothstep(wide+.05-px,wide+.05+px,near))*mix(.75,1.,shown));
			}
		}
		float inside=1.-smoothstep(-px,px,d);
		float fill=max(.15+.20*spread,hot);
		// A strip that goes on burning after the rush repeats the sign of fire (glyph 5).
		float mark=shape==2?sign_at(p):(shape==1&&glyph==5?sign_at(p-axis*(floor(q.x/1.7)+.5)*1.7):9.);
		fill=max(fill,.95*(1.-smoothstep(.05-px,.05+px,mark)));
		split=max(split,1.-smoothstep(.10,.10+2.*px,mark));
		float w=max(.062,1.9*px);
		// The torn edge varies in weight, so it reads as broken ground.
		w*=.75+.65*saw(q.x*2.3+q.y*3.1);
		float rim=band(d,-w,0.,px);
		float lip=max(band(d,-w-.06,-w,px),band(d,0.,.08,px));
		if(owner==1){
			// The second Alpha always tears a double edge.
			rim=max(rim,band(d,-.29,-.20,px));
			lip=max(lip,band(d,-.35,-.14,px));
		}
		a=max(inside*fill,rim);
		dark=max(split*inside*(1.-hot)*.72,lip*(1.-rim)*.8);
		dark=max(dark,inside*.22);
		col=shape==2?mix(tint,vec3(1.,.028,.076),rim):tint;
		col=mix(col,vec3(1.,.95,.82),max(now*(.45-.4*rim),max(rim*.06,hot*clock*.4*float(shape!=2))));
		a=max(a,now*inside*.66);
#ifdef GHOST
		// A quiet copy of the edge shows through walls, cars, flames and bodies.
		a=band(d,-w,0.,px)*.42;
		dark=0.;
#endif
		a*=mix(.12,1.,rest);
		dark*=rest;
	}else if(shape==3){
		// Strengthens the horde. Pale splinters drawn in from both sides, no area.
		vec2 s=vec2(abs(p.x),p.y);
		for(int k=0;k<4;k++){
			vec2 way=normalize(vec2(1.,(float(k)-1.5)*.52));
			float slip=.55*fract(left*.9+float(k)*.31);
			float along=dot(s,way)-.75-slip-.12*float(k%2);
			float across=dot(s,vec2(-way.y,way.x))-wander(along,float(k))*.5;
			float len=.74;
			float wide=.085*clamp(along/len,0.,1.);
			float on=step(0.,along)*step(along,len);
			float fade=.35+.65*(1.-slip/.55);
			a=max(a,on*(1.-smoothstep(wide-px,wide+px,abs(across)))*fade*.9);
			dark=max(dark,on*(1.-smoothstep(wide+.05-px,wide+.05+px,abs(across)))*.6*fade);
		}
		dark*=1.-a;
	}else if(shape==4){
		// Something breaks through here: a toothed split that opens.
		float e=radius*1.25;
		float open=mix(.44,.12,clamp(left/1.4,0.,1.))*e;
		vec2 s=vec2(p.x*.94+p.y*.34,p.y*.94-p.x*.34);
		float body=1.-abs(s.x)/e;
		float lipped=open*body+(saw(s.x*2.6+(s.y<0.?.25:0.))-.35)*.24*smoothstep(0.,.35,body);
		float d=abs(s.y)-max(0.,lipped);
		float on=step(0.,body);
		a=band(d,0.,.085,px)*on*.95;
		dark=max((1.-smoothstep(-px,px,d))*.82,band(d,.085,.15,px)*.6)*on*(1.-a);
	}else if(shape==6){
		// Tracks of slow shots. Chips run ahead of each one, the track closes behind it.
		float d=9.;
		float rest=0.;
		float chip=0.;
		float lip=0.;
		for(int k=0;k<cracks;k++){
			vec4 c=crack[k];
			if(c.z<.6)continue;
			float along=dot(p,c.xy);
			float across=dot(p,vec2(-c.y,c.x));
			float e=max(abs(across)-.42*(.78+.22*saw(along*1.3)),max(.5-along,along-c.z));
			// A later shot has a paler track until the first one has gone.
			float open=smoothstep(ran-c.w-.45,ran-c.w-.05,along-.5)*(c.w>.01&&ran<c.w*.6?.62:1.);
			if(e<0.)rest=max(rest,open);
			else if(e<.1)rest=max(rest,open*step(d,9.));
			if(e<d)d=e;
			float f=fract((along+abs(across)*.9+left*3.)/1.05);
			float on=step(e,0.)*open;
			chip=max(chip,band(f,.0,.27,px)*(1.-smoothstep(.22,.27,abs(across)))*on);
			lip=max(lip,band(f,-.06,.34,px)*(1.-smoothstep(.27,.33,abs(across)))*on);
		}
		float inside=1.-smoothstep(-px,px,d);
		float w=max(.05,1.7*px);
		if(owner==1)w*=1.5;
		float rim=band(d,-w,0.,px);
		a=max(max(inside*(.16+.14*clock),chip),rim)*rest;
		a=max(a,now*inside*.6*rest);
		dark=max(max(band(d,-w-.05,-w,px),band(d,0.,.07,px))*.8,max(lip*(1.-chip)*.7,inside*.24))*rest;
		col=mix(tint,vec3(1.,.95,.82),max(now*.8,chip*.5*clock));
#ifdef GHOST
		a=rim*.42*rest;
		dark=0.;
#endif
	}else{
		// Leads from an Alpha to its mark. A jagged line for the first, bars for the second.
		float along=q.x+span;
		float d;
		if(owner==1){
			float f=fract((along+left*1.6)/.62)*.62-.22;
			d=max(abs(f)-.15,abs(q.y)-.055);
		}else d=abs(q.y-(saw((along+left*1.2)*1.25)-.5)*.24)*.86-.04;
		if(glyph==9)d=min(d,max(abs(fract((along+abs(q.y)*.9+left*2.4)/1.3)*1.3-.12)-.07,abs(q.y)-.3));
		float fade=smoothstep(.0,.5,along)*(1.-smoothstep(-.1,.0,q.x));
		a=.92*(1.-smoothstep(-px,px,d))*fade;
		dark=.6*(1.-smoothstep(.05-px,.05+px,d))*fade*(1.-a);
	}
#ifdef GHOST
	if(shape>2&&shape<6)discard;
#endif
	float total=a+dark*(1.-a);
	ALBEDO=mix(ink,col,a/max(total,.001));
	ALPHA=total;
}
