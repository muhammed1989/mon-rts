extends Node

const Art = preload("res://src/village_art.gd")
const KEYS := ["house","farm","barracks","mill","sawmill","quarry","manor","landmark"]
const EFFECTS := ["+5 places","Cultiver la nourriture","Former des soldats",
	"Dépôt de nourriture","Dépôt de bois","Dépôt de pierre et d’or","+12 places"]
var images := {}
var last_age := 0


# Rendre les modèles une fois par âge, hors de la scène de la partie.
func refresh(world) -> void:
	if last_age == world.age:
		return
	last_age = world.age
	for old in get_children():
		old.queue_free()
	for key in KEYS:
		var vp := SubViewport.new()
		vp.size = Vector2i(96,96)
		vp.own_world_3d = true
		vp.transparent_bg = true
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		add_child(vp)
		var model := Art.new()
		model.building(world.nation.building.model if key == "landmark" else key,world.age)
		if int(world.rules[key].get("age",1)) > world.age:
			model.material.vertex_color_use_as_albedo = false
			model.material.albedo_color = Color("888888")
		vp.add_child(model)
		var light := DirectionalLight3D.new()
		light.rotation = Vector3(-0.87,-0.61,0)
		light.light_energy = 0.65
		vp.add_child(light)
		var camera := Camera3D.new()
		camera.environment = Environment.new()
		camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		camera.environment.ambient_light_color = Color.WHITE
		camera.environment.ambient_light_energy = 0.55
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		var tall: bool = key == "manor" or (key == "house" and world.age == 4)
		camera.size = 3.55 if tall or key == "barracks" else 3.14
		camera.rotation.x = -0.51
		camera.position = camera.basis.z*10+Vector3.UP*(0.2 if key == "farm" else (1.24 if tall else 0.9))
		vp.add_child(camera)
		images[key] = vp.get_texture()
