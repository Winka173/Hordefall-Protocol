shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform, fog_disabled;
// Shafts, halos and lit panes in one draw. Columns: axis / width at the start,
// width at the end, energy / kind, seed, softness / origin.
uniform sampler2D field : repeat_enable, filter_linear_mipmap;
uniform float clock;
uniform vec3 drift;
varying flat vec4 spec;
varying vec2 at;
varying vec3 where_;
void vertex(){
	mat4 m=MODEL_MATRIX;
	float kind=m[2].x;
	vec2 c=VERTEX.xy; // -.5 .. .5
	vec3 eye;
	float energy=m[1].z;
	if(kind<.5 || kind>2.5){
		vec3 a=(VIEW_MATRIX*vec4(m[3].xyz,1.)).xyz;
		vec3 b=(VIEW_MATRIX*vec4(m[3].xyz+m[0].xyz,1.)).xyz;
		float t=c.x+.5;
		vec2 along=b.xy-a.xy;
		vec2 side=normalize(vec2(-along.y,along.x)+vec2(1e-5));
		eye=mix(a,b,t);
		eye.xy+=side*c.y*mix(m[1].x,m[1].y,t);
		at=vec2(t,c.y*2.);
		eye.z+=.35;
	}else if(kind<1.5){
		eye=(VIEW_MATRIX*vec4(m[3].xyz,1.)).xyz;
		eye.xy+=c*m[1].x;
		eye.z+=.6;
		at=c*2.;
	}else{
		eye=(VIEW_MATRIX*vec4(m[3].xyz+m[0].xyz*c.x+vec3(0.,m[1].x*c.y,0.),1.)).xyz;
		eye.z+=.1;
		at=c*2.;
	}
	where_=(INV_VIEW_MATRIX*vec4(eye,1.)).xyz;
	spec=vec4(kind,m[2].y,energy,m[2].z);
	VERTEX=eye;
}
void fragment(){
	float a;
	vec3 color=COLOR.rgb;
	if(spec.x<.5 || spec.x>2.5){
		float t=at.x;
		float edge=1.-abs(at.y);
		// Dust rolls through the shaft. Bright grains sparkle and go out.
		vec2 uv=vec2(where_.x+where_.y*.4,where_.z-where_.y*.6);
		float smoke=texture(field,(uv-drift.xz)*.034+spec.y).r*.62+texture(field,(uv-drift.xz*1.4)*.091-spec.y).g*.38;
		a=smoothstep(0.,.75,edge)*(.40+1.2*smoothstep(.30,.72,smoke));
		if(spec.x<.5)a*=smoothstep(0.,.04,t)*pow(1.-t,spec.w);
		else a*=sin(t*3.1416)*spec.w;
		vec2 grid=(uv-drift.xz*.8+vec2(0.,clock*.05))*5.2;
		vec2 cell=floor(grid);
		float h=fract(sin(dot(cell,vec2(12.99,78.23)))*4375.5);
		vec2 spot=fract(grid)-.5-.3*vec2(sin(h*40.+clock*.6),cos(h*70.+clock*.5));
		float grain=step(.70,h)*smoothstep(.13,.03,length(spot))*(.5+.5*sin(clock*1.7+h*60.));
		a+=grain*smoothstep(.1,.5,edge)*(1.-t)*.9*(spec.x<.5?1.:.3);
	}else if(spec.x<1.5){
		float r=length(at);
		float g=max(0.,1.-r);
		a=g*g*.55+pow(g,7.)*1.5;
		// A thin star keeps the source readable without a ring around it.
		a+=(max(0.,1.-abs(at.y)*16.)+max(0.,1.-abs(at.x)*26.)*.5)*g*g*.35;
	}else{
		vec2 q=abs(at);
		a=(1.-smoothstep(.82,1.,max(q.x,q.y)))*(.62+.3*sin(at.x*3.+spec.y*9.)*at.y);
		a*=1.-.75*step(q.x,.05);
	}
	ALBEDO=color*a*spec.z;
	ALPHA=1.;
}
