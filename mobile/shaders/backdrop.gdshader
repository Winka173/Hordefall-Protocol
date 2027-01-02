// The painted street behind the camp, brought up from night to first light low over the houses;
// it goes dark again on the pages that are lists.
shader_type canvas_item;

uniform float open = 1.0;       // 1 on the camp page, 0 on the others

float band(float y, float at, float w) {
	return exp(-pow((y - at) / w, 2.0));
}

void fragment() {
	vec3 c = texture(TEXTURE, UV).rgb;
	float l = dot(c, vec3(0.3, 0.59, 0.11));
	float y = UV.y;
	vec3 up = pow(c, vec3(0.72)) * 1.06;
	up *= mix(vec3(0.94, 0.92, 1.04), vec3(1.16, 0.99, 0.82), smoothstep(0.1, 0.5, y));
	up += vec3(1.0, 0.54, 0.20) * band(y, 0.40, 0.14) * (0.14 + 0.46 * l) * (0.94 + 0.06 * sin(TIME * 0.7));
	up += vec3(1.0, 0.70, 0.40) * band(length((UV - vec2(0.5, 0.64)) * vec2(1.0, 2.6)), 0.0, 0.34) * 0.10;
	// the line of money at the top and the cards at the foot keep a quiet ground
	float calm = max(smoothstep(0.10, 0.0, y) * 0.45, smoothstep(0.70, 1.0, y) * 0.55);
	up = mix(up, up * 0.45, calm);
	COLOR = vec4(mix(c * 0.62, up, open), 1.0);
}
