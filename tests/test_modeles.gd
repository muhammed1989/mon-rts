extends SceneTree

const Models = preload("res://src/models.gd")


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var total := 0
	for section in ["units","buildings","nature"]:
		for spec in Models.catalog[section].values():
			var path: String = spec if spec is String else spec[0]
			var mesh := Models.mesh(path)
			if not mesh or mesh.get_aabb().size.length() == 0:
				push_error("Maillage manquant ou vide "+path)
				quit(1)
				return
			total += 1
	var scene = load("res://tests/galerie.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	for nation in scene.nations:
		for code in [KEY_1,KEY_2,KEY_3,KEY_4,KEY_TAB]:
			var e := InputEventKey.new()
			e.keycode = code
			e.pressed = true
			scene._input(e)
			var fingerprint: String = scene.world.fingerprint()
			scene.frame_gallery()
			if fingerprint != scene.world.fingerprint() or scene.world.tick != 0:
				quit(2)
				return
			await process_frame
	print(total," modèles vérifiés, galerie des quatre âges et des deux civilisations")
	scene.sound.finish()
