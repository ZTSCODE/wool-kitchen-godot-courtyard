shader_type spatial;
render_mode specular_disabled;
#include "res://matte_light.gdshaderinc"

uniform vec4 base : source_color = vec4(0.65, 0.57, 0.47, 1.0);
uniform vec4 exposed : source_color = vec4(0.52, 0.48, 0.45, 1.0);
uniform float roughness : hint_range(0.0, 1.0) = 0.96;
uniform float patch_scale : hint_range(0.2, 25.0) = 2.7;
uniform float wear : hint_range(0.0, 1.0) = 0.35;
uniform float patch_cut : hint_range(0.0, 1.0) = 0.58;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float edge = block_noise(world * patch_scale * vec3(1.0, 1.2, 1.0));
	edge += 0.29 * (block_noise(world * patch_scale * 3.7) - 0.5);
	edge += 0.11 * (block_noise(world * patch_scale * 12.1) - 0.5);
	float outcrop = ink_step(patch_cut, edge);
	float small = ink_step(0.69, block_noise(world * 32.0));
	float inner = ink_step(patch_cut + 0.045, edge);
	float border = max(0.0, outcrop - inner);
	vec3 scumble = mix(base.rgb, exposed.rgb, outcrop * wear * 0.86);
	ALBEDO = scumble * (1.0 - 0.031 * small - 0.032 * border);
	ROUGHNESS = roughness;
	SPECULAR = 0.0;
}
