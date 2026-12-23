shader_type spatial;
render_mode specular_schlick_ggx;
uniform sampler2D tex : source_color, filter_nearest_mipmap, repeat_enable;
uniform vec4 tint : source_color;
uniform float tile = 0.25;
uniform float gloss = 0.0;
uniform float jitter = 0.16;
varying vec2 coord;

void vertex() {
	vec3 local = VERTEX * vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
	vec3 n = abs(NORMAL);
	coord = (n.y > 0.6 ? local.xz : (n.x > n.z ? local.zy : local.xy)) * tile;
	vec4 clip = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec2 grid = VIEWPORT_SIZE * 0.5;
	if (clip.w > 0.1) {
		vec2 s = clip.xy / clip.w * grid;
		clip.xy += (round(s) - s) * jitter * clip.w / grid;
	}
	POSITION = clip;
}
void fragment() {
	vec3 grain = texture(tex,coord).rgb;
	ALBEDO = tint.rgb * grain;
	ROUGHNESS = 0.91 - gloss * grain.g;
	SPECULAR = 0.16 + gloss * 0.5;
}
