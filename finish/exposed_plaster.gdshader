shader_type spatial;
render_mode specular_disabled;
#include "res://matte_light.gdshaderinc"

uniform sampler2D brush_mask : filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 base : source_color = vec4(0.77, 0.59, 0.39, 1.0);
uniform vec4 exposed : source_color = vec4(0.58, 0.47, 0.40, 1.0);
uniform vec4 pale : source_color = vec4(0.78, 0.67, 0.52, 1.0);
uniform vec3 origin;
uniform vec3 wing_x = vec3(1.0, 0.0, 0.0);
uniform float roughness : hint_range(0.8, 1.0) = 0.99;
uniform float contact_wear : hint_range(0.0, 1.0) = 0.0;
varying vec3 world;

float chipped_lime(vec2 point, vec2 center, vec2 radius, float seed) {
	vec3 uv = vec3(point * vec2(25.0, 20.0), seed);
	float broken_edge = (block_noise(uv) - 0.5) * 0.33;
	broken_edge += (block_noise(uv * 3.12) - 0.5) * 0.16;
	broken_edge += (block_noise(uv * 10.0) - 0.5) * 0.061;
	float distance_to_edge = 1.0 - length((point - center) / radius) + broken_edge;
	return ink_step(0.0, distance_to_edge);
}

float contact_chipping(vec2 face) {
	float return_coat = chipped_lime(face,vec2(-0.465,1.844),vec2(0.074,0.176),1.96);
	return_coat = max(return_coat,0.65*chipped_lime(face,vec2(-0.426,1.652),vec2(0.051,0.118),2.56));
	return_coat = max(return_coat,chipped_lime(face,vec2(-0.528,0.857),vec2(0.077,0.168),5.04));
	return_coat = max(return_coat,0.83*chipped_lime(face,vec2(-0.403,0.487),vec2(0.048,0.178),8.42));
	float plinth = chipped_lime(face,vec2(0.595,0.43),vec2(0.218,0.245),13.4);
	plinth = max(plinth,0.89*chipped_lime(face,vec2(0.291,0.534),vec2(0.136,0.106),7.10));
	plinth = max(plinth,0.57*chipped_lime(face,vec2(0.695,0.816),vec2(0.128,0.161),10.74));
	return max(return_coat, plinth);
}

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float facade_x = dot(world - origin, wing_x);
	vec2 uv = vec2((facade_x + 2.05) / 3.06, 1.0 - world.y / 5.0);
	vec3 coat = texture(brush_mask, uv).rgb;
	float contact = 0.0;
	if (contact_wear > 0.0) {
		contact = contact_chipping(vec2(facade_x, world.y)) * contact_wear;
	}
	// The authored loss follows the jamb, corner, and masonry line.
	float edge = max(coat.r, contact);
	float topcoat = ink_step(0.42, edge);
	float earth = ink_step(0.61, edge);
	float old_surface = ink_step(0.68, coat.g) * (1.0 - topcoat);
	float pitting = ink_step(0.66, coat.b) * ink_step(0.42, coat.g);
	vec3 facing = mix(base.rgb, pale.rgb, 0.22 * old_surface);
	vec3 underskin = mix(base.rgb, exposed.rgb, 0.50) * 1.025;
	vec3 masonry = exposed.rgb * (0.91 + 0.11 * ink_step(0.56, coat.g));
	ALBEDO = mix(mix(facing, underskin, topcoat), masonry, earth) * (1.0 - 0.037 * pitting);
	ROUGHNESS = roughness;
	SPECULAR = 0.0;
}
