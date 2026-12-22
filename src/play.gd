extends Control

const World = preload("res://src/simulation/world.gd")
const Land = preload("res://src/land.gd")
const S := Land.S
const INK := Color("10252cf2")
const GOLD := Color("ffce79")
const IVORY := Color("fff3d4")
var world := preload("res://src/simulation/battle.gd").new()
var stage := preload("res://src/stage.gd").new()
const ARMY_BUTTON := Rect2(18,84,262,42)
const CAMP_BUTTON := Rect2(288,84,219,42)
const PANEL := Rect2(18,130,570,444)
var menu := false
var camp_index := -1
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


const AGE_BOX := Rect2(30,395,267,72)
const WORKER_BOX := Rect2(30,478,267,51)
var hall_open := false
var barracks := Vector2i(-1,-1)
var pointer_inside := false


func edge_direction(pos: Vector2) -> Vector2:
	if not Rect2(Vector2.ZERO,size).has_point(pos) or menu or panning or help.visible:
		return Vector2.ZERO
	var edge := 14.0
	return Vector2(int(pos.x >= size.x-edge)-int(pos.x < edge),
		int(pos.y >= size.y-edge)-int(pos.y < edge)).normalized()


func open_building(cell: Vector2i) -> void:
	hall_open = cell == world.HALL
	if not hall_open:
		barracks = cell
	menu = true
	mode = ""
	selection.clear()
	countdown = 0


func building_click(point: Vector2) -> bool:
	var cell := Vector2i((point/S).floor())
	var key: Vector2i = world.footprint.get(cell,world.NONE)
	if key == world.NONE:
		for pos in world.sites:
			var delta_p := point-(Vector2(pos)+Vector2.ONE)*S
			if absf(delta_p.x) < 41 and delta_p.y < -47 and delta_p.y > -76:
				key = pos
				break
	if key == world.NONE or world.sites[key].left > 0 or world.sites[key].kind not in ["hall","barracks"]:
		return false
	open_building(key)
	return true


func toggle_army() -> void:
	if menu and not hall_open:
		menu = false
	else:
		open_building(world.finished("barracks"))


func panel_click() -> void:
	if hall_open:
		if WORKER_BOX.has_point(cursor):
			world.train()
			say(world.message)
			return
		if AGE_BOX.has_point(cursor) and world.can_advance():
			world.request("age"+str(world.age+1))
			say(world.message)
			return
	for i in range(5 if hall_open else 0,8):
		if row_box(i).has_point(cursor):
			if i == 4:
				command(4)
				return
			world.request(military_key(i),barracks)
			say(world.message)
			return


func draw_hall(h: Control) -> void:
	label(h,Vector2(32,161),"Halle • Âge %d" % world.age,IVORY,19)
	label(h,Vector2(32,196),world.studies["age"+str(world.age)].name,GOLD,18)
	if world.age < 4:
		var key := "age"+str(world.age+1)
		var y := 230
		for k in ["farm","barracks"]:
			var ready := world.finished(k) != world.NONE
			label(h,Vector2(32,y),world.rules[k].name,GOLD,16)
			label(h,Vector2(159,y),"Terminée" if ready else "À construire",
				Color("a5efbb") if ready else Color("ffaf8a"),16)
			y += 30
		for k in world.rules[key].cost:
			var need := int(world.rules[key].cost[k])
			label(h,Vector2(32,y),names[k],IVORY,16)
			label(h,Vector2(159,y),"%d / %d" % [world.stock[k],need],
				Color("a5efbb") if world.stock[k] >= need else Color("ffaf8a"),16)
			y += 30
		var ready := world.can_advance()
		h.draw_rect(AGE_BOX,Color("247457") if ready else Color("41464a"))
		var title := "Passer à l’âge %d" % (world.age+1)
		if world.research == key:
			title = "En cours • %d s" % ((world.study_left+19)/20)
		label(h,Vector2(43,424),title,IVORY if ready else Color("bdc1c3"),19)
		label(h,Vector2(43,450),world.rules[key].name,GOLD if ready else Color("bdc1c3"),15)
	else:
		label(h,Vector2(32,240),"Dernier âge atteint",IVORY,17)
	h.draw_rect(WORKER_BOX,Color("244752"))
	label(h,Vector2(43,510),"Villageois • "+cost("worker"),IVORY,16)


