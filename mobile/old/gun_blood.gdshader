shader_type spatial;
render_mode unshaded,depth_draw_never,shadows_disabled;
// Drops on whatever the hero holds. Drawn over the gun, gone when it is clean.
uniform float amount=0.;
global uniform float sky_dark;
varying vec3 spot;
float h(vec3 p){return fract(sin(dot(p,vec3(127.1,311.7,74.7)))*43758.5453);}
float n(vec3 p){
	vec3 i=floor(p),f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(mix(h(i),h(i+vec3(1.,0.,0.)),f.x),mix(h(i+vec3(0.,1.,0.)),h(i+vec3(1.,1.,0.)),f.x),f.y),
		mix(mix(h(i+vec3(0.,0.,1.)),h(i+vec3(1.,0.,1.)),f.x),mix(h(i+vec3(0.,1.,1.)),h(i+vec3(1.,1.,1.)),f.x),f.y),f.z);
}
void vertex(){
	spot=VERTEX;
	VERTEX+=NORMAL*.0015;
}
void fragment(){
	float v=n(spot*vec3(17.,17.,9.))*.62+n(spot*43.)*.38;
	float edge=mix(.86,.52,amount);
	ALBEDO=vec3(.17,.013,.010)*(.65+.6*v)*mix(1.,.62,sky_dark);
	ALPHA=smoothstep(edge,edge+.05,v)*.92;
}
