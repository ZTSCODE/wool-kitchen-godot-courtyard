shader_type spatial;
render_mode specular_disabled;
#include "res://matte_light.gdshaderinc"

uniform sampler2D brush_mask : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 base : source_color = vec4(0.33, 0.41, 0.27, 1.0);
uniform vec4 exposed : source_color = vec4(0.49, 0.38, 0.26, 1.0);
uniform float roughness : hint_range(0.7, 1.0) = 0.96;
uniform float wear : hint_range(0.0, 1.0) = 0.37;
uniform bool follow_x = false;
varying vec3 local_pos;
varying flat vec3 seed_pos;

void vertex() {
	local_pos = VERTEX;
	seed_pos = MODEL_MATRIX[3].xyz;
}

void fragment() {
	vec3 p = local_pos;
	if (follow_x) {
		p.xy = p.yx;
	}
	vec2 uv = vec2((p.x + p.z * 0.71) * 2.9, p.y * 0.72);
	uv += fract(seed_pos.xz * vec2(0.59, 0.74));
	vec3 finish = texture(brush_mask, uv).rgb;
	float brush = finish.b - finish.r * 0.50;
	vec3 grain = base.rgb * (0.87 + 0.10 * ink_step(0.26, brush) + 0.12 * ink_step(0.52, brush));
	float broken_paint = ink_step(0.47, finish.g) * wear * 0.83;
	ALBEDO = mix(grain, exposed.rgb, broken_paint);
	ROUGHNESS = roughness;
	SPECULAR = 0.0;
}
