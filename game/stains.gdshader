shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled,skip_vertex_transform;
// Everything a fight leaves behind, one quad per mark and one draw for all.
// A mark is written once: the third column of its transform carries birth,
// life (0 stays) and how far it is pulled towards the camera, so a flat quad
// sits on a curved car. The rest runs on the clock.
uniform float clock=0.;
global uniform float sky_dark;
varying flat vec4 row;    // seed, kind, seconds to grow, strength
varying flat vec3 tint;
varying flat vec3 span;   // age, share of life, alpha
varying flat vec2 half_;  // metres
varying vec2 at;          // -1 to 1, up or forward is +y
float h(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float n(vec2 p){
	vec2 i=floor(p),f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(h(i),h(i+vec2(1.,0.)),f.x),mix(h(i+vec2(0.,1.)),h(i+vec2(1.,1.)),f.x),f.y);
}
float limb(vec2 p,vec2 a,vec2 b,float r){
	vec2 d=b-a;
	return length(p-a-d*clamp(dot(p-a,d)/dot(d,d),0.,1.))-r;
}
void vertex(){
	mat4 m=MODEL_MATRIX;
	float age=max(0.,clock-m[2].x);
	float life=m[2].y;
	at=VERTEX.xy*2.;
	vec3 p=m[3].xyz;
	float share=life>0.?age/life:0.;
	if(share<1.)p+=m[0].xyz*VERTEX.x+m[1].xyz*VERTEX.y;
	half_=vec2(length(m[0].xyz),length(m[1].xyz))*.5;
	row=INSTANCE_CUSTOM;
	tint=COLOR.rgb;
	span=vec3(age,share,COLOR.a);
	vec3 eye=(VIEW_MATRIX*vec4(p,1.)).xyz;
	eye.z+=m[2].z;
	VERTEX=eye;
}
void fragment(){
	int kind=int(row.y+.5);
	vec2 s=vec2(row.x*57.,row.x*23.);
	float age=span.x;
	float u=row.z>0.?clamp(age/row.z,0.,1.):1.;
	u=1.-(1.-u)*(1.-u);
	float d=length(at);
	float ang=atan(at.y,at.x);
	float grit=n(at*7.+s);
	float a=0.;
	vec3 c=vec3(0.);
	vec3 glow=vec3(0.);
	bool wet=false;
	if(kind==0){
		// A burst on a wall whose heavy drops find their way down.
		vec2 q=at-vec2(0.,.42);
		a=smoothstep(.05,.15,n(at*3.+s)*.75+n(at*8.+s)*.25-length(q*vec2(1.05,1.75))*.98);
		vec2 g=at*5.+s;
		a=max(a,step(.64,h(floor(g)))*smoothstep(.36,.27,length(fract(g)-.5))*step(length(q*vec2(1.,1.3)),.86));
		float id=floor((at.x+1.)*6.5);
		float lane=h(vec2(id,row.x*91.));
		float mid=(id+.5+(h(vec2(id,row.x*17.))-.5)*.5)/6.5-1.;
		float tip=.4-lane*1.32*u;
		float off=abs(at.x-mid-.014*sin(at.y*15.+lane*30.));
		float wide=.026+.024*lane;
		float on=step(.4,lane)*step(abs(at.x),.74);
		a=max(a,on*smoothstep(wide,wide*.5,off)*step(tip,at.y)*step(at.y,.5));
		a=max(a,on*smoothstep(1.,.6,length(vec2(off/(wide*1.7),(at.y-tip)/(wide*2.2*half_.x/half_.y)))));
		wet=true;
	}else if(kind==1){
		// A round: broken rim, dark middle, a few cracks.
		float rag=.36+.24*n(vec2(ang*2.,row.x*40.));
		float chip=smoothstep(rag+.07,rag-.03,d);
		float hole=smoothstep(.27,.17,d);
		float k=abs(fract(ang*.7958+row.x*9.+.12*n(at*4.+s))-.5);
		float crack=smoothstep(.05,.02,k*d*1.3)*smoothstep(1.,.45,d)*.75;
		a=max(chip,crack);
		c=mix(vec3(.05,.045,.04),tint,chip*(.7+.3*grit));
		c=mix(c,vec3(.012),hole);
	}else if(kind==2){
		// Burnt in. The middle glows until it has cooled.
		float rim=.7+(n(vec2(ang*1.6,row.x*30.))-.5)*.5+(grit-.5)*.3;
		a=smoothstep(rim,rim-.5,d)*.88;
		c=mix(vec3(.022,.019,.018),vec3(.075,.062,.055),grit);
		glow=tint*tint*smoothstep(.55,.0,d+(grit-.5)*.4)*exp(-age*.75)*1.7;
	}else if(kind==3){
		// Frost flower: six arms with feathers, grown from the middle.
		float turn=abs(mod(ang+row.x*6.283,1.0472)-.5236);
		float along=d*cos(turn),off=d*sin(turn);
		float reach=1.-.35*n(vec2(floor((ang+row.x*6.283)/1.0472)*3.1,row.x*70.));
		float grown=step(d,u*reach);
		float arm=smoothstep(.030,.008,off);
		float feather=smoothstep(.17,.03,abs(fract((along-off*1.15)*8.)-.5)-.0)*step(off,.36*(reach-along))*step(.12,along);
		float hoar=smoothstep(.42,.8,n(at*4.+s)*.6+n(at*15.+s)*.4+.25-d*.5)*smoothstep(1.,.5,d);
		a=max(max(arm,feather*.85)*grown,hoar*.5*u);
		c=tint*(.72+.4*max(arm,feather));
	}else if(kind==4){
		// Eaten through: ragged pit, a pale lip, bubbles while it is fresh.
		float rim=.62*u+(n(vec2(ang*1.9,row.x*50.))-.5)*.42+(grit-.5)*.2;
		a=smoothstep(rim+.1,rim+.02,d);
		float pit=smoothstep(rim-.02,rim-.2,d);
		c=mix(tint*(.55+.5*grit),vec3(.014,.016,.01),pit);
		vec2 g=at*6.+s;
		float beat=fract(age*.9+h(floor(g)));
		float bubble=step(.55,h(floor(g)+3.))*smoothstep(.09,.03,abs(length(fract(g)-.5)-.34*beat));
		glow=tint*bubble*a*(1.-smoothstep(3.,7.,age))*(1.-beat);
		vec2 holes=at*4.3+s*1.7;
		float small=step(.6,h(floor(holes)))*smoothstep(.3,.2,length(fract(holes)-.5))*step(d,.95);
		if(small>a){a=small;c=vec3(.014,.016,.01);}
	}else if(kind==5){
		// A current's way through the ground, burnt in forks.
		float w1=ang*.7958+(n(vec2(d*4.5,row.x*80.))-.5)*1.1+(n(vec2(d*13.,row.x*33.))-.5)*.35;
		float w2=ang*1.7508+(n(vec2(d*6.,row.x*21.))-.5)*1.5;
		float l1=abs(fract(w1)-.5)*d/.7958;
		float l2=abs(fract(w2)-.5)*d/1.7508;
		float line=smoothstep(.045,.012,l1)*step(d,.96-.4*h(vec2(floor(w1),row.x)));
		line=max(line,smoothstep(.028,.008,l2)*step(.3,d)*step(d,.85-.4*h(vec2(floor(w2),row.x+3.)))*.8);
		a=max(line,smoothstep(.2,.05,d))*.9;
		c=vec3(.035,.027,.03);
		glow=tint*line*(1.-smoothstep(.2,1.7,age))*(.5+.5*step(.5,h(vec2(floor(age*19.),row.x))));
	}else if(kind==6){
		// Where somebody burnt: the ground is black around the shape, ash inside.
		vec2 p=at*half_;
		p.x=abs(p.x);
		float body=length(p-vec2(0.,.78))-.13;
		body=min(body,limb(p,vec2(0.,.56),vec2(0.,.04),.19));
		body=min(body,limb(p,vec2(.17,.5),vec2(.40+.14*row.x,.86-.9*row.x),.065));
		body=min(body,limb(p,vec2(.09,0.),vec2(.2,-.82),.085));
		body+=(grit-.5)*.07;
		float out_=smoothstep(.44,.03,body+(n(at*4.+s)-.5)*.3);
		float inside=smoothstep(.02,-.04,body);
		a=mix(out_*.9,.5,inside);
		c=mix(vec3(.02,.017,.016),vec3(.20,.185,.17)*(.7+.6*grit),inside);
		glow=vec3(.9,.25,.04)*smoothstep(.05,.0,abs(body))*smoothstep(.55,.8,n(at*9.+s+age*.2))*(1.-smoothstep(2.,9.,age));
	}else if(kind==7){
		float sole=length((at-vec2(0.,.28))*vec2(1.65,1.35))-.62;
		float heel=length((at+vec2(0.,.56))*vec2(1.9,2.1))-.62;
		a=smoothstep(.08,-.12,min(sole,heel))*(.55+.45*step(.35,fract(at.y*3.4)))*smoothstep(.12,.5,grit+.1);
		wet=true;
	}else if(kind==8){
		// Dragged: streaks along the way. The pieces of one trail share their seed,
		// and row.z tells how far along a piece lies, so the streaks run through.
		float streak=n(vec2(at.x*8.+s.x,(at.y*half_.y+row.z)*1.7+s.y));
		a=smoothstep(.32,.6,streak)*smoothstep(1.,.65,abs(at.x))*smoothstep(1.,.88,abs(at.y));
		a*=mix(1.,.6-.4*at.y,row.w);
		wet=true;
	}else if(kind==9){
		// Broken pane.
		float k=ang*1.5915+row.x*9.;
		float l=abs(fract(k+(h(vec2(floor(k),row.x))-.5)*.5)-.5);
		float r=abs(fract(d*3.2+.35*h(vec2(floor(k+.5),row.x*5.)))-.5);
		float crack=max(smoothstep(.030,.010,l*d),smoothstep(.06,.02,r)*.8)*smoothstep(1.,.7,d);
		float rag=.42+.34*n(vec2(ang*2.6,row.x*60.));
		float gone=smoothstep(rag+.02,rag-.02,d);
		a=max(crack*.8,gone);
		c=mix(tint,vec3(.012,.016,.018),gone);
	}else{
		// A bare foot: ball, heel, toes.
		float foot=min(length((at-vec2(0.,.2))*vec2(1.5,1.5))-.55,length((at+vec2(0.,.5))*vec2(2.1,1.7))-.6);
		for(int i=0;i<4;i++)foot=min(foot,(length(at-vec2(-.5+.33*float(i),.8-.09*float(i*i)*.4))-.13)*1.6);
		a=smoothstep(.09,-.1,foot)*smoothstep(.1,.5,grit+.12);
		wet=true;
	}
	if(wet){
		// Dark and dull, darker still once it has dried. Bright red means danger.
		float dry=smoothstep(4.,40.,age);
		c=tint*tint*(.62+.45*grit)*mix(1.,.58,dry);
		c+=vec3(.05,.035,.03)*smoothstep(.66,.78,n(at*5.+s*1.7))*(1.-dry)*float(kind==0);
	}
	ALBEDO=c*mix(1.,.62,sky_dark)+glow;
	ALPHA=clamp(a*span.z*(1.-smoothstep(.68,1.,span.y)),0.,1.);
}
