shader_type spatial;
render_mode world_vertex_coords;

varying vec3 ground;

void vertex() {
	ground = VERTEX;
}

float hash(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*vec3(0.1031,0.1030,0.0973));
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}

float patch(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = smoothstep(vec2(0.),vec2(1.),fract(p));
	return mix(mix(hash(cell),hash(cell+vec2(1.,0.)),f.x),
	           mix(hash(cell+vec2(0.,1.)),hash(cell+1.),f.x),f.y);
}

void fragment() {
	vec3 pigment = pow(COLOR.rgb,vec3(2.2));
	if (ground.y < 0.001) {
		vec2 p = ground.xz;
		float grain = patch(p*13.0);
		float field = patch(p*0.36)*0.63+patch(p*1.3)*0.27+grain*0.1;
		pigment *= mix(vec3(0.38,0.65,0.72),vec3(1.13,1.14,0.93),smoothstep(0.12,0.88,field));
		pigment += vec3(0.12,0.062,0.009)*smoothstep(0.71,0.9,field);
		pigment *= 0.91+0.16*grain;
	}
	ALBEDO = pigment;
	ROUGHNESS = 0.96;
}
