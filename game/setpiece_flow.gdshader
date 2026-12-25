shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
// A sheet that runs along UV.x: molten steel that grows a crust, or a wave.
uniform sampler2D field: repeat_enable, filter_linear_mipmap;
uniform vec2 size=vec2(14.,4.);
uniform float front=0.;
uniform float heat=1.;
uniform float water=0.;
uniform float fade=1.;
uniform float day=1.;
void fragment(){
	vec2 p=UV*size;
	float n=texture(field,p*.052).r;
	float drift=mix(.045*heat,.5,water);
	float m=texture(field,p*vec2(.07,.15)-vec2(TIME*drift,0.)).g;
	float f=texture(field,p*vec2(.19,.34)-vec2(TIME*drift*1.9,TIME*.02)).b;
	float edge=1.-abs(UV.y*2.-1.);
	float ahead=front*size.x-p.x;
	float body=smoothstep(0.,.13,edge-.3*n-.26*f)*smoothstep(-.2,.7,ahead-1.9*n)*smoothstep(0.,.9,p.x-1.1*f);
	vec3 c;
	float a;
	if(water>.5){
		float foam=smoothstep(.56,.72,.5*m+.5*f+.28*smoothstep(2.6,0.,ahead)+.14*smoothstep(.4,.0,edge));
		c=mix(vec3(.05,.13,.16),vec3(.16,.31,.35),m*1.3-.15);
		c=mix(c,vec3(.74,.84,.85),foam)*mix(.42,1.,day);
		a=(.62+.36*foam)*fade;
	}else{
		// The middle stays liquid longest, the crust closes in from the banks.
		float hot=clamp(heat*1.5-.7*(1.-edge)-.72*m-.3*f+.12*smoothstep(3.,0.,ahead),0.,1.);
		c=mix(vec3(.045,.038,.04)+.05*vec3(m),vec3(.62,.07,.01),smoothstep(.02,.24,hot));
		c=mix(c,vec3(1.,.36,.04),smoothstep(.2,.5,hot));
		c=mix(c,vec3(1.,.86,.42),smoothstep(.6,1.,hot));
		a=.97;
	}
	ALBEDO=c;
	ALPHA=a*body;
}
