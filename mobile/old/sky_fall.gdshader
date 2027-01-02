shader_type spatial;
render_mode world_vertex_coords, unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// Rain, snow, ash, dust and spores share one mesh and one draw call. Every
// quad finds its own place around the camera, so nothing is updated on the CPU.
// VERTEX is the random home of a quad, UV its corner, UV2 its random pair.
uniform vec3 speed=vec3(-2.,-17.,.6);
uniform vec2 size=vec2(.022,.62);
uniform vec4 tint : source_color=vec4(.7,.8,.9,.5);
uniform float amount=0.;
uniform float splash=0.;
uniform float streak=1.;
uniform float sway=0.;
uniform float glow=0.;
uniform vec4 shelter;
uniform vec2 shelter_axis=vec2(1.,0.);
varying vec2 corner;
varying float fade;
varying flat vec2 kind;
const vec3 BOX=vec3(42.,14.,34.);
float hash(vec2 p){return fract(sin(dot(p,vec2(41.7,289.3)))*4571.31);}
void vertex(){
	vec3 eye=INV_VIEW_MATRIX[3].xyz;
	vec3 ray=-INV_VIEW_MATRIX[2].xyz;
	vec2 focus=(eye+ray*((eye.y-.85)/max(.2,-ray.y))).xz;
	vec3 right=INV_VIEW_MATRIX[0].xyz;
	vec3 up=INV_VIEW_MATRIX[1].xyz;
	bool ground=COLOR.r>.5;
	vec3 home=VERTEX*BOX;
	vec3 p;
	corner=UV*2.-1.;
	fade=0.;
	kind=vec2(ground?1.:0.,UV2.x);
	float seen=ground?splash:amount;
	if(ground){
		// A drop lands somewhere new on every beat.
		float beat=TIME*(2.1+UV2.x)+UV2.y*7.;
		vec2 jump=vec2(hash(VERTEX.xz+floor(beat)),hash(VERTEX.zx-floor(beat)));
		p=vec3(jump.x*BOX.x,.05,jump.y*BOX.z);
		p.xz=mod(p.xz-focus,BOX.xz)-BOX.xz*.5+focus;
		float t=fract(beat);
		fade=(1.-t)*step(UV2.y,seen);
		p+=(right*corner.x*(.07+.13*t)+vec3(0.,1.,0.)*(corner.y*.5+.5)*(.12+.16*t))*(.7+.6*UV2.x);
	}else{
		vec3 v=speed*(.82+.36*UV2.x);
		p=home+v*TIME;
		p.x+=sway*sin(TIME*(.9+UV2.x)+UV2.y*30.);
		p.z+=sway*cos(TIME*(.7+UV2.y)+UV2.x*30.);
		p.xz=mod(p.xz-focus,BOX.xz)-BOX.xz*.5+focus;
		p.y=mod(p.y,BOX.y);
		fade=step(UV2.y,seen)*smoothstep(0.,.5,p.y)*(1.-smoothstep(BOX.y-2.,BOX.y,p.y));
		vec3 along=up;
		vec3 across=right;
		if(streak>.5){
			along=normalize(v);
			across=normalize(cross(along,ray));
		}else{
			float a=TIME*(UV2.x-.5)*3.+UV2.y*40.;
			along=up*cos(a)+right*sin(a);
			across=right*cos(a)-up*sin(a);
		}
		p+=(across*corner.x*size.x+along*corner.y*size.y)*(.6+.8*UV2.x);
		if(glow>0.)fade*=.45+.55*sin(TIME*1.7+UV2.y*50.);
	}
	// Nothing falls through the roof the player stands under.
	vec2 q=p.xz-shelter.xy;
	q=vec2(dot(q,shelter_axis),dot(q,vec2(-shelter_axis.y,shelter_axis.x)));
	if(shelter.z>0. && all(lessThan(abs(q),shelter.zw)))fade=0.;
	VERTEX=p;
	if(fade<=.001)VERTEX=vec3(0.,-60.,0.);
}
void fragment(){
	float a;
	if(kind.x>.5){
		// Three short spikes of a crown, never a ring.
		float x=abs(corner.x);
		float y=corner.y*.5+.5;
		float spike=max(1.-abs(x-.72*y)*7.,(1.-x*9.)*step(y,.8));
		a=clamp(spike,0.,1.)*(1.-y*.6);
	}else if(streak>.5){
		a=(1.-abs(corner.x))*smoothstep(-1.,.7,-corner.y)*smoothstep(1.,.9,-corner.y);
	}else{
		// Ragged flakes, each cut a little differently.
		float w=atan(corner.y,corner.x);
		float r=length(corner);
		a=smoothstep(1.,.45,r*(1.+.26*sin(w*3.+kind.y*20.)+.17*sin(w*5.-kind.y*9.)));
	}
	ALBEDO=tint.rgb;
	ALPHA=a*tint.a*fade;
}
