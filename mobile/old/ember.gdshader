shader_type spatial;
render_mode unshaded,blend_add,cull_back,shadows_disabled;
uniform float heat=0.;
void fragment(){
	ALBEDO=COLOR.rgb*COLOR.rgb*1.7*heat;
}
