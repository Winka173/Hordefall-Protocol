// Lamps, windows, fires, blasts and muzzle flashes as one short list of pools.
// Ground, mist and smoke read the same list, so a lamp lights the road under
// it, the fog around it and the smoke drifting past without a light node each.
#define POOLS 14
uniform vec4 pool_at[POOLS];   // x, height, z, reach
uniform vec4 pool_tint[POOLS]; // rgb times energy, share that reflects in water
uniform int pool_count;
uniform vec4 beam_at;          // torch: x, z, reach, energy
uniform vec4 beam_dir;         // torch: heading x, z, cosine of the half angle, unused

vec3 pooled(vec2 p){
	vec3 sum=vec3(0.);
	for(int i=0;i<pool_count;i++){
		vec2 q=p-pool_at[i].xz;
		float d=dot(q,q)/(pool_at[i].w*pool_at[i].w);
		if(d<1.)sum+=pool_tint[i].rgb*(1.-d)*(1.-d);
	}
	return sum;
}
float torch(vec2 p){
	vec2 q=p-beam_at.xy;
	float d=length(q)+.001;
	float cone=smoothstep(beam_dir.z-.03,beam_dir.z+.10,dot(q/d,beam_dir.xy));
	return beam_at.w*cone*smoothstep(.1,1.1,d)*(1.-smoothstep(beam_at.z*.55,beam_at.z,d));
}
// The camera is orthographic: a lamp at height h mirrors 1.219 h down the screen.
vec3 mirrored(vec2 p){
	vec3 sum=vec3(0.);
	for(int i=0;i<pool_count;i++){
		if(pool_tint[i].w<=0.)continue;
		vec2 q=p-pool_at[i].xz-vec2(0.,pool_at[i].y*1.219);
		sum+=pool_tint[i].rgb*pool_tint[i].w*(exp(-q.x*q.x*14.-q.y*q.y*1.5)*2.2+exp(-q.x*q.x*1.6-q.y*q.y*.35)*.34);
	}
	return sum;
}
