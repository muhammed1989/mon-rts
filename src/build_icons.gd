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
	for key in KEYS + world.CORPS + ["worker","hall","tower","next_age"]:
		var vp := SubViewport.new()
		vp.size = Vector2i(96,96)
		vp.own_world_3d = true
		vp.transparent_bg = true
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		add_child(vp)
		var model := Art.new()
		model.accent_color = Art.Models.heraldry(world.nation)
		var person: bool = world.army.has(key)
		var shape: String = key
		if person:
			shape = world.army[key].get("model",key)
			model.body(shape,key == "tower",model.accent_color,key == "champion")
			model.rotation.y = -0.62 if shape == "engine" else -0.38
			if shape != "tower":
				var item := Art.new()
				item.tool(shape)
				item.position = Vector3(0.26,0.93 if shape == "rider" else 0.46,0.13)
				item.rotation.x = 0.22
				if shape == "engine":
					item.position = Vector3(0,0.7,0.2)
					item.rotation.x = -0.21
				model.add_child(item)
		elif key == "next_age":
			model.building("house",mini(4,world.age+1))
		else:
			model.building(world.nation.building.model if key == "landmark" else key,world.age)
		if key in KEYS and int(world.rules[key].get("age",1)) > world.age:
			model.material.vertex_color_use_as_albedo = false
			model.material.albedo_color = Color("888888")
			for child in model.get_children():
				child.material_override = model.material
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
		var tall: bool = key == "manor" or (key == "house" and world.age == 4) or (key == "next_age" and world.age >= 3)
		camera.size = 3.55 if tall or key == "barracks" else 3.14
		camera.rotation.x = -0.51
		camera.position = camera.basis.z*10+Vector3.UP*(0.2 if key == "farm" else (1.24 if tall else 0.9))
		if person or key == "hall":
			camera.rotation.x = -0.32
			camera.size = {"rider":2.25,"engine":2.13,"tower":3.9,"hall":4.3}.get(shape,1.58)
			camera.position = camera.basis.z*10+Vector3.UP*camera.size*0.42
		vp.add_child(camera)
		images[key] = vp.get_texture()


func paint(h: Control, key: String, box: Rect2, dim := false) -> void:
	var tint := Color("879397") if dim else Color.WHITE
	if images.has(key):
		h.draw_texture_rect(images[key],box,false,tint)
		return
	var p := box.get_center()
	var s := box.size.x/80
	var gold := Color("ffce79")*tint
	var steel := Color("d3ebf5")*tint
	var teal := Color("418f91")*tint
	match key:
		"steel":
			h.draw_line(p+Vector2(-24,24)*s,p+Vector2(18,-18)*s,gold,7*s,true)
			h.draw_colored_polygon(PackedVector2Array([p+Vector2(-14,6)*s,p+Vector2(13,-22)*s,
				p+Vector2(26,-26)*s,p+Vector2(22,-13)*s,p+Vector2(-6,14)*s]),steel)
			h.draw_line(p+Vector2(-22,2)*s,p+Vector2(-2,22)*s,gold,5*s,true)
		"mail":
			for i in 2:
				var k := s*(1.0-i*0.16)
				h.draw_colored_polygon(PackedVector2Array([p+Vector2(-23,-19)*k,p+Vector2(0,-26)*k,
					p+Vector2(23,-19)*k,p+Vector2(19,12)*k,p+Vector2(0,28)*k,p+Vector2(-19,12)*k]),steel if not i else teal)
			h.draw_line(p+Vector2.UP*17*s,p+Vector2.DOWN*18*s,gold,5*s)
			h.draw_line(p+Vector2(-14,-5)*s,p+Vector2(14,-5)*s,gold,5*s)
		"sights":
			for i in 4:
				h.draw_circle(p,(25-6*i)*s,steel if i%2 == 0 else Color("be5536")*tint)
			h.draw_line(p,p+Vector2(26,-26)*s,gold,4*s,true)
			h.draw_line(p+Vector2(19,-19)*s,p+Vector2(20,-30)*s,gold,5*s,true)
		"tradition":
			var star := PackedVector2Array()
			for i in 16:
				star.append(p+Vector2.UP.rotated(i*PI/8)*s*(29 if i%2 == 0 else 16))
			h.draw_colored_polygon(star,gold)
			h.draw_circle(p,12*s,teal)
			h.draw_circle(p,6*s,steel)
