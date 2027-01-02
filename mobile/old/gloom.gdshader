shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, depth_test_disabled, fog_disabled, shadows_disabled;
// Darkness under one roof. The sheet hangs over the house, every pixel looks up
// the floor it covers, and the torch cuts its cone out of it.
uniform vec2 home;
uniform vec2 turn=vec2(1.,0.); // cosine and sine from the world to the house
uniform vec2 room=vec2(3.6,2.72);
uniform float base=0.;
uniform vec2 eye;
uniform vec2 aim=vec2(1.,0.);
uniform float reach=9.;
uniform float amount=0.;
uniform float flash=0.;
uniform vec3 tint : source_color=vec3(.035,.05,.105);
varying vec3 at;
void vertex(){at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec3 way=-normalize(INV_VIEW_MATRIX[2].xyz);
	vec2 p=(at+way*((at.y-base-.5)/-way.y)).xz;
	vec2 q=p-home;
	q=abs(vec2(q.x*turn.x-q.y*turn.y,q.x*turn.y+q.y*turn.x));
	vec2 edge=smoothstep(room+.12,room-.22,q);
	vec2 d=p-eye;
	float far=length(d);
	float facing=dot(d/max(far,.01),aim);
	float cone=smoothstep(.83,.965,facing)*smoothstep(reach+.9,reach-.8,far)*mix(1.,.62,clamp(far/9.,0.,1.));
	// A body reaches up the picture, so the pool around the hero does as well.
	float near=smoothstep(1.9,.45,length(vec2(d.x,d.y<0.?min(0.,d.y+1.5):d.y)));
	float lit=clamp(max(cone,near)+flash,0.,1.);
	ALBEDO=tint;
	ALPHA=amount*edge.x*edge.y*(1.-lit);
}
