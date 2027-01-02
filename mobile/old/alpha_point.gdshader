shader_type spatial;
render_mode specular_disabled;
// Weak point of an Alpha, see alpha_points.gd. CUSTOM0 holds the way every
// corner goes when the lid opens, w marks the heart inside.
#include "res://old/art/paint.gdshaderinc"
instance uniform vec4 point=vec4(0.);    // open, beat
varying float heart;
varying vec3 raw;
void vertex(){
	vec2 uv_out;
	vec4 swatch_out;
	map_paint(VERTEX,NORMAL,COLOR.rgb,uv_out,swatch_out);
	paint_uv=uv_out;
	swatch=swatch_out;
	paint_up=(MODEL_MATRIX*vec4(NORMAL,0.)).y;
	raw=COLOR.rgb;
	COLOR.rgb=settle(COLOR.rgb);
	heart=CUSTOM0.w;
	VERTEX+=CUSTOM0.xyz*(point.x+heart*point.y*.34);
}
void fragment(){
	// Lids turn, so the face is measured where it is now.
	vec3 n=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
	NORMAL=dot(n,VIEW)<0.?-n:n;
	vec3 skin=paint_surface(COLOR.rgb);
	ROUGHNESS=1.;
	if(heart>.5){
		// Shut: a dead coal. Open: brighter than anything else on the body.
		vec3 deep=raw*raw;
		float form=.45+.55*clamp(NORMAL.y*.75+NORMAL.z*.35+.15,0.,1.);
		ALBEDO=mix(raw*.13,deep*.7,point.x);
		EMISSION=deep*form*point.x*(.38+.85*point.y)+vec3(1.,.42,.06)*point.x*point.y*.12;
	}else{
		ALBEDO=skin;
		EMISSION=paint_glow(skin,NORMAL,VIEW,vec4(.27,.38,.69,.12+.55*sky_dark));
		// Light of the heart on the inside of the lids.
		EMISSION+=vec3(1.,.42,.06)*point.x*(.02+.1*point.y);
	}
}
