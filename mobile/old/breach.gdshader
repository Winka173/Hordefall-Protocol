shader_type spatial;
render_mode specular_disabled;
#include "res://old/art/paint.gdshaderinc"
#include "res://old/vehicle.gdshaderinc"
uniform vec2 axis;
uniform vec2 anchor;
uniform int count;
uniform bool detached=false;
uniform mat4 assembled;
uniform vec4 piece;
uniform float fracture;
uniform vec4 cuts[20];
uniform vec4 strikes[20];
varying vec3 local;

void vertex(){
	vec2 uv_out;
	vec4 swatch_out;
	hull=VERTEX;
	facing=NORMAL;
	map_paint(VERTEX,NORMAL,base_coat(COLOR),uv_out,swatch_out);
	paint_uv=uv_out;
	swatch=swatch_out;
	paint_up=(MODEL_MATRIX*vec4(NORMAL,0.)).y;
	vec3 p = ((detached ? assembled : MODEL_MATRIX)*vec4(VERTEX,1.)).xyz;
	vec2 d=p.xz-anchor;
	local=vec3(dot(d,axis), p.y, dot(d,vec2(-axis.y,axis.x)));
}

// World-locked fracture. The ejected piece uses the complementary side of
// the very same irregular edge, even while it rotates away from the hull.
float tear(vec3 p, vec4 box, float seed, float grit){
	vec2 off=p.xz-box.xy;
	vec2 phase=p.xz+vec2(p.y*.81,-p.y*.95);
	float size=min(box.z,box.w);
	float strength=clamp(size*.48,.28,.71);
	vec2 warp=sin(phase.yx*3.13+vec2(seed,seed*2.13));
	warp+=.49*sin(phase.yx*7.51+vec2(seed*3.36,seed*1.19));
	warp+=.29*abs(fract(phase.yx*2.72+seed)*2.-1.);
	vec2 q=abs(off+warp*strength*.46)-box.zw;
	float bevel=size*.51;
	q+=vec2(bevel);
	float d=length(max(q,vec2(0.)))+min(max(q.x,q.y),0.)-bevel;
	float tooth=abs(fract(dot(p,vec3(1.93,2.89,-1.56))+seed)*2.-1.);
	d+=strength*(.23*(tooth-.5)+.23*(grit-.5)+.22*sin(p.y*4.7+seed));
	if(p.y>2.54)d-=.13+(p.y-2.54)*.12;
	return d-.057;
}
void fragment(){
	float shade=1.;
	float grain=fract(sin(dot(floor(local*10.),vec3(13.71,22.39,7.13)))*51.21);
	if(detached){
		if(any(greaterThan(abs(local.xz-piece.xy),piece.zw+vec2(1.64))))discard;
		if(tear(local,piece,fracture,grain)>0.)discard;
	}
	for(int i=0;i<count;i++){
		vec4 box=cuts[i];
		vec4 shot=strikes[i];
		if(shot.w>.5){
			if(any(greaterThan(abs(local.xz-box.xy),box.zw+vec2(1.64))))continue;
			float d=tear(local,box,shot.w,grain);
			if(d<0.)discard;
			shade=min(shade,mix(.15,1.,smoothstep(.038,.27+grain*.27,d)));
		}else{
			float g=length(vec3(local.xz-shot.xy,local.y-1.24))+.09*grain;
			if(g<shot.z*.58)discard;
			shade=min(shade,mix(.25,1.,smoothstep(.02,shot.z*1.51,g)));
		}
	}
	ALBEDO=paint_surface(settle(livery(COLOR)))*shade;
	ROUGHNESS=1.;
}
