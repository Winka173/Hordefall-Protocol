shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled;
// Custom data: seed, style (0 pool, 1 spray, 2 smear), growth.
varying vec4 row;
float h(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float n(vec2 p){
	vec2 i=floor(p),f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(h(i),h(i+vec2(1.,0.)),f.x),mix(h(i+vec2(0.,1.)),h(i+vec2(1.,1.)),f.x),f.y);
}
global uniform float sky_dark;
void vertex(){row=INSTANCE_CUSTOM;}
void fragment(){
	vec2 p=UV*2.-1.;
	vec2 s=vec2(row.x*57.,row.x*23.);
	float a=0.,wet=0.;
	if(row.y<.5){
		// Uneven lobes and a few loose drops. The rim is torn, never round.
		float rag=n(p*2.1+s)*.55+n(p*5.3+s)*.29+n(p*13.+s)*.1;
		float d=length(p*vec2(1.,1.15));
		a=smoothstep(.02,.09,rag*1.08-d*.86);
		vec2 q=p*6.+s;
		a=max(a,step(.87,h(floor(q)))*smoothstep(.42,.3,length(fract(q)-.5))*step(d,.95)*.9);
		wet=smoothstep(.72,.8,n(p*3.4+s*1.7+.4))*.035;
	}else if(row.y<1.5){
		vec2 q=p*5.+s;
		float core=smoothstep(.06,.16,n(p*3.2+s)*.75+n(p*8.+s)*.25-length(p)*.98);
		float drops=step(.62,h(floor(q)))*smoothstep(.36,.27,length(fract(q)-.5)*(1.+.8*length(p)))*step(length(p),.93);
		// Runs that lengthen for a moment after the hit.
		float lane=h(vec2(floor(p.x*9.),row.x*9.));
		float run=step(.66,lane)*step(abs(fract(p.x*9.)-.5),.17)*step(-.05,p.y)*step(p.y,.1+lane*.85*row.z);
		a=max(max(core,drops),run*step(abs(p.x),.6));
	}else{
		float edge=.5+.28*n(vec2(p.x*2.,p.y*3.)+s);
		float streak=n(vec2(p.x*15.+s.x,p.y*1.6));
		a=smoothstep(.34,.6,streak)*smoothstep(edge+.1,edge-.1,abs(p.x))*smoothstep(-1.,-.55,p.y);
	}
	// Dark and dull: bright red is kept for danger.
	ALBEDO=(COLOR.rgb*COLOR.rgb*(.62+.45*n(p*4.+s))+wet)*mix(1.,.62,sky_dark);
	ALPHA=a*.93;
}
