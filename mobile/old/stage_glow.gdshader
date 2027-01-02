shader_type spatial;
render_mode unshaded, blend_add, fog_disabled, depth_draw_never, shadows_disabled, cull_disabled;
// A soft light seen through haze, always facing the camera.
uniform vec4 tint : source_color=vec4(1.,.5,.2,1.);
uniform float power=1.;
void vertex(){
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(length(MODEL_MATRIX[0].xyz),0.,0.,0.),vec4(0.,length(MODEL_MATRIX[1].xyz),0.,0.),vec4(0.,0.,1.,0.),MODEL_MATRIX[3]);
}
void fragment(){
	float v=max(0.,1.-length(UV*2.-1.));
	ALBEDO=tint.rgb*power*(v*v*.5+pow(v,5.)*.7);
}
