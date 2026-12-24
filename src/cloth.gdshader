shader_type spatial;
render_mode cull_disabled;
uniform sampler2D fabric : source_color, hint_default_white, filter_linear_mipmap;
uniform vec4 team : source_color;
uniform vec4 dye : source_color = vec4(1.);
uniform float metal;
uniform float rough = 0.8;
uniform float height;
uniform bool mounted;
uniform bool worker;
uniform bool archer;
uniform bool elite;
varying float level;

void vertex() {
	level = VERTEX.y / height;
	float side = sign(VERTEX.x);
	if (mounted) {
		side *= sign(VERTEX.z);
	}
	float leg = 1.0 - smoothstep(0.0, mounted ? 0.32 : 0.45, level);
	float gait = INSTANCE_CUSTOM.x * side;
	VERTEX.z += gait * leg * (mounted ? 0.26 : 0.17);
	VERTEX.y += max(0.,gait) * leg * 0.08;
}

void fragment() {
	vec3 base = texture(fabric,UV).rgb * dye.rgb;
	if (worker) {
		base *= level < 0.46 ? vec3(0.38,0.20,0.095) : vec3(1.,0.68,0.35);
	}
	if (archer) {
		base = max(base,level > 0.7 ? vec3(0.14,0.23,0.09) : vec3(0.19,0.074,0.026));
	}
	float band = mounted ? 0.64 : 0.52;
	if (level > band && level < band + 0.175) {
		base = team.rgb * (0.82 + base.g * 0.58);
	}
	if (elite && level > 0.9) {
		base = vec3(0.95,0.54,0.08);
	}
	ALBEDO = base;
	METALLIC = metal;
	ROUGHNESS = rough;
}
