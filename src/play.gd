extends Control

const World = preload("res://src/simulation/world.gd")
const Land = preload("res://src/land.gd")
const S := Land.S
const INK := Color("10252cf2")
const GOLD := Color("ffce79")
const IVORY := Color("fff3d4")
var world := preload("res://src/simulation/village.gd").new()
var village := preload("res://src/village_art.gd").new()
var mode := ""
var notice := ""
var countdown := 0.0
const names := {"food":"Nourriture","wood":"Bois","stone":"Pierre","gold":"Or","pop":"Population"}
const colors := [Color("ff8360"),Color("87cc84"),Color("b8bcc1"),GOLD,IVORY]
var center := Vector2(25,24)*S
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
	village.world = world
	field.add_child(village)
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
	if i >= previous.size():
		return Vector2(world.position_of(world.units[i]))*S/World.SIDE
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
	countdown -= delta
	village.queue_redraw()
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
	if clicked and not additive:
		countdown = 0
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
			KEY_V: command(0)
			KEY_M: command(1)
			KEY_F: command(2)
			KEY_R: command(3)
			KEY_H: command(4)
			KEY_ESCAPE:
				if mode != "":
					mode = ""
				elif selection.is_empty():
					get_tree().quit()
				else:
					selection.clear()
			KEY_SPACE:
				var id: int = 0 if selection.is_empty() else selection[0]
				center = shown(id)
				update_camera()
			KEY_T:
				mode = ""
				selection = range(12)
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
			if e.pressed:
				if show_build_menu() and build_panel().has_point(cursor):
					for i in 2:
						if build_choice(i).has_point(cursor):
							command(i+1)
							return
					return
				for i in 5:
					if action_box(i).has_point(cursor):
						command(i)
						return
				if mode != "" and not on_map:
					if world.build(selection,Vector2i((p/S).floor()),mode):
						mode = ""
					say(world.message)
					return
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
			if e.pressed and mode != "":
				mode = ""
				countdown = 0
			elif e.pressed and show_build_menu() and build_panel().has_point(cursor):
				return
			elif e.pressed and not selection.is_empty():
				var point := Vector2i((p/S).floor())
				targets = world.assign(selection,point)
				if world.deposits.has(point) and not world.workers(selection).is_empty():
					say("Récolte    •    " + names[world.deposits[point]])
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
		if u.has("worker"):
			actors.draw_rect(Rect2(-9,-23,18,17),Color("8b421e"))
			actors.draw_rect(Rect2(-7,-22,14,13),Color("ffad3d"))
			actors.draw_circle(Vector2(0,-26),7,Color("f7c38e"))
			actors.draw_circle(Vector2(0,-33),8,Color("ad6022"))
			actors.draw_rect(Rect2(-14,-33,28,5),GOLD)
			var swing := sin(world.tick*0.42)*9 if world.working(i) else 0.0
			actors.draw_line(Vector2(9,-8),Vector2(16,-26+swing),Color("643821"),4)
			actors.draw_circle(Vector2(16,-26+swing),5,Color("d9e2dd"))
			continue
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
	h.draw_rect(Rect2(18,18,180,55),INK)
	h.draw_rect(Rect2(18,18,4,55),GOLD)
	label(h,Vector2(30,43),"Le gué d’Ambre",IVORY,19)
	label(h,Vector2(30,62),"M2    •    VILLAGE",GOLD,13)
	var r := mini_rect()
	h.draw_rect(r.grow(6),INK)
	h.draw_texture_rect(overview,r,false)
	var ratio := r.size/map_size()
	for i in world.units.size():
		h.draw_circle(r.position+shown(i)*ratio,3,GOLD if world.units[i].has("worker") else Color("193c89"))
	h.draw_rect(Rect2(r.position+(center-size/(2*zoom))*ratio,size/zoom*ratio).intersection(r),IVORY,false,2)
	economy_hud(h)


func show_build_menu() -> bool:
	return mode.is_empty() and not world.workers(selection).is_empty()


func build_panel() -> Rect2:
	return Rect2(size.x-309,size.y-334,291,232)


func build_choice(index: int) -> Rect2:
	return Rect2(build_panel().position + Vector2(11,58+index*84),Vector2(269,77))


func draw_build_menu(h: Control) -> void:
	var panel := build_panel()
	var origin := panel.position
	var count := world.workers(selection).size()
	h.draw_rect(panel,INK)
	h.draw_rect(panel,GOLD,false,2)
	label(h,origin+Vector2(14,26),"Construire",GOLD,21)
	label(h,origin+Vector2(14,47),"%d villageois   •   Choisis un bâtiment" % count,IVORY,14)
	for i in 2:
		var r := build_choice(i)
		var k := "house" if i == 0 else "farm"
		var pos := r.position
		var hover := r.has_point(cursor)
		h.draw_rect(r,Color("38685f") if hover else Color("204348"))
		h.draw_rect(r,GOLD if hover else Color("658180"),false,1)
		if i == 0:
			h.draw_rect(Rect2(pos+Vector2(14,32),Vector2(36,28)),IVORY)
			h.draw_rect(Rect2(pos+Vector2(26,42),Vector2(12,18)),Color("673c2a"))
			h.draw_colored_polygon(PackedVector2Array([pos+Vector2(7,34),
				pos+Vector2(32,12),pos+Vector2(57,34)]),Color("f18a55"))
		else:
			h.draw_rect(Rect2(pos+Vector2(11,16),Vector2(42,45)),Color("925535"))
			for x in [17,27,37,47]:
				for y in [28,40,52]:
					h.draw_line(pos+Vector2(x-3,y+3),pos+Vector2(x+2,y-6),GOLD,5)
		label(h,pos+Vector2(67,24),"Maison   [M]" if i == 0 else "Ferme   [F]",IVORY,18)
		label(h,pos+Vector2(67,46),cost(k),GOLD,15)
		var effect := "+%d places" % world.rules.house.beds if i == 0 else "+%d nourriture / s" % world.rules.farm.yield_per_second
		label(h,pos+Vector2(67,66),effect,Color("ace7c0"),14)


