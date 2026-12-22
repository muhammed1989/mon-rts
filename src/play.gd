extends Control

const World = preload("res://src/simulation/world.gd")
const Land = preload("res://src/land.gd")
const S := Land.S
const INK := Color("10252cf2")
const GOLD := Color("ffce79")
const IVORY := Color("fff3d4")
var world := World.new()
var center := Vector2(28,24)*S
var zoom := 1.0
var selection := []
var dragging := false
var anchor := Vector2.ZERO
var cursor := Vector2.ZERO
var panning := false
var accumulator := 0.0
var targets := []
var flash := 0.0
var field := Node2D.new()
var actors := Node2D.new()
var previous := []
var overview := ImageTexture.new()
var help: Control
var hud := Control.new()


func _ready() -> void:
	# La carte fixe est dessinée une seule fois dans une texture.
	var cache := SubViewport.new()
	cache.size = Vector2i(World.WIDTH,World.HEIGHT)*S
	cache.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(cache)
	var land := Land.new()
	land.world = world
	cache.add_child(land)
	add_child(field)
	var ground := Sprite2D.new()
	ground.centered = false
	ground.texture = cache.get_texture()
	field.add_child(ground)
	field.add_child(actors)
	actors.draw.connect(draw_units)
	var image := Image.create_empty(World.WIDTH,World.HEIGHT,false,Image.FORMAT_RGB8)
	var palette := [Color("94b764"),Color("379aac"),Color("215645"),Color("61656a"),GOLD]
	for y in World.HEIGHT:
		for x in World.WIDTH:
			image.set_pixel(x,y,palette[world.tile(Vector2i(x,y))])
	overview = ImageTexture.create_from_image(image)
	remember()
	update_camera()
	hud.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(hud)
	hud.draw.connect(draw_hud.bind(hud))
	help = preload("res://src/main.tscn").instantiate()
	add_child(help)
	help.hide()


func remember() -> void:
	previous.clear()
	for u in world.units:
		previous.append(world.position_of(u))


func map_size() -> Vector2:
	return Vector2(World.WIDTH,World.HEIGHT)*S


func update_camera() -> void:
	var half := size / (2*zoom)
	center = center.clamp(half.max(Vector2.ZERO).min(map_size()/2), (map_size()-half).max(map_size()/2))
	field.scale = Vector2.ONE*zoom
	field.position = size/2 - center*zoom


func local_point(screen: Vector2) -> Vector2:
	return (screen - size/2)/zoom + center


func shown(i: int) -> Vector2:
	return Vector2(previous[i]).lerp(Vector2(world.position_of(world.units[i])),
		accumulator)*S/World.SIDE


func mini_rect() -> Rect2:
	return Rect2(size.x-204,20,184,138)


func _process(delta: float) -> void:
	if help.visible:
		return
	var dir := Vector2.ZERO
	dir.x = float(Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_A))
	dir.y = float(Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_Z) or Input.is_key_pressed(KEY_W))
	center += dir.normalized()*delta*680/zoom
	update_camera()
	accumulator += delta * World.RATE
	while accumulator >= 1.0:
		remember()
		world.advance()
		accumulator -= 1.0
	flash = maxf(0,flash-delta)
	actors.queue_redraw()
	hud.queue_redraw()


func pick(a: Vector2, b: Vector2, additive: bool) -> void:
	if not additive:
		selection.clear()
	var box := Rect2(a,b-a).abs()
	var clicked := box.size.length()*zoom < 7
	var closest := -1
	var radius := 25.0
	for i in world.units.size():
		var p := shown(i)-Vector2(0,11)
		if clicked:
			if p.distance_to(b) < radius:
				closest = i
				radius = p.distance_to(b)
		elif (box.has_point(p) or box.has_point(shown(i))) and not selection.has(i):
			selection.append(i)
	if closest >= 0:
		if additive and selection.has(closest):
			selection.erase(closest)
		elif not selection.has(closest):
			selection.append(closest)


func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_F1 or (help.visible and e.keycode == KEY_ESCAPE):
			help.visible = not help.visible
			help.credits = false
			help.queue_redraw()
			dragging = false
			panning = false
			get_viewport().set_input_as_handled()
			return
		if help.visible:
			return
		match e.keycode:
			KEY_ESCAPE:
				if selection.is_empty():
					get_tree().quit()
				else:
					selection.clear()
			KEY_SPACE:
				var id: int = 0 if selection.is_empty() else selection[0]
				center = shown(id)
				update_camera()
			KEY_T:
				selection = range(world.units.size())
	if help.visible:
		return
	if e is InputEventMouseMotion:
		cursor = e.position
		if panning:
			center -= e.relative/zoom
			update_camera()
	if not e is InputEventMouseButton:
		return
	cursor = e.position
	var p := local_point(cursor)
	var on_map := mini_rect().has_point(cursor)
	if on_map:
		p = (cursor-mini_rect().position)/mini_rect().size*map_size()
	match e.button_index:
		MOUSE_BUTTON_MIDDLE:
			panning = e.pressed
		MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
			if e.pressed and not on_map:
				zoom = clampf(zoom * (1.15 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1/1.15),0.55,2.1)
				center += p-local_point(cursor)
				update_camera()
		MOUSE_BUTTON_LEFT:
			if e.pressed and on_map:
				center = p
				update_camera()
			elif e.pressed:
				anchor = p
				dragging = true
			elif dragging:
				dragging = false
				pick(anchor,local_point(cursor),e.shift_pressed)
		MOUSE_BUTTON_RIGHT:
			if e.pressed and not selection.is_empty():
				targets = world.order(selection,Vector2i((p/S).floor()))
				flash = 1.1


