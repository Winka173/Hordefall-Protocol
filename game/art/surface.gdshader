shader_type spatial;
render_mode specular_disabled;
#include "res://art/paint.gdshaderinc"
void vertex(){
	vec2 uv_out;
	vec4 swatch_out;
	map_paint(VERTEX,NORMAL,COLOR.rgb,uv_out,swatch_out);
	paint_uv=uv_out;
	swatch=swatch_out;
}
void fragment(){
	ALBEDO=paint_surface(COLOR.rgb);
	ROUGHNESS=1.;
}
