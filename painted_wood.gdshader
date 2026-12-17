shader_type spatial;
render_mode specular_disabled;
#include "res://matte_light.gdshaderinc"

uniform vec4 base : source_color = vec4(0.32, 0.41, 0.29, 1.0);
uniform vec4 undercoat : source_color = vec4(0.32, 0.32, 0.23, 1.0);
uniform float roughness : hint_range(0.0, 1.0) = 0.94;
uniform float wear : hint_range(0.0, 1.0) = 0.47;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float streak = block_noise(world * vec3(15.0, 1.5, 15.0));
	float flake = smoothstep(0.80, 0.855, streak + 0.33 * block_noise(world * 13.0));
	float fine = smoothstep(0.69, 0.78, block_noise(world * vec3(53.0, 2.4, 53.0)));
	ALBEDO = mix(base.rgb * (0.94 + streak * 0.10 - fine * 0.026), undercoat.rgb, flake * wear * 0.58);
	ROUGHNESS = roughness;
	SPECULAR = 0.0;
}
