extends Control

const World = preload("res://src/simulation/world.gd")
const Land = preload("res://src/land.gd")
const S := Land.S
const INK := Color("10252cf2")
const GOLD := Color("ffce79")
const IVORY := Color("fff3d4")
const Battle = preload("res://src/simulation/battle.gd")
const Stage = preload("res://src/stage.gd")
var world: Battle
var stage: Stage
var options_open := false
const SETTINGS := "user://graphismes.cfg"
var sound := preload("res://src/game_audio.gd").new()
const UI_SCALE := 0.81
const Trim = preload("res://src/ornaments.gd")
const PANEL := Rect2(18,130,480,304)
const Icons = preload("res://src/build_icons.gd")
var icons: Icons
const RESOURCE_BAR := Rect2(12,8,424,42)
var idle_ids := []
var last_idle := -1
var idle_alert := 0.0
var recent_idle := -1
var idle_message := ""
var victories := 0
var palette_auto := false
var palette_origin := Vector2.ZERO
var palette_open := false
const SOURCES := {"food":"Buisson","wood":"Arbre","stone":"Pierre","gold":"Filon d’or"}
var inspected := Vector2i(-1,-1)
var menu := false
var camp_index := -1
var mode := ""
var notice := ""
var countdown := 0.0
const names := {"food":"Nourriture","wood":"Bois","stone":"Pierre","gold":"Or","pop":"Population"}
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
var field: Node2D
var actors: Node2D
var previous := []
var resource_count := -1
var overview := ImageTexture.new()
var help: Control
var hud: Control


const AGE_BOX := Rect2(124,178,84,84)
const WORKER_BOX := Rect2(32,178,84,84)
var hall_open := false
var barracks := Vector2i(-1,-1)
var pointer_inside := false


func edge_direction(pos: Vector2) -> Vector2:
	if not Rect2(Vector2.ZERO,size).has_point(pos) or panning or help.visible:
		return Vector2.ZERO
	var edge := 44.0
	if dock().grow(4).has_point(pos) or options_box().has_point(pos):
		return Vector2.ZERO
	if RESOURCE_BAR.has_point(pos):
		return Vector2.UP
	if pos.y < 55 and pos.x >= edge and pos.x < size.x-edge and not mini_rect().has_point(pos):
		return Vector2.UP
	return Vector2(int(pos.x >= size.x-edge)-int(pos.x < edge),
		int(pos.y >= size.y-edge)-int(pos.y < edge)).normalized()


func open_building(cell: Vector2i) -> void:
	palette_open = false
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
	if key == world.NONE or world.sites[key].left > 0:
		return false
	if world.sites[key].kind in ["hall","barracks"]:
		open_building(key)
	else:
		inspected = key
		selection.clear()
		menu = false
		palette_open = false
	return true


func toggle_army() -> void:
	if menu and not hall_open:
		menu = false
	else:
		open_building(world.finished("barracks"))


func panel_click() -> void:
	var point := cursor/UI_SCALE
	if hall_open:
		if WORKER_BOX.has_point(point):
			world.train()
			say(world.message)
			return
		if AGE_BOX.has_point(point) and world.can_advance():
			world.request("age"+str(world.age+1))
			say(world.message)
			return
	for i in range(5 if hall_open else 0,9):
		if row_box(i).has_point(point):
			world.request(military_key(i),barracks)
			say(world.message)
			return


func progress_bar(h: Control, rect: Rect2, left: int, total: int) -> void:
	var bar := Rect2(rect.position+Vector2(6,rect.size.y-10),Vector2(rect.size.x-12,7))
	h.draw_rect(bar,Color("0c1a21"))
	bar.size.x *= clampf(1.0-float(left)/maxi(1,total),0.0,1.0)
	h.draw_rect(bar,Color("65d9ad"))


func age_requirements() -> Array[String]:
	var lines: Array[String] = []
	if world.age >= 4:
		return lines
	var key := "age"+str(world.age+1)
	if world.research == key:
		lines.append("Passage en cours • %d s" % ((world.study_left+19)/20))
		return lines
	for kind in ["farm","barracks"]:
		if world.finished(kind) == world.NONE:
			var started := world.sites.values().any(func(s): return s.kind == kind)
			lines.append(("Terminer la " if started else "Construire la ")+world.rules[kind].name.to_lower())
	for resource in world.rules[key].cost:
		var deficit := int(world.rules[key].cost[resource])-int(world.stock[resource])
		if deficit > 0:
			lines.append("%s manquant%s  •  %d" % [names[resource],"e" if resource in ["food","stone"] else "",deficit])
	if world.research != "":
		lines.append("Attendre la fin de la recherche")
	return lines


func draw_sword(h: Control) -> void:
	if not pointer_inside or dragging or mode != "" or mini_rect().has_point(cursor):
		return
	if over_ui(cursor):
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
	add_child(sound)
	get_tree().auto_accept_quit = false
	set_process(false)
	set_process_input(false)
	var chooser := preload("res://src/choice.gd").new()
	add_child(chooser)
	chooser.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	chooser.chosen.connect(start_game,CONNECT_ONE_SHOT)
	chooser.exit_requested.connect(sound.finish)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		sound.finish()


