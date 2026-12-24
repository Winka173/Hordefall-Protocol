shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform, fog_disabled;
// Hot air over a fire bends what is behind it. High quality on desktop only,
// because it needs a copy of the screen.
uniform sampler2D scene_color : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D field : repeat_enable, filter_linear_mipmap;
uniform float clock;
varying vec2 at;
varying flat float power;
varying flat float seed;
void vertex(){
	vec2 c=VERTEX.xy;
	at=c*2.;
	vec3 eye=(VIEW_MATRIX*vec4(MODEL_MATRIX[3].xyz,1.)).xyz;
	eye.xy+=c*vec2(MODEL_MATRIX[0].x,MODEL_MATRIX[1].y);
	eye.z+=1.2;
	power=INSTANCE_CUSTOM.x;
	seed=INSTANCE_CUSTOM.y;
	VERTEX=eye;
}
void fragment(){
	vec2 uv=at*.13+vec2(seed,-clock*.21);
	vec2 bend=texture(field,uv).rg-.5+(texture(field,uv*2.1+vec2(.3,-clock*.13)).gb-.5)*.6;
	float mask=smoothstep(1.,.25,length(at*vec2(1.,.9)))*smoothstep(-1.,-.45,at.y)*power;
	ALBEDO=texture(scene_color,SCREEN_UV+bend*vec2(.016,.022)*mask).rgb;
	ALPHA=smoothstep(0.,.2,mask);
}
