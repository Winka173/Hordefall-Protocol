shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled, depth_draw_never;
// The far end of the menu scene on one sheet: clouds, a glow behind them and
// two rows of broken roofs. haze is the fog colour, so the ground runs into it.
uniform vec4 haze : source_color=vec4(.2,.26,.36,1.);
uniform vec4 zenith : source_color=vec4(.05,.08,.13,1.);
uniform vec4 glow : source_color=vec4(.56,.65,.78,1.);
uniform vec2 heart=vec2(-9.,9.);
uniform float moon=1.;
uniform float flash=0.;
uniform sampler2D field : repeat_enable, filter_linear_mipmap;
float hash(float v){return fract(sin(v*12.9898)*43758.547);}
void fragment(){
	vec2 p=vec2((UV.x-.5)*120.,(1.-UV.y)*50.-7.);
	float up=clamp(p.y/17.,0.,1.);
	float a=texture(field,p*vec2(.006,.015)+vec2(TIME*.0011,0.)).r;
	float b=texture(field,p*vec2(.017,.039)-vec2(TIME*.0019,.3)).g;
	float cloud=smoothstep(.36,.68,a*.62+b*.42);
	vec3 c=mix(haze.rgb,zenith.rgb,pow(up,.62));
	float d=length((p-heart)*vec2(.86,1.));
	c+=glow.rgb*(.42*exp(-d*.26)+.17*exp(-d*.08))*(1.-.62*cloud);
	c+=glow.rgb*moon*(1.-smoothstep(1.32,1.44,d))*(1.-.8*cloud);
	c=mix(c,c*.62+haze.rgb*.12,cloud*.5);
	c+=flash*vec3(.30,.36,.46)*(.35+.65*cloud);
	for(int i=0;i<2;i++){
		float row=float(i);
		float x=p.x/(4.3+2.3*row)+17.3*row;
		float id=floor(x);
		float f=fract(x);
		float tall=(1.6+hash(id+row*9.)*(8.6-3.4*row))*step(.24,hash(id*3.1+4.));
		// Roofs lost pieces: every quarter of a block stops at its own height.
		tall-=hash(floor(x*5.)+id*2.)*1.5*step(.35,hash(id*5.3));
		float inside=step(p.y,tall)*step(.05+.1*hash(id*1.7),f)*step(f,.97-.12*hash(id*2.3));
		vec3 wall=mix(haze.rgb,zenith.rgb,.42+.24*row);
		vec2 cell=floor(vec2(p.x*1.15,p.y*.95));
		vec2 at=abs(fract(vec2(p.x*1.15,p.y*.95))-.5);
		float lit=step(.982,hash(cell.x*7.1+cell.y*31.7+row))*step(at.x,.24)*step(at.y,.27);
		wall=mix(wall,vec3(.78,.27,.06)*(.75+.25*sin(TIME*7.+cell.x*3.)),lit);
		wall=mix(haze.rgb,wall,smoothstep(-.5,4.2,p.y));
		c=mix(c,wall,inside);
	}
	ALBEDO=c;
}
