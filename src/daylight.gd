extends WorldEnvironment

const LEVELS := ["Bas","Moyen","Élevé"]
var sun := DirectionalLight3D.new()
var quality := 1
var legacy := false


func _ready() -> void:
	add_child(sun)
	sun.rotation = Vector3(-0.88,-0.98,0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 100
	sun.directional_shadow_blend_splits = true
	sun.directional_shadow_split_1 = 0.39
	sun.directional_shadow_split_2 = 0.54
	sun.directional_shadow_split_3 = 0.68
	sun.shadow_normal_bias = 1.15
	sun.shadow_bias = 0.075


func configure(level: int) -> void:
	quality = clampi(level,0,2)
	legacy = RenderingServer.get_current_rendering_method() == "gl_compatibility"
	var high := quality == 2
	var medium := quality >= 1
	var viewport := get_viewport()
	viewport.use_occlusion_culling = not legacy
	var env := Environment.new()
	environment = env
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	if legacy:
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color("243c40")
		env.ambient_light_color = Color("c4d6ef")
		env.ambient_light_energy = 0.51
		viewport.msaa_3d = Viewport.MSAA_4X
		sun.rotation = Vector3(-0.79,-0.99,0)
		sun.light_color = Color("fff0d4")
		sun.light_energy = 0.55
		sun.light_angular_distance = 0
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		return
	viewport.msaa_3d = Viewport.MSAA_4X if high else (Viewport.MSAA_2X if medium else Viewport.MSAA_DISABLED)
	sun.rotation = Vector3(-0.88,-0.98,0)
	sun.light_color = Color("ffe2b3")
	sun.light_energy = 1.34
	sun.light_angular_distance = 0.16 if high else 0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if high else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_split_1 = 0.39 if high else 0.55
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	var atmosphere := ProceduralSkyMaterial.new()
	atmosphere.sky_top_color = Color("467cad")
	atmosphere.sky_horizon_color = Color("ffebc9")
	atmosphere.sun_angle_max = 12.0
	env.sky.sky_material = atmosphere
	env.ambient_light_color = Color("bbd4ff")
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.07
	env.tonemap_agx_contrast = 1.52
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.28
	env.glow_enabled = medium
	env.glow_intensity = 0.24
	env.glow_bloom = 0.035
	env.ssao_enabled = medium
	env.ssao_radius = 0.74
	env.ssao_intensity = 2.4
	env.ssao_light_affect = 0.58
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 46.0
	env.fog_depth_end = 96.0
	env.fog_density = 0.11
	env.fog_light_color = Color("b1ccdf")
	env.fog_sky_affect = 0.08
	env.ssr_enabled = high
	env.ssr_max_steps = 32
	env.sdfgi_enabled = high
	env.sdfgi_cascades = 4
	env.sdfgi_min_cell_size = 0.16
	env.sdfgi_use_occlusion = true
	env.sdfgi_read_sky_light = true
	env.sdfgi_normal_bias = 1.05
	env.sdfgi_probe_bias = 1.1
	env.sdfgi_energy = 0.92
