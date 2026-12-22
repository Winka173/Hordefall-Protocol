shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
float hash21(vec2 p) { return fract(923.83*sin(dot(p, vec2(41.72, 13.91)))); }
float ripple(vec2 p) {
	vec2 f=fract(p), i=floor(p);
	return mix(mix(hash21(i),hash21(i+vec2(1.,0.)),f.x),mix(hash21(i+vec2(0.,1.)),hash21(i+1.),f.x),f.y);
}
void fragment(){
	vec2 p=UV*vec2(12.,17.);
	float a=ripple(p-vec2(TIME*3.,.17*TIME));
	float b=ripple(p*vec2(.42,2.3)-vec2(1.2*TIME,.2*TIME));
	float d=abs(UV.y-.5)*2.+.16*a+.08*b;
	float t=(a+b)*.5;
	float foam=smoothstep(.78,.86,t)+smoothstep(.91,.97,d)*b;
	ALBEDO=mix(vec3(.026,.07,.11),vec3(.11,.26,.37),t);
	ALBEDO=mix(ALBEDO,vec3(.58,.84,.91),min(1.,foam));
	ALPHA=(1.-smoothstep(.96,1.,d))*(.46+.42*foam)*smoothstep(0.,.058,min(UV.x,1.-UV.x));
}

