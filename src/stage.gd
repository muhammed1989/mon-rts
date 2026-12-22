extends Node3D

const Land = preload("res://src/land.gd")
const Model = preload("res://src/village_art.gd")
var land := Land.new()
var camera := Camera3D.new()
var buildings := {}
var figures := []
var templates := {}
var preview: Node3D
var preview_kind := ""
var preview_age := 0
const CORPSE_SECONDS := 8
var scene_world


func setup(world) -> void:
	scene_world = world
	var sky := Environment.new()
	sky.background_mode = Environment.BG_COLOR
	sky.background_color = Color("243c40")
	sky.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	sky.ambient_light_color = Color("c4d6ef")
	sky.ambient_light_energy = 0.51
	get_viewport().msaa_3d = Viewport.MSAA_4X
	camera.far = 114
	camera.environment = sky
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.rotation.x = -Land.PITCH
	add_child(camera)
	camera.current = true
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.79,-0.99,0)
	sun.light_color = Color("fff0d4")
	sun.light_energy = 0.55
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 120
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.shadow_normal_bias = 1.6
	sun.shadow_bias = 0.16
	add_child(sun)
	add_child(land)
	land.setup(world)
	var leg := Model.new()
	leg.boot()
	templates["leg"] = [leg]


func _exit_tree() -> void:
	for models in templates.values():
		for model in models:
			model.free()


func focus(center: Vector2, height: float, zoom: float) -> void:
	camera.size = height/(Land.S*zoom)
	camera.position = Land.ground(center/Land.S)+camera.basis.z*55


func add_unit(u: Dictionary) -> void:
	var key: String = u.kind+str(u.team)
	if not templates.has(key):
		var body := Model.new()
		body.body(u.model,u.team == 1,Color.from_string(scene_world.nation.color,Color.BLUE),u.kind == "champion")
		var tool := Model.new()
		tool.tool(u.model)
		templates[key] = [body,tool]
	var figure := Node3D.new()
	add_child(figure)
	for model in templates[key]:
		figure.add_child(model.duplicate())
	for index in (4 if u.model == "rider" else 2):
		var s := -1 if index%2 == 0 else 1
		var foot: Node3D = templates.leg[0].duplicate()
		foot.position = Vector3(0.103*s,0.27,0)
		if u.model == "rider":
			foot.position = Vector3(s*0.154,0.47,-0.29 if index < 2 else 0.29)
			foot.scale.y = 1.75
		foot.visible = u.kind not in ["engine","tower"]
		figure.add_child(foot)
	figures.append(figure)


func placement(view) -> void:
	if view.mode != preview_kind or preview_age != scene_world.age:
		preview_age = scene_world.age
		if preview:
			preview.queue_free()
			preview = null
		preview_kind = view.mode
		if not preview_kind.is_empty():
			var ghost := Model.new()
			ghost.building(scene_world.nation.building.model if preview_kind == "landmark" else preview_kind,preview_age)
			ghost.material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			ghost.material.albedo_color = Color(0.9,1.0,0.84,0.63)
			for mesh in ghost.get_children():
				mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(ghost)
			preview = ghost
	if preview:
		var cell := Vector2i((view.local_point(view.cursor)/Land.S).floor())
		preview.visible = scene_world.valid(cell) and not view.mini_rect().has_point(view.cursor)
		preview.position = Land.ground(Vector2(cell)+Vector2.ONE)


func sync(view) -> void:
	placement(view)
	land.refresh_deposits(scene_world)
	for cell in scene_world.sites:
		var site: Dictionary = scene_world.sites[cell]
		var kind: String = "site" if site.left else site.kind
		if buildings.has(cell):
			if buildings[cell].kind == kind and buildings[cell].age == scene_world.age:
				continue
			buildings[cell].model.queue_free()
		var model := Model.new()
		model.building(scene_world.nation.building.model if kind == "landmark" else kind,scene_world.age)
		model.position = Land.ground(Vector2(cell)+Vector2.ONE)
		add_child(model)
		buildings[cell] = {"kind":kind,"model":model,"age":scene_world.age}
	for i in scene_world.units.size():
		var u: Dictionary = scene_world.units[i]
		var worker := u.has("worker")
		if i >= figures.size():
			add_unit(u)
		var figure: Node3D = figures[i]
		if u.hp <= 0:
			var elapsed: float = (scene_world.tick-u.fallen_at+view.accumulator)/scene_world.RATE
			figure.visible = elapsed < CORPSE_SECONDS and not u.fixed and u.kind != "engine"
			if figure.visible:
				var fall := smoothstep(0.0,0.42,elapsed)
				figure.position = Land.ground(Vector2(u.cell)+Vector2(0.5,0.5))
				if scene_world.tile(u.cell) == scene_world.BRIDGE:
					figure.position.y += 0.104
				figure.rotation.z = (1 if i%2 else -1)*fall*PI/2
				figure.position.y += 0.18*fall - smoothstep(CORPSE_SECONDS-1.0,CORPSE_SECONDS,elapsed)
				figure.get_child(1).visible = false
			continue
		figure.position = Land.ground(view.shown(i)/Land.S)
		if scene_world.tile(u.next) == scene_world.BRIDGE or scene_world.tile(u.cell) == scene_world.BRIDGE:
			figure.position.y = 0.104
		var clock: float = scene_world.tick+view.accumulator
		var step := sin(clock*PI/4) if u.cell != u.next else 0.0
		var firing: float = maxf(0,1.0-(clock-u.last_fire)/8.0)
		var yaw: float = u.face*0.42
		if clock-u.last_fire < 24:
			yaw = atan2(u.aim.x,u.aim.y)
		if u.fixed:
			continue
		if u.cell != u.next:
			yaw = atan2(u.next.x-u.cell.x,u.next.y-u.cell.y)
		figure.rotation.y = lerp_angle(figure.rotation.y,yaw,0.28)
		figure.get_child(0).position.y = absf(step)*0.043
		var item := figure.get_child(1)
		item.position = Vector3(0.257,0.465+absf(step)*0.042,0.137)
		item.rotation.x = 0.85+sin(clock*0.43)*0.99 if worker and scene_world.working(i) else 0.13
		if u.model == "rider":
			item.position.y += 0.48
			figure.get_child(4).rotation.x = -0.62*step
			figure.get_child(5).rotation.x = 0.62*step
		if u.kind == "engine":
			item.position = Vector3(0,0.7,0.2-firing*0.25)
			item.rotation.x = -0.21
		elif not worker:
			item.rotation.x += firing*1.1
		figure.get_child(2).rotation.x = 0.64*step
		figure.get_child(3).rotation.x = -0.64*step