func draw_sword(h: Control) -> void:
	if not pointer_inside or dragging or mode != "" or mini_rect().has_point(cursor):
		return
	if cursor.y < 74 or ARMY_BUTTON.has_point(cursor) or CAMP_BUTTON.has_point(cursor):
		return
	if cursor.y > size.y-130 or (menu and PANEL.has_point(cursor)):
		return
	if show_build_menu() and build_panel().has_point(cursor):
		return
	if enemy_at(local_point(cursor)) < 0:
		return
	var p := cursor+Vector2(23,-15)
	h.draw_circle(p,18,Color("902c21"))
	h.draw_arc(p,18,0,TAU,32,GOLD,2,true)
	h.draw_line(p+Vector2(-10,10),p+Vector2(10,-10),INK,7,true)
	h.draw_line(p+Vector2(-4,4),p+Vector2(10,-10),Color.WHITE,5,true)
	h.draw_line(p+Vector2(-10,0),p+Vector2(0,10),GOLD,3,true)
	h.draw_circle(p+Vector2(-10,10),3,GOLD)


func _ready() -> void:
	get_window().mouse_exited.connect(func(): pointer_inside = false)
	get_window().focus_exited.connect(func(): pointer_inside = false)
	add_child(stage)
	stage.setup(world)
	add_child(field)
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
	stage.focus(center,size.y,zoom)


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
	if pointer_inside and get_window().has_focus() and dir == Vector2.ZERO:
		dir = edge_direction(cursor)
	center += dir.normalized()*delta*680/zoom
	update_camera()
	accumulator += delta * World.RATE
	while accumulator >= 1.0:
		remember()
		world.advance()
		accumulator -= 1.0
	countdown -= delta
	selection = selection.filter(world.owned)
	stage.sync(self)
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
		if not world.owned(i):
			continue
		var p := shown(i)-Vector2(0,16)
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
			KEY_B: toggle_army()
			KEY_C: command(5)
			KEY_E: next_camp()
			KEY_V: command(0)
			KEY_M: command(1)
			KEY_F: command(2)
			KEY_R: command(3)
			KEY_H: command(4)
			KEY_ESCAPE:
				if menu:
					menu = false
				elif mode != "":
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
				selection = world.troops()
				menu = false
	if help.visible:
		return
	if e is InputEventMouseMotion:
		pointer_inside = true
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
				if ARMY_BUTTON.has_point(cursor):
					toggle_army()
					return
				if CAMP_BUTTON.has_point(cursor):
					next_camp()
					return
				if menu and PANEL.has_point(cursor):
					panel_click()
					return
				menu = false
				if show_build_menu() and build_panel().has_point(cursor):
					for i in 3:
						if build_choice(i).has_point(cursor):
							command([1,2,5][i])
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
				var end := local_point(cursor)
				if anchor.distance_to(end)*zoom < 7 and not e.shift_pressed and building_click(end):
					return
				pick(anchor,end,e.shift_pressed)
		MOUSE_BUTTON_RIGHT:
			if e.pressed and menu:
				menu = false
				return
			if e.pressed and mode != "":
				mode = ""
				countdown = 0
			elif e.pressed and show_build_menu() and build_panel().has_point(cursor):
				return
			elif e.pressed and not selection.is_empty():
				var point := Vector2i((p/S).floor())
				var enemy := enemy_at(p)
				if on_map:
					for id in world.camps:
						if world.units[id].hp > 0 and shown(id).distance_to(p) < S*3:
							enemy = id
				if enemy >= 0:
					targets = world.assault(selection,enemy)
					say("Assaut lancé" if not targets.is_empty() else "Sélectionne les soldats avec T")
					flash = 1.1
					return
				targets = world.assign(selection,point)
				if world.deposits.has(point) and not world.workers(selection).is_empty():
					say("Récolte    •    " + names[world.deposits[point]])
				flash = 1.1


