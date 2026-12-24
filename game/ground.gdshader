shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform bool painted;
uniform sampler2D soil_sheet : source_color, filter_linear_mipmap, repeat_disable;
uniform bool station;
uniform float service_end;
uniform vec3 bypass;
uniform bool runway;
uniform bool fort;
uniform bool night;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform sampler2D scars : repeat_disable, filter_nearest;
varying vec2 damage;
varying vec2 world;
varying float cloud;
void vertex(){
	vec2 uv=VERTEX.xz/48.0;
	vec2 data=textureLod(scars,(uv*256.+128.5)/257.,0.).rg;
	float v=round(data.r*255.);
	VERTEX.y=(v<192.?-v:256.-v)*.004;
	damage=vec2(VERTEX.y,data.g);
	if(abs(VERTEX.x)>23.99)VERTEX.x*=4.48;
	if(abs(VERTEX.z)>23.99)VERTEX.z*=4.48;
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xz;
}
float n(vec2 p){
	return texture(grain,p/256.).r;
}
// Keep lane paint, service roads, runway markings and the terrain height field
// authoritative. Only the underlying surface receives the painted aggregate.
vec3 ground_art(vec3 base,vec2 road,vec2 cell,vec2 tile_size,float mean,float amount){
	vec2 tile=road/tile_size+vec2(.53,.77);
	tile+=vec2(.057,.038)*sin(tile.yx*3.61+tile*.64);
	vec2 uv=1.-abs(mod(tile,2.)-1.);
	vec3 texel=textureLod(soil_sheet,.5*cell+.02+.46*uv,1.1).rgb;
	float value=dot(texel,vec3(.30,.59,.11));
	return max(vec3(.001),base*(1.+amount*(value/mean-1.))+.18*(texel-value));
}
void fragment(){
	vec2 p = world;
	float flecks=n(p*26.);
	float grit=n(p*6.);
	float patch=n(p*1.8);
	vec2 road = vec2(dot(p,vec2(.76,.65)),dot(p,vec2(-.65,.76)));
	float ragged = (grit-.5)*.36 + (patch-.5)*.63 + (flecks-.5)*.12;
	float grass = n(p*.23)*.65 + n(p*.52)*.28 + patch*.07;
	vec3 color = mix(vec3(.49,.565,.15),vec3(.683,.62,.285),smoothstep(.39,.61,grass));
	color += (patch-.5)*.038 + (n(p*.85)-.5)*.067;
	color = mix(color, vec3(.581,.466,.255), smoothstep(.636,.782,n(p*.38)*.7+patch*.3)*.56);
	if(painted)color=ground_art(color,road,vec2(0.),vec2(4.75,4.9),.468,.92);
	float edge = abs(road.y)-4.7;
	bool pad = station && abs(road.x)<16.;
	if (edge<1.1+ragged*1.9+(n(p*.65)-.5)*2.0) {
		vec3 dirt=vec3(.65,.454,.293);
		if(painted)dirt=ground_art(dirt,road,vec2(0.,1.),vec2(4.8),.426,1.);
		color = mix(dirt,color,smoothstep(.28,1.7,edge-ragged));
	}
	// Delimit the work yards with worn aggregate and broken wheel ruts.
	if(service_end>0. && abs(road.x)>18. && abs(road.x)<service_end && edge>0.) {
		float d=abs(mod(abs(road.x)-23.1,12.)-6.);
		float wear=smoothstep(.15,.96,grass+grit*.22);
		float apron=1.-smoothstep(3.7,5.3,d+.43*ragged);
		float gate=1.-smoothstep(3.6,4.7,edge+ragged);
		vec3 soil=mix(vec3(.48,.36,.23),vec3(.67,.55,.35),wear);
		if(painted)soil=ground_art(soil,road,vec2(0.,1.),vec2(4.8),.426,1.);
		color=mix(color,soil,apron*gate*(.48+.42*grit));
		float track=abs(abs(road.y)-6.7);
		color*=1.-.14*(1.-smoothstep(.04,.23,abs(track-.74)))*apron*patch;
	}
	if(edge < (pad ? .27 + ragged*.2 : ragged)) {
		color = vec3(.36,.321,.337) + (patch-.5)*.019 + (n(p*.49)-.5)*.035;
		if(pad){
			vec2 seams = abs(fract(road/4.+0.5)-0.5);
			color=vec3(.616,.504,.367) + (n(floor(road/4.+.5))-.5)*.026;
			if(painted)color=ground_art(color,road,vec2(1.),vec2(5.9),.597,1.31);
			color *= .78+.22*smoothstep(.002,.012,min(seams.x,seams.y));
			color *= 1.-.19*smoothstep(.715,.84,patch*.37+grit*.36+n(p*.85)*.27);
		} else {
			if(painted)color=ground_art(color,road,vec2(1.,0.),vec2(8.7,8.),.358,1.29);
			float tire = abs(abs(road.y)-2.33);
			color *= 1.-.103*(1.-smoothstep(.071,.22,abs(tire-.8)))*smoothstep(.27,.7,n(road*vec2(.23,.68)));
			float lane = abs(mod(road.x+2.,4.)-2.);
			if(abs(road.y)<.082+ragged*.06 && lane<1.18 && flecks*.6+grit*.4>.19){
				color=vec3(.865,.8,.693);
			}
		}
	}
	if(abs(abs(road.y)-4.34)<.046 && grit>.184) color = mix(color,vec3(.824,.741,.551),.69);
	if(runway && abs(road.y)<4.79){
		color=vec3(.312,.302,.326)+(patch-.5)*.042;
		if(painted)color=ground_art(color,road,vec2(1.,0.),vec2(9.),.358,1.35);
		float x=abs(road.x);
		if ((x>5.0 && abs(road.y)<.106 && mod(x,4.)<2.2) || (x>16. && x<19.7 && abs(road.y)<3.9 && mod(abs(road.y),.82)>.35) || abs(abs(road.y)-4.32)<.07)
			color=mix(color,vec3(.93,.88,.71),.82-.46*grit);
		color*=1.-.23*smoothstep(.65,.84,grit)*step(abs(abs(road.y)-1.5),.41);
	}
	if((runway||fort) && abs(road.x)<21.+ragged && abs(road.y)>4.8 && abs(road.y)<19.+ragged){
		vec2 seam=abs(fract(road*.32)-.5);
		color=mix(vec3(.49,.447,.386),vec3(.405,.389,.37),grit)*(.79+.21*smoothstep(.002,.014,min(seam.x,seam.y)));
		color*=.86+.14*n(floor(road*.32));
		if(painted)color=ground_art(color,road,vec2(1.),vec2(6.3),.597,1.2);
		if(runway && road.y>5. && road.y<16. && abs(road.x+12.)<.08)color=vec3(.84,.62,.21);
	}
	if (bypass.z!=0. && road.y*bypass.z>3.99) {
		vec2 q=vec2(abs(road.x)-bypass.x,road.y*bypass.z-bypass.y)+vec2(5.);
		float strip=abs(length(max(q,vec2(0.)))+min(max(q.x,q.y),0.)-5.);
		float cut=strip+.44*ragged;
		float shoulder=smoothstep(2.05,2.72,cut);
		if(road.y*bypass.z>4.66)color=mix(vec3(.56,.42,.268)+.11*(grit-.5),color,shoulder);
		vec3 tar=vec3(.356,.325,.342)+.052*(patch-.5)+.024*(grit-.5);
		if(painted)tar=ground_art(tar,road,vec2(1.,0.),vec2(7.),.358,1.46);
		tar*=1.-.125*(1.-smoothstep(.03,.26,abs(strip-.73)))*patch;
		if (strip>1.497 && strip<1.585 && grit>.245)tar=mix(tar,vec3(.87,.76,.54),.68);
		color=mix(tar,color,smoothstep(1.65,1.82,cut));
	}
	color += (flecks-.5)*.014+(grit-.5)*.012;
	float shadow=n(p*.104+vec2(TIME*.027,0.))*.74+.26*n(p*.23);
	cloud=smoothstep(.25,.78,shadow);
	float value=dot(color,vec3(.30,.59,.11));
	color=mix(color,vec3(value),night?.58:.36);
	ALBEDO=night && edge>0. ? mix(color,vec3(.30,.355,.41),.73) : color;
	vec3 wp=vec3(world.x,damage.x,world.y);
	vec3 slope=normalize(cross(dFdx(wp),dFdy(wp)));
	if(slope.y<0.)slope=-slope;
	float charred=smoothstep(.01,.92,damage.y+.12*(grit-.5)+.06*(flecks-.5));
	float loose=smoothstep(.012,.118,damage.x);
	float depth=smoothstep(.01,.54,-damage.x);
	vec3 soil=mix(vec3(.385,.263,.183),vec3(.167,.122,.111),depth);
	soil=mix(soil,soil.bgr*vec3(.97,.9,.95),.31*(1.-smoothstep(4.6,5.3,abs(road.y))));
	soil+=.105*(grit-.5)+.075*(flecks-.5);
	soil=mix(soil,mix(vec3(.59,.414,.247),vec3(.41,.337,.306),1.-smoothstep(4.4,5.2,abs(road.y)))+.23*(grit-.5),loose);
	float lightness=.71+.43*dot(slope,normalize(vec3(-.59,1.,.66)));
	ALBEDO=mix(ALBEDO,soil*lightness,max(max(charred,loose),depth));
	EMISSION=vec3(.047,.029,.021)*depth*(night?.16:1.);
}
void light(){
	if(LIGHT_IS_DIRECTIONAL){
		vec3 lit=night ? vec3(.064,.108,.222) : mix(vec3(.275,.324,.377),vec3(.545,.537,.477),cloud);
		lit*=1.-.32*smoothstep(.17,.64,length((SCREEN_UV-.5)*vec2(1.17,1.)));
		DIFFUSE_LIGHT += lit * mix(vec3(.12,.22,.41),vec3(1.),ATTENUATION);
	}else{
		DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * .24;
	}
}
