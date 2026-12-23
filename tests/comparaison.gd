extends "res://src/play.gd"

# Une seule carte figée, sans appel à advance() ni écriture des préférences.
const Nations = preload("res://src/simulation/civilisations.gd")
const MAP_BEFORE = preload("res://tests/reference/carte.png")
const VILLAGE_BEFORE = preload("res://tests/reference/village.png")
var before := false


func _ready() -> void:
	get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	add_child(sound)
	start_game(Nations.catalog()[0])
	sound.music.stream_paused = true
	set_process(false)
	hud.draw.disconnect(draw_hud)
	hud.draw.connect(draw_guide)
	zoom = 0.79
	center = Vector2(26.5,23.5)*S
	stage.set_quality(1)
	resized.connect(frame_map)
	frame_map()


func frame_map() -> void:
	update_camera()
	stage.sync(self)
	hud.queue_redraw()


func _input(e: InputEvent) -> void:
	if not e is InputEventKey or not e.pressed or e.echo:
		return
	match e.keycode:
		KEY_ESCAPE: sound.finish()
		KEY_SPACE: before = not before
		KEY_1,KEY_2,KEY_3:
			before = false
			stage.set_quality(e.keycode-KEY_1)
		KEY_TAB:
			zoom = 1.48 if zoom < 1.0 else 0.79
			center = Vector2(20,23)*S if zoom > 1.0 else Vector2(26.5,23.5)*S
	frame_map()


func draw_guide() -> void:
	if before:
		hud.draw_texture(VILLAGE_BEFORE if zoom > 1.0 else MAP_BEFORE,Vector2.ZERO)
	var mode_name: String = "Avant • capture OpenGL" if before else "Forward+ • "+stage.light.LEVELS[stage.light.quality]
	var pos := Vector2(22,size.y-64)
	hud.draw_rect(Rect2(pos,Vector2(855,42)),INK)
	label(hud,pos+Vector2(15,27),mode_name,GOLD,16)
	label(hud,pos+Vector2(236,27),"Espace  Comparer     1 / 2 / 3  Qualité     Tab  Changer de vue     Échap  Quitter",IVORY,15)