func start_game(nation: Dictionary) -> void:
	world = Battle.new(1777,nation)
	sound.configure(nation)
	idle_ids = world.idle_workers()
	icons = Icons.new()
	stage = Stage.new()
	field = Node2D.new()
	actors = Node2D.new()
	hud = Control.new()
	set_process(true)
	set_process_input(true)
	get_window().mouse_exited.connect(func(): pointer_inside = false)
	get_window().focus_exited.connect(func(): pointer_inside = false)
	add_child(icons)
	icons.refresh(world)
	add_child(stage)
	stage.setup(world)
	var config := ConfigFile.new()
	if config.load(SETTINGS) == OK:
		stage.set_quality(int(config.get_value("video","quality",1)))
	add_child(field)
	field.add_child(actors)
	actors.draw.connect(draw_units)
	refresh_overview()
	remember()
	update_camera()
	hud.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(hud)
	hud.draw.connect(draw_hud.bind(hud))
	help = preload("res://src/main.tscn").instantiate()
	add_child(help)
	help.hide()


func refresh_overview() -> void:
	resource_count = world.deposits.size()
	var image := Image.create_empty(World.WIDTH,World.HEIGHT,false,Image.FORMAT_RGB8)
	var palette := [Color("94b764"),Color("379aac"),Color("215645"),Color("61656a"),GOLD]
	for y in World.HEIGHT:
		for x in World.WIDTH:
			var point := Vector2i(x,y)
			var color: Color = palette[world.tile(point)]
			if world.deposits.get(point) == "gold":
				color = Color("ffda40")
			elif world.deposits.get(point) == "food":
				color = Color("f37a5e")
			image.set_pixel(x,y,color)
	overview = ImageTexture.create_from_image(image)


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


func dock() -> Rect2:
	return Rect2(12,size.y-157,274,145)


func mini_rect() -> Rect2:
	return Rect2(dock().position+Vector2(9,9),Vector2(168,126))


func shortcut(index: int) -> Rect2:
	return Rect2(dock().position+Vector2(182+42*(index%2),10+42*(index/2)),Vector2(40,40))


func age_box() -> Rect2:
	return Rect2(roundf(size.x*0.5)-122,8,244,42)


