shader_type spatial;
render_mode unshaded;
// The ground is a solid sheet, so a room below it can never be drawn in place.
// The play camera is orthographic: sliding a vertex towards it along the view
// ray keeps its picture. The whole cellar is squeezed into a thin slab above
// the floor boards, and everything outside the hatch opening is discarded.
uniform vec2 anchor;
uniform vec2 axis;
uniform vec2 opening;
uniform vec3 lantern;
uniform float lid=.15;
varying vec2 seen;
varying vec3 at;

void vertex(){
	vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	vec3 look=-normalize(INV_VIEW_MATRIX[2].xyz);
	float back=(lid-p.y)/min(look.y,-.05);
	vec3 top=p+look*back;
	vec2 d=top.xz-anchor;
	seen=vec2(dot(d,axis),dot(d,vec2(-axis.y,axis.x)));
	at=p;
	vec3 slab=top-look*back*.02;
	POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(slab,1.);
}

void fragment(){
	if(any(greaterThan(abs(seen),opening)))discard;
	float grain=fract(sin(dot(floor(at*22.),vec3(13.7,22.4,7.1)))*51.2);
	float near=1./(1.+1.5*dot(at-lantern,at-lantern));
	vec3 tint=pow(COLOR.rgb,vec3(1.8))*(.88+.2*grain);
	vec3 glow=vec3(.26,.25,.3)+vec3(2.9,2.05,1.2)*near;
	// The rim throws a shadow over the first hand of the walls.
	ALBEDO=tint*glow*mix(1.,.72,smoothstep(-.45,0.,at.y));
}
