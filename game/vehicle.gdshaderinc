// Vehicle colours. Vertex alpha below one marks a surface painted in the
// vehicle's own coat or second colour, with the shade in the red channel.
uniform vec3 coat=vec3(.5);
uniform vec3 trim=vec3(.8);
// dust, rust, mud, soot
uniform vec4 wear=vec4(0.);
uniform float blotch=0.;
varying vec3 hull;
varying vec3 facing;

vec3 base_coat(vec4 c){
	if(c.a>.9){return c.rgb;}
	return (c.a>.38?coat:trim)*c.r*2.;
}

float cell(vec3 p){
	p=fract(p*vec3(.1031,.1173,.0973));
	p+=dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}

float flake(vec3 p){
	vec3 i=floor(p);
	vec3 f=fract(p);
	f=f*f*(3.-2.*f);
	vec2 e=vec2(0.,1.);
	return mix(mix(mix(cell(i),cell(i+e.yxx),f.x),mix(cell(i+e.xyx),cell(i+e.yyx),f.x),f.y),
		mix(mix(cell(i+e.xxy),cell(i+e.yxy),f.x),mix(cell(i+e.xyy),cell(i+vec3(1.)),f.x),f.y),f.z);
}

vec3 livery(vec4 c){
	vec3 tint=base_coat(c);
	if(wear.x+wear.y+wear.z+wear.w<=0.){return tint;}
	vec3 p=hull;
	float a=sin(p.x*3.7+blotch+1.6*sin(p.z*1.9+p.y*2.3))*sin(p.z*3.1-blotch*1.7+1.3*sin(p.x*2.7));
	float b=sin(p.x*11.3+p.y*7.1+blotch*2.)*sin(p.z*9.7-p.y*8.3+2.*a);
	// Two octaves of cell noise break the stains into flakes.
	float grit=.62*flake(p*3.6+blotch)+.38*flake(p*11.3-blotch);
	float blot=clamp(.5+.2*a+.12*b+.95*(grit-.5),0.,1.);
	bool lit=max(c.r,max(c.g,c.b))>.86;
	bool shell=c.a<.9;
	float up=max(facing.y,0.);
	if(wear.w>0.){
		vec3 ash=mix(vec3(.15,.138,.135),vec3(.37,.335,.3),smoothstep(.3,.75,grit)*(.25+.6*up));
		ash=mix(ash,vec3(.35,.23,.165),smoothstep(.62,.34,blot)*(shell?.62:.25));
		tint=mix(tint,ash*(.72+.5*dot(tint,vec3(.33))),(shell?.97:.8)*wear.w);
	}
	if(shell && wear.w<.5){
		// Rust starts low on the doors and around the arches, then spreads.
		float low=smoothstep(1.05,.35,p.y)*.16;
		float line=1.04-wear.y*.44-low;
		float eaten=smoothstep(line,line+.05,blot);
		float halo=smoothstep(line-.13,line,blot);
		tint=mix(tint,tint*vec3(.8,.66,.55),halo*.6);
		tint=mix(tint,mix(vec3(.4,.225,.14),vec3(.255,.155,.115),grit),eaten*.93);
	}
	float film=wear.x*(.18+.62*up)*(.45+.7*blot);
	tint=mix(tint,vec3(.56,.475,.345),film*(lit?.1:(shell?.8:.5)));
	float splash=wear.z*smoothstep(.98,.2,p.y+.22*a+.1*b);
	return mix(tint,vec3(.29,.225,.155),splash*(lit?.15:.72));
}
