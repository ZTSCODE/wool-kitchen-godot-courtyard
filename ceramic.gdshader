shader_type spatial;
render_mode specular_schlick_ggx;
#define LOW_SHEEN
#include "res://matte_light.gdshaderinc"

uniform vec4 body : source_color = vec4(0.79, 0.65, 0.46, 1.0);
uniform vec4 glaze : source_color = vec4(0.22, 0.33, 0.41, 1.0);
uniform float roughness : hint_range(0.0, 1.0) = 0.78;
uniform float band : hint_range(0.0, 0.3) = 0.06;
uniform float painted_mark : hint_range(0.0, 1.0) = 1.0;
varying vec3 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	float uneven = block_noise(local * 30.0);
	float lip = smoothstep(1.0 - band - 0.013, 1.0 - band, UV.y + (uneven - 0.5) * 0.024);
	float angle = UV.x * TAU * 6.0 + (UV.y - 0.51) * 1.9;
	float petal_shape = sin(angle) - 7.8 * pow(abs(UV.y - 0.53), 1.62);
	float petal = smoothstep(-0.035, 0.035, petal_shape);
	float slip = max(lip * 0.65, petal * painted_mark);
	ALBEDO = mix(body.rgb, glaze.rgb, slip) * (0.94 + 0.09 * uneven);
	ROUGHNESS = roughness;
	SPECULAR = 0.0;
}
