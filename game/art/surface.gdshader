shader_type spatial;
render_mode specular_disabled;
#include "res://art/paint.gdshaderinc"
// Plants, marked by less than full alpha in outdoor batches. See breeze.gd.
uniform bool sways=false;
global uniform vec4 sky_wind;    // direction x z, force, clock
global uniform vec4 sky_push0;   // where x z, seconds since, size
global uniform vec4 sky_push1;
global uniform vec4 sky_push2;
global uniform vec4 sky_walk;    // the hero x z, reach, force
// The shock runs outwards, throws the plant over, and it swings back.
vec2 shove(vec4 b,vec2 w){
	if(b.w<=0.){return vec2(0.);}
	vec2 d=w-b.xy;
	float far=length(d)+.01;
	float t=b.z-far/34.;
	float reach=7.+12.*b.w;
	if(t<=0. || far>reach){return vec2(0.);}
	return d/far*b.w*(1.-far/reach)*(t<.07?t/.07:exp(-(t-.07)*2.6)*cos((t-.07)*8.5));
}
vec3 bend(vec3 w){
	float h=max(w.y,0.);
	float phase=sky_wind.w*1.5-dot(w.xz,sky_wind.xy)*.5;
	vec2 d=sky_wind.xy*sky_wind.z*(.2+.3*sin(phase)+.14*sin(phase*2.7+w.x*.6));
	d+=vec2(sin(sky_wind.w*6.+w.x*3.1),cos(sky_wind.w*5.3+w.z*2.7))*.06*sky_wind.z;
	d+=2.2*(shove(sky_push0,w.xz)+shove(sky_push1,w.xz)+shove(sky_push2,w.xz));
	if(h<1.3){
		vec2 q=w.xz-sky_walk.xy;
		float gap=length(q)+.01;
		d+=q/gap*sky_walk.w*max(0.,1.-gap/max(sky_walk.z,.01))*1.3;
	}
	d*=.5*min(h,.6)+.06*h+.018*h*h;
	return vec3(d.x,-min(dot(d,d)/(2.*max(h,.1)),h*.55),d.y);
}
void vertex(){
	vec2 uv_out;
	vec4 swatch_out;
	map_paint(VERTEX,NORMAL,COLOR.rgb,uv_out,swatch_out);
	paint_uv=uv_out;
	swatch=swatch_out;
	paint_up=(MODEL_MATRIX*vec4(NORMAL,0.)).y;
	COLOR.rgb=settle(COLOR.rgb);
	if(sways && COLOR.a<.9){
		// Back into the space of the batch. Turned and evenly scaled is all there is.
		mat3 m=mat3(MODEL_MATRIX);
		VERTEX+=bend((MODEL_MATRIX*vec4(VERTEX,1.)).xyz)*m/dot(m[0],m[0]);
	}
}
void fragment(){
	ALBEDO=paint_surface(COLOR.rgb);
	ROUGHNESS=1.;
	if(paint_role>0 && paint_role<4){EMISSION=paint_glow(ALBEDO,NORMAL,VIEW,vec4(.27,.38,.69,.12+.55*sky_dark));}
	// Growths drawn with less than full alpha carry their own light.
	if(paint_role==3){EMISSION+=COLOR.rgb*(1.-COLOR.a)*(.24+.46*clamp(NORMAL.y*.7+NORMAL.z*.5,0.,1.));}
}
