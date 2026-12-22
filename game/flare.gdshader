shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
varying vec4 data;
void vertex(){
	data=INSTANCE_CUSTOM;
	mat4 m=MODELVIEW_MATRIX;
	m[0].xyz=vec3(length(MODEL_MATRIX[0].xyz),0.,0.);
	m[1].xyz=vec3(0.,length(MODEL_MATRIX[1].xyz),0.);
	m[2].xyz=vec3(0.,0.,1.);
	MODELVIEW_MATRIX=m;
}
void fragment(){
	vec2 d=UV*2.-1.;
	float r=dot(d,d);
	float halo=max(0.,1.-r);
	float core=halo*halo;
	float beam=max(0.,1.-abs(d.y)*23.)*halo;
	ALBEDO=mix(vec3(.97,.21,.033),vec3(1.,.74,.28),core*core*core);
	ALPHA=data.w*(core*core+.29*beam*data.z)*(1.-smoothstep(.04,1.,data.x));
}
