shader_type spatial;
render_mode specular_disabled;
// Grown bodies: colour and baked shade come with the mesh, see flesh.gd.
// COLOR.a is roughness, near zero marks what glows.
global uniform float sky_dark;
uniform float ground=0.;
// Blood, dust, rain water and soot, each 0 to 1.
uniform vec4 grime=vec4(0.);
uniform vec4 halo=vec4(0.);
// A hit lights the body up for two frames.
uniform float flash=0.;
// Frost, fire, char, acid.
uniform vec4 coat=vec4(0.);
// A dead one is drawn a shade darker.
uniform float rest=1.;
// The world is painted brighter than life for its dim sun, so are people.
uniform float gain=1.9;
// A body with slots carries only shade, the colours come from its owner:
// cloth, trousers, leather, accent, skin. UV.x says which.
uniform vec3 dye[8];
varying vec3 spot;
varying float low;
void vertex(){
	spot=VERTEX;
	low=(MODEL_MATRIX*vec4(VERTEX,1.)).y-ground;
}
float grain(vec3 p){
	return .5+.25*(sin(p.x*13.+4.*sin(p.y*7.))*sin(p.y*17.+p.z*5.)+sin(p.z*19.+3.*sin(p.x*11.))*sin(p.y*9.-p.x*6.));
}
void fragment(){
	vec3 c=mix(COLOR.rgb/12.92,pow((COLOR.rgb+.055)/1.055,vec3(2.4)),step(.04045,COLOR.rgb));
	int slot=int(UV.x*8.);
	if(slot>0)c*=2.*dye[slot];
	float ember=1.-step(.06,COLOR.a);
	float a=grain(spot*1.35);
	float b=grain(spot*3.1+2.7);
	c=mix(c,vec3(.36,.285,.19)*(.8+.4*b),grime.y*clamp(1.15-low*.62+(b-.5)*.9,0.,.86));
	c=mix(c,vec3(.022,.019,.018),.93*grime.w*smoothstep(1.-.78*grime.w,1.16-.62*grime.w,a+.35*(b-.5)));
	c=mix(c,vec3(.27,.018,.014)*(.6+.7*b),.92*smoothstep(.93-.62*grime.x,1.-.6*grime.x,a*.62+b*.5)*step(.02,grime.x));
	c*=1.-grime.z*(.4+.16*step(.62,b));
	c=mix(c,vec3(.36,.60,.72)*(.7+.5*b),coat.x*.82);
	c=mix(c,vec3(.03,.024,.022),max(coat.z,coat.y*.6)*(.75+.25*step(.4,b)));
	c=mix(c,vec3(.36,.46,.07)*(.5+.7*b),coat.w*.6);
	c=mix(vec3(dot(c,vec3(.30,.59,.11))),c,.86)*gain*rest;
	c=c/(1.+max(max(c.r,c.g),c.b)*.28);
	ALBEDO=c*(1.-ember);
	ROUGHNESS=1.;
	float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),1.7)*smoothstep(-.45,.4,NORMAL.y+.35*abs(NORMAL.x));
	EMISSION=c*ember*mix(1.4,2.4,sky_dark)*rest+c*vec3(.20,.235,.30)*sky_dark+halo.rgb*rim*halo.a*(1.+.5*sky_dark)*.5;
	EMISSION+=vec3(1.,.36,.06)*coat.y*step(.62,a+.3*sin(TIME*7.+spot.y*9.))*.9;
	EMISSION+=vec3(1.,.86,.66)*flash*.26;
}
