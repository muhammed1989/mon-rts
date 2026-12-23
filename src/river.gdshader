shader_type spatial;
render_mode world_vertex_coords;

varying vec2 river;

void vertex() {
	river = VERTEX.xz;
}

void fragment() {
	float t = TIME * 0.9;
	float a = sin(river.y * 11.0 - t * 1.8 + sin(river.x * 5.2 + t));
	float b = sin(river.x * 7.0 + river.y * 19.0 - t * 2.4);
	float c = sin(river.y * 2.2 + river.x * 3.2 - t);
	float crest = smoothstep(1.63, 2.0, a + b);
	ALBEDO = mix(vec3(0.012,0.135,0.21),vec3(0.026,0.34,0.36),0.49+c*0.26+a*0.09);
	ALBEDO += vec3(0.12,0.22,0.23)*crest;
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(b*0.048,0.0,a*0.08,0.0)).xyz);
	ROUGHNESS = 0.24 + 0.09*c;
	SPECULAR = 0.38;
}
