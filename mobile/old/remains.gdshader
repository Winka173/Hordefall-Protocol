shader_type spatial;
render_mode specular_disabled;
// 0 frozen, 1 burning, 2 charred, 3 dissolved. Flat colour bands follow the
// facets, so a body keeps its shape under the coating.
uniform int mode=0;
varying vec3 at;
varying vec3 face;
float n(vec3 p){return fract(sin(dot(floor(p),vec3(12.9,78.2,37.7)))*43758.5);}
void vertex(){
	at=VERTEX;
	face=NORMAL;
}
void fragment(){
	vec3 c=COLOR.rgb;
	float grey=dot(c,vec3(.3,.59,.11));
	float grit=n(at*17.)*.6+n(at*41.)*.4;
	if(mode==0){
		float rime=smoothstep(.2,.9,face.y*.6+grit*.8);
		ALBEDO=mix(vec3(.17,.39,.52)+grey*.5,vec3(.83,.95,.98),rime*.8);
		EMISSION=vec3(.05,.13,.17)*(1.+rime);
	}else if(mode==1){
		// Still the same person: scorched cloth above, glowing seams, not a black lump.
		float soot=smoothstep(.45,1.,grit)*.62;
		ALBEDO=mix(c*vec3(.82,.56,.4),vec3(.09,.055,.04),soot);
		float vein=smoothstep(.8,.97,n(at*11.+vec3(0.,-floor(TIME*7.)*.31,0.)));
		EMISSION=vec3(1.,.36,.06)*vein*.8+c*vec3(.3,.1,.02)*(.35+.65*max(0.,-face.y+.35));
	}else if(mode==2){
		ALBEDO=mix(vec3(.036,.031,.031),vec3(.17,.155,.15),smoothstep(.62,.95,grit));
		EMISSION=vec3(.55,.11,.015)*smoothstep(.93,.99,n(at*19.))*.6;
	}else{
		ALBEDO=mix(c*vec3(.45,.56,.2),vec3(.5,.62,.13),smoothstep(.35,.85,grit));
	}
	ROUGHNESS=mode==0?.45:1.;
}
