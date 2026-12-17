shader_type spatial;
render_mode specular_disabled;
#include "res://matte_light.gdshaderinc"

uniform vec4 base : source_color = vec4(.68,.60,.51,1.0);
uniform vec4 crease_color : source_color = vec4(.30,.24,.22,1.0);
uniform float roughness : hint_range(.7,1.0) = .97;
varying vec3 object_frag;

void vertex() {
	object_frag = VERTEX;
}
void fragment() {
	float vertical_fold = sin(24.0*object_frag.x + 3.92*object_frag.y + 2.25*sin(6.41*object_frag.z));
	float band = ink_step(.67, vertical_fold) * .15;
	float dye = ink_step(.60, block_noise(object_frag * 26.0));
	ALBEDO = mix(base.rgb, crease_color.rgb, band) * (.972 + .033 * dye);
	ROUGHNESS = roughness;
	SPECULAR = 0.0;
}
