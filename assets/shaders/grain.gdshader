shader_type canvas_item;
uniform sampler2D screen_texture : hint_screen_texture, filter_nearest, repeat_disable;
uniform float strength = 1.0;

float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec3 c = texture(screen_texture,uv).rgb;
	vec2 d = uv * 2.0 - 1.0;
	float vignette = 1.0 - 0.26 * dot(d,d);
	float noise = hash(floor(FRAGCOORD.xy/2.0) + floor(TIME * 16.0)) - 0.5;
	vec2 p = mod(floor(FRAGCOORD.xy/2.0),2.0);
	float bayer = (2.0 * abs(p.x - p.y) + p.y) / 4.0;
	vec3 retro = floor((c * vignette + noise * 0.033) * 48.0 + bayer) / 48.0;
	COLOR = vec4(mix(c,retro,strength),1.0);
}