func draw_units() -> void:
	if flash > 0:
		for slot in targets:
			var dest := (Vector2(slot)+Vector2(0.5,0.5))*S
			actors.draw_arc(dest,10+flash*6,0,TAU,24,Color("fff1a0"),3,true)
	for i in world.units.size():
		var u: Dictionary = world.units[i]
		var p := shown(i)
		actors.draw_set_transform(p,0,Vector2(1,0.48))
		actors.draw_circle(Vector2.ZERO,17,Color("21261c68"))
		if selection.has(i):
			actors.draw_arc(Vector2.ZERO,21,0,TAU,36,Color("184536"),6,true)
			actors.draw_arc(Vector2.ZERO,21,0,TAU,36,Color("fff593"),3,true)
		var walk := sin((world.tick+accumulator)*PI/4) if u.progress else 0.0
		actors.draw_set_transform(p,0,Vector2(u.face,1))
		for s in [-1,1]:
			actors.draw_line(Vector2(s*4,-12),Vector2(s*(5+walk*3),-2),Color("47332d"),6)
		actors.draw_set_transform(p-Vector2(0,absf(walk)*2),0,Vector2(u.face,1))
		actors.draw_line(Vector2(13,0),Vector2(13,-43),Color("533023"),3)
		actors.draw_colored_polygon(PackedVector2Array([Vector2(9,-40),Vector2(13,-51),Vector2(17,-40)]),IVORY)
		actors.draw_rect(Rect2(10,-36,3,7),GOLD)
		actors.draw_rect(Rect2(-10,-24,20,16),Color("152f52"))
		actors.draw_rect(Rect2(-7,-23,14,13),Color("327ac5"))
		actors.draw_rect(Rect2(-6,-14,14,3),Color("e9b55b"))
		actors.draw_circle(Vector2(1,-29),9,Color("233340"))
		actors.draw_circle(Vector2(3,-27),6,Color("f1ba86"))
		actors.draw_arc(Vector2(1,-29),6,PI,TAU,16,Color("cfdfdf"),6,true)
		actors.draw_line(Vector2(-9,-29),Vector2(11,-29),Color("405360"),3)
		actors.draw_circle(Vector2(-8,-16),9,Color("ffe2a1"))
		actors.draw_circle(Vector2(-8,-16),7,Color("21478c"))
		actors.draw_circle(Vector2(-8,-16),3,GOLD)
	actors.draw_set_transform(Vector2.ZERO)


func label(h: Control, pos: Vector2, msg: String, color: Color, px := 16) -> void:
	h.draw_string(ThemeDB.fallback_font,pos,msg,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)


func draw_hud(h: Control) -> void:
	if dragging:
		var start := field.position + anchor*zoom
		var rect := Rect2(start,cursor-start).abs()
		h.draw_rect(rect,Color("fff3d43c"))
		h.draw_rect(rect,IVORY,false,2)
	h.draw_rect(Rect2(18,18,262,68),INK)
	h.draw_rect(Rect2(18,18,4,68),GOLD)
	label(h,Vector2(36,46),"Le gué d’Ambre",IVORY,22)
	label(h,Vector2(36,71),"M1    •    EXERCICE DE MARCHE",GOLD,13)
	var r := mini_rect()
	h.draw_rect(r.grow(6),INK)
	h.draw_texture_rect(overview,r,false)
	var ratio := r.size/map_size()
	for i in world.units.size():
		h.draw_circle(r.position+shown(i)*ratio,3,Color("193c89"))
	h.draw_rect(Rect2(r.position+(center-size/(2*zoom))*ratio,size/zoom*ratio).intersection(r),IVORY,false,2)
	var y := size.y-82
	h.draw_rect(Rect2(18,y,724,66),INK)
	var tip := "Clic gauche ou rectangle pour sélectionner    •    T pour tout sélectionner"
	if not selection.is_empty():
		tip = "%d / %d en sélection    •    Clic droit pour déplacer    •    Échap pour désélectionner" % [selection.size(),world.units.size()]
	label(h,Vector2(36,y+27),tip,GOLD,17)
	label(h,Vector2(36,y+51),"ZQSD / Flèches   Caméra      Molette   Zoom      Espace   Recentrer      F1   Accueil",IVORY,15)
