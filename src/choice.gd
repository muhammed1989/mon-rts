extends "res://src/main.gd"

signal chosen(nation: Dictionary)
signal exit_requested
const Nations = preload("res://src/simulation/civilisations.gd")
const RESOURCES := {"food":"nourriture","wood":"bois","stone":"pierre","gold":"or"}
var choices := Nations.catalog()
var page := 0
var hover := -1


func card(slot: int) -> Rect2:
	return Rect2(72,174+slot*211,580,194)


func local_mouse(p: Vector2) -> Vector2:
	var factor := minf(size.x/1280,size.y/720)
	return (p-size/2)/factor+Vector2(640,360)


func _input(e: InputEvent) -> void:
	var pick := -1
	var turn := 0
	if e is InputEventMouseMotion or e is InputEventMouseButton:
		var pos := local_mouse(e.position)
		hover = -1
		for i in 2:
			if card(i).has_point(pos):
				hover = i
		if e is InputEventMouseButton and e.pressed:
			if e.button_index == MOUSE_BUTTON_LEFT:
				pick = hover
				if Rect2(72,600,580,58).has_point(pos):
					turn = 1 if pos.x > 362 else -1
			elif e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
				turn = 1 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_1,KEY_KP_1,KEY_ENTER: pick = 0
			KEY_2,KEY_KP_2: pick = 1
			KEY_LEFT: turn = -1
			KEY_RIGHT: turn = 1
			KEY_ESCAPE: exit_requested.emit()
	else:
		return
	get_viewport().set_input_as_handled()
	page = wrapi(page+turn,0,maxi(1,(choices.size()+1)/2))
	queue_redraw()
	if pick >= 0 and page*2+pick < choices.size():
		set_process_input(false)
		chosen.emit(choices[page*2+pick])
		queue_free()


func caption(p: Vector2, value: String, pixels: int, color: Color) -> void:
	draw_string(ThemeDB.fallback_font,p,value,HORIZONTAL_ALIGNMENT_LEFT,490,pixels,color)


func _draw() -> void:
	landscape()
	_line("L E S   M A R C H E S   D ’ A M B R E",71,17,GOLD)
	_line("Choisis ta civilisation",136,43,PAPER)
	for i in 2:
		if page*2+i >= choices.size():
			break
		var c := choices[page*2+i]
		var r := card(i)
		var color := Color.from_string(c.color,GOLD)
		draw_rect(r,Color("193b42") if hover == i else Color("10252cf9"))
		draw_rect(r,GOLD if hover == i else color,false,2)
		var p := r.position
		draw_colored_polygon(PackedVector2Array([p+Vector2(17,1),p+Vector2(62,1),
			p+Vector2(62,53),p+Vector2(40,70),p+Vector2(17,53)]),color)
		caption(p+Vector2(33,41),str(i+1),22,PAPER)
		p.x += 80
		caption(p+Vector2(0,39),c.name,28,PAPER)
		caption(p+Vector2(383,36),"Jouer   ›",18,GOLD)
		var bonus := PackedStringArray()
		for k in c.bonus:
			bonus.append("+%d %s" % [c.bonus[k],RESOURCES[k]])
		caption(p+Vector2(0,69),"Départ    " + "   ·   ".join(bonus),16,GOLD)
		caption(p+Vector2(0,105),"%s   ·   %s dès l’âge %d" % [c.unit.name,c.unit.family,c.unit.age],17,PAPER)
		caption(p+Vector2(0,136),c.building.name+"   ·   "+c.building.effect,16,PAPER)
		caption(p+Vector2(0,167),c.tech.name+"   ·   "+c.tech.effect,16,PAPER)
	if choices.is_empty():
		_line("Aucune civilisation valide dans data/civilisations",220,21,PAPER)
	if choices.size() > 2:
		_line("‹   Précédent           %d / %d                  Suivant   ›" % [page+1,(choices.size()+1)/2],636,20,GOLD)
	_line("Clique sur une carte pour commencer.     Échap   Quitter",690,17,PAPER)