func action_box(i: int) -> Rect2:
	return Rect2(18+i*188,size.y-84,180,66)


func command(i: int) -> void:
	mode = ""
	countdown = 0
	match i:
		0:
			selection = world.workers(range(world.units.size()))
		1,2:
			if world.workers(selection).is_empty():
				selection = world.workers(range(world.units.size()))
			mode = "house" if i == 1 else "farm"
		3:
			world.train()
			say(world.message)
		4:
			center = Vector2(world.HALL+Vector2i.ONE)*S
			update_camera()


func say(msg: String) -> void:
	notice = msg
	countdown = 2.5


func cost(kind: String) -> String:
	var amounts := PackedStringArray()
	for k in world.rules[kind].cost:
		amounts.append("%d %s" % [world.rules[kind].cost[k],names[k].to_lower()])
	return " + ".join(amounts)


func economy_hud(h: Control) -> void:
	if show_build_menu():
		draw_build_menu(h)
	for i in 5:
		var x := 204+i*168
		var k: String = names.keys()[i]
		h.draw_rect(Rect2(x,18,162,55),INK)
		h.draw_rect(Rect2(x,18,4,55),colors[i])
		label(h,Vector2(x+14,39),names[k],IVORY,14)
		var amount := str(world.stock.get(k,0))
		if i == 4:
			amount = "%d / %d" % [world.units.size(),world.capacity]
		label(h,Vector2(x+14,63),amount,GOLD,21)
	var actions := ["V   Villageois","M   Maison","F   Ferme","R   Recruter","H   Halle"]
	var details := ["Tout sélectionner",cost("house"),cost("farm"),cost("worker"),"Recentrer la vue"]
	if world.queued:
		details[3] = "%d en file  •  %d s" % [world.queued,(world.remaining+19)/20]
	for i in 5:
		var rect := action_box(i)
		var active: bool = rect.has_point(cursor) or (i == 1 and mode == "house") or (i == 2 and mode == "farm")
		h.draw_rect(rect,Color("285358") if active else INK)
		h.draw_rect(rect,GOLD if active else Color("476565"),false,2)
		label(h,rect.position+Vector2(12,26),actions[i],GOLD,18)
		label(h,rect.position+Vector2(12,49),details[i],IVORY,14)
	var cell := Vector2i((local_point(cursor)/S).floor())
	var msg := "V sélectionne les villageois   •   Clic droit sur une ressource pour récolter"
	if not selection.is_empty():
		msg = "Sélection : %d   •   Clic droit pour déplacer ou récolter   •   Échap désélectionne" % selection.size()
	if world.deposits.has(cell):
		msg = names[world.deposits[cell]] + "    •    Sélectionne les villageois avec V puis fais un clic droit ici"
	elif world.footprint.has(cell):
		var site: Dictionary = world.sites[world.footprint[cell]]
		msg = world.rules[site.kind].name
		if site.left:
			msg += "    •    Clic droit avec des villageois pour reprendre le chantier"
		elif site.kind == "hall":
			msg += "    •    R pour recruter un villageois"
		elif site.kind == "house":
			msg += "    •    +%d places" % world.rules.house.beds
		else:
			msg += "    •    +%d nourriture par seconde" % world.rules.farm.yield_per_second
	if mode != "":
		var area := Rect2(field.position+Vector2(cell)*S*zoom,Vector2.ONE*S*2*zoom)
		var tint := Color("79ffac") if world.valid(cell) else Color("ff544c")
		h.draw_rect(area,Color(tint,0.35))
		h.draw_rect(area,tint,false,3)
		msg = world.rules[mode].name + "    •    Clic gauche sur une zone verte pour bâtir    •    Clic droit pour annuler"
		var hint := "Placer la maison" if mode == "house" else "Placer la ferme"
		if not world.valid(cell):
			hint = "Choisis un terrain libre"
		var tag := Vector2(clampf(cursor.x+16,4,size.x-222),clampf(cursor.y-46,4,size.y-44))
		h.draw_rect(Rect2(tag,Vector2(218,36)),INK)
		label(h,tag+Vector2(10,24),hint,tint,16)
	if countdown > 0:
		msg = notice
	h.draw_rect(Rect2(18,size.y-129,932,39),INK)
	label(h,Vector2(32,size.y-103),msg,IVORY,17)
	h.draw_rect(Rect2(size.x-309,size.y-84,291,66),INK)
	label(h,Vector2(size.x-295,size.y-58),"T   Soldats     •     F1   Pause",GOLD,16)
	label(h,Vector2(size.x-295,size.y-35),"Flèches   Caméra    •    Molette   Zoom",IVORY,14)