func draw_units() -> void:
	draw_combat()
	if flash > 0:
		for slot in targets:
			var dest := (Vector2(slot)+Vector2(0.5,0.5))*S
			actors.draw_arc(dest,10+flash*6,0,TAU,24,Color("fff1a0"),3,true)
	for i in selection:
		actors.draw_set_transform(shown(i),0,Vector2(1,0.68))
		actors.draw_arc(Vector2.ZERO,21,0,TAU,40,Color("193d38"),5,true)
		actors.draw_arc(Vector2.ZERO,21,0,TAU,40,Color("fff087"),2.6,true)
	actors.draw_set_transform(Vector2.ZERO)
	for cell in world.sites:
		var site: Dictionary = world.sites[cell]
		if site.left > 0:
			var start := (Vector2(cell)+Vector2.ONE)*S-Vector2(42,56)
			actors.draw_rect(Rect2(start,Vector2(84,11)),INK)
			var progress: float = 1.0-float(site.left)/world.rules[site.kind].ticks
			actors.draw_rect(Rect2(start+Vector2(2,2),Vector2(progress*80,7)),GOLD)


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
	label(h,Vector2(30,62),"M3 • Âge %d" % world.age,GOLD,14)
	var r := mini_rect()
	h.draw_rect(r.grow(6),INK)
	h.draw_texture_rect(overview,r,false)
	var ratio := r.size/map_size()
	for i in world.units.size():
		var u: Dictionary = world.units[i]
		if u.hp > 0:
			var dot := r.position+shown(i)*ratio
			if u.team == 0:
				h.draw_circle(dot,3,GOLD if u.has("worker") else Color("193c89"))
			else:
				h.draw_circle(dot,5 if u.fixed else 2,Color("d72419"))
	h.draw_rect(Rect2(r.position+(center-size/(2*zoom))*ratio,size/zoom*ratio).intersection(r),IVORY,false,2)
	economy_hud(h)
	draw_orders(h)
	draw_sword(h)


func show_build_menu() -> bool:
	return not menu and mode.is_empty() and not world.workers(selection).is_empty()


func build_panel() -> Rect2:
	return Rect2(size.x-309,size.y-418,291,316)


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
	for i in 3:
		var r := build_choice(i)
		var k: String = ["house","farm","barracks"][i]
		var pos := r.position
		var hover := r.has_point(cursor)
		h.draw_rect(r,Color("38685f") if hover else Color("204348"))
		h.draw_rect(r,GOLD if hover else Color("658180"),false,1)
		if i == 0:
			h.draw_rect(Rect2(pos+Vector2(14,32),Vector2(36,28)),IVORY)
			h.draw_rect(Rect2(pos+Vector2(26,42),Vector2(12,18)),Color("673c2a"))
			h.draw_colored_polygon(PackedVector2Array([pos+Vector2(7,34),
				pos+Vector2(32,12),pos+Vector2(57,34)]),Color("f18a55"))
		elif i == 2:
			for s in [-1,1]:
				h.draw_line(pos+Vector2(31+s*16,17),pos+Vector2(31-s*16,62),IVORY,5)
			h.draw_circle(pos+Vector2(31,40),16,GOLD)
			h.draw_circle(pos+Vector2(31,40),12,Color("214993"))
		else:
			h.draw_rect(Rect2(pos+Vector2(11,16),Vector2(42,45)),Color("925535"))
			for x in [17,27,37,47]:
				for y in [28,40,52]:
					h.draw_line(pos+Vector2(x-3,y+3),pos+Vector2(x+2,y-6),GOLD,5)
		label(h,pos+Vector2(67,24),["Maison   [M]","Ferme   [F]","Caserne   [C]"][i],IVORY,18)
		label(h,pos+Vector2(67,46),cost(k),GOLD,15)
		var effect := "+%d places" % world.rules.house.beds if i == 0 else "+%d nourriture / s" % world.rules.farm.yield_per_second
		label(h,pos+Vector2(67,66),"Former des soldats" if i == 2 else effect,Color("ace7c0"),14)


func action_box(i: int) -> Rect2:
	return Rect2(18+i*188,size.y-84,180,66)


