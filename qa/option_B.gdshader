shader_type spatial;
render_mode unshaded, cull_back, blend_mix, depth_draw_never;
uniform int layer;
uniform vec3 focus;
varying vec4 life;
varying vec3 sample_p;
varying vec2 screen_offset;
void vertex(){
	life=INSTANCE_CUSTOM;
	float t=life.x;
	float spin=life.y*18.;
	vec3 p=VERTEX*2.;
	sample_p=p;
	float h=p.y*.5+.5;
	float wave=sin(p.x*4.+p.y*3.+spin+t*2.)*sin(p.z*3.+p.x*2.-t*4.1);
	float tall=length(MODEL_MATRIX[1].xyz)/max(.001,length(MODEL_MATRIX[0].xyz));
	if(layer==2){
		p.xz*=1.69-1.6*pow(h,1.39);
		p.y*=1.28;
		p.x+=.63*sin(h*5.6+spin-4.3*t)*h;
	}else if(tall>1.53){
		p.xz*=1.56-1.42*h;
		p.y*=1.23;
	}else{
		p*=layer==1?1.19:1.06;
	}
	VERTEX=p*.5*(1.+.154*wave);
	screen_offset=(MODELVIEW_MATRIX*vec4(VERTEX,1.)).xy-(VIEW_MATRIX*vec4(focus,1.)).xy;
}
void fragment(){
	float t=life.x;
	vec3 p=sample_p;
	float e=dot(NORMAL,VIEW);
	float light=dot(NORMAL,normalize(vec3(-.54,.62,.45)));
	float flow=sin(5.8*p.x+life.y*14.+p.y*3.-t*4.7)*cos(p.z*3.-p.y*4.+t*4.);
	float v=.52*e+.14*flow-.33*p.y+.24*life.z-.58*t;
	vec3 color;
	if(layer==0){
		float g=light+.22*flow;
		color=g<.1?vec3(.153,.12,.147):g<.57?vec3(.269,.199,.234):vec3(.48,.345,.303);
		if(e<.23) color=vec3(.122,.086,.113);
		if(p.y<-.36&&t<.45)color=vec3(.91,.272,.043);
	}else{
		color=vec3(.63,.088,.08);
		if(v>-.09)color=vec3(.976,.155,.052);
		if(v>.12)color=vec3(1.,.454,.013);
		if(v>.32)color=vec3(1.,.817,.047);
		if(v>.50)color=vec3(1.,.986,.654);
		if(e<.153)color=vec3(.742,.096,.021);
	}
	ALBEDO=color;
	ALPHA=(1.-smoothstep(layer==0?.26:.59,1.,t))*(.12+.88*smoothstep(.36,.99,length(screen_offset)))*smoothstep(.0,.11,e);
}
