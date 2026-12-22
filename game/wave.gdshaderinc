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
	float d=r-.895+.006*n;
	float filament=1.-smoothstep(.001,.009,abs(d+.128+.019*n));
	float rim=1.-smoothstep(.003,.027+.016*data.x,abs(d));
	float trailing=1.-smoothstep(.0,.054,abs(d+.081+.017*n));
	float haze=smoothstep(-.33,-.07,d)*(1.-smoothstep(-.08,.041,d));
	float life=1.-smoothstep(.18,1.,data.x);
	float dust=haze*(.32+.17*n+.15*grain)+trailing*.19+filament*.144;
	vec3 color=mix(vec3(.62,.39,.236),vec3(1.,.938,.767),rim+.18*grain);
	float coverage=rim*(.84+.16*n)+dust*1.21;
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