func draw_counters(h: Control) -> void:
	Trim.frame(h,RESOURCE_BAR)
	var tip := ""
	for i in 5:
		var k: String = names.keys()[i]
		var p := RESOURCE_BAR.position+Vector2(7+i*78,21)
		var amount := str(world.stock.get(k,0)) if i < 4 else "%d/%d" % [world.population(),world.capacity]
		if i:
			h.draw_line(p-Vector2(1,12),p+Vector2(-1,12),Trim.STEEL,1)
		Trim.resource(h,p+Vector2(15,0),k)
		var px := 14
		while ThemeDB.fallback_font.get_string_size(amount,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x > (66 if i==4 else 45) and px > 10:
			px -= 1
		label(h,p+Vector2(31,5),amount,IVORY,px)
		if Rect2(p-Vector2(0,20),Vector2(98 if i==4 else 78,40)).has_point(cursor):
			tip = names[k]+"   "+amount
	var r := age_box()
	Trim.frame(h,r)
	var medallion := r.position+Vector2(21,21)
	Trim.badge(h,medallion,22,Color("713a23"))
	var roman: String = ["I","II","III","IV"][world.age-1]
	var width := ThemeDB.fallback_font.get_string_size(roman,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
	label(h,medallion+Vector2(-width/2,6),roman,IVORY,18)
	var title: String = world.studies["age"+str(world.age)].name.to_upper()
	h.draw_string(ThemeDB.fallback_font,r.position+Vector2(43,26),title,HORIZONTAL_ALIGNMENT_CENTER,193,14,Trim.LIGHT)
	if world.research.begins_with("age"):
		progress_bar(h,Rect2(r.position+Vector2(42,1),Vector2(196,43)),world.study_left,int(world.rules[world.research].ticks))
	if r.has_point(cursor):
		tip = "Âge %d   •   Ouvrir la halle [H]" % world.age
	if not tip.is_empty():
		var p := Vector2(maxf(10,cursor.x-65),55)
		h.draw_rect(Rect2(p,Vector2(ThemeDB.fallback_font.get_string_size(tip,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+20,26)),INK)
		label(h,p+Vector2(10,18),tip,GOLD,14)


func draw_shortcuts(h: Control) -> void:
	var descriptions := ["Halle","Caserne","Villageois","Armée","Tours détruites   %d/3" % world.conquered(),"Sans tâche   %d" % idle_ids.size()]
	for i in 6:
		var r := shortcut(i)
		var hot := r.has_point(cursor)
		var bg := Color("365361") if hot else Color("203342")
		if i == 5 and not idle_ids.is_empty():
			bg = Color("98381e").lerp(Color("d57929"),0.5+0.5*sin(world.tick*0.22))
		h.draw_rect(r,bg)
		h.draw_rect(r,Trim.LIGHT if hot else Trim.BRASS,false,1)
		if i < 5:
			icons.paint(h,["hall","barracks","worker","guard","tower"][i],r.grow(-1))
		else:
			label(h,r.position+Vector2(8,24),"! "+str(idle_ids.size()),IVORY,14)
		h.draw_rect(Rect2(r.position+Vector2(1,25),Vector2(13,14)),Trim.SLATE)
		label(h,r.position+Vector2(3,36),"HBVTEI"[i],GOLD,11)
		if hot:
			var p := dock().position-Vector2(0,32)
			h.draw_rect(Rect2(p,Vector2(274,28)),INK)
			label(h,p+Vector2(10,19),descriptions[i]+"   ["+"HBVTEI"[i]+"]",IVORY,14)


func build_button() -> Rect2:
	return Rect2(684,size.y-84,122,36)


func _process(delta: float) -> void:
	if help.visible:
		return
	var dir := Vector2.ZERO
	dir.x = float(Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_A))
	dir.y = float(Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_Z) or Input.is_key_pressed(KEY_W))
	# Relire la position locale à chaque image, même au-dessus du HUD immobile.
	if not options_open and get_window().has_focus() and dir == Vector2.ZERO:
		var actual := get_local_mouse_position()
		if RESOURCE_BAR.has_point(actual):
			dir = Vector2.UP
		elif pointer_inside:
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
	idle_alert = maxf(0,idle_alert-delta)
	var now_idle := world.idle_workers()
	var available := now_idle.filter(func(id): return id not in idle_ids)
	if not available.is_empty():
		idle_alert = 5.0
		idle_message = "Villageois disponible" if available.size() == 1 else "%d villageois disponibles" % available.size()
		last_idle = -1
		recent_idle = available[0]
		sound.cue("cloche")
		sound.reply(world,available,"done")
	idle_ids = now_idle
	if world.conquered() > victories:
		victories = world.conquered()
		sound.reply(world,world.troops(),"victory")
	if palette_auto and palette_open and not palette_area().has_point(cursor):
		palette_open = false
	if resource_count != world.deposits.size():
		refresh_overview()
	icons.refresh(world)
	stage.sync(self)
	flash = maxf(0,flash-delta)
	actors.queue_redraw()
	hud.queue_redraw()


func pick(a: Vector2, b: Vector2, additive: bool) -> void:
	palette_open = false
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
		if selection == [closest] and can_build():
			open_worker_palette()
	if not selection.is_empty():
		sound.reply(world,selection,"select")


func open_worker_palette() -> void:
	palette_open = true
	palette_auto = true
	palette_origin = cursor


func palette_area() -> Rect2:
	return build_panel().expand(palette_origin).grow(18)


func focus_idle() -> void:
	idle_ids = world.idle_workers()
	if idle_ids.is_empty():
		say("Tous les villageois sont occupés")
		return
	if idle_alert > 0 and recent_idle in idle_ids:
		last_idle = recent_idle
	else:
		last_idle = idle_ids[(idle_ids.find(last_idle)+1)%idle_ids.size()]
	selection = [last_idle]
	sound.reply(world,selection,"select")
	idle_alert = 0
	menu = false
	mode = ""
	palette_open = false
	center = shown(last_idle)
	update_camera()


func options_box() -> Rect2:
	return Rect2(size.x-162,8,150,42)


func option_row(i: int) -> Rect2:
	return Rect2(size.x-346,60+48*i,293,44)


func video_input(e: InputEvent) -> bool:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_F4 or (options_open and e.keycode == KEY_ESCAPE):
			options_open = not options_open
			dragging = false
			panning = false
			return true
	if e is InputEventMouseButton and e.pressed:
		if options_box().has_point(e.position) and e.button_index == MOUSE_BUTTON_LEFT:
			options_open = not options_open
			dragging = false
			panning = false
			return true
		if options_open:
			if e.button_index == MOUSE_BUTTON_LEFT:
				for i in 3:
					if option_row(i).has_point(e.position):
						stage.set_quality(i)
						var config := ConfigFile.new()
						config.set_value("video","quality",i)
						if config.save(SETTINGS) != OK:
							say("Réglage temporaire • sauvegarde impossible")
						return true
			options_open = false
			return true
	return options_open


func draw_options(h: Control) -> void:
	var button := options_box()
	Trim.frame(h,button)
	label(h,button.position+Vector2(15,26),"F4   Options vidéo" if not options_open else "F4   Fermer",GOLD,13)
	if options_open:
		h.draw_rect(Rect2(option_row(0).position-Vector2(5,5),Vector2(303,150)),INK)
		for i in 3:
			var r := option_row(i)
			var active := stage.light.quality == i
			h.draw_rect(r,Color("28625c") if active else Color("203941"))
			if active:
				h.draw_rect(r,GOLD,false,1)
			label(h,r.position+Vector2(10,27),stage.light.LEVELS[i],GOLD,15)
			label(h,r.position+Vector2(84,27),["Priorité à la fluidité","Ombres de contact et halo","Reflets et lumière indirecte"][i],IVORY,13)


func _input(e: InputEvent) -> void:
	if not help.visible and video_input(e):
		return
	if e is InputEventKey and e.pressed and not e.echo:
		inspected = Vector2i(-1,-1)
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
			KEY_F2:
				sound.music.stream_paused = not sound.music.stream_paused
				say("Musique coupée" if sound.music.stream_paused else "Musique activée")
			KEY_F3:
				sound.toggle_effects()
				say("Bruitages activés" if sound.effects_enabled else "Bruitages coupés")
			KEY_I: focus_idle()
			KEY_B: toggle_army()
			KEY_C: command(5)
			KEY_L: command(6)
			KEY_X: command(7)
			KEY_G: command(8)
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
				elif palette_open:
					palette_open = false
				elif selection.is_empty():
					sound.finish()
				else:
					selection.clear()
			KEY_SPACE:
				var id: int = 0 if selection.is_empty() else selection[0]
				center = shown(id)
				update_camera()
			KEY_T:
				mode = ""
				selection = world.troops()
				sound.reply(world,selection,"select")
				menu = false
	if help.visible:
		return
	if e is InputEventMouseMotion:
		pointer_inside = true
		cursor = e.position
		if palette_open and palette_auto and not palette_area().has_point(cursor):
			palette_open = false
		if panning:
			center -= e.relative/zoom
			update_camera()
	if not e is InputEventMouseButton:
		return
	if e.pressed and e.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
		inspected = Vector2i(-1,-1)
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
				if shortcut(5).has_point(cursor) and not idle_ids.is_empty():
					focus_idle()
					return
				if build_button().has_point(cursor) and can_build():
					palette_open = not palette_open
					palette_auto = false
					return
				if shortcut(0).has_point(cursor) or age_box().has_point(cursor):
					command(4)
					return
				if shortcut(2).has_point(cursor):
					command(0)
					return
				if shortcut(3).has_point(cursor):
					selection = world.troops()
					sound.reply(world,selection,"select")
					menu = false
					mode = ""
					return
				if shortcut(1).has_point(cursor):
					toggle_army()
					return
				if shortcut(4).has_point(cursor):
					next_camp()
					return
				if (dock().has_point(cursor) and not on_map) or RESOURCE_BAR.has_point(cursor):
					return
				if menu and PANEL.has_point(cursor/UI_SCALE):
					panel_click()
					return
				menu = false
				if show_build_menu() and build_panel().has_point(cursor):
					for i in Icons.KEYS.size():
						if build_choice(i).has_point(cursor):
							choose_building(i)
							return
					return
				palette_open = false
				if mode != "" and not on_map:
					if world.build(selection,Vector2i((p/S).floor()),mode):
						sound.reply(world,world.workers(selection),mode if mode in ["house","farm"] else "build")
						mode = ""
						sound.cue("chantier")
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
			if not on_map and (dock().has_point(cursor) or age_box().has_point(cursor) or RESOURCE_BAR.has_point(cursor)):
				return
			if e.pressed and menu:
				menu = false
				return
			if e.pressed and mode != "":
				mode = ""
				countdown = 0
			elif e.pressed and not selection.is_empty():
				palette_open = false
				var point := Vector2i((p/S).floor())
				var enemy := enemy_at(p)
				if on_map:
					for id in world.camps:
						if world.units[id].hp > 0 and shown(id).distance_to(p) < S*3:
							enemy = id
				if enemy >= 0:
					targets = world.assault(selection,enemy)
					if not targets.is_empty():
						sound.cue("marche")
						sound.reply(world,selection.filter(func(id): return not world.units[id].has("worker")),"attack")
					say("Assaut lancé" if not targets.is_empty() else "Sélectionne les soldats avec T")
					flash = 1.1
					return
				targets = world.assign(selection,point)
				var crew := world.workers(selection)
				var site: Vector2i = world.footprint.get(point,point)
				if not crew.is_empty() and not world.source(site).is_empty():
					sound.reply(world,crew,"farm" if world.sites.has(site) else world.source(site))
				elif not crew.is_empty() and world.sites.has(site) and world.sites[site].left > 0:
					sound.reply(world,crew,"build")
				elif not targets.is_empty():
					sound.reply(world,selection,"move")
				elif not crew.is_empty() and world.units[crew[0]].drop == site:
					sound.reply(world,crew,"deliver")
				if not targets.is_empty() and selection.any(func(id): return not world.units[id].has("worker")):
					sound.cue("marche")
				if world.deposits.has(point):
					countdown = 0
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
	draw_reserves(h)
	if dragging:
		var start := field.position + anchor*zoom
		var rect := Rect2(start,cursor-start).abs()
		h.draw_rect(rect,Color("fff3d43c"))
		h.draw_rect(rect,IVORY,false,2)
	draw_counters(h)
	var r := mini_rect()
	Trim.frame(h,dock())
	h.draw_rect(r.grow(2),Trim.BRASS,false,1)
	draw_shortcuts(h)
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
	draw_selection(h)
	economy_hud(h)
	draw_orders(h)
	draw_sword(h)
	draw_options(h)


func show_build_menu() -> bool:
	return palette_open and can_build()


func can_build() -> bool:
	return not menu and mode.is_empty() and not world.workers(selection).is_empty()


func build_panel() -> Rect2:
	var crew := world.workers(selection)
	if crew.is_empty():
		return Rect2()
	var pos := field.position+shown(crew[0])*zoom
	var dims := Vector2(188,98)
	var origin := pos+Vector2(32,-62)
	if pos.y >= 112+dims.y+54:
		origin.y = pos.y-dims.y-54
	if origin.x+dims.x > size.x-48:
		origin.x = pos.x-dims.x-32
	origin = origin.clamp(Vector2(48,96),size-dims-Vector2(48,48))
	if dock().grow(8).intersects(Rect2(origin,dims)):
		origin.y = dock().position.y-dims.y-12
	return Rect2(origin,dims)


func build_choice(index: int) -> Rect2:
	return Rect2(build_panel().position+Vector2(5+45*(index%4),5+45*(index/4)),Vector2(43,43))


func choose_building(index: int) -> void:
	var key: String = Icons.KEYS[index]
	var unlock := int(world.rules[key].get("age",1))
	if world.age < unlock:
		say("Disponible à l’âge %d" % unlock)
		return
	countdown = 0
	mode = key


func draw_build_menu(h: Control) -> void:
	var panel := build_panel()
	h.draw_rect(panel,INK)
	h.draw_rect(panel,Color("d4b37b"),false,1)
	var hovered := -1
	for i in Icons.KEYS.size():
		var r := build_choice(i)
		var k: String = Icons.KEYS[i]
		var unlock := int(world.rules[k].get("age",1))
		var locked := world.age < unlock
		var hot := r.has_point(cursor)
		if hot:
			hovered = i
		h.draw_rect(r,Color("383f44") if locked else Color("32615b" if hot else "24434a"))
		h.draw_texture_rect(icons.images[k],r,false)
		if hot:
			h.draw_rect(r,GOLD,false,2)
		if locked:
			h.draw_rect(Rect2(r.position+Vector2(23,26),Vector2(20,17)),INK)
			label(h,r.position+Vector2(25,40),["I","II","III","IV"][unlock-1],IVORY,11)
	if hovered >= 0:
		var k: String = Icons.KEYS[hovered]
		var unlock := int(world.rules[k].get("age",1))
		var hint := panel.position+Vector2(0,101 if panel.end.y+79 < size.y else -77)
		var name_text: String = world.rules[k].name
		if k in ["sawmill","quarry","mill"]:
			name_text += "  ["+{"sawmill":"X","quarry":"G","mill":"L"}[k]+"]"
		if unlock > world.age:
			name_text += " • Âge %d requis" % unlock
		h.draw_rect(Rect2(hint,Vector2(216,73)),INK)
		label(h,hint+Vector2(8,20),name_text,GOLD,14)
		label(h,hint+Vector2(8,41),world.rules.landmark.effect if k == "landmark" else Icons.EFFECTS[hovered],IVORY,13)
		label(h,hint+Vector2(8,61),cost(k),IVORY if world.can_pay(k) else Color("ffac8c"),13)


func command(i: int) -> void:
	palette_open = false
	menu = false
	mode = ""
	countdown = 0
	match i:
		0:
			selection = world.workers(range(world.units.size()))
			sound.reply(world,selection,"select")
		1,2,5,6,7,8:
			if world.workers(selection).is_empty():
				selection = world.workers(range(world.units.size()))
			mode = {1:"house",2:"farm",5:"barracks",6:"mill",7:"sawmill",8:"quarry"}[i]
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


func symbol(h: Control,p: Vector2,k: String) -> void:
	h.draw_circle(p,12,INK)
	if k == "food":
		h.draw_circle(p+Vector2(-3,1),5,Color("fb6950"))
		h.draw_circle(p+Vector2(3,2),5,Color("ff9765"))
		h.draw_line(p+Vector2(0,-3),p+Vector2(4,-8),Color("a1e36a"),3)
	elif k == "farm":
		h.draw_line(p+Vector2(0,8),p+Vector2(0,-7),GOLD,2)
		for y in [-5,-1,3]:
			for s in [-1,1]:
				h.draw_line(p+Vector2(0,y+3),p+Vector2(s*5,y),GOLD,2)
	elif k == "cart":
		h.draw_rect(Rect2(p-Vector2(7,5),Vector2(14,9)),GOLD)
		for s in [-1,1]:
			h.draw_circle(p+Vector2(s*5,6),2,IVORY)
	else:
		h.draw_line(p+Vector2(-6,7),p+Vector2(5,-6),Color("efae66"),3)
		if k == "wood":
			h.draw_colored_polygon(PackedVector2Array([p+Vector2(-2,-7),p+Vector2(6,-6),
				p+Vector2(8,2),p+Vector2(3,4)]),Color("bcf3ca"))
		else:
			h.draw_line(p+Vector2(-4,-8),p+Vector2(8,3),GOLD if k == "gold" else IVORY,4)


func reserve_text(cell: Vector2i) -> String:
	var kind: String = world.deposits[cell]
	return "%s • %d / %d" % [SOURCES[kind],world.reserves[cell],world.rules.reserves[kind]]


func draw_reserves(h: Control) -> void:
	var active := {}
	for cell in world.jobs.values():
		if world.reserves.has(cell):
			active[cell] = true
	var hover := Vector2i((local_point(cursor)/S).floor())
	if pointer_inside and not dragging and mode.is_empty() and not over_ui(cursor) and world.reserves.has(hover):
		active[hover] = true
	else:
		hover = world.NONE
	for cell in active:
		var kind: String = world.deposits[cell]
		var tile := Rect2(field.position+Vector2(cell)*S*zoom,Vector2.ONE*S*zoom)
		if not tile.intersects(Rect2(Vector2.ZERO,size)):
			continue
		if cell == hover:
			h.draw_rect(tile,GOLD,false,2)
		var w := minf(38,S*zoom-3)
		var pos := Vector2(tile.get_center().x-w/2,tile.end.y-6)
		var ratio := float(world.reserves[cell])/float(world.rules.reserves[kind])
		h.draw_rect(Rect2(pos-Vector2(1,1),Vector2(w+2,6)),INK)
		h.draw_rect(Rect2(pos,Vector2(w*ratio,4)),GOLD if cell == hover else Color("75e4c0"))


func unit_title(u: Dictionary) -> String:
	var family: String = world.army[u.kind].get("family","")
	return ("Ennemi   •   " if u.team else "")+world.rules[u.kind].name+("   •   "+family if family else "")


func unit_stats(u: Dictionary) -> String:
	return "%d/%d PV   •   %s" % [u.hp,world.army[u.kind].hp,abilities(u)]


func draw_selection(h: Control) -> void:
	if menu or mode != "":
		return
	var pos := Vector2(302,size.y-84)
	var lines: Array = []
	if world.sites.has(inspected):
		var k: String = world.sites[inspected].kind
		var effect: String = world.rules.landmark.effect if k == "landmark" else Icons.EFFECTS[Icons.KEYS.find(k)]
		lines.append([k,world.rules[k].name+"   •   "+effect,cost(k)])
	elif selection.size() == 1:
		var u: Dictionary = world.units[selection[0]]
		lines.append([u.kind,unit_title(u),unit_stats(u)])
	elif selection.size() > 1:
		var groups := {}
		for id in selection:
			var u: Dictionary = world.units[id]
			if not groups.has(u.kind):
				groups[u.kind] = [0,0,u]
			groups[u.kind][0] += 1
			groups[u.kind][1] += u.hp
		for k in groups:
			var g: Array = groups[k]
			lines.append([k,"%d × %s" % [g[0],unit_title(g[2])],"%d/%d PV   •   %s" % [g[1],g[0]*world.army[k].hp,abilities(g[2])]])
	for line in lines:
		Trim.frame(h,Rect2(pos,Vector2(374,65)))
		icons.paint(h,line[0],Rect2(pos,Vector2(64,64)))
		label(h,pos+Vector2(68,25),line[1],GOLD,14)
		label(h,pos+Vector2(68,48),line[2],IVORY,14)
		pos.y -= 67


func hover_info(h: Control) -> void:
	if not pointer_inside or dragging or not mode.is_empty() or over_ui(cursor):
		return
	var cell := Vector2i((local_point(cursor)/S).floor())
	var key: Vector2i = world.footprint.get(cell,cell)
	var id := unit_at(local_point(cursor))
	if id >= 0 and not world.deposits.has(cell):
		var u: Dictionary = world.units[id]
		var at := Vector2(cursor.x+48 if cursor.x+402 < size.x else cursor.x-360,clampf(cursor.y-77,5,size.y-70))
		h.draw_rect(Rect2(at,Vector2(348,60)),INK)
		label(h,at+Vector2(12,23),unit_title(u),Color("ff977c") if u.team else GOLD,15)
		label(h,at+Vector2(12,46),unit_stats(u),IVORY,14)
		return
	var icon := ""
	var info := ""
	if world.deposits.has(cell):
		icon = world.deposits[cell]
		info = reserve_text(cell)
		if can_build():
			info += "  •  "+{"wood":"X  Scierie","stone":"G  Dépôt minier","gold":"G  Dépôt minier","food":"L  Moulin"}[icon]
	elif world.sites.has(key):
		var site: Dictionary = world.sites[key]
		info = world.rules[site.kind].name
		if site.left:
			info += "  •  Chantier"
		elif site.kind == "farm":
			icon = "farm"
			info += "  •  %d affectés  •  Clic droit pour cultiver" % world.jobs.values().count(key)
		elif site.kind == "landmark":
			info += "  •  "+world.rules.landmark.effect
		elif site.kind == "sawmill":
			info += "  •  Dépôt de bois"
		elif site.kind == "quarry":
			info += "  •  Dépôt de pierre et d’or"
		elif site.kind == "manor":
			info += "  •  +12 places"
		elif site.kind == "mill":
			info += "  •  Dépôt de nourriture"
		elif site.kind == "hall":
			info += "  •  Dépôt et passage d’âge"
		elif site.kind == "barracks":
			info += "  •  Former des soldats"
	if info.is_empty():
		return
	var w := ThemeDB.fallback_font.get_string_size(info,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x + 48
	var pos := Vector2(clampf(cursor.x+18,5,size.x-w-6),clampf(cursor.y-36,6,size.y-35))
	h.draw_rect(Rect2(pos,Vector2(w,31)),INK)
	if not icon.is_empty():
		symbol(h,pos+Vector2(16,16),icon)
	label(h,pos+Vector2(32,21),info,IVORY,14)


func over_ui(pos: Vector2) -> bool:
	if options_open or options_box().has_point(pos):
		return true
	return dock().has_point(pos) or (menu and PANEL.has_point(pos/UI_SCALE)) or (
		show_build_menu() and build_panel().has_point(pos)) or RESOURCE_BAR.has_point(pos) or (
		age_box().has_point(pos)) or (build_button().has_point(pos) and can_build())


func economy_hud(h: Control) -> void:
	if not idle_ids.is_empty():
		var pulse := 0.5+0.5*sin(world.tick*0.22)
		for id in idle_ids:
			var top := field.position+shown(id)*zoom+Vector2(14*zoom+7,-40*zoom-5-3*pulse)
			if top.y < 56 or mini_rect().grow(10).has_point(top):
				continue
			h.draw_circle(top,10,INK)
			h.draw_arc(top,10,0,TAU,24,GOLD,1.5,true)
			label(h,top+Vector2(-3,6),"!",GOLD,16)
		if idle_alert > 0 and not dock().has_point(cursor):
			var alert := dock().position-Vector2(0,32)
			h.draw_rect(Rect2(alert,Vector2(274,28)),INK)
			label(h,alert+Vector2(10,19),idle_message,GOLD,14)
	for i in world.jobs:
		var u: Dictionary = world.units[i]
		var p: Vector2i = world.jobs[i]
		var icon := world.source(p)
		if u.drop != world.NONE:
			icon = "cart"
		elif world.sites.has(p) and icon == "food":
			icon = "farm"
		if icon != "":
			var pos := field.position+shown(i)*zoom-Vector2(0,51*zoom+13)
			symbol(h,pos,icon)
			if selection.has(i) and u.load > 0:
				h.draw_rect(Rect2(pos+Vector2(11,-9),Vector2(24,18)),INK)
				label(h,pos+Vector2(14,5),str(u.load),GOLD,12)
	if can_build():
		Trim.frame(h,build_button())
		label(h,build_button().position+Vector2(12,23),"×  Fermer" if palette_open else "+  Construire",GOLD,14)
	if show_build_menu():
		draw_build_menu(h)
	var msg := ""
	if not selection.is_empty() and world.jobs.has(selection[0]):
		var worker: Dictionary = world.units[selection[0]]
		var task: Vector2i = world.jobs[selection[0]]
		if world.build_queues.has(selection[0]):
			var pending: int = world.build_queues[selection[0]].size()-1
			msg = "%s • %d en attente" % [world.rules[world.sites[task].kind].name,pending]
		elif worker.drop != world.NONE:
			msg = "%d %s  →  %s" % [worker.load,names[worker.cargo].to_lower(),world.rules[world.sites[worker.drop].kind].name]
		elif world.reserves.has(task):
			msg = reserve_text(task)
		elif world.source(task) == "food":
			msg = "Culture de la ferme"
	if mode != "":
		var cell := Vector2i((local_point(cursor)/S).floor())
		var area := Rect2(field.position+Vector2(cell)*S*zoom,Vector2.ONE*S*2*zoom)
		var tint := Color("79ffac") if world.valid(cell) else Color("ff544c")
		if not world.can_pay(mode):
			tint = Color("ff544c")
		h.draw_rect(area,Color(tint,0.28))
		h.draw_rect(area,tint,false,2)
		msg = world.rules[mode].name+"   •   Clic gauche pour bâtir, droit pour annuler"

	if countdown > 0:
		msg = notice
	if msg != "":
		var width := ThemeDB.fallback_font.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+24
		h.draw_rect(Rect2(48,472 if menu else 105,width,28),INK)
		label(h,Vector2(60,491 if menu else 124),msg,GOLD,14)
	hover_info(h)


func enemy_at(point: Vector2) -> int:
	return unit_at(point,true)


func unit_at(point: Vector2, enemies_only := false) -> int:
	var found := -1
	var closest := 100.0
	for i in world.units.size():
		var u: Dictionary = world.units[i]
		if u.hp <= 0 or (enemies_only and u.team == 0):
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
	if i < 5:
		return world.CORPS[i]
	return world.TECH[i-5]


func row_box(i: int) -> Rect2:
	return Rect2(32+92*(i%5),178 if i<5 else 303,84,84)


func abilities(u: Dictionary) -> String:
	if u.kind == "worker":
		return "Récolte et construction"
	var power := world.attack(u.kind) if u.team == 0 else int(world.army[u.kind].damage)
	return "Attaque %d   •   Portée %d" % [power,world.reach(u)]


func details(key: String) -> Array[String]:
	var rule: Dictionary = world.rules[key]
	var lines: Array[String] = [rule.name]
	if key.begins_with("age"):
		lines[0] = "Âge %d  •  " % (world.age+1)+rule.name
		var unlock: String = ["Archers","Cavalerie","Siège"][world.age-1]
		if int(world.army.champion.age) == world.age+1:
			unlock += " et "+world.army.champion.name
		lines.append("Débloque   •   "+unlock)
	elif key in world.TECH:
		lines.append(["+%d dégâts" % rule.get("damage",0),"+%d armure" % rule.get("armor",0),
			"+%d portée des tirs" % rule.get("reach",0),rule.get("effect","")][world.TECH.find(key)])
	elif key == "worker":
		lines.append("Récolte, construit et cultive les fermes.")
	else:
		var model: String = rule.get("model",key)
		lines.append("%s   •   %d PV" % [rule.family,rule.hp])
		lines.append(abilities({"kind":key,"team":0,"model":model}))
		match model:
			"guard":
				lines.append("Combat au contact et protège les tireurs.")
			"bow":
				lines.append("Tire à distance derrière la première ligne.")
			"rider":
				lines.append("Unité rapide pour déborder les tireurs.")
		if rule.has("vs_tower"):
			lines.append("Dégâts ×%d contre les tours. À escorter." % rule.vs_tower)
	lines.append("%s   •   %d s" % [cost(key),(int(rule.ticks)+19)/20])
	if key.begins_with("age"):
		lines.append_array(age_requirements())
	elif key in world.known:
		lines.append("Déjà acquis")
	elif world.research == key:
		lines.append("En cours   •   %d s" % ((world.study_left+19)/20))
	elif world.age < int(rule.get("age",1)):
		lines.append("Âge %d requis" % rule.age)
	elif key in world.CORPS and world.finished("barracks") == world.NONE:
		lines.append("Construire une caserne")
	elif key in world.army and world.reserved_population() >= world.capacity:
		lines.append("Population maximale • Construire une maison")
	elif key in world.TECH and world.research != "":
		lines.append("Attendre la fin de la recherche")
	elif not world.can_pay(key):
		lines.append("Ressources insuffisantes")
	return lines


func action_icon(h: Control, key: String, box: Rect2) -> void:
	var rule: Dictionary = world.rules[key]
	var next := key.begins_with("age")
	var done := key in world.known
	var locked := world.age < int(rule.get("age",1)) or (next and not world.can_advance())
	var hover := box.has_point(cursor/UI_SCALE)
	var left := 0
	if key == world.research:
		left = world.study_left
	elif key == "worker" and world.queued > 0:
		left = world.remaining
	elif not world.recruits.is_empty() and world.recruits[0] == key and world.muster_points[0] == barracks:
		left = world.training
	h.draw_rect(box,Color("244752") if not locked else Color("27353c"))
	icons.paint(h,"next_age" if next else key,box.grow(-3),locked and left == 0)
	h.draw_rect(box,GOLD if hover else Color("567078"),false,2 if hover else 1)
	if left > 0:
		progress_bar(h,box,left,int(rule.ticks))
	elif done or locked or next:
		var badge: String = "OK" if done else ["I","II","III","IV"][world.age if next else int(rule.age)-1]
		h.draw_rect(Rect2(box.position,Vector2(29,23)),INK)
		label(h,box.position+Vector2(4,17),badge,GOLD,14)
	if hover:
		var lines := details(key)
		var pos := Vector2(PANEL.end.x+10,box.position.y)
		var width := 415.0
		for line in lines:
			width = maxf(width,ThemeDB.fallback_font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+28)
		h.draw_rect(Rect2(pos,Vector2(width,22+26*lines.size())),INK)
		for j in lines.size():
			label(h,pos+Vector2(14,28+j*26),lines[j],GOLD if j==0 else IVORY,17)


func draw_orders(h: Control) -> void:
	if not menu:
		return
	h.draw_set_transform(Vector2.ZERO,0,Vector2.ONE*UI_SCALE)
	Trim.frame(h,PANEL)
	var line := "Survole une icône pour voir son coût   •   Échap pour fermer"
	if hall_open:
		label(h,Vector2(32,161),"Halle   •   "+world.studies["age"+str(world.age)].name,IVORY,19)
		action_icon(h,"worker",WORKER_BOX)
		if world.age < 4:
			action_icon(h,"age"+str(world.age+1),AGE_BOX)
			label(h,Vector2(224,220),"Passer à l’âge %d" % (world.age+1),GOLD)
		else:
			label(h,Vector2(130,220),"Dernier âge atteint",GOLD)
		if world.queued:
			line = "Villageois • %d s • %d en file" % [(world.remaining+19)/20,world.queued]
	else:
		label(h,Vector2(32,161),"Caserne   •   "+world.nation.name,IVORY,19)
		if not world.recruits.is_empty() and world.muster_points[0] == barracks:
			line = "%s • %d s • %d en file" % [world.rules[world.recruits[0]].name,(world.training+19)/20,world.recruits.size()]
	label(h,Vector2(32,293),"Recherches",GOLD,17)
	for i in range(5 if hall_open else 0,9):
		action_icon(h,military_key(i),row_box(i))
	label(h,Vector2(32,417),line,IVORY,14)
	h.draw_set_transform(Vector2.ZERO)


func draw_combat() -> void:
	for i in world.units.size():
		var u: Dictionary = world.units[i]
		if u.hp == 0:
			continue
		var hp := int(world.army[u.kind].hp)
		if u.team == 0 and (not selection.has(i) or u.has("worker")) and u.hp == hp:
			continue
		var pos := shown(i)-Vector2(19,111 if u.fixed else (64 if u.model == "rider" else 48))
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
