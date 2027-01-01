// Dark hull behind a character: keeps heroes and infected readable over any ground.
shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled;

uniform float width = 0.014;
uniform vec3 col : source_color = vec3(0.06, 0.045, 0.07);
instance uniform float fade : instance_index(3) = 0.0;
instance uniform vec4 edge : source_color, instance_index(5) = vec4(0.0, 0.0, 0.0, 0.0);

void vertex() {
	VERTEX += NORMAL * width * (1.0 + edge.a * 1.2);
}

void fragment() {
	if (fade > 0.3) discard;
	ALBEDO = mix(col, edge.rgb, edge.a);
}
