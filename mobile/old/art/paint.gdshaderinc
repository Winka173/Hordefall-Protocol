// Atlas cells are ordered from top left to bottom right. Never wrap across
// cell boundaries. Mirror adjacent tiles and inset the lookup for mip padding.
uniform int paint_family=-1;
uniform float paint_grain=1.;
uniform float paint_power=1.;
// Ink kept on dirt, snow and spills lying on the ground.
uniform float paint_floor=1.;
uniform sampler2D paint_atlas : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 paint_mean;
varying vec2 paint_uv;
varying flat vec4 swatch;
// Weather settles on faces that look up. Written by weather.gd for every batch.
global uniform vec4 sky_cover;
global uniform float sky_wet;
// Night share, written by weather.gd as well.
global uniform float sky_dark;
// 0 things, 1 upper body, 2 legs, 3 what grows or hangs on the infected, 4 scenery,
// 5 like 3, but grown or forged on an Alpha: never shirt or denim.
uniform int paint_role=0;
varying float paint_up;

void map_paint(vec3 p,vec3 face,vec3 c,out vec2 uv_out,out vec4 swatch_out){
	vec3 n=abs(face);
	vec2 coord=n.y>max(n.x,n.z)?p.xz:vec2(n.x>n.z?p.z:p.x,-p.y);
	float value=dot(c,vec3(.30,.59,.11));
	float warm=c.r-c.g;
	float cold=c.b-c.r;
	int tile=0;
	float scale=1.24;
	float strength=1.;
	if(paint_family==11){
		tile=1;
		strength=.126;
		scale=.52;
	}else if(paint_family==1){
		// Pilot. Keep skin, rank insignia and the color of each class.
		scale=.59;
		if(warm>.19 && c.g<.315){tile=3;}
		else if(warm>.085 && c.g>c.b+.066){tile=1;scale=.54;}
		else if(value<.255){tile=2;scale=.48;}
		if(c.r>.57 && c.g>.39 && c.b>.26){strength=.16;}
	}else if(paint_family==2 || paint_family==7 || paint_family==8){
		scale=.65;
		if(paint_role==5){
			// Raw red is muscle, everything else carries veins and stains.
			strength=.74;
			if(c.r>.07 && c.r>c.g*6. && c.r>c.b*5.){tile=3;}
		}else if(paint_family==7){
			strength=.72;
			scale=.39;
		}else if(paint_family==8 && warm>.07){
			tile=3;
			strength=.88;
		}else if(warm>.09){
			tile=1;
		}else if(cold>.03 || value<.34){
			tile=2;
		}
	}else if(paint_family==3 || paint_family==6 || paint_family==9){
		scale=paint_family==6?2.18:1.57;
		if(paint_family==9 || value<.176){tile=3;}
		else if(cold>.038){tile=2;}
		else if(warm>.064){tile=1;}
		else if(paint_family==3 && value<.32){tile=3;}
		strength=1.18;
	}else if(paint_family==4){
		scale=2.68;
		if(n.y>.62 && p.y>2.47){
			tile=warm>.096?2:1;
			scale=3.36;
		}else if(cold>.014 || (value<.33 && warm<.049)){tile=1;}
		else if(value>.54 && warm<.13){tile=3;}
		else {tile=0;}
		strength=1.13;
	}else if(paint_family==17){
		// Poured concrete and panels: broad stains and hairline cracks.
		tile=3;
		scale=5.2;
		strength=value<.07?.12:.34;
	}else if(paint_family==12){
		tile=2;
		scale=.98;
	}else if(paint_family==5){
		scale=1.74;
		// Pale warm greys are concrete, canvas or road paint, never foliage.
		if(c.g>c.b+.042 && c.r<c.g+.052 && !(c.r>c.g && c.g<c.b+.11)){tile=0;}
		else if(warm>.19 && c.g>c.b+.05){tile=3;strength=.62;scale=2.3;} // red rock
		else if(warm>.049 && value<.414){tile=1;}
		else if(warm>.038 && p.y>.25){tile=2;scale=.92;}
		else {tile=3;strength=.53;}
	}else{
		scale=paint_family==10?.34:.88;
		if(warm>.095 && c.b<c.g-.118 && c.g>.39){tile=2;}
		else if(warm>.076){tile=1;}
		else if(value<.154){tile=3;scale*=.63;}
		strength=paint_family==10?1.49:1.;
	}
	// Preserve bright optics, painted warnings, eyes and mission markings.
	strength*=1.-.94*smoothstep(.61,.84,max(max(c.r,c.g),c.b));
	strength*=paint_power;
	if(p.y<.07 && n.y>.9){strength*=paint_floor;}
	if(paint_role==3){strength*=tile==3?.45:.7;}  // muscle drawn large looks like planks
	uv_out=coord/(scale*paint_grain)+vec2(.41,.37);
	swatch_out=vec4(float(tile%2),float(tile/2),paint_mean[tile],strength);
}

