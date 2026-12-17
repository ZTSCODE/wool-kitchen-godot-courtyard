shader_type spatial;
render_mode unshaded, specular_disabled;

uniform vec4 rim_color : source_color = vec4(0.88, 0.40, 0.13, 1.0);
uniform vec4 field_color : source_color = vec4(1.0, 0.66, 0.26, 1.0);
uniform vec4 core_color : source_color = vec4(1.0, 0.86, 0.50, 1.0);
uniform float brightness : hint_range(0.5, 2.0) = 1.10;

void fragment() {
	float rim = min(min(UV.x, 1.0 - UV.x), min(UV.y, 1.0 - UV.y));
	float middle = 0.51 - 0.095 * (UV.y - 0.45);
	float width = UV.y < 0.54 ? 0.19 : 0.25 - 0.26 * (UV.y - 0.54);
	bool lit_paper = abs(UV.x - middle) < width && UV.y > 0.28 + 0.16 * UV.x && UV.y < 0.89;
	bool lamp_core = abs(UV.x - middle + 0.041) < 0.089 && UV.y > 0.52 && UV.y < 0.84 - 0.13 * UV.x;
	vec3 paper = rim < 0.105 ? rim_color.rgb : field_color.rgb;
	ALBEDO = brightness * (lamp_core ? core_color.rgb * 1.08 : (lit_paper ? core_color.rgb * 0.87 : paper));
}