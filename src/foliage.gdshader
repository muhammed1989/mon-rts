shader_type spatial;
render_mode cull_disabled;
uniform vec4 foliage : source_color;
varying vec3 local;
varying float tint;

void vertex() {
	local = VERTEX;
	tint = fract(sin(dot(MODEL_MATRIX[3].xz, vec2(15.7,63.4)))*4291.2);
}

float leaf(vec3 p) {
	return fract(sin(dot(floor(p),vec3(19.15,76.4,8.52)))*4375.3);
}

void fragment() {
	vec3 base = mix(foliage.rgb,vec3(0.23,0.31,0.049),0.38*tint);
	float dapple = leaf(local*23.)*0.42+leaf(local*12.)*0.58;
	ALBEDO = base*(0.43+0.50*local.y)*(0.65+0.77*dapple);
	ROUGHNESS = 0.9;
}
