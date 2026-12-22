extends SceneTree

var screen: Control


func _initialize() -> void:
	run.call_deferred()


func tap(key: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.pressed = true
	root.push_input(event)
	var release := event.duplicate() as InputEventKey
	release.pressed = false
	root.push_input(release)


func run() -> void:
	var scene := load(ProjectSettings.get_setting("application/run/main_scene")) as PackedScene
	if scene == null:
		push_error("Scène de départ introuvable")
		quit(1)
		return
	screen = scene.instantiate() as Control
	root.add_child(screen)
	await process_frame
	if screen.get("credits") != false:
		push_error("Accueil absent")
		quit(1)
		return
	tap(KEY_ENTER)
	await process_frame
	if screen.get("credits") != true:
		push_error("Crédits absents")
		quit(1)
		return
	tap(KEY_ENTER)
	await process_frame
	if screen.get("credits") != false:
		push_error("Retour impossible")
		quit(1)
		return
	print("Accueil, crédits et retour validés. Test de fermeture.")
	tap(KEY_ESCAPE)
	await process_frame
	await process_frame
	push_error("Échap ne ferme pas la fenêtre")
	quit(1)
