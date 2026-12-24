render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;
varying vec4 data;
#ifdef BEND_LIGHT
uniform sampler2D scene_color : hint_screen_texture, filter_linear, repeat_disable;
#endif

void vertex(){data=INSTANCE_CUSTOM;}
void fragment(){
	vec2 v=UV*2.-1.;
	float r=length(v);
	if(r>.99 || r<.47)discard;
	float n=sin(v.x*31.+data.y*29.)*cos(v.y*26.+data.x*5.);
	float grain=fract(sin(dot(floor(v*87.),vec2(31.77,77.83)))*412.1);
	// The front rolls out as torn dust. A clean circle reads as a target mark.
	vec2 u=v/r;
	float lobes=sin(u.x*5.3+data.y*17.)*cos(u.y*6.1-data.y*9.)+.55*sin(u.x*13.7-u.y*11.3+data.y*31.)+.3*sin(u.x*23.+u.y*29.);
	float torn=smoothstep(-.35,.95,lobes+.5*n);
	float d=r-.86+.02*n+.045*lobes;
	float filament=1.-smoothstep(.001,.009,abs(d+.128+.019*n));
	float rim=(1.-smoothstep(.0,.05+.03*data.x,abs(d)))*torn;
	float trailing=1.-smoothstep(.0,.054,abs(d+.081+.017*n));
	float haze=smoothstep(-.33,-.07,d)*(1.-smoothstep(-.08,.041,d));
	float life=1.-smoothstep(.18,1.,data.x);
	float dust=haze*(.38+.2*n+.18*grain)*(.45+.55*torn)+trailing*.19*torn+filament*.1*torn;
	vec3 color=mix(vec3(.62,.39,.236),vec3(.93,.83,.66),.55*rim+.18*grain);
	float coverage=rim*(.3+.16*n+.2*grain)+dust*1.3;
#ifdef BEND_LIGHT
	vec2 axis=normalize(vec2(v.x,-v.y));
	float compression=sin(clamp(-d*19.,-3.14,3.14))*.011*life;
	vec3 bent=texture(scene_color,SCREEN_UV+axis*compression).rgb;
	float mask=1.-smoothstep(.063,.187,abs(d));
	color=mix(bent,color,clamp(coverage,0.,1.));
	coverage=max(coverage,mask*.95);
#endif
	ALBEDO=color;
	ALPHA=clamp(data.w*coverage*life,0.,1.);
}