// Who may stand out: buildings, cars and plants stay in a dull band, clothes
// of the infected are plain and light, their legs dark, growths keep a colour.
// See docs/Color-guide.md. Values are linear, so the numbers look stronger here.
vec3 settle(vec3 c){
	if(paint_family<0){return c;}
	const vec3 grey=vec3(.30,.59,.11);
	float hi=max(max(c.r,c.g),max(c.b,.001));
	float s=1.-min(min(c.r,c.g),c.b)/hi;
	float red=clamp((c.r-max(c.g,c.b))/hi*1.6,0.,1.);
	if(paint_role>0 && paint_role!=4){
		float l=max(dot(c,grey),.001);
		float knee=paint_role>=3?.74-.2*red:.34-.13*red;
		float cap=min(s,knee)+max(0.,s-knee)*(paint_role>=3?.6:.28);
		vec3 d=mix(vec3(l),c,cap/max(s,.001));
		float to=l;
		if(paint_role==1){to=mix(l,.33+.32*l,smoothstep(.035,.13,l));}
		else if(paint_role==2){to=.10+.34*l;}
		else{to=mix(l,.16+.62*l,smoothstep(.03,.12,l));}
		return min(d*(to/max(dot(d,grey),.001)),vec3(.95));
	}
	bool open=paint_family>=3 && paint_family<=6 || paint_family==12 || paint_family==17 || paint_role==4;
	if(!open){
		// Machines, crates and finds only lose their loudest paint.
		if(paint_family!=0){return c;}
		return mix(vec3(dot(c,grey)),c,(min(s,.5)+max(0.,s-.5)*.4)/max(s,.001));
	}
	float knee=.32-.06*red;
	float cap=min(s,knee)+max(0.,s-knee)*.24;
	c=mix(vec3(dot(c,grey)),c,cap/max(s,.001));
	hi=max(max(c.r,c.g),max(c.b,.001));
	return c*((min(hi,.36)+max(0.,hi-.36)*.52)/hi);
}

// Light that people keep for themselves: enough to read a body in the dark and
// a thin edge towards the sky. edge.a is the strength of the edge by day.
vec3 paint_glow(vec3 skin,vec3 n,vec3 v,vec4 edge){
	float rim=pow(1.-clamp(dot(n,v),0.,1.),1.7)*smoothstep(-.45,.4,n.y+.35*abs(n.x));
	return skin*vec3(.20,.235,.30)*sky_dark+edge.rgb*rim*edge.a*(1.+.5*sky_dark);
}

vec3 paint_spot(vec3 base,vec2 at){
	if(paint_family<0){return base;}
	// People, infected and hand guns keep their own colours.
	bool open=paint_family!=1 && paint_family!=2 && paint_family!=7 && paint_family!=8 && paint_family!=10 && paint_family!=11;
	vec2 uv=1.-abs(mod(at,2.)-1.);
	vec2 size=fwidth(at)*512.;
	float lod=clamp(log2(max(max(size.x,size.y),1.)),0.,4.);
	vec3 ink=textureLod(paint_atlas,swatch.xy*.5+.021+uv*.458,lod).rgb;
	float brightness=dot(ink,vec3(.30,.59,.11));
	float contrast=clamp((brightness-swatch.z)/max(.26,swatch.z),-.67,.92);
	// Scenery keeps the drawing of the sheet and leaves out most of its colour.
	vec3 tint=(ink-vec3(brightness))*(open?.03:.086);
	vec3 done=clamp(base+(base*contrast*1.13+tint)*swatch.w,vec3(.002),vec3(1.));
	if(open && sky_wet>0.){done*=1.-sky_wet*(.13+.17*smoothstep(.2,.8,paint_up));}
	if(open && sky_cover.a>0. && paint_up>.3){
		float drift=.5+.25*sin(paint_uv.x*5.3+2.*sin(paint_uv.y*3.7))+.25*sin(paint_uv.y*6.1-1.7*sin(paint_uv.x*2.9))-contrast*.3;
		done=mix(done,sky_cover.rgb*(.93+.09*contrast),smoothstep(.95-sky_cover.a*.95,1.15-sky_cover.a*.95,drift)*smoothstep(.3,.72,paint_up)*.92);
	}
	return done;
}

vec3 paint_surface(vec3 base){return paint_spot(base,paint_uv);}
