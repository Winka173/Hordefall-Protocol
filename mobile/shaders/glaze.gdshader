// A second pass over painted metal that has no instance switches of its own: hit flash, element, frost, weak point.
shader_type spatial;
render_mode blend_mix, unshaded, shadows_disabled, depth_draw_never, cull_back;

instance uniform vec4 flash : source_color, instance_index(0) = vec4(1.0, 1.0, 1.0, 0.0);
instance uniform vec4 status : source_color, instance_index(1) = vec4(0.0, 0.0, 0.0, 0.0);
instance uniform float frost : instance_index(2) = 0.0;
instance uniform vec4 edge : source_color, instance_index(5) = vec4(0.0, 0.0, 0.0, 0.0);

void fragment() {
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2);
	float a = edge.a * fres * 0.8;
	vec3 c = edge.rgb;
	float s = status.a * (0.15 + 0.6 * fres);
	c = mix(c, status.rgb, step(a, s));
	a = max(a, s);
	c = mix(c, vec3(0.75, 0.92, 1.0), frost);
	a = max(a, frost * 0.55);
	c = mix(c, flash.rgb, flash.a);
	a = max(a, flash.a);
	ALBEDO = c;
	ALPHA = a;
}
