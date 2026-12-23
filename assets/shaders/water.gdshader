shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled;
varying vec2 pos;
float hash(vec2 p) {
	return fract(52.982 * fract(dot(p,vec2(0.06711,0.005837))));
}
void vertex() {
	pos = (MODEL_MATRIX * vec4(VERTEX,1.0)).xz;
}
void fragment() {
	vec2 q = floor(pos * 36.0) / 36.0;
	float t = fract(TIME * 1.8 + hash(floor(q)));
	float circle = abs(length(fract(q) - vec2(0.5)) - t * 0.35);
	float rings = (1.0 - smoothstep(0.005,0.035,circle)) * (1.0-t);
	float fresnel = pow(1.0-abs(dot(NORMAL,VIEW)),3.0);
	ALBEDO = vec3(0.09,0.13,0.14);
	EMISSION = vec3(0.24,0.32,0.34) * (0.38 + fresnel * 0.97 + rings * 0.6);
	ROUGHNESS = 0.24;
	ALPHA = 0.68;
}