func command(i: int) -> void:
	menu = false
	mode = ""
	countdown = 0
	match i:
		0:
			selection = world.workers(range(world.units.size()))
		1,2,5:
			if world.workers(selection).is_empty():
				selection = world.workers(range(world.units.size()))
			mode = {1:"house",2:"farm",5:"barracks"}[i]
		3:
			world.train()
			say(world.message)
		4:
			open_building(world.HALL)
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
			amount = "%d / %d" % [world.population(),world.capacity]
		label(h,Vector2(x+14,63),amount,GOLD,21)
	var actions := ["V   Villageois","M   Maison","F   Ferme","R   Recruter","H   Halle"]
	var details := ["Tout sélectionner",cost("house"),cost("farm"),cost("worker"),"Changer d’âge"]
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
			msg += "    •    Cliquer pour changer d’âge ou recruter"
		elif site.kind == "barracks":
			msg += "    •    Cliquer pour former des soldats"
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
		var hint: String = "Placer la "+world.rules[mode].name.to_lower()
		if not world.valid(cell):
			hint = "Choisis un terrain libre"
		var tag := Vector2(clampf(cursor.x+16,4,size.x-222),clampf(cursor.y-46,4,size.y-44))
		h.draw_rect(Rect2(tag,Vector2(218,36)),INK)
		label(h,tag+Vector2(10,24),hint,tint,16)
	if mode == "" and not selection.is_empty() and world.units[selection[0]].kind != "worker":
		msg = "Troupes : %d    •    E pour voir une tour    •    Clic droit sur un ennemi pour attaquer" % selection.size()
	if world.research != "":
		msg = "%s   •   Recherche en cours : %d s" % [world.rules[world.research].name,(world.study_left+19)/20]
	if countdown > 0:
		msg = notice
	h.draw_rect(Rect2(18,size.y-129,932,39),INK)
	label(h,Vector2(32,size.y-103),msg,IVORY,17)
	h.draw_rect(Rect2(size.x-309,size.y-84,291,66),INK)
	label(h,Vector2(size.x-295,size.y-58),"T   Soldats     •     F1   Pause",GOLD,16)
	label(h,Vector2(size.x-295,size.y-35),"Flèches   Caméra    •    Molette   Zoom",IVORY,14)


func enemy_at(point: Vector2) -> int:
	var found := -1
	var closest := 100.0
	for i in world.units.size():
		var u: Dictionary = world.units[i]
		if u.hp <= 0 or u.team == 0:
			continue
		var distance := point.distance_to(shown(i)-Vector2(0,37 if u.fixed else 16))
		if u.fixed and absf(point.x-shown(i).x) < 29 and point.y > shown(i).y-105 and point.y < shown(i).y+9:
			return i
		if distance < closest and distance <= (46 if u.fixed else 29):
			found = i
			closest = distance
	return found


func next_camp() -> void:
	mode = ""
	for n in world.camps.size():
		camp_index = (camp_index+1)%world.camps.size()
		var id: int = world.camps[camp_index]
		if world.units[id].hp > 0:
			center = shown(id)
			update_camera()
			menu = false
			say("Clic droit sur la tour rouge pour lancer l’assaut")
			return
	say("Les trois tours sont tombées")


func military_key(i: int) -> String:
	if i < 4:
		return world.CORPS[i]
	return "age"+str(world.age+1) if i == 4 else world.TECH[i-5]


func row_box(i: int) -> Rect2:
	return Rect2(29+278*(i/4),177+90*(i%4),269,83)


