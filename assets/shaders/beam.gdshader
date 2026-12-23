shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform vec4 color : source_color;
void fragment() {
	float edge = abs(dot(NORMAL,VIEW));
	ALBEDO = color.rgb;
	ALPHA = color.a * (1.0-smoothstep(6.0,22.0,length(VERTEX))) * smoothstep(0.0,0.42,edge) * pow(clamp(1.-UV.y,0.,1.),2.0);
}
