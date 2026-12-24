extends "res://src/play.gd"

# Vitrine isolée. Aucun ordre et aucun pas de simulation.
const Nations = preload("res://src/simulation/civilisations.gd")
var nations := Nations.catalog()
var selected := 0
var era := 3


func _ready() -> void:
	get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	add_child(sound)
	sound.music.stream_paused = true
	set_process(false)
	field = Node2D.new()
	add_child(field)
	hud = Control.new()
	add_child(hud)
	hud.draw.connect(guide)
	zoom = 1.24
	center = Vector2(21.3,22.45)*S
	compose()
	resized.connect(frame_gallery)


func compose() -> void:
	if stage:
		stage.queue_free()
	world = Battle.new(1777,nations[selected])
	world.age = era
	for j in 4:
		world.add_site(Vector2i([15,18,21,25][j],19),["house","barracks","mill","quarry"][j],0)
	for j in 4:
		world.create(Vector2i(21+j*2,22),["bow","rider","champion","worker"][j],0)
	world.add_site(Vector2i(15,23),"farm",0)
	stage = Stage.new()
	add_child(stage)
	stage.setup(world)
	stage.set_quality(2)
	frame_gallery()


func frame_gallery() -> void:
	update_camera()
	stage.sync(self)
	hud.queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		sound.finish()


func _input(e: InputEvent) -> void:
	if not e is InputEventKey or not e.pressed or e.echo:
		return
	match e.keycode:
		KEY_ESCAPE: sound.finish()
		KEY_TAB:
			selected = (selected+1)%nations.size()
			compose()
		KEY_1,KEY_2,KEY_3,KEY_4:
			era = e.keycode-KEY_1+1
			world.age = era
			frame_gallery()


func guide() -> void:
	var r := Rect2(18,14,425,42)
	Trim.frame(hud,r)
	label(hud,r.position+Vector2(14,26),"%s   •   Âge %d   •   %s" % [world.nation.name,era,world.studies["age"+str(era)].name],GOLD,16)
	var bar := Rect2(18,size.y-55,550,40)
	Trim.frame(hud,bar)
	label(hud,bar.position+Vector2(16,26),"1 à 4   Changer d’âge       Tab   Civilisation       Échap   Quitter",IVORY,16)
