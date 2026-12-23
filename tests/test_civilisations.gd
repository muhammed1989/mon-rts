extends SceneTree

const Battle = preload("res://src/simulation/battle.gd")
const Nations = preload("res://src/simulation/civilisations.gd")
var failed := false


func check(ok: bool, label: String) -> void:
	if not ok:
		failed = true
		push_error(label)


func _initialize() -> void:
	run.call_deferred()


func simulate(nation: Dictionary) -> String:
	var v := Battle.new(1777,nation)
	var france: bool = nation.id == "francais"
	check(v.stock.food == (210 if france else 160) and v.stock.stone == (100 if france else 80),"Vivres et pierre")
	check(v.stock.gold == (40 if france else 80) and v.stock.wood == (180 if france else 200),"Or et bois")
	var place := Vector2i(14,22) if france else Vector2i(16,18)
	check(v.build([12],place,"landmark"),"Chantier")
	for i in 400:
		v.advance()
	check(v.finished("landmark") == place and v.capacity == (24 if france else 21),"Logement")
	v.assign([12],Vector2i(13,26) if france else Vector2i(15,15))
	var delivered := false
	for i in 750:
		v.advance()
		if v.units[12].drop == place:
			delivered = true
	check(delivered,"Trajet du dépôt")
	v.add_site(Vector2i(25,17),"barracks",0)
	v.add_site(Vector2i(28,17),"farm",0)
	for k in v.stock:
		v.stock[k] = 1000
	check(not v.request("champion") and not v.request("tradition"),"Verrouillage")
	check(v.request("age2"),"Passage")
	for i in 120:
		v.advance()
	check(v.request("champion") and v.request("tradition"),"Commandes exclusives")
	for i in 120:
		v.advance()
	var u: Dictionary = v.units.back()
	check(u.kind == "champion" and not v.request("tradition"),"Unité et recherche unique")
	check(v.attack("guard") == 12 and v.attack("rider") == (29 if france else 24),"Ciblage du bonus")
	check(v.damage(u,v.units[v.camps[0]]) == (27 if france else 16),"Dégâts")
	check(v.reach(u) == (1 if france else 8) and v.reach(v.units[v.camps[0]+3]) == 6,"Portée alliée et ennemie")
	return v.fingerprint()


func click(p: Vector2) -> void:
	for down in [true,false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = p
		e.pressed = down
		root.push_input(e,true)


func run() -> void:
	var seen := {}
	var catalog := Nations.catalog()
	for index in catalog.size():
		var nation := catalog[index]
		if nation.id not in ["francais","ottomans"]:
			continue
		seen[nation.id] = simulate(nation)
		check(seen[nation.id] == simulate(nation),"Déterminisme "+nation.name)
		var game = load("res://src/play.tscn").instantiate()
		root.add_child(game)
		await process_frame
		var offset: Vector2 = (game.size-Vector2(1280,720))/2
		for i in range(index/2):
			click(offset+Vector2(472,624))
		click(offset+Vector2(226,250+211*(index%2)))
		await process_frame
		var v = game.world
		if v == null:
			quit(2)
			return
		check(v.nation.id == nation.id,"Sélection")
		game.command(0)
		if nation.id == "ottomans":
			check(game.sound.clips.size() == 120,"Catalogue turc")
			var end := 0
			for clip in game.sound.clips.values():
				check(int(clip.start) == end and clip.length > 0,"Découpage des voix")
				end += int(clip.length)
			check(end == game.sound.samples.size(),"Banque PCM complète")
			check(game.sound.last_line == "koylu_01","Sélection turque")
			game.sound.reply(v,[13],"food")
			check(game.sound.last_line == "koylu_kadin_14","Cueillette")
			game.sound.reply(v,[0],"attack")
			check(game.sound.last_line == "piyade_09","Attaque")
			game.sound.toggle_effects()
			game.sound.reply(v,[0],"move")
			check(game.sound.last_line == "piyade_09","Voix désactivées")
			game.sound.toggle_effects()
		else:
			check(game.sound.clips.is_empty() and game.sound.last_line.is_empty(),"Aucune voix turque côté français")
		click(game.build_button().get_center())
		click(game.build_choice(7).get_center())
		check(game.mode == "landmark","Miniature")
		game.mode = ""
		v.age = 2
		v.add_site(Vector2i(25,17),"barracks",0)
		v.stock.gold = 300
		game.toggle_army()
		click(game.row_box(4).get_center()*game.UI_SCALE)
		game.command(4)
		click(game.row_box(8).get_center()*game.UI_SCALE)
		game._process(6.0)
		check(v.units.back().kind == "champion" and "tradition" in v.known,"Caserne et halle")
		game.queue_free()
		await process_frame
	check(seen.size() == 2 and seen.francais != seen.ottomans,"Deux civilisations distinctes")
	print("Fin du test des civilisations")
	quit(1 if failed else 0)