func draw_orders(h: Control) -> void:
	h.draw_rect(ARMY_BUTTON,INK)
	h.draw_rect(ARMY_BUTTON,GOLD,false,1)
	label(h,Vector2(30,111),"B   Caserne et recherches   " + ("−" if menu and not hall_open else "+"),GOLD,16)
	h.draw_rect(CAMP_BUTTON,INK)
	label(h,Vector2(302,111),"E   Tours rouges   %d / 3" % world.conquered(),Color("ffb29c"),16)
	if world.conquered() == 3:
		h.draw_rect(Rect2(288,130,219,36),INK)
		label(h,Vector2(304,154),"Objectif accompli",GOLD,17)
	if not menu:
		return
	h.draw_rect(PANEL,INK)
	h.draw_rect(PANEL,Color("be9c62"),false,1)
	if hall_open:
		draw_hall(h)
	else:
		label(h,Vector2(32,161),"Caserne",IVORY,19)
	label(h,Vector2(312,161),"Technologies",IVORY,19)
	if hall_open:
		label(h,Vector2(312,220),"V puis F • Ferme",GOLD,16)
		label(h,Vector2(312,248),"V puis C • Caserne",GOLD,16)
		if world.age < 4:
			label(h,Vector2(312,191),["Débloque les archers","Débloque la cavalerie","Débloque le siège"][world.age-1],IVORY,16)
	for i in range(5 if hall_open else 0,8):
		var key := military_key(i)
		var r := row_box(i)
		var pos := r.position
		if i == 4:
			h.draw_rect(r,Color("244752"))
			label(h,pos+Vector2(10,31),"H   Maison principale",GOLD,18)
			label(h,pos+Vector2(10,60),"Ouvrir la halle pour changer d’âge",IVORY,14)
			continue
		var done := key in world.known
		var rule: Dictionary = world.rules.get(key,{})
		var locked := world.age < int(rule.get("age",0))
		var missing := i < 4 and world.finished("barracks") == world.NONE
		locked = locked or missing
		var bg := Color("244752") if not locked else Color("27353c")
		h.draw_rect(r,bg.lightened(0.13) if r.has_point(cursor) else bg)
		if done:
			label(h,pos+Vector2(10,30),rule.name,IVORY,17)
			label(h,pos+Vector2(10,59),"Acquis",Color("a5efbb"),15)
			continue
		label(h,pos+Vector2(10,22),rule.name,GOLD,16)
		var effect := ""
		if i < 4:
			effect = "%s  •  %d PV  •  %d dégâts" % [rule.family,rule.hp,int(rule.damage)+(int(world.studies.steel.damage) if "steel" in world.known else 0)]
		else:
			effect = ["+%d dégâts" % rule.get("damage",0),"+%d armure" % rule.get("armor",0),
				"+%d portée des tirs" % rule.get("reach",0)][i-5]
		label(h,pos+Vector2(10,46),effect,IVORY,14)
		var status := cost(key)
		if missing:
			status = "Construis une caserne  [C]"
		elif locked:
			status = "Âge %d requis" % rule.age
		elif key == world.research:
			status = "Recherche en cours"
		label(h,pos+Vector2(10,70),status,Color("aacbd2"),14)
	var line := "Bouton vert = âge disponible    •    Échap pour fermer" if hall_open else "Forme tes troupes ici. H ouvre la maison principale."
	if not hall_open and not world.recruits.is_empty():
		line = "%s • %d s • %d en file" % [world.rules[world.recruits[0]].name,(world.training+19)/20,world.recruits.size()]
	label(h,Vector2(32,557),line,IVORY,14)


func draw_combat() -> void:
	for i in world.units.size():
		var u: Dictionary = world.units[i]
		if u.hp == 0:
			continue
		var hp := int(world.army[u.kind].hp)
		if u.team == 0 and not selection.has(i) and u.hp == hp:
			continue
		var pos := shown(i)-Vector2(19,111 if u.fixed else (64 if u.kind == "rider" else 48))
		var tint := Color("ff5348") if u.team else Color("8deb8b")
		if world.tick-u.last_hit < 4:
			tint = Color.WHITE
		actors.draw_rect(Rect2(pos,Vector2(38,6)),INK)
		actors.draw_rect(Rect2(pos+Vector2.ONE,Vector2(36.0*u.hp/hp,4)),tint)
	for shot in world.shots:
		var t := clampf((world.tick+accumulator-int(shot[0]))/6.0,0,1)
		var a := (Vector2(shot[1])+Vector2(0.5,0.5))*S
		var b := (Vector2(shot[2])+Vector2(0.5,0.5))*S
		var p := a.lerp(b,t)-Vector2(0,20+sin(PI*t)*34)
		actors.draw_line(p,p-(b-a).normalized()*17,Color("ffdb82"),3,true)
		actors.draw_circle(p,5 if shot[3] == "engine" else 3,INK)