// Atlas cells are ordered from top left to bottom right. Never wrap across
// cell boundaries. Mirror adjacent tiles and inset the lookup for mip padding.
uniform int paint_family=-1;
uniform sampler2D paint_atlas : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 paint_mean;
varying vec2 paint_uv;
varying flat vec4 swatch;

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
		if(paint_family==7){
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
	}else if(paint_family==12){
		tile=2;
		scale=.98;
	}else if(paint_family==5){
		scale=1.74;
		if(c.g>c.b+.042 && c.r<c.g+.052){tile=0;}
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
	uv_out=coord/scale+vec2(.41,.37);
	swatch_out=vec4(float(tile%2),float(tile/2),paint_mean[tile],strength);
}

vec3 paint_surface(vec3 base){
	if(paint_family<0){return base;}
	vec2 uv=1.-abs(mod(paint_uv,2.)-1.);
	vec2 size=fwidth(paint_uv)*512.;
	float lod=clamp(log2(max(max(size.x,size.y),1.)),0.,4.);
	vec3 ink=textureLod(paint_atlas,swatch.xy*.5+.021+uv*.458,lod).rgb;
	float brightness=dot(ink,vec3(.30,.59,.11));
	float contrast=clamp((brightness-swatch.z)/max(.26,swatch.z),-.67,.92);
	vec3 tint=(ink-vec3(brightness))*.086;
	return clamp(base+(base*contrast*1.13+tint)*swatch.w,vec3(.002),vec3(1.));
}
