shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;
uniform int layer;
uniform vec3 focus;
uniform sampler2D field: repeat_enable, filter_linear_mipmap;
varying vec4 life;
varying vec2 screen_offset;
void vertex(){
	life=INSTANCE_CUSTOM;
	float a=length(MODEL_MATRIX[0].xyz), b=length(MODEL_MATRIX[1].xyz);
	bool flame=layer==2;
	if(b>a*2.29)b=a*1.45;
	mat4 m=MODELVIEW_MATRIX;
	m[0].xyz=vec3(a*(flame?1.47:1.75),0.,0.);
	m[1].xyz=vec3(0.,b*(flame?1.81:1.82),0.);
	m[2].xyz=vec3(0.,0.,1.);
	m[3].x-=flame?.45*b*life.x:.13*b*life.x;
	m[3].y+=flame?.26*b:.14*b;
	MODELVIEW_MATRIX=m;
	screen_offset=(m*vec4(VERTEX,1.)).xy-(VIEW_MATRIX*vec4(focus,1.)).xy;
}
void fragment(){
	float t=life.x;
	float seed=life.y;
	vec2 p=UV*2.-1.;
	float h=1.-UV.y;
	vec2 uv=UV*vec2(.097,.145)+vec2(seed,17.*seed)+vec2(.012,t*.128);
	float a=texture(field,uv).r;
	vec2 warp=texture(field,uv*vec2(1.54,.79)+vec2(.02,-.055)*t).gb-.5;
	float b=texture(field,uv*1.92+warp*.033+vec2(0.,.056)*t).g;
	float c=texture(field,uv*2.9+vec2(a,b)*.014+vec2(.11,-.012)*t).b;
	float n=(.48*a+.36*b+.16*c)-.5;
	p.x+=warp.x*.36*h+.164*sin(seed*43.+h*6.-t*4.)*h;
	p.x+=.54*h*h-.083;
	float r=length(p);
	float mask=1.-smoothstep(.77,.999,max(abs(p.x),abs(p.y)));
	float density=.677-r+1.09*n;
	float heat=density+.31*life.z+.29*(.57-h)-.74*t;
	if(layer==2){
		density=.76-length(vec2(p.x*(.72+1.47*h),p.y*.91))+1.34*n;
		heat=.63+density*.84-.79*h-.17*t;
	}
	vec3 smoke=mix(vec3(.063,.059,.075),vec3(.485,.432,.419),clamp(.45+.19*p.x+.22*h+.81*n,0.,1.));
	vec3 fire=mix(vec3(.64,.039,.009),vec3(1.,.283,.024),smoothstep(.04,.37,heat));
	fire=mix(fire,vec3(1.,.684,.14),smoothstep(.37,.58,heat));
	fire=mix(fire,vec3(1.,.988,.806),smoothstep(.57,.84,heat));
	if(layer==0){
		fire=smoke*.62+vec3(.35,.084,.009)*max(0.,.86-h)*(1.-smoothstep(.05,.57,t));
	}else{
		fire=mix(smoke,fire,smoothstep(-.16,.09,heat));
	}
	float alpha=smoothstep(-.134,.39,density);
	if(layer==2)alpha=smoothstep(.012,.29,density);
	ALBEDO=fire;
	ALPHA=life.w*mask*alpha*(1.-smoothstep(.34,1.,t))*(layer==0?.54:.933)*(layer==0?.02+.98*smoothstep(.8,2.,length(screen_offset*vec2(1.,.8))):.12+.88*smoothstep(.45,1.3,length(screen_offset)));
}
