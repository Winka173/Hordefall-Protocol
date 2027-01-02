shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform, fog_disabled;
#include "res://old/air_pools.gdshaderinc"
// Three sheets of one mesh, thick near the ground and thin above. Feet and
// wheels sink in while heads stay clear. The sheets open around the player and
// after a blast, then close again. UV2.x is the height share of the sheet.
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform sampler2D field : repeat_enable, filter_linear_mipmap;
// Set by weather.gd: night share, fog density, fog colour, base 0 for the high haze.
uniform float night;
uniform float density;
uniform vec3 tint=vec3(.5);
uniform vec2 wind;
uniform float base=1.;
uniform float flat_out;
// Heights of a planned map. The sheets thin out where the ground climbs to them,
// or a bank would cut them off in a hard line.
uniform sampler2D relief : repeat_disable, filter_linear;
uniform float pace;
uniform vec2 turn=vec2(1.,0.);
varying flat float lift;
// Set by air.gd.
uniform float dark;
uniform float thick=.6;
uniform float sheets=3.;
uniform vec3 day_tint=vec3(.60,.62,.58);
uniform vec3 night_tint=vec3(.20,.27,.40);
uniform vec2 drift;
uniform float clock;
uniform vec4 parts[8]; // x, z, radius, strength
uniform vec4 grade;    // tint and strength of the present danger
varying vec2 ground;
varying flat float level;
void vertex(){
	vec4 w=MODEL_MATRIX*vec4(VERTEX,1.);
	ground=w.xz;
	level=UV2.x;
	lift=w.y;
	VERTEX=(VIEW_MATRIX*w).xyz;
}
void fragment(){
	float body=clamp(thick*base+density*.9,0.,1.6);
	vec2 slide=drift*(.7+.5*level);
	vec2 p=ground-slide;
	float broad=texture(field,p*vec2(.013,.019)+level*.31).r;
	float curl=texture(field,p*vec2(.034,.047)+vec2(broad*.09,level*.17-clock*.003)).g;
	float fine=texture(field,p*vec2(.083,.112)-slide*.02+curl*.05).b;
	float bank=broad*.55+curl*.32+fine*.13;
	// Long tatters, with real gaps between the banks.
	float veil=smoothstep(.42-.13*body,.74-.10*body,bank+.05-.05*level);
	// Weather fog fills the gaps until only soft swells are left.
	veil=mix(veil,.52+.30*bank,clamp(density*.95,0.,.72));
	// Thinner over the street. A planned map has roads all over, so it stays even.
	float verge=flat_out>0.?4.4:abs(dot(ground,vec2(-.65,.76)));
	veil*=.72+.42*smoothstep(3.4,8.5,verge);
	float open=1.;
	for(int i=0;i<8;i++){
		if(parts[i].w<=0.)continue;
		float d=length(ground-parts[i].xy)/parts[i].z;
		open*=1.-parts[i].w*(1.-smoothstep(.30,1.05,d+(curl-.5)*.55));
	}
	float side=length((SCREEN_UV-.5)*vec2(1.18,1.));
	float fringe=smoothstep(.10,.60,side);
	float a=veil*body*(.17+.24*fringe*base)*open*(1.-.45*level);
	// A dry clear day has air one can see through. The banks belong to fog,
	// swamps and the dark, and they stay at the rim of the picture.
	a*=mix(mix(.10+.20*fringe,1.,clamp(density*1.7+max(0.,thick-.85)*.9,0.,1.)),.34+.40*fringe,dark*(1.-clamp(density*1.7,0.,1.)));
	vec3 color=mix(mix(day_tint,night_tint,dark),tint*1.25,clamp(density*1.7,0.,.85))*(.86+.34*curl);
	vec3 lit=pooled(ground)*(.40+.8*bank)+vec3(1.,.93,.74)*torch(ground)*(.16+.26*bank);
	color+=lit*(.55+.45*dark);
	// Lamps thicken the air they shine through.
	a+=clamp(dot(lit,vec3(.34)),0.,.8)*body*.24*veil*open;
	if(base>.5 && (level>.9 || sheets<1.5)){
		// The top sheet also carries the vignette and the danger tint.
		float rim=mix(.12,.30,dark)*fringe*(.6+.4*min(1.,body));
		vec3 deep=mix(vec3(.10,.115,.12),vec3(.030,.045,.075),dark);
		float total=a+rim*(1.-a);
		color=mix(deep,color,a/max(total,.001));
		a=total;
		float g=grade.a*(.05+.62*fringe);
		float all=a+g*(1.-a);
		color=mix(color,grade.rgb,g/max(all,.001));
		a=all;
	}
	if(pace>0.){
		vec2 at=vec2(ground.x*turn.x+ground.y*turn.y,-ground.x*turn.y+ground.y*turn.x)/pace/vec2(textureSize(relief,0))+.5;
		a*=1.-smoothstep(.03,lift*.92,texture(relief,at).r);
	}
	ALBEDO=color;
	ALPHA=clamp(a,0.,.86);
}
