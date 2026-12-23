extends SceneTree

const Land = preload("res://src/land.gd")


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var game = load("res://src/play.tscn").instantiate()
	root.add_child(game)
	await process_frame
	var choose := InputEventKey.new()
	choose.keycode = KEY_1
	choose.pressed = true
	root.push_input(choose,true)
	await process_frame
	var camera: Camera3D = game.stage.camera
	var start: String = game.world.fingerprint()
	for level in [0,1,2,1]:
		game.stage.set_quality(level)
		game.stage.sync(game)
		var sky: Environment = game.stage.light.environment
		if sky.sdfgi_enabled != (level == 2) or sky.ssao_enabled != (level >= 1) or sky.tonemap_mode != Environment.TONE_MAPPER_AGX:
			push_error("Profil graphique incorrect")
			quit(5)
			return
		if game.world.fingerprint() != start or game.stage.groups.guard0.multimesh.visible_instance_count != 12:
			push_error("État ou effectif modifié par le rendu")
			quit(6)
			return
	for zoom in [0.55,1.0,1.65,2.1]:
		game.zoom = zoom
		game.center = Vector2(26.25,24.5)*Land.S
		game.update_camera()
		game.stage.sync(game)
		var batch = game.stage.groups.guard0
		if (batch.multimesh.mesh == batch.distant) != (zoom < 0.78):
			push_error("Niveau de détail incorrect")
			quit(7)
			return
		for coord in [Vector2(23.5,23.5),Vector2(25,26),Vector2(28.1,25)]:
			var screen := camera.unproject_position(Land.ground(coord))
			var back: Vector2 = game.local_point(screen)/Land.S
			if back.distance_to(coord) > 0.001:
				push_error("Décalage de caméra : " + str(back))
				quit(1)
				return
	game.command(1)
	game.cursor = camera.unproject_position(Land.ground(Vector2(21.5,27.5)))
	game.stage.sync(game)
	if not game.stage.preview.visible:
		push_error("Aperçu de maison absent")
		quit(2)
		return
	game.cursor = camera.unproject_position(Land.ground(Vector2(18.5,23.5)))
	game.stage.sync(game)
	if game.stage.preview.visible or start != game.world.fingerprint():
		push_error("Placement ou état de la simulation incorrect")
		quit(3)
		return
	var house := Vector2i(16,21)
	game.world.add_site(house,"house",0)
	var silhouettes := []
	for age in range(1,5):
		game.world.age = age
		game.stage.sync(game)
		var home: Dictionary = game.stage.buildings[house]
		var count := 0
		for mesh in home.model.meshes.values():
			count += mesh.instance_count
		if home.age != age or count in silhouettes:
			quit(4)
			return
		silhouettes.append(count)
	print("Projection, aperçu et quatre maisons validés")
	quit(0)
