shader_type sky;

uniform vec4 high_sky : source_color = vec4(.354,.242,.424,1.0);
uniform vec4 low_sky : source_color = vec4(.500,.264,.409,1.0);
uniform vec4 cloud_ink : source_color = vec4(.251,.216,.347,1.0);

float curve(float x, float a, float b, float width) {
	return smoothstep(a,a+width,x) * (1.0-smoothstep(b-width,b,x));
}

float cloud_blade(float azimuth, float elevation, vec4 bounds, float seed) {
	float phase = azimuth*31.5+seed;
	float wobble = .0032*sin(phase) + .002*sin(phase*1.83+seed*3.1) + .0009*cos(phase*3.13);
	float gate = curve(azimuth,bounds.x,bounds.y,.091);
	float tip = .006*sin(phase*.36)+.009;
	float thickness = bounds.w*(.39 + .7*gate)+tip*.15;
	float ragged = .00135*sin(azimuth*193.1+seed) + .00082*cos(azimuth*312.2-seed);
	float shape = 1.0 - smoothstep(max(.001,thickness-.0018),thickness+.0009,abs(elevation-bounds.z-wobble-ragged));
	return shape*gate;
}

void sky() {
	float turn = atan(EYEDIR.x,-EYEDIR.z);
	float altitude = atan(EYEDIR.y,length(EYEDIR.xz));
	float projected_height = tan(altitude)/max(.52,cos(turn-.545));
	float horizon_band = .408 + .015 * sin(turn * 8.0 + 1.2) + .004 * cos(turn * 31.0) + .0018 * sin(turn * 141.0);
	vec3 backdrop = projected_height >= horizon_band ? high_sky.rgb : low_sky.rgb;
	float upper = cloud_blade(turn,projected_height-.009*sin(turn*4.7),vec4(1.12,1.44,.501,.0089),.7);
	float middle = cloud_blade(turn,projected_height-.012*cos(turn*5.3),vec4(.775,1.199,.425,.0082),2.43);
	float broken = cloud_blade(turn,projected_height,vec4(.877,1.164,.397,.0041),4.6);
	float fine = cloud_blade(turn,projected_height,vec4(.937,1.278,.366,.0031),6.1);
	float sidelight = upper*.69 + middle*.47 + broken*.35 + fine*.29;
	COLOR = sidelight > .252 ? mix(backdrop,cloud_ink.rgb,.53) : backdrop;
}
