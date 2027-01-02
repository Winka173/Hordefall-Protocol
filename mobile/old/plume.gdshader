shader_type spatial;
render_mode unshaded, cull_back, blend_mix, depth_draw_never;

// One batch per layer. Instance data = age, spin, heat and density.
uniform int layer;
uniform vec3 focus;
uniform vec3 tone=vec3(1.);
varying vec4 data;
varying vec3 sample_pos;
varying vec2 offset;
void vertex(){
	data=INSTANCE_CUSTOM;
	float t=data.x;
	float a=data.y*31.4;
	vec3 v=VERTEX*2.;
	float wobble=sin(v.x*4.+v.y*2.1+a+3.3*t)*cos(v.z*3.7+a-2.5*t);
	float fold=sin(dot(v,vec3(5.,-4.,6.))+a+2.*t);
	sample_pos=v;
	v*=1.+.171*wobble+.097*fold;
	if (layer==2){
		// A broad foot, a folded tip and a lateral curl as the tongue rises.
		float h=clamp(v.y*.5+.5,0.,1.);
		v.xz*=1.24-h*.88;
		v.x+=h*h*(.57*sin(t*5.6+a)+.27);
		v.z+=h*h*.31*cos(a-t*4.6);
		v.y+=h*h*(.42+.279*wobble);
	}
	VERTEX=v*.5;
	vec3 eye=(MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz;
	offset=eye.xy-(VIEW_MATRIX*vec4(focus,1.)).xy;
}
void fragment(){
	float t=data.x;
	float a=data.y*31.4;
	float heat=data.z;
	vec3 v=sample_pos;
	vec3 face=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
	if(dot(face,VIEW)<0.)face=-face;
	float edge=clamp(dot(normalize(NORMAL),VIEW),0.,1.);
	float curl=sin(v.x*5.+v.y*4.-t*5.+a)*cos(v.z*5.6+v.y*2.8+t*3.+a);
	float light=clamp(dot(face,vec3(-.46,.75,.48))*.5+.5,0.,1.);
	float reveal=smoothstep(.49,1.42,length(offset*vec2(1.,.8)));
	// Many puffs lie over each other, so smoke leaves the hero nearly clear.
	if(layer==0 || layer==3)reveal=smoothstep(.8,2.05,length(offset*vec2(1.,.78)))-.12;
	float opacity=data.w*(.13+.87*reveal)*smoothstep(.0,.28,edge);
	if(layer==3){
		float h=clamp(.22+light*.53+.12*curl+.21*t,0.,1.);
		ALBEDO=mix(vec3(.19,.144,.126),vec3(.84,.66,.419),h)*tone;
		ALPHA=opacity*(1.-smoothstep(.33,1.,t))*(.47+.53*edge);
	}else if(layer==0){
		float ash=clamp(.075+light*.57+.15*edge+.15*curl+.17*t,0.,1.);
		vec3 smoke=mix(vec3(.047,.043,.056),vec3(.55,.508,.45),ash);
		float firelight=(1.-smoothstep(.09,.75,t))*heat;
		float rim=clamp(.55-.54*v.y+.18*curl,0.,1.);
		smoke+=firelight*rim*rim*vec3(.74,.257,.051);
		ALBEDO=smoke;
		ALPHA=opacity*(1.-smoothstep(.23,1.,t))*(.63+.37*edge);
	}else{
		float hot=heat+.17*edge+.195*curl-.21*v.y+.11*light-.71*t;
		hot-=.117*(1.-light);
		hot=mix(hot,floor(hot*7.)/7.,.28);
		if(layer==2)hot+=.11-.14*v.y;
		vec3 fire=mix(vec3(.27,.078,.053),vec3(.91,.147,.024),smoothstep(.03,.34,hot));
		fire=mix(fire,vec3(1.,.477,.046),smoothstep(.30,.63,hot));
		fire=mix(fire,vec3(1.,.855,.204),smoothstep(.59,.84,hot));
		fire=mix(fire,vec3(1.,.985,.758),smoothstep(.83,1.13,hot));
		fire=mix(fire,vec3(.142,.096,.079),smoothstep(.51,.95,t)*smoothstep(.0,.6,v.y));
		ALBEDO=fire;
		ALPHA=opacity*(1.-smoothstep(.54,1.,t))*(.59+.41*edge);
	}
}

