shader_type spatial;
render_mode cull_disabled;
// Loose cloth: the farther from the pole, the more the wind moves it.
uniform float force=.16;
uniform float pace=4.6;
void vertex(){
	float r=length(VERTEX.xz);
	float w=sin(r*1.9-TIME*pace)*.7+sin(r*3.7-TIME*pace*1.6+VERTEX.y*2.)*.3;
	VERTEX.z+=w*force*r;
	VERTEX.y+=w*force*.35*r;
}
void fragment(){
	ALBEDO=COLOR.rgb*(FRONT_FACING?1.:.74);
	ROUGHNESS=.95;
}
