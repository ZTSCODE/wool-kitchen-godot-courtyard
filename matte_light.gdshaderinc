float hash3(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.17, 0.11, 0.39));
	return fract(17.0 * p.x * p.y * p.z * (p.x + p.y + p.z));
}

float block_noise(vec3 p) {
	vec3 a = floor(p);
	vec3 t = smoothstep(vec3(0.0), vec3(1.0), fract(p));
	return mix(
		mix(mix(hash3(a), hash3(a + vec3(1,0,0)), t.x),
			mix(hash3(a + vec3(0,1,0)), hash3(a + vec3(1,1,0)), t.x), t.y),
		mix(mix(hash3(a + vec3(0,0,1)), hash3(a + vec3(1,0,1)), t.x),
			mix(hash3(a + vec3(0,1,1)), hash3(a + vec3(1,1,1)), t.x), t.y), t.z);
}

uniform float directional_gain : hint_range(0.0, 1.0) = 1.0;
uniform float light_cut : hint_range(0.0, 1.0) = 0.43;
uniform float light_flatten : hint_range(0.0, 1.0) = 0.48;

#ifdef LOW_SHEEN
uniform float sheen : hint_range(0.0, 0.16) = 0.045;
#endif

float ink_step(float threshold, float amount) {
	float coverage = min(0.045, 0.55 * fwidth(amount));
	return smoothstep(threshold - coverage - 0.0001, threshold + coverage + 0.0001, amount);
}

float lantern_levels(float amount) {
	return 0.075 * ink_step(0.030, amount) + 0.185 * ink_step(0.155, amount)
		+ 0.320 * ink_step(0.385, amount) + 0.420 * ink_step(0.700, amount);
}

void light() {
	float cosine = max(dot(NORMAL, LIGHT), 0.0);
	float face = (0.20 + 0.08 * light_flatten) * step(0.04, cosine)
		+ 0.39 * step(light_cut, cosine) + 0.35 * step(0.72, cosine);
	float reach = LIGHT_IS_DIRECTIONAL ? directional_gain * ink_step(0.50, ATTENUATION) : lantern_levels(ATTENUATION);
	DIFFUSE_LIGHT += LIGHT_COLOR * reach * face / PI;
#ifdef LOW_SHEEN
	vec3 half_ray = normalize(LIGHT + VIEW);
	float highlight = step(0.985, dot(half_ray, NORMAL));
	SPECULAR_LIGHT += LIGHT_COLOR * (highlight * sheen * reach * step(light_cut, cosine)) / PI;
#endif
}