shader_type spatial;
render_mode specular_disabled;
#include "res://old/art/paint.gdshaderinc"
#include "res://old/vehicle.gdshaderinc"
void vertex(){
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
	ALBEDO=paint_surface(settle(livery(COLOR)));
	ROUGHNESS=1.;
}
