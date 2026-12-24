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
const Batch = preload("res://src/unit_batch.gd")
var light := preload("res://src/daylight.gd").new()
var groups := {}
var scene_world


func setup(world) -> void:
	scene_world = world
	add_child(light)
	camera.far = 114
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.rotation.x = -Land.PITCH
	add_child(camera)
	camera.current = true
	add_child(land)
	land.setup(world)
	set_quality(1)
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


func set_quality(level: int) -> void:
	light.configure(level)
	land.set_materials(light.legacy)


func pivot_for(figure: Node3D, key: String, model) -> Node3D:
	var pivot := Node3D.new()
	figure.add_child(pivot)
	if model.imported or not model.meshes.is_empty():
		if not groups.has(key):
			var batch := Batch.new()
			batch.setup(model)
			add_child(batch)
			groups[key] = batch
		groups[key].pivots.append(pivot)
	return pivot


func add_unit(u: Dictionary) -> void:
	var key: String = u.kind+str(u.team)
	if not templates.has(key):
		var body := Model.new()
		body.body(u.model,u.team == 1,Model.Models.heraldry(scene_world.nation),u.kind == "champion")
		var tool := Model.new()
		tool.tool(u.model)
		templates[key] = [body,tool]
	var figure := Node3D.new()
	add_child(figure)
	pivot_for(figure,key,templates[key][0])
	pivot_for(figure,key+"_tool",templates[key][1])
	for index in (4 if u.model == "rider" else 2):
		var s := -1 if index%2 == 0 else 1
		var foot := pivot_for(figure,"boots",templates.leg[0])
		foot.position = Vector3(0.103*s,0.27,0)
		if u.model == "rider":
			foot.position = Vector3(s*0.154,0.47,-0.29 if index < 2 else 0.29)
			foot.scale.y = 1.75
		foot.visible = u.kind not in ["engine","tower"] and not templates[key][0].imported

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
			ghost.accent_color = Model.Models.heraldry(scene_world.nation)
			ghost.building(scene_world.nation.building.model if preview_kind == "landmark" else preview_kind,preview_age)
			ghost.material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			ghost.material.albedo_color = Color(0.9,1.0,0.84,0.63)
			for mesh in ghost.get_children():
				mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mesh.transparency = 0.4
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
		model.accent_color = Model.Models.heraldry(scene_world.nation)
		model.building(scene_world.nation.building.model if kind == "landmark" else kind,scene_world.age)
		model.position = Land.ground(Vector2(cell)+Vector2.ONE)
		for part in model.get_children():
			part.gi_mode = GeometryInstance3D.GI_MODE_STATIC
		if kind in ["hall","barracks","house","manor"]:
			var occlusion := OccluderInstance3D.new()
			var box := BoxOccluder3D.new()
			box.size = Vector3(0.94,0.54,0.94)
			occlusion.occluder = box
			occlusion.position.y = 0.28
			model.add_child(occlusion)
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
		figure.get_child(0).set_meta("step",step)
		var item := figure.get_child(1)
		item.position = Vector3(0.174,0.49+absf(step)*0.042,0.092)
		item.scale = Vector3.ONE*(0.69 if worker else 0.92)
		item.rotation.x = 0.85+sin(clock*0.43)*0.99 if worker and scene_world.working(i) else 0.13
		if u.model == "rider":
			item.position.y += 0.48
			item.position.x = 0.23
			figure.get_child(4).rotation.x = -0.62*step
			figure.get_child(5).rotation.x = 0.62*step
		if u.kind == "engine":
			item.scale = Vector3.ONE
			item.position = Vector3(0,0.7,0.2-firing*0.25)
			item.rotation.x = -0.21
		elif not worker:
			item.rotation.x += firing*1.1
		figure.get_child(2).rotation.x = 0.64*step
		figure.get_child(3).rotation.x = -0.64*step
	# Marge pour les ombres et les armes en bord d’écran.
	var span: Vector2 = get_viewport().get_visible_rect().size/(Land.S*view.zoom)
	var mid := Land.ground(view.center/Land.S)
	span.y *= Land.DEPTH
	var area := Rect2(Vector2(mid.x,mid.z)-span/2,span).grow(5)
	var coarse: bool = not light.legacy and view.zoom < [1.01,0.78,0.62][light.quality]
	for batch in groups.values():
		batch.update_instances(coarse,area)
