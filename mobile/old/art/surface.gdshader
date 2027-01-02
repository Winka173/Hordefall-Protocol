shader_type spatial;
render_mode specular_disabled;
#include "res://old/art/paint.gdshaderinc"
// Plants, marked by less than full alpha in outdoor batches. See breeze.gd.
uniform bool sways=false;
// Under 1 for the dead: they sink towards the ground so the living stand out.
uniform float paint_rest=1.;
global uniform vec4 sky_wind;    // direction x z, force, clock
global uniform vec4 sky_push0;   // where x z, seconds since, size
global uniform vec4 sky_push1;
global uniform vec4 sky_push2;
global uniform vec4 sky_walk;    // the hero x z, reach, force
// Trees torn out by blasts, see timber.gd.
uniform int felled_count=0;
uniform vec4 felled_box=vec4(0.);
uniform vec4 felled[40];         // root x z, way, turned by
uniform vec4 felled_more[40];    // reach, height, kind of tree + burnt, ground
// The shock runs outwards, throws the plant over, and it swings back.
vec2 shove(vec4 b,vec2 w){
	if(b.w<=0.){return vec2(0.);}
	vec2 d=w-b.xy;
	float far=length(d)+.01;
	float t=b.z-far/34.;
	float reach=7.+12.*b.w;
	if(t<=0. || far>reach){return vec2(0.);}
	return d/far*b.w*(1.-far/reach)*(t<.07?t/.07:exp(-(t-.07)*2.6)*cos((t-.07)*8.5));
}
vec3 bend(vec3 w){
	float h=max(w.y,0.);
	float phase=sky_wind.w*1.5-dot(w.xz,sky_wind.xy)*.5;
	vec2 d=sky_wind.xy*sky_wind.z*(.2+.3*sin(phase)+.14*sin(phase*2.7+w.x*.6));
	d+=vec2(sin(sky_wind.w*6.+w.x*3.1),cos(sky_wind.w*5.3+w.z*2.7))*.06*sky_wind.z;
	d+=2.2*(shove(sky_push0,w.xz)+shove(sky_push1,w.xz)+shove(sky_push2,w.xz));
	if(h<1.3){
		vec2 q=w.xz-sky_walk.xy;
		float gap=length(q)+.01;
		d+=q/gap*sky_walk.w*max(0.,1.-gap/max(sky_walk.z,.01))*1.3;
	}
	d*=.5*min(h,.6)+.06*h+.018*h*h;
	return vec3(d.x,-min(dot(d,d)/(2.*max(h,.1)),h*.55),d.y);
}
// Turns a vertex over with its tree. Gives back how burnt it is, -1 when it stands.
// "hot" is how much of it still glows, and one that burns upright keeps swaying.
float topple(inout vec3 w,float tone,out float hot){
	hot=0.;
	if(felled_count==0 || any(lessThan(w.xz,felled_box.xy)) || any(greaterThan(w.xz,felled_box.zw))){return -1.;}
	int mine=-1;
	float best=1.;
	for(int i=0;i<felled_count;i++){
		float d=distance(w.xz,felled[i].xy)/felled_more[i].x;
		// Each kind of tree has its own alpha, so a neighbour is left standing.
		if(d<best && abs(tone-(.1+.012*floor(felled_more[i].z)))<.005){best=d;mine=i;}
	}
	if(mine<0){return -1.;}
	vec4 a=felled[mine];
	vec4 b=felled_more[mine];
	if(w.y-b.w>b.y*1.25){return -1.;}
	hot=floor(a.w*.25)*.1;
	a.w=mod(a.w,4.);
	float burnt=fract(b.z);
	// The crown burns away first.
	w.xz=a.xy+(w.xz-a.xy)*(1.-.42*smoothstep(.55,.98,burnt));
	if(a.w<.001){
		w+=bend(w);
		return burnt;
	}
	vec2 way=vec2(cos(a.z),sin(a.z));
	vec2 off=w.xz-a.xy;
	float along=dot(off,way);
	float h=w.y-b.w;
	float c=cos(a.w);
	float s=sin(a.w);
	w.xz=a.xy+off+way*(along*c+h*s-along);
	// Branches under the trunk are pressed flat, the rest rests on them.
	float up=h*c-along*s;
	w.y=b.w+(up<0.?.03+.02*fract(h*7.3):up*(1.-.3*s)+.12*s);
	return burnt;
}
varying float ember;
// Round growths have no one side: they pick theirs again for every pixel.
varying vec3 paint_at;
varying vec3 paint_side;
void vertex(){
	ember=0.;
	vec2 uv_out;
	vec4 swatch_out;
	map_paint(VERTEX,NORMAL,COLOR.rgb,uv_out,swatch_out);
	paint_uv=uv_out;
	paint_at=VERTEX;
	paint_side=NORMAL;
	swatch=swatch_out;
	paint_up=(MODEL_MATRIX*vec4(NORMAL,0.)).y;
	COLOR.rgb=settle(COLOR.rgb);
	if(sways && COLOR.a<.9){
		// Back into the space of the batch. Turned and evenly scaled is all there is.
		mat3 m=mat3(MODEL_MATRIX);
		vec3 at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
		vec3 to=at;
		float hot;
		float burnt=topple(to,COLOR.a,hot);
		ember=hot*(.35+.65*fract(sin(dot(floor(at*2.3),vec3(12.7,31.1,7.3)))*437.))*(.75+.25*sin(sky_wind.w*7.+at.x*4.+at.y*5.));
		if(burnt<0.){to+=bend(at);}
		else{COLOR.rgb=mix(COLOR.rgb,vec3(.035,.028,.024),burnt*.8);}
		VERTEX+=(to-at)*m/dot(m[0],m[0]);
	}
}
void fragment(){
	if(paint_role==3 || paint_role==5){
		vec3 n=abs(paint_side);
		vec2 at=n.y>max(n.x,n.z)?paint_at.xz:vec2(n.x>n.z?paint_at.z:paint_at.x,-paint_at.y);
		ALBEDO=paint_spot(COLOR.rgb,at/(.65*paint_grain)+vec2(.41,.37));
	}
	else{ALBEDO=paint_surface(COLOR.rgb);}
	ROUGHNESS=1.;
	if(paint_role>0 && paint_role!=4){EMISSION=paint_glow(ALBEDO,NORMAL,VIEW,vec4(.27,.38,.69,.12+.55*sky_dark));}
	EMISSION+=vec3(1.,.27,.04)*ember*.8;
	// Growths drawn with less than full alpha carry their own light.
	if(paint_role==3 || paint_role==5){EMISSION+=COLOR.rgb*(1.-COLOR.a)*(.24+.46*clamp(NORMAL.y*.7+NORMAL.z*.5,0.,1.));}
	ALBEDO*=paint_rest;
	EMISSION*=paint_rest*paint_rest;
}
