shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
#include "res://old/air_pools.gdshaderinc"
uniform bool painted;
uniform sampler2D soil_sheet : source_color, filter_linear_mipmap, repeat_disable;
uniform bool station;
uniform float service_end;
uniform vec3 bypass;
uniform bool runway;
uniform bool fort;
uniform float night;
// Light on the ground, split in cloud shadow and open sky.
uniform vec3 shade=vec3(.275,.324,.377);
uniform vec3 shine=vec3(.545,.537,.477);
uniform vec4 cover;
uniform float wet;
varying vec3 sheen;
uniform vec4 turf;
uniform vec4 dust;
uniform vec4 yard;
uniform vec3 yard_tint;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform sampler2D scars : repeat_disable, filter_nearest;
// Maps with a plan of their own, see area.gd. Unset on every older layout.
uniform float pace;
uniform sampler2D relief : repeat_disable, filter_linear;
uniform sampler2D plan : repeat_disable, filter_linear; // distance to tar, soil, paving
uniform sampler2D shore : repeat_disable, filter_linear;
uniform sampler2D zones : repeat_disable, filter_nearest;
uniform vec2 plan_size;
uniform vec3 track_tint=vec3(1.); // a tint for the dirt roads of a plan
uniform vec2 turn=vec2(1.,0.); // cosine and sine from the drawing to the world
vec2 drawn(vec2 v){return vec2(v.x*turn.x+v.y*turn.y,v.y*turn.x-v.x*turn.y);}
uniform vec2 zone_size;
varying vec2 damage;
varying vec2 world;
uniform bool lean; // low setting: no hairlines, stains or roots
varying float cloud;
varying vec3 lie; // rise of a hill towards x and z, and its height
// Ground as in the references: cut patches of a few flat tones, strokes and
// cracks kept faint, so that people are the sharpest thing in view.
uniform bool soft=false;
varying vec3 truth; // what lamps bring back: true colour over night colour
void vertex(){
	vec2 uv=VERTEX.xz/48.0;
	vec2 at=(uv*256.+128.5)/257.;
	if(pace>0.)at=(drawn((MODEL_MATRIX*vec4(VERTEX,1.)).xz)/pace+.5*vec2(textureSize(scars,0)))/vec2(textureSize(scars,0));
	vec2 data=textureLod(scars,at,0.).rg;
	float v=round(data.r*255.);
	VERTEX.y=(v<192.?-v:256.-v)*.004;
	damage=vec2(VERTEX.y,data.g);
	lie=vec3(0.);
	if(pace>0.){
		float up=textureLod(relief,at,0.).r;
		VERTEX.y+=up;
		vec2 px=1./vec2(textureSize(relief,0));
		vec2 fall=vec2(textureLod(relief,at+vec2(px.x,0.),0.).r-textureLod(relief,at-vec2(px.x,0.),0.).r,textureLod(relief,at+vec2(0.,px.y),0.).r-textureLod(relief,at-vec2(0.,px.y),0.).r)*.5/pace;
		lie=vec3(fall.x*turn.x-fall.y*turn.y,fall.x*turn.y+fall.y*turn.x,up);
	}
	else{
		if(abs(VERTEX.x)>23.99)VERTEX.x*=4.48;
		if(abs(VERTEX.z)>23.99)VERTEX.z*=4.48;
	}
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xz;
}
float n(vec2 p){
	return texture(grain,p/256.).r;
}
// A border like cut paper: one tone or the other, a hand wide in between.
float snip(float v,float at){return soft?smoothstep(at-.022,at+.022,v):smoothstep(at-.013,at+.013,v);}
// Hairline: the places where a smooth noise passes one value.
float hair(float v,float at,float wide){return lean?0.:(soft?.62:1.)*(1.-smoothstep(wide*.4,wide,abs(v-at)));}
float hash(vec2 c){return fract(sin(dot(c,vec2(12.9898,78.233)))*43758.547);}
// Tar as it is mended: long flat tones, square repairs with a sealed rim, cracks.
vec3 tarred(vec3 base,vec2 road,vec2 p,float patch,float flecks){
	vec3 c=base*(.97+.06*snip(n(p*.12+vec2(3.))*.7+n(p*.5)*.3,.5)+.05*(flecks-.5));
	vec2 q=road/vec2(5.3,3.1);
	vec2 id=floor(q);
	float h=hash(id);
	if(h>.70){
		vec2 half_=vec2(.16+.26*fract(h*7.),.15+.22*fract(h*13.));
		vec2 d=(abs(fract(q)-.5)-half_)*vec2(5.3,3.1);
		float inside=max(d.x,d.y)+.05*(patch-.5);
		c*=1.+(fract(h*31.)>.4?-.13:.10)*(1.-smoothstep(-.02,.02,inside));
		c*=1.-.24*(1.-smoothstep(.02,.05,abs(inside)));
	}
	if(lean)return c;
	return c*(1.-.30*hair(n(p*.62+vec2(29.)),.5,.010)*snip(n(p*.23+vec2(13.)),.57));
}
// Keep lane paint, service roads, runway markings and the terrain height field
// authoritative. Only the underlying surface receives the painted aggregate.
vec3 ground_art(vec3 base,vec2 road,vec2 cell,vec2 tile_size,float mean,float amount){
	vec2 tile=road/tile_size+vec2(.53,.77);
	tile+=vec2(.057,.038)*sin(tile.yx*3.61+tile*.64);
	vec2 uv=1.-abs(mod(tile,2.)-1.);
	vec3 texel=textureLod(soil_sheet,.5*cell+.02+.46*uv,1.1).rgb;
	float value=dot(texel,vec3(.30,.59,.11));
	// The sheet only breathes under the big patches. Grain here hides people.
	return max(vec3(.001),base*(1.+.15*amount*(value/mean-1.))+.04*(texel-value));
}
// Which floor lies here. Laid floors keep their straight edge, soft ones wear
// into each other. seam_of is the distance past the edge of a laid floor.
void floored(vec2 pl,vec2 drift_at,out vec4 zone,out float seam_of){
	vec2 grid=vec2(textureSize(zones,0));
	vec2 at=(pl/zone_size+.5)*grid-.5;
	ivec2 c=ivec2(floor(at));
	vec2 f=at-floor(at);
	ivec2 last=ivec2(grid)-1;
	vec4 best=texelFetch(zones,clamp(c,ivec2(0),last),0);
	bool same=best==texelFetch(zones,clamp(c+ivec2(1,0),ivec2(0),last),0)&&best==texelFetch(zones,clamp(c+ivec2(0,1),ivec2(0),last),0)&&best==texelFetch(zones,clamp(c+ivec2(1),ivec2(0),last),0);
	int kind=int(best.a*8.);
	float hard=kind==0||kind==5||kind==7?0.:1.;
	seam_of=9.;
	if(!same){
		// A border runs here. A soft look at sixteen squares takes the steps out
		// of it; four equal squares always win such a vote, so nothing jumps.
		vec4 wx=vec4((1.-f.x)*(1.-f.x)*(1.-f.x),4.+3.*f.x*f.x*(f.x-2.),0.,f.x*f.x*f.x)/6.;
		vec4 wy=vec4((1.-f.y)*(1.-f.y)*(1.-f.y),4.+3.*f.y*f.y*(f.y-2.),0.,f.y*f.y*f.y)/6.;
		wx.z=1.-wx.x-wx.y-wx.w;
		wy.z=1.-wy.x-wy.y-wy.w;
		vec4 laid[4];
		vec4 votes=vec4(0.);
		int count=0;
		hard=0.;
		for(int i=0;i<16;i++){
			ivec2 o=ivec2(i&3,i>>2);
			vec4 t=texelFetch(zones,clamp(c+o-1,ivec2(0),last),0);
			int k=int(t.a*8.);
			if(k==0||k==5||k==7)continue;
			float w=wx[o.x]*wy[o.y];
			hard+=w;
			int j=0;
			while(j<count&&laid[j]!=t)j++;
			if(j==count){
				if(count==4)continue;
				laid[count++]=t;
			}
			votes[j]+=w;
		}
		float top=0.;
		for(int i=0;i<count;i++)if(votes[i]>top){top=votes[i];best=laid[i];}
		if(hard>.02&&hard<.98)seam_of=(hard-.5)*zone_size.x/grid.x*1.35;
	}
	if(hard>=.5){zone=best;return;}
	zone=texture(zones,(pl+drift_at)/zone_size+.5);
	int k=int(zone.a*8.);
	if(k!=0&&k!=5&&k!=7)zone=texelFetch(zones,ivec2(at+.5),0);
	k=int(zone.a*8.);
	if(k!=0&&k!=5&&k!=7)zone=vec4(0.);
}
void fragment(){
	vec2 p = world;
	float flecks=n(p*26.);
	float grit=n(p*6.);
	float patch=n(p*1.8);
	if(soft){
		flecks=mix(.5,flecks,.6);
		grit=mix(.5,grit,.75);
		patch=patch*.6+n(p*.83+vec2(5.))*.4;
	}
	vec2 road = vec2(dot(p,vec2(.76,.65)),dot(p,vec2(-.65,.76)));
	float ragged = (grit-.5)*.36 + (patch-.5)*.63 + (flecks-.5)*.12;
	float grass = n(p*.23)*.65 + n(p*.52)*.28 + patch*.07;
	// Flat tones with a cut edge, as in reference 03: meadow, straw, bare earth.
	float field=n(p*.17+vec2(31.))*.62+n(p*.46)*.31+patch*.07;
	float straw=snip(field+.05*(grit-.5),.505);
	vec3 color = mix(vec3(.375,.425,.175),vec3(.50,.475,.215),straw);
	color = mix(color,vec3(.31,.375,.15),1.-snip(field+.04*(grit-.5),.395));
	// Blades: short strokes in one direction, a tone darker or lighter.
	float blade=n(p*vec2(9.,3.4)+vec2(17.));
	color*=1.+(soft?.45:1.)*(.13*(1.-snip(blade,.34))-.17*snip(blade,.64));
	color = mix(color, vec3(.50,.36,.215)*(.94+.12*snip(grit,.55)), snip(n(p*.31)*.75+patch*.25,.665)*.92);
	if(painted)color=ground_art(color,road,vec2(0.),vec2(4.75,4.9),.468,.6);
	vec3 tone=vec3(.30,.59,.11);
	if(turf.a>0.)color=mix(color,turf.rgb*(.42+1.12*dot(color,tone)),turf.a);
	// Everything that follows the straight street stays away from a planned map.
	bool planned=plan_size.x>0.;
	float across=planned ? 9. : road.y;
	float bare=0.;     // laid ground, where drifts are trodden down
	float pool_of=0.;  // open water
	float edge = abs(across)-4.7;
	bool pad = station && abs(road.x)<16.;
	if (edge<1.1+ragged*1.9+(n(p*.65)-.5)*2.0) {
		vec3 dirt=mix(vec3(.50,.345,.215),vec3(.565,.41,.265),snip(patch*.6+grit*.4,.55));
		if(painted)dirt=ground_art(dirt,road,vec2(0.,1.),vec2(4.8),.426,1.);
		if(turf.a>0.)dirt=mix(dirt,turf.rgb*(.36+1.05*dot(dirt,tone)),turf.a*.72);
		float rim=edge-1.5*ragged-.95;
		color=mix(dirt,color*(1.-.22*(1.-smoothstep(.02,.16,rim))),smoothstep(-.04,.04,rim));
	}
	// Delimit the work yards with worn aggregate and broken wheel ruts.
	if(service_end>0. && abs(road.x)>18. && abs(road.x)<service_end && edge>0.) {
		float d=abs(mod(abs(road.x)-23.1,12.)-6.);
		float wear=smoothstep(.15,.96,grass+grit*.22);
		float apron=1.-smoothstep(3.7,5.3,d+.43*ragged);
		float gate=1.-smoothstep(3.6,4.7,edge+ragged);
		vec3 soil=mix(vec3(.43,.315,.20),vec3(.52,.405,.255),snip(wear,.5));
		if(painted)soil=ground_art(soil,road,vec2(0.,1.),vec2(4.8),.426,1.);
		color=mix(color,soil,snip(apron*gate+.22*(grit-.5),.5)*.92);
		float track=abs(abs(across)-6.7);
		color*=1.-.13*(1.-smoothstep(.15,.19,abs(track-.74)+.08*(grit-.5)))*snip(apron,.5);
	}
	// Worn standing under the landmark, with a ragged outline.
	if(yard.z>0. && edge>.2){
		vec2 q=abs(road-yard.xy)-yard.zw+vec2(1.6);
		float rim=length(max(q,vec2(0.)))+min(max(q.x,q.y),0.)-1.6+1.5*ragged+(n(p*.8)-.5)*1.3;
		vec3 bed=yard_tint*vec3(1.09,.93,.73)*(.93+.17*patch-.1*grit);
		if(painted)bed=ground_art(bed,road,vec2(1.),vec2(6.1),.597,1.15);
		bed*=1.-.13*snip(patch*.4+grit*.34+n(p*.7)*.26,.60);
		color=mix(bed,color*(1.-.22*(1.-smoothstep(.02,.16,rim))),smoothstep(-.03,.03,rim));
	}
	if(edge < (pad ? .27 + ragged*.2 : ragged)) {
		color = tarred(vec3(.285,.268,.312),road,p,patch,flecks);
		if(pad){
			vec2 seams = abs(fract(road/4.+0.5)-0.5);
			color=vec3(.47,.425,.375) + (n(floor(road/4.+.5))-.5)*.026;
			if(painted)color=ground_art(color,road,vec2(1.),vec2(5.9),.597,1.31);
			color *= .78+.22*smoothstep(.002,.012,min(seams.x,seams.y));
			color *= 1.-.19*smoothstep(.715,.84,patch*.37+grit*.36+n(p*.85)*.27);
		} else {
			if(painted)color=ground_art(color,road,vec2(1.,0.),vec2(8.7,8.),.358,.55);
			float tire = abs(abs(across)-2.33);
			color *= 1.-.103*(1.-smoothstep(.071,.22,abs(tire-.8)))*smoothstep(.27,.7,n(road*vec2(.23,.68)));
			float lane = abs(mod(road.x+2.,4.)-2.);
			if(abs(across)<.082+ragged*.06 && lane<1.18 && flecks*.6+grit*.4>.19){
				color=vec3(.865,.8,.693);
			}
		}
	}
	if(abs(abs(across)-4.34)<.046 && grit>.184) color = mix(color,vec3(.824,.741,.551),.69);
	if(runway && abs(across)<4.79){
		color=vec3(.312,.302,.326)+(patch-.5)*.042;
		if(painted)color=ground_art(color,road,vec2(1.,0.),vec2(9.),.358,1.35);
		float x=abs(road.x);
		if ((x>5.0 && abs(across)<.106 && mod(x,4.)<2.2) || (x>16. && x<19.7 && abs(across)<3.9 && mod(abs(across),.82)>.35) || abs(abs(across)-4.32)<.07)
			color=mix(color,vec3(.93,.88,.71),.82-.46*grit);
		color*=1.-.23*smoothstep(.65,.84,grit)*step(abs(abs(across)-1.5),.41);
	}
	if((runway||fort) && abs(road.x)<21.+ragged && abs(across)>4.8 && abs(across)<19.+ragged){
		vec2 seam=abs(fract(road*.32)-.5);
		color=mix(vec3(.49,.447,.386),vec3(.405,.389,.37),grit)*(.79+.21*smoothstep(.002,.014,min(seam.x,seam.y)));
		color*=.86+.14*n(floor(road*.32));
		if(painted)color=ground_art(color,road,vec2(1.),vec2(6.3),.597,1.2);
		if(runway && road.y>5. && road.y<16. && abs(road.x+12.)<.08)color=vec3(.84,.62,.21);
	}
	if(planned){
		vec2 pl=drawn(p);
		vec4 zone;
		float seam_of;
		floored(pl,vec2(ragged,n(p*1.1+vec2(7.))-.5)*1.5,zone,seam_of);
		int kind=int(zone.a*8.);
		float wear=n(p*.17+vec2(3.))*.6+n(p*.49)*.4;
		float lum=dot(zone.rgb,tone);
		if(kind==0&&zone.a>.03){
			// The tint of a district colours its grass, the drawing stays.
			color=mix(color,zone.rgb/max(lum,.01)*dot(color,tone),.5);
		}else if(kind==5){
			float hi=max(zone.r,max(zone.g,zone.b));
			float s=1.-min(zone.r,min(zone.g,zone.b))/hi;
			vec3 bed=zone.rgb*zone.rgb;
			bed=mix(vec3(dot(bed,tone)),bed,.60)*1.45;
			if(zone.g>=zone.r){
				// Kitchen beds and long grass: rows a stride apart.
				float row=abs(fract(pl.y/.92+.09*(patch-.5))-.5);
				bed=mix(vec3(.27,.185,.115),bed*(.9+.4*snip(grit,.5)),1.-snip(row+.12*(grit-.5),.29));
			}else if(s<.24){
				// Gravel: single stones, light and dark, with grit between.
				float stone=n(p*8.3);
				bed*=.80+.26*snip(stone,.46)+.32*snip(stone,.60)-.22*(1.-snip(stone,.34));
			}else if(hi<.34){
				// Mud: dark and smooth, wheel furrows, water standing in the low spots.
				float low=n(p*.7+vec2(4.))*.7+patch*.3;
				float furrow=abs(fract(pl.x*.42+pl.y*.11+.35*(low-.5))-.5);
				bed*=.95+.30*snip(furrow+.1*(grit-.5),.34)-.2*(1.-snip(furrow,.12));
				bed*=1.25;
				float slop=1.-snip(low,.34);
				bed=mix(bed,vec3(.10,.115,.12),slop*.8);
				bed+=vec3(.15,.17,.18)*slop*snip(n(p*vec2(1.3,4.1)),.60);
			}else if(hi<.442){
				// Needles: thin strokes lying both ways, a cone or root here and there.
				float a=n(p*vec2(23.,6.)+p.yx*3.);
				float b=n(p.yx*vec2(21.,5.4)-p*2.7+vec2(9.));
				bed*=.90+.21*snip(a,.63)-.13*(1.-snip(b,.36));
				bed=mix(bed,bed*vec3(.70,.80,.62),snip(wear+.06*(grit-.5),.54));
				bed*=1.-.42*hair(n(p*.55+vec2(41.)),.5,.013)*snip(patch,.5);
			}else{
				// Trodden earth: pale, smooth, cracked, a few pebbles.
				bed*=.98+.13*snip(wear+.06*(grit-.5),.5)-.12*snip(n(p*.8+vec2(6.)),.62);
				bed*=1.-.26*hair(n(p*1.15+vec2(19.)),.5,.013)*snip(wear,.45);
				bed*=1.+.22*snip(n(p*7.),.80);
			}
			if(soft&&zone.b<zone.g*1.2){
				// Grass comes back wherever nobody walks, in cut patches of three
				// tones as in reference 03, with a dark lip where the turf ends.
				bed=mix(vec3(dot(bed,tone)),bed,1.12)*1.08;
				float dry=n(p*.21+vec2(12.))*.62+n(p*.57)*.26+patch*.12+.05*(grit-.5);
				float tall=n(p*.33+vec2(40.))*.6+n(p*1.05+vec2(3.))*.4+.06*(grit-.5);
				vec3 green=mix(vec3(.335,.385,.15),vec3(.435,.455,.19),snip(tall,.47));
				green=mix(green,vec3(.535,.505,.235),snip(tall,.60));
				green*=1.+.45*(.13*(1.-snip(blade,.34))-.17*snip(blade,.64));
				float turfed=snip(dry,.47);
				bed*=1.-.30*snip(dry,.445)*(1.-turfed);
				bed=mix(bed,green,turfed);
			}
			color=bed;
			bare=.7;
		}else if(kind>0){
			vec2 q=pl;
			vec2 cell=kind==1 ? vec2(1.7,1.25) : kind==2 ? vec2(.52,.46) : kind==3 ? vec2(4.6,4.1) : kind==4 ? vec2(3.1,.36) : kind==6 ? vec2(2.4,1.2) : vec2(7.3,6.1);
			vec2 tile=q/cell;
			if(kind!=3&&kind!=7)tile.x+=.5*mod(floor(tile.y),2.);
			vec2 seam=(.5-abs(fract(tile)-.5))*cell; // metres to the nearest joint
			float joint=min(seam.x,seam.y);
			float own=hash(floor(tile));
			// Poured concrete is the palest floor, a tarred yard the darkest.
			vec3 bed=zone.rgb*zone.rgb*(kind==7 ? 1.22 : kind==2 ? 1.25 : kind==4 ? 1.35 : 1.66);
			if(kind==7&&zone.b>zone.r*1.45){
				// Lake ice: dark glass, white cracks that run far, snow the wind packed.
				bed=zone.rgb*zone.rgb*1.5*(.84+.3*n(p*.19+vec2(8.)));
				float split_=max(hair(n(p*.085+vec2(2.)),.5,.0035),max(hair(n(p*.21+vec2(33.)),.5,.007),.6*hair(n(p*.7+vec2(5.)),.5,.012)*snip(patch,.55)));
				bed+=vec3(.26,.33,.35)*split_;
				float blown=n(vec2(dot(p,vec2(.9,.43))*.045,dot(p,vec2(-.43,.9))*.19)+vec2(4.))*.74+patch*.16+grit*.1;
				bed=mix(bed,vec3(.60,.68,.73)*(.92+.12*patch),.86*snip(blown,.60));
				bed=mix(bed,bed*1.35,.7*(snip(blown,.55)-snip(blown,.60)));
			}else if(kind==7){
				bed=tarred(bed,road,p,patch,flecks);
				bed*=1.-.30*(1.-smoothstep(.02,.045,joint));
			}else if(kind==2){
				// Setts: round heads with a lit shoulder and dark mortar.
				vec2 f=fract(tile)-.5;
				bed*=.90+.19*own+.17*dot(f,vec2(-.5,-.62));
				float round_=.10-length(max(vec2(.10)-seam,vec2(0.)));
				bed*=1.-.40*(1.-smoothstep(.012,.045,round_-.02*own));
			}else{
				bed*=.95+(kind==3 ? .09 : .15)*(own-.3)+.03*(flecks-.5);
				float wide=kind==3 ? .035 : kind==4 ? .02 : .022;
				bed*=1.-(kind==4 ? .6 : .46)*(1.-smoothstep(wide*.6,wide*1.5,joint));
				// The edge away from the sun catches light.
				vec2 lit=fract(tile)*cell;
				bed*=1.+.13*(1.-smoothstep(wide*1.5,wide*2.6,min(lit.x,lit.y)));
				if(kind==6){
					vec2 stud=abs(vec2(abs(seam.x-.13),mod(seam.y,.3)-.15));
					bed*=1.+.35*(1.-smoothstep(.02,.035,length(stud)));
				}
			}
			// Wear with an outline: oil where machines stood, cracks, a broken corner.
			float spill=lean?0.:n(p*.31+vec2(11.))*.6+n(p*1.1)*.4;
			if(kind!=4)bed*=1.-(kind==6 ? .3 : .11)*snip(spill,.66)-.12*snip(spill,.71);
			if(kind==6)bed=mix(bed,vec3(.27,.125,.07),.55*snip(n(p*.7)*.6+patch*.4,.57));
			if(kind<4&&kind!=2)bed*=1.-.42*hair(n(p*.48+vec2(23.)),.5,.009)*snip(own,.45);
			if(kind==4&&own>.80)bed*=.3;
			// Weeds only in joints of old floors and along their edge.
			if(kind<4)bed=mix(bed,color*.8,(1.-smoothstep(.03,.10,joint+.12*(grit-.5)))*snip(wear,.58)*.85);
			color=bed;
			bare=.8;
		}
		// A kerb where a laid floor ends: pale stone, then the shadow beside it.
		if(seam_of<9.){
			float line_=1.-smoothstep(.075,.095,abs(seam_of-.05));
			color=mix(color,vec3(.40,.385,.355)*(.9+.2*snip(patch,.5)),line_*.85);
			color*=1.-.42*(1.-smoothstep(.0,.13,abs(seam_of+.11)));
		}
		vec4 d=(.5-texture(plan,pl/plan_size+.5))*6.4;
		if(d.g<2.4){
			vec3 dirt=mix(vec3(.475,.335,.205),vec3(.405,.28,.17),snip(patch*.6+grit*.4,.54));
			if(painted)dirt=ground_art(dirt,road,vec2(0.,1.),vec2(4.8),.426,1.1);
			dirt*=track_tint;
			// Two furrows a wheel wide, sharp on the inner side.
			float rut=abs(d.g+.78)+.10*(grit-.5);
			dirt*=1.-.27*(1.-smoothstep(.17,.20,rut));
			dirt*=1.+.14*(smoothstep(.17,.20,rut)-smoothstep(.27,.30,rut));
			float rim=d.g+1.25*ragged-.12;
			float open_=smoothstep(-.035,.035,rim);
			color=mix(dirt,color*(1.-.24*(1.-smoothstep(.02,.15,rim))),open_);
			bare=max(bare,1.-open_);
		}
		if(d.b<.5){
			vec2 cell=vec2(1.35,1.1);
			vec2 tile=pl/cell;
			tile.x+=.5*mod(floor(tile.y),2.);
			vec2 seam=(.5-abs(fract(tile)-.5))*cell;
			float own=hash(floor(tile));
			vec3 bed=vec3(.415,.392,.352)*(.92+.17*own+.03*(flecks-.5));
			bed*=1.-.44*(1.-smoothstep(.013,.032,min(seam.x,seam.y)));
			if(own>.9)bed*=.86;
			color=mix(color,color*.62,(1.-smoothstep(.09,.2,d.b))*smoothstep(-.02,.06,d.b));
			color=mix(vec3(.47,.45,.41),color,smoothstep(.03,.06,d.b));
			color=mix(bed,color,smoothstep(-.13,-.10,d.b));
			bare=max(bare,1.-smoothstep(-.05,.05,d.b));
		}
		if(d.r<1.1){
			vec3 tar=tarred(vec3(.285,.268,.312),road,p,patch,flecks);
			if(painted)tar=ground_art(tar,road.yx,vec2(1.,0.),vec2(7.),.358,.55);
			tar*=1.-.10*(1.-smoothstep(.16,.22,abs(d.r+1.25)));
			// Potholes and crumbled edges.
			float rim=d.r+.30*ragged+.9*smoothstep(.76,.78,n(p*.62+vec2(17.))*.55+patch*.45);
			float stones=snip(grit,.5);
			color=mix(vec3(.35,.295,.23)*(.86+.28*stones),color,smoothstep(.24,.29,rim+.12*(grit-.5)));
			color=mix(tar*.62,color,smoothstep(.03,.06,rim));
			color=mix(tar,color,smoothstep(-.06,-.03,rim));
			bare=max(bare,1.-smoothstep(-.05,.07,rim));
		}
		float sea=(.5-texture(shore,pl/plan_size+.5).r)*6.4;
		if(sea<.5){
			float run=n(p*vec2(.35,.9)+vec2(TIME*.17,-TIME*.11))*.6+n(p*vec2(1.1,2.3)-vec2(TIME*.12,TIME*.09))*.4;
			vec3 deep=mix(vec3(.145,.215,.205),vec3(.09,.155,.178),smoothstep(0.,3.,-sea));
			deep+=.05*smoothstep(.5,.72,run)*vec3(.8,1.,.95);
			deep=mix(deep,vec3(.34,.39,.38),.32*smoothstep(.63,.7,run+.25*smoothstep(-1.6,-.2,sea)));
			pool_of=1.-smoothstep(-.12,.1,sea);
			color=mix(color,deep,pool_of);
			bare=max(bare,pool_of);
		}
	}
	if (bypass.z!=0. && road.y*bypass.z>3.99) {
		vec2 q=vec2(abs(road.x)-bypass.x,road.y*bypass.z-bypass.y)+vec2(5.);
		float strip=abs(length(max(q,vec2(0.)))+min(max(q.x,q.y),0.)-5.);
		float cut=strip+.44*ragged;
		float shoulder=smoothstep(2.36,2.42,cut+.5*ragged);
		if(road.y*bypass.z>4.66)color=mix(vec3(.50,.36,.225)*(.94+.12*snip(grit,.55)),color,shoulder);
		vec3 tar=tarred(vec3(.285,.268,.312),road,p,patch,flecks);
		if(painted)tar=ground_art(tar,road,vec2(1.,0.),vec2(7.),.358,.55);
		tar*=1.-.125*(1.-smoothstep(.03,.26,abs(strip-.73)))*patch;
		if (strip>1.497 && strip<1.585 && grit>.245)tar=mix(tar,vec3(.87,.76,.54),.68);
		color=mix(tar,color,smoothstep(1.71,1.76,cut));
	}
	// Snow, ash, mud or sand drifted over the paving.
	if(dust.a>0.){
		float drift=grass*.52+n(p*.31+vec2(9.))*.3+patch*.18+.13*smoothstep(1.2,4.8,abs(across))-.09*(1.-smoothstep(.1,.5,abs(abs(abs(across)-2.33)-.8)));
		color=mix(color,dust.rgb*(.9+.2*patch),smoothstep(1.-dust.a-.035,1.-dust.a+.015,drift+.06*(grit-.5))*.80*(1.-pool_of)*(1.-.62*bare));
	}
	color += (flecks-.5)*.006+(grit-.5)*.006;
	// One wide cloud passes now and then. It has an outline, not a haze.
	cloud=smoothstep(.41,.47,n(p*.031+vec2(TIME*.021,0.))*.86+.14*n(p*.21));
	float value=dot(color,vec3(.30,.59,.11));
	vec3 by_lamp=color;
	color=mix(color,vec3(value),mix(.10,.50,night));
	if(night>0. && edge>0.)color=mix(color,turf.a>0. ? mix(vec3(.30,.355,.41),turf.rgb*vec3(.66,.76,.93),turf.a*.55) : vec3(.30,.355,.41)*(.35+1.6*value),.60*night*(1.-bare));
	truth=mix(vec3(1.),by_lamp/max(color,vec3(.02)),.85*night);
	ALBEDO=color;
	sheen=vec3(0.);
	if(pool_of>0.)sheen=vec3(n(p*vec2(1.1,3.3)+vec2(TIME*.5,-TIME*.8))-.5,n(p*2.9-vec2(TIME))-.5,.6*pool_of);
	vec3 gleam=vec3(0.);
	float lay=0.;
	// Fresh snow, ash or dust from the current weather. Wheel ruts stay visible.
	if(cover.a>0.){
		float depth_of=n(p*.29+vec2(21.))*.44+grass*.34+patch*.22;
		if(edge<0.)depth_of-=.12*(1.-smoothstep(.1,.45,abs(abs(abs(across)-2.33)-.8)));
		lay=smoothstep(.93-cover.a*.62,.99-cover.a*.62,depth_of+.07*(grit-.5))*min(1.,cover.a*1.6);
		ALBEDO=mix(ALBEDO,cover.rgb*(.88+.2*patch+.06*(flecks-.5)),lay*.88);
	}
	if(wet>0.){
		float low=n(p*.23+vec2(5.))*.5+n(p*.61)*.32+patch*.18+(edge<0.?.05*smoothstep(3.,4.5,abs(across)):-.04);
		low+=.06*(grit-.5);
		float damp=smoothstep(.585-.12*wet,.615-.12*wet,low)*wet*(1.-lay);
		float pool=smoothstep(.700-.1*wet,.720-.1*wet,low)*wet*(1.-lay);
		// Calm water mirrors a dim sky in broken, drifting strips.
		float wave=n(p*vec2(1.1,3.3)+vec2(TIME*.7,-TIME*1.1));
		float strip=smoothstep(.60,.65,wave*.7+.3*n(p*vec2(3.7,6.1)-vec2(TIME*1.7)));
		vec3 sky=mix(shade,shine,.55);
		sky=mix(vec3(dot(sky,vec3(.30,.59,.11))),sky,.55);
		ALBEDO*=1.-(.15+.33*damp)*wet*(1.-lay*.6);
		ALBEDO=mix(ALBEDO,vec3(.11,.13,.155),pool*.82);
		// The brighter the sun, the smaller the share of it a puddle may return.
		sky/=1.+1.6*dot(sky,vec3(.30,.59,.11));
		gleam=sky*(pool*(.13+.16*strip)+.02*damp);
		// Lamps, fires and windows stand upside down in the water.
		gleam+=mirrored(p+vec2(.22*(wave-.5),0.))*(pool*.8+.08*wet);
		// The torch breaks up on the ripples, so its beam flickers across the water.
		gleam+=vec3(1.,.92,.76)*torch(p)*pool*(.05+.42*strip);
		sheen=vec3(wave-.5,n(p*2.9-vec2(TIME))-.5,wet*(1.-lay)*(.2+.4*damp+.7*pool));
	}
	// Snow, ash and salt stay a floor: nobody can be paler than a bright white one.
	float bright=dot(ALBEDO,tone);
	ALBEDO*=(min(bright,.41)+max(0.,bright-.41)*.22)/max(bright,.001);
	// Slopes towards the sun are lighter, those behind a crest darker, and high
	// ground is a little paler than low. Shores and faces of rock keep their tone.
	if(abs(lie.x)+abs(lie.y)+abs(lie.z)>.01){
		float steep=length(lie.xy);
		float sun=dot(normalize(vec3(-lie.x,1.,-lie.y)),vec3(-.519,.618,.590))/.618;
		ALBEDO*=mix(1.,clamp(1.+(sun-1.)*mix(.85,.6,night),.66,1.3),(1.-smoothstep(.95,1.15,steep))*(1.-pool_of));
		ALBEDO*=1.+.03*clamp(lie.z,-4.,4.)*(1.-pool_of);
	}
	vec3 wp=vec3(world.x,damage.x,world.y);
	vec3 slope=normalize(cross(dFdx(wp),dFdy(wp)));
	if(slope.y<0.)slope=-slope;
	float charred=smoothstep(.01,.92,damage.y+.12*(grit-.5)+.06*(flecks-.5));
	float loose=smoothstep(.012,.118,damage.x);
	float depth=smoothstep(.01,.54,-damage.x);
	vec3 soil=mix(vec3(.385,.263,.183),vec3(.167,.122,.111),depth);
	soil=mix(soil,soil.bgr*vec3(.97,.9,.95),.31*(1.-smoothstep(4.6,5.3,abs(across))));
	soil+=.105*(grit-.5)+.075*(flecks-.5);
	soil=mix(soil,mix(vec3(.59,.414,.247),vec3(.41,.337,.306),1.-smoothstep(4.4,5.2,abs(across)))+.23*(grit-.5),loose);
	float lightness=.71+.43*dot(slope,normalize(vec3(-.59,1.,.66)));
	ALBEDO=mix(ALBEDO,soil*lightness,max(max(charred,loose),depth));
	EMISSION=vec3(.047,.029,.021)*depth*mix(1.,.16,night)+gleam*(1.-max(max(charred,loose),depth))+ALBEDO*truth*pooled(p);
}
void light(){
	if(LIGHT_IS_DIRECTIONAL){
		vec3 lit=mix(shade,shine,mix(1.,mix(.60,1.,cloud),1.-night));
		lit*=1.-mix(.13,.36,night)*smoothstep(.17,.64,length((SCREEN_UV-.5)*vec2(1.17,1.)));
		// Shadows take the colour of the sky, not a darker sun.
		DIFFUSE_LIGHT += mix(mix(shade*.66,lit*vec3(.12,.22,.41),night),lit,ATTENUATION);
	}else{
		// By day the hand lamp lights people, not the floor under them.
		DIFFUSE_LIGHT += LIGHT_COLOR * truth * ATTENUATION * mix(.10,.31,night);
		if(sheen.z>0.){
			vec3 face=normalize(NORMAL+vec3(sheen.xy*.42,0.));
			DIFFUSE_LIGHT+=LIGHT_COLOR*ATTENUATION*sheen.z*1.5*pow(max(dot(face,normalize(LIGHT+VIEW)),0.),22.);
		}
	}
}
