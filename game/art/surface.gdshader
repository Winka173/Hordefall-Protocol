shader_type spatial;
render_mode specular_disabled;
#include "res://art/paint.gdshaderinc"
void vertex(){
	vec2 uv_out;
	vec4 swatch_out;
	map_paint(VERTEX,NORMAL,COLOR.rgb,uv_out,swatch_out);
	paint_uv=uv_out;
	swatch=swatch_out;
	paint_up=(MODEL_MATRIX*vec4(NORMAL,0.)).y;
	COLOR.rgb=settle(COLOR.rgb);
}
void fragment(){
	ALBEDO=paint_surface(COLOR.rgb);
	ROUGHNESS=1.;
	if(paint_role>0 && paint_role<4){EMISSION=paint_glow(ALBEDO,NORMAL,VIEW,vec4(.27,.38,.69,.12+.55*sky_dark));}
	// Growths drawn with less than full alpha carry their own light.
	if(paint_role==3){EMISSION+=COLOR.rgb*(1.-COLOR.a)*(.24+.46*clamp(NORMAL.y*.7+NORMAL.z*.5,0.,1.));}
}
