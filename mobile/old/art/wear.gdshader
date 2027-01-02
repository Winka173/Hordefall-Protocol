shader_type spatial;
render_mode specular_disabled;
#include "res://old/art/paint.gdshaderinc"
// Clothing of people. COLOR.a: 1 rigid, down to .5 hangs loose, under .4 glows.
uniform vec3 sway;
uniform float flutter=0.;
uniform float ground=0.;
// Blood, dust, rain water and soot, each 0 to 1.
uniform vec4 grime=vec4(0.);
// Edge light and team dye. Cream belongs to the player alone, see wardrobe.gd.
uniform vec4 halo=vec4(0.);
uniform vec4 clan=vec4(0.);
// 1 for a class nobody has hired yet: moving cloth would slip through an overlay.
uniform float veil=0.;
varying vec3 spot;
varying float low;
varying float ember;
void vertex(){
	vec2 uv_out;
	vec4 swatch_out;
	map_paint(VERTEX,NORMAL,COLOR.rgb,uv_out,swatch_out);
	paint_uv=uv_out;
	swatch=swatch_out;
	spot=VERTEX;
	ember=clamp(1.-COLOR.a/.4,0.,1.);
	float loose=COLOR.a>.45?clamp((1.-COLOR.a)*2.,0.,1.):0.;
	vec3 at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	low=at.y-ground;
	if(loose>.01){
		vec3 push=sway+flutter*vec3(sin(TIME*6.1+at.y*7.+at.z*3.),.35*sin(TIME*4.3+at.x*9.),cos(TIME*5.3+at.y*6.+at.x*4.));
		push.y+=.45*dot(push.xz,push.xz);
		VERTEX+=inverse(mat3(MODEL_MATRIX))*push*loose;
	}
}
float grain(vec3 p){
	return .5+.25*(sin(p.x*13.+4.*sin(p.y*7.))*sin(p.y*17.+p.z*5.)+sin(p.z*19.+3.*sin(p.x*11.))*sin(p.y*9.-p.x*6.));
}
void fragment(){
	vec3 c=paint_surface(COLOR.rgb);
	if(dot(grime,vec4(1.))>.01){
		float a=grain(spot*1.35);
		float b=grain(spot*3.1+2.7);
		float dust=grime.y*clamp(1.15-low*.62+(b-.5)*.9,0.,.86);
		c=mix(c,vec3(.36,.285,.19)*(.8+.4*b),dust);
		float soot=grime.w*smoothstep(1.-.78*grime.w,1.16-.62*grime.w,a+.35*(b-.5));
		c=mix(c,vec3(.022,.019,.018),soot*.93);
		float gore=smoothstep(.93-.62*grime.x,1.-.6*grime.x,a*.62+b*.5)*step(.02,grime.x);
		c=mix(c,vec3(.27,.018,.014)*(.6+.7*b),gore*.92);
		c*=1.-grime.z*(.4+.16*step(.62,b));
	}
	ALBEDO=c;
	ROUGHNESS=1.;
	// Legs sink, chest and head come forward.
	ALBEDO*=mix(.62,1.35,smoothstep(.72,1.02,low));
	if(halo.a>0.){
		// The player alone: by day a little lighter.
		float l=dot(ALBEDO,vec3(.30,.59,.11));
		ALBEDO=max(mix(vec3(l),ALBEDO,1.+.04*(1.-sky_dark)),vec3(0.))*(1.+.1*(1.-sky_dark)*smoothstep(.72,1.02,low));
	}
	// What glows keeps its colour in the sun instead of burning out to white.
	ALBEDO*=1.-.75*ember;
	if(clan.a>0.){
		float l=dot(ALBEDO,vec3(.30,.59,.11));
		ALBEDO=mix(ALBEDO,clan.rgb*(.42+1.5*l),clan.a*(1.-ember));
	}
	EMISSION=COLOR.rgb*ember*mix(.72,1.,sky_dark)*(.95+.4*sin(TIME*3.3+spot.y*7.))+paint_glow(ALBEDO,NORMAL,VIEW,halo);
	EMISSION=mix(EMISSION,vec3(.03,.035,.05)*.8+EMISSION*.2,veil);
	ALBEDO*=1.-.8*veil;
}
