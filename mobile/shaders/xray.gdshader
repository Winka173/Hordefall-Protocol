// The hero seen through a truck or a wall: drawn only where something stands well in front of him.
shader_type spatial;
render_mode unshaded, depth_test_inverted, depth_draw_never, blend_mix, shadows_disabled;

uniform vec4 col : source_color = vec4(0.35, 0.85, 1.0, 0.5);

void vertex() {
	// pulled towards the camera, so his own body never counts as cover
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wp += normalize(CAMERA_POSITION_WORLD - wp) * 1.1;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz;
}

void fragment() {
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.5);
	ALBEDO = col.rgb;
	ALPHA = col.a * (0.45 + 0.55 * f);
}
