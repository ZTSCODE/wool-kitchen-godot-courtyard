shader_type spatial;
render_mode cull_disabled, specular_disabled;
#include "res://matte_light.gdshaderinc"

uniform vec4 base : source_color = vec4(0.77, 0.69, 0.56, 1.0);
uniform vec4 pigment : source_color = vec4(0.56, 0.29, 0.29, 1.0);
uniform float roughness : hint_range(0.8, 1.0) = 0.99;

float edge_line(float at, float center, float width) {
	float feather = max(fwidth(at) * 0.8, 0.001);
	return 1.0 - smoothstep(width - feather, width + feather, abs(at - center));
}

void fragment() {
	float two_warp = max(edge_line(UV.x, 0.742, 0.020), edge_line(UV.x, 0.799, 0.012));
	float two_weft = max(edge_line(UV.y, 0.913, 0.012), edge_line(UV.y, 0.954, 0.012));
	float selvedge = max(two_warp, two_weft);
	ALBEDO = mix(base.rgb, pigment.rgb, selvedge * 0.90);
	ROUGHNESS = roughness;
	SPECULAR = 0.0;
}
