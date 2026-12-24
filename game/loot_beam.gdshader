shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;
instance uniform vec4 tint=vec4(1.);
instance uniform float rank=1.;
void vertex(){
	// Turn around the vertical axis only, so the shaft stands on the ground.
	vec3 side=normalize(vec3(INV_VIEW_MATRIX[0].x,0.,INV_VIEW_MATRIX[0].z));
	vec3 s=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),1.);
	vec3 at=MODEL_MATRIX[3].xyz+side*VERTEX.x*s.x+vec3(0.,VERTEX.y*s.y,0.);
	POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(at,1.);
}
void fragment(){
	float x=abs(UV.x*2.-1.);
	float up=1.-UV.y;
	float core=pow(1.-x,3.);
	float bars=.72+.28*sin(up*15.-TIME*(1.6+rank));
	float fade=pow(1.-up,1.5)*smoothstep(0.,.05,up);
	ALBEDO=mix(tint.rgb,vec3(1.),core*.35)*(core*.85+.22*(1.-x))*bars*fade*(.42+rank*.13);
}
