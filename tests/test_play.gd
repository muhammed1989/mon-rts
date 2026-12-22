extends SceneTree

var game
var failed := false


func _initialize() -> void:
	run.call_deferred()


func check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error(message)


func mouse(button: MouseButton, point: Vector2, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.position = point
	event.button_index = button
	event.pressed = pressed
	root.push_input(event, true)


func key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event, true)


func run() -> void:
	game = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(game)
	await process_frame
	var p: Vector2 = game.field.position + game.shown(0)
	mouse(MOUSE_BUTTON_LEFT,p,true)
	mouse(MOUSE_BUTTON_LEFT,p,false)
	check(game.selection == [0],"Clic")
	mouse(MOUSE_BUTTON_LEFT,p-Vector2(24,30),true)
	mouse(MOUSE_BUTTON_LEFT,p+Vector2(306,216),false)
	check(game.selection.size() == 12,"Rectangle")
	mouse(MOUSE_BUTTON_RIGHT,p+Vector2(350,120),true)
	mouse(MOUSE_BUTTON_RIGHT,p+Vector2(350,120),false)
	check(game.targets.size() == 12,"Déplacement")
	game._process(0.15)
	check(game.world.tick >= 3,"Horloge")
	mouse(MOUSE_BUTTON_WHEEL_UP,p,true)
	check(game.zoom > 1,"Zoom")
	key(KEY_ESCAPE)
	check(game.selection.is_empty(),"Désélection")
	await process_frame
	key(KEY_T)
	check(game.selection.size() == 12,"Sélection totale")
	key(KEY_F1)
	check(game.help.visible,"Accueil")
	key(KEY_F1)
	check(not game.help.visible,"Reprise")
	print("Fin du test de commandes")
	quit(1 if failed else 0)
