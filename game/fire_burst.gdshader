shader_type spatial;
render_mode unshaded, cull_back, blend_mix, depth_draw_never;
uniform int layer;
uniform vec3 focus;
uniform sampler2D field: repeat_enable, filter_linear_mipmap;
varying vec4 life;
varying vec3 uvw;
varying vec2 screen_offset;
void vertex(){
	life=INSTANCE_CUSTOM;
	float phase=life.y*47.;
	float t=life.x;
	vec3 p=VERTEX*2.;
	uvw=p;
	vec3 variation=sin(3.4*p.zxy+phase-3.1*t)*sin(3.7*p.yzx+phase+2.4*t);
	float dent=dot(variation,vec3(.14,.154,.113));
	float h=.5+.5*p.y;
	float tall=length(MODEL_MATRIX[1].xyz)/max(.001,length(MODEL_MATRIX[0].xyz));
	p*=1.+dent+.064*sin(phase+8.*p.y-6.*t);
	if(layer==2){
		p.xz*=1.43-.76*h;
		p.y*=.86;
		p.x+=.29*sin(phase+h*4.-t*5.)*h;
	}else if(tall>1.45){
		p.y*=min(.92,1.62/tall);
		p.xz*=1.14;
	}else{
		p*=layer==1?1.16:1.21;
	}
	VERTEX=p*.5;
	screen_offset=(MODELVIEW_MATRIX*vec4(VERTEX,1.)).xy-(VIEW_MATRIX*vec4(focus,1.)).xy;
}
void fragment(){
	float t=life.x;
	vec3 p=uvw;
	vec2 uv=p.xy*.126+p.z*vec2(.053,.046)+life.y*23.-vec2(.031,.106)*t;
	float eddy=texture(field,uv*.72).r;
	float rough=texture(field,uv*1.87+.018*eddy+vec2(.0,t*.053)).g;
	vec2 plane=vec2(p.z+.16*p.x,p.y+.39*p.z)*.132+life.y*17.-vec2(.016,.118)*t;
	float side=texture(field,plane).r*.58+texture(field,plane*1.89).g*.42;
	float n=mix(.61*eddy+.39*rough,side,smoothstep(.39,.93,abs(p.x)));
	float billow=sin(p.x*4.3+p.y*2.82+life.y*8.+t*4.)*sin(p.y*3.7+p.z*3.1+life.y*23.);
	n=mix(n,.5+.34*billow,.24);
	float edge=clamp(dot(NORMAL,VIEW),0.,1.);
	float f=clamp(.18+.77*dot(NORMAL,vec3(-.47,.72,.46))+.3*n,0.,1.);
	float fade=smoothstep(.02,.48,edge+.84*(n-.46))*life.w;
	float flame=life.z*.59+.27*edge+1.02*(n-.51)-.096*p.y-.94*t+.109;
	if(layer==2)flame+=.232-.12*p.y;
	if(layer==0)flame-=.54;
	float heat=clamp(flame,0.,1.);
	vec3 soot=mix(vec3(.041,.035,.042),vec3(.39,.338,.306),f*f*.73+.12*n);
	vec3 fire=mix(soot,vec3(.73,.099,.012),smoothstep(.06,.27,heat));
	fire=mix(fire,vec3(1.,.385,.046),smoothstep(.21,.46,heat));
	fire=mix(fire,vec3(1.,.728,.24),smoothstep(.434,.71,heat));
	fire=mix(fire,vec3(1.,.98,.761),smoothstep(.69,.93,heat));
	float rim=smoothstep(.17,.52,1.-edge);
	fire+=vec3(.19,.046,.014)*rim*(1.-t);
	if(layer==0)fire*=mix(vec3(.46,.43,.45),vec3(.94),smoothstep(.28,.51,heat));
	ALBEDO=fire;
	ALPHA=fade*(1.-smoothstep(layer==0?.32:.58,1.,t))*(layer==0?.02+.98*smoothstep(.8,2.,length(screen_offset*vec2(1.,.8))):.12+.88*smoothstep(.45,1.3,length(screen_offset)));
}
