shader_type spatial;
render_mode specular_disabled;
#include "res://old/art/paint.gdshaderinc"
#include "res://old/vehicle.gdshaderinc"
global uniform vec4 hero_eye;    // the mobile hero, world place, and how wide a hole to leave round him
varying vec3 at_world;
void vertex(){
	at_world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	vec2 uv_out;
	vec4 swatch_out;
	hull=VERTEX;
	facing=NORMAL;
	map_paint(VERTEX,NORMAL,base_coat(COLOR),uv_out,swatch_out);
	paint_uv=uv_out;
	swatch=swatch_out;
	paint_up=(MODEL_MATRIX*vec4(NORMAL,0.)).y;
}
void fragment(){
	if(hero_eye.w>0.){
		vec3 to=hero_eye.xyz-CAMERA_POSITION_WORLD;
		float reach=length(to);
		vec3 ray=to/reach;
		vec3 me=at_world-CAMERA_POSITION_WORLD;
		float along=dot(me,ray);
		if(along<reach-.7){
			float off=length(me-ray*along)/hero_eye.w;
			float grain=fract(52.9829189*fract(dot(floor(FRAGCOORD.xy*.5),vec2(.06711056,.00583715))));
			if(grain>smoothstep(.45,1.,off)+.12)discard;
		}
	}
	ALBEDO=paint_surface(settle(livery(COLOR)));
	ROUGHNESS=1.;
}
