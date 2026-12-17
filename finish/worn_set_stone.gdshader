shader_type spatial;
render_mode specular_disabled;
#include "res://matte_light.gdshaderinc"

uniform sampler2D brush_mask : filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 base : source_color = vec4(0.43, 0.40, 0.41, 1.0);
uniform vec4 wear_tone : source_color = vec4(0.58, 0.48, 0.42, 1.0);
uniform float roughness : hint_range(0.6, 1.0) = 0.98;
uniform float wear_strength : hint_range(0.0, 1.0) = 0.61;
uniform float rim_strength : hint_range(0.0, 1.0) = 0.39;
uniform float scratch_strength : hint_range(0.0, 1.0) = 0.45;
uniform float plaster_trace : hint_range(0.0, 0.5) = 0.0;
uniform vec4 historic_plaster : source_color = vec4(0.68, 0.50, 0.35, 1.0);
uniform float footing_weathering : hint_range(0.0, 1.0) = 0.0;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 brush = texture(brush_mask, UV).rgb;
	float field = block_noise(world * vec3(1.8, 3.6, 2.1) + vec3(8.8, 4.2, 13.7));
	float grain = block_noise(world * vec3(5.1, 9.9, 6.2) + vec3(17.6, 6.7, 3.2));
	float face_wear = ink_step(0.65, field + 0.23 * (grain - 0.5));
	float small_chips = ink_step(0.325, brush.g) * ink_step(0.45, grain + field * 0.30);
	float chalk_edge = (1.0 - ink_step(0.28, UV2.x)) * ink_step(0.61, grain + 0.18 * (brush.r - 0.5));
	float amount = clamp(0.31 * face_wear * wear_strength + 0.84 * small_chips * scratch_strength
		+ 0.58 * chalk_edge * rim_strength, 0.0, 0.69);
	vec3 stone = base.rgb * (0.94 + 0.11 * ink_step(0.57, grain));
	vec3 dressed = mix(stone, wear_tone.rgb, amount);
	float pigment = ink_step(0.54, brush.r + brush.b * 0.18);
	float adhesion = plaster_trace * pigment;
	if (footing_weathering > 0.0) {
		float coating = block_noise(world * vec3(9.1,12.9,8.0));
		coating += 0.24 * (block_noise(world * 41.0) - 0.5);
		float residual = ink_step(0.55, coating + 0.085 * (1.0 - ink_step(0.22, world.y)));
		adhesion = clamp(adhesion + footing_weathering * residual,0.0,0.82);
	}
	ALBEDO = mix(dressed, historic_plaster.rgb, adhesion);
	ROUGHNESS = roughness;
	SPECULAR = 0.0;
}
