shader_type spatial;
render_mode specular_disabled,cull_disabled,shadows_disabled,depth_draw_never;
// Foam around a moving boat. The sheet is 9 by 20 m, the bow sits at z=9.4.
uniform float run=1.;
varying vec2 at;
float h(vec2 p){p=fract(p*vec2(123.34,345.45));p+=dot(p,p+34.345);return fract(p.x*p.y);}
float n(vec2 p){vec2 i=floor(p);vec2 f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
void vertex(){at=VERTEX.xz;}
void fragment(){
	float back=9.2-at.y;             // metres behind the bow
	float side=abs(at.x);
	vec2 flow=vec2(at.x*1.5,at.y*.9+TIME*5.*run);
	float grain=n(flow*1.3)*.55+n(flow*3.1+4.)*.3+n(flow*6.7)*.15;
	// Two arms open from the bow and thin out.
	float arm=.55+back*.17;
	float bow=smoothstep(.5,.0,abs(side-arm-.12*sin(back*2.3+TIME*3.)))*smoothstep(-.1,1.,back)*exp(-back*.12);
	// The jets boil in the middle and drift apart.
	float past=back-8.6;
	float churn=smoothstep(.7+past*.13,.1,side)*smoothstep(-.2,.7,past)*exp(-past*.16)*1.25;
	float hull=smoothstep(.34,.0,abs(side-1.42))*smoothstep(1.2,3.,back)*smoothstep(9.4,8.,back)*.8;
	float foam=max(max(bow,churn),hull*run);
	float a=smoothstep(.62-.5*foam,.92-.5*foam,grain+foam*.35)*smoothstep(.02,.25,foam);
	// Smooth water between the arms is a shade lighter.
	float slick=smoothstep(arm+.3,arm-.6,side)*smoothstep(0.,2.,back)*exp(-back*.1)*.22;
	ALBEDO=mix(vec3(.34,.56,.56),vec3(.80,.90,.87),a);
	ROUGHNESS=1.;
	ALPHA=max(a*.95,slick)*run*smoothstep(4.5,3.6,side)*smoothstep(-10.,-6.5,at.y);
}
