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


func open_palette() -> void:
	var button: Vector2 = game.build_button().get_center()
	mouse(MOUSE_BUTTON_LEFT,button,true)
	mouse(MOUSE_BUTTON_LEFT,button,false)
	check(game.show_build_menu(),"Ouverture de la palette")


func run() -> void:
	game = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(game)
	await process_frame
	key(KEY_1)
	await process_frame
	var p: Vector2 = game.field.position + game.shown(0)
	mouse(MOUSE_BUTTON_LEFT,p,true)
	mouse(MOUSE_BUTTON_LEFT,p,false)
	check(game.selection == [0],"Clic")
	var guard: Dictionary = game.world.units[0]
	check(game.unit_at(game.shown(0)-Vector2(0,16)) == 0,"Survol du soldat")
	check("Infanterie" in game.unit_title(guard) and "100/100 PV" in game.unit_stats(guard),"Fiche du soldat")
	for kind in game.world.CORPS + ["worker","next_age"]:
		check(game.icons.images.has(kind),"Portrait "+kind)
	var artillery: String = " ".join(game.details("engine"))
	check("Foudre de bronze" in artillery and "65 bois + 45 or" in artillery and "Âge 4 requis" in artillery,"Infobulle de siège")
	check("Construire la ferme" in game.details("age2"),"Prérequis de passage d’âge")
	for tech in game.world.TECH:
		check(game.cost(tech) in " ".join(game.details(tech)),"Coût de "+tech)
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
	var worker: Vector2 = game.field.position + (game.shown(12)-Vector2(0,12))*game.zoom
	mouse(MOUSE_BUTTON_LEFT,worker,true)
	mouse(MOUSE_BUTTON_LEFT,worker,false)
	check(game.selection == [12] and game.show_build_menu(),"Palette automatique")
	var motion := InputEventMouseMotion.new()
	motion.position = game.build_choice(0).get_center()
	root.push_input(motion,true)
	check(game.show_build_menu(),"Trajet vers les icônes")
	motion.position = Vector2(940,380)
	root.push_input(motion,true)
	check(not game.show_build_menu(),"Sortie de la palette")
	open_palette()
	for index in [4,5]:
		var depot: Vector2 = game.build_choice(index).get_center()
		mouse(MOUSE_BUTTON_LEFT,depot,true)
		mouse(MOUSE_BUTTON_LEFT,depot,false)
		check(game.mode == game.Icons.KEYS[index],"Dépôt disponible dès l’âge I")
		mouse(MOUSE_BUTTON_RIGHT,worker,true)
		mouse(MOUSE_BUTTON_RIGHT,worker,false)
	var locked: Vector2 = game.build_choice(6).get_center()
	mouse(MOUSE_BUTTON_LEFT,locked,true)
	mouse(MOUSE_BUTTON_LEFT,locked,false)
	check(game.mode == "" and game.show_build_menu(),"Manoir verrouillé")
	var farm: Vector2 = game.build_choice(1).get_center()
	mouse(MOUSE_BUTTON_LEFT,farm,true)
	mouse(MOUSE_BUTTON_LEFT,farm,false)
	check(game.mode == "farm" and not game.show_build_menu(),"Choix de la ferme")
	mouse(MOUSE_BUTTON_RIGHT,worker,true)
	mouse(MOUSE_BUTTON_RIGHT,worker,false)
	check(game.show_build_menu(),"Annulation du placement")
	var behind: Vector2 = game.build_choice(0).get_center()
	mouse(MOUSE_BUTTON_RIGHT,behind,true)
	mouse(MOUSE_BUTTON_RIGHT,behind,false)
	check(not game.show_build_menu() and game.selection == [12] and not game.targets.is_empty(),"Ordre à travers la palette")
	key(KEY_V)
	check(game.selection.size() == 4,"Sélection villageois")
	game.zoom = 0.75
	game.center = Vector2(23,23)*48
	game.update_camera()
	for task in [[13,26,"food"],[15,15,"wood"],[31,23,"stone"],[24,28,"gold"]]:
		open_palette()
		var aim: Vector2 = game.field.position + (Vector2(task[0],task[1])+Vector2(0.5,0.5))*48*game.zoom
		var stock: int = game.world.stock[task[2]]
		mouse(MOUSE_BUTTON_RIGHT,aim,true)
		mouse(MOUSE_BUTTON_RIGHT,aim,false)
		check(not game.show_build_menu(),"Fermeture sur ordre")
		game._process(65.0 if task[2] == "wood" else 36.0)
		print(task[2], " ",game.world.stock[task[2]]-stock)
		check(game.world.stock[task[2]] > stock,"Récolte "+task[2])
	open_palette()
	var button: Vector2 = game.build_choice(0).get_center()
	mouse(MOUSE_BUTTON_LEFT,button,true)
	mouse(MOUSE_BUTTON_LEFT,button,false)
	check(game.mode == "house","Bouton Maison")
	var dest: Vector2 = game.field.position + Vector2(15.5,23.5)*48*game.zoom
	mouse(MOUSE_BUTTON_LEFT,dest,true)
	mouse(MOUSE_BUTTON_LEFT,dest,false)
	game._process(20.0)
	check(game.world.capacity == 23,"Construction")
	var house: Vector2i = game.world.finished("house")
	check(game.building_click((Vector2(house)+Vector2.ONE)*game.S) and game.inspected == house,"Inspection de la maison")
	key(KEY_R)
	game._process(5.0)
	check(game.world.population() == 17,"Recrutement")
	game.shown(game.world.units.size()-1)
	check(game.edge_direction(Vector2(2,340)) == Vector2.LEFT,"Bord gauche")
	check(game.edge_direction(Vector2(game.size.x/2,game.size.y-1)) == Vector2.DOWN,"Bord bas")
	check(game.edge_direction(Vector2(game.size.x-1,300)) == Vector2.RIGHT,"Bord droit")
	check(game.dock().encloses(game.mini_rect()) and game.mini_rect().end.y > game.size.y-30,"Minicarte en bas à gauche")
	check(game.age_box().get_center().x == game.size.x/2,"Âge centré")
	for i in 6:
		check(game.edge_direction(game.shortcut(i).get_center()) == Vector2.ZERO,"Caméra stable sur les icônes")
	check(game.edge_direction(Vector2(640,1)) == Vector2.UP,"Bord haut")
	for x in [32,110,188,266,344]:
		check(game.edge_direction(Vector2(x,28)) == Vector2.UP,"Survol compteur "+str(x))
	check(game.edge_direction(game.size/2) == Vector2.ZERO,"Centre")
	var minimap_point: Vector2 = game.mini_rect().get_center()
	mouse(MOUSE_BUTTON_LEFT,minimap_point,true)
	mouse(MOUSE_BUTTON_LEFT,minimap_point,false)
	check(game.center.distance_to(game.map_size()/2) < 1.0,"Recentrage depuis la minicarte")
	mouse(MOUSE_BUTTON_LEFT,game.age_box().get_center(),true)
	mouse(MOUSE_BUTTON_LEFT,game.age_box().get_center(),false)
	check(game.menu and game.hall_open,"Clic sur le médaillon d’âge")
	key(KEY_ESCAPE)
	for slot in [2,3]:
		mouse(MOUSE_BUTTON_LEFT,game.shortcut(slot).get_center(),true)
		mouse(MOUSE_BUTTON_LEFT,game.shortcut(slot).get_center(),false)
		check(game.selection.size() == (5 if slot == 2 else 12),"Sélection par raccourci de minicarte")
	game.center = Vector2(25,23)*48
	game.zoom = 0.85
	game.update_camera()
	var hall: Vector2 = game.field.position + Vector2(19,24)*48*game.zoom
	mouse(MOUSE_BUTTON_LEFT,hall,true)
	mouse(MOUSE_BUTTON_LEFT,hall,false)
	check(game.menu and game.hall_open and not game.world.can_advance(),"Halle bloquée")
	var saved := int(game.world.stock.food)
	game.world.stock.food = 39
	var waiting: Array = game.age_requirements()
	check(waiting.has("Construire la ferme") and waiting.has("Construire la caserne") and waiting.has("Nourriture manquante  •  51"),"Manques exacts")
	game.world.stock.food = saved
	for index in [1,2]:
		key(KEY_V)
		open_palette()
		var choice: Vector2 = game.build_choice(index).get_center()
		mouse(MOUSE_BUTTON_LEFT,choice,true)
		mouse(MOUSE_BUTTON_LEFT,choice,false)
		var spot := Vector2(26.5,17.5) if index == 1 else Vector2(14.5,19.5)
		var build: Vector2 = game.field.position + spot*48*game.zoom
		mouse(MOUSE_BUTTON_LEFT,build,true)
		mouse(MOUSE_BUTTON_LEFT,build,false)
		check(game.mode == "","Pose "+str(index))
		game._process(15.0)
	check(game.world.can_advance(),"Bâtiments achevés")
	check(game.age_requirements().is_empty(),"Passage prêt")
	mouse(MOUSE_BUTTON_LEFT,hall,true)
	mouse(MOUSE_BUTTON_LEFT,hall,false)
	var age_button: Vector2 = game.AGE_BOX.get_center()*game.UI_SCALE
	mouse(MOUSE_BUTTON_LEFT,age_button,true)
	mouse(MOUSE_BUTTON_LEFT,age_button,false)
	game._process(6.1)
	check(game.world.age == 2,"Âge II")
	var barracks: Vector2 = game.field.position + Vector2(15,20)*48*game.zoom
	mouse(MOUSE_BUTTON_LEFT,barracks,true)
	mouse(MOUSE_BUTTON_LEFT,barracks,false)
	check(game.menu and not game.hall_open,"Ouverture caserne")
	var archer: Vector2 = game.row_box(1).get_center()*game.UI_SCALE
	mouse(MOUSE_BUTTON_LEFT,archer,true)
	mouse(MOUSE_BUTTON_LEFT,archer,false)
	game._process(4.1)
	key(KEY_T)
	check(game.selection.size() == 13,"Archer formé")
	key(KEY_E)
	var tower: int = game.world.camps[0]
	check("Ennemi" in game.unit_title(game.world.units[tower]),"Identification du camp ennemi")
	var aim_tower: Vector2 = game.field.position + (game.shown(tower)-Vector2(0,58))*game.zoom
	mouse(MOUSE_BUTTON_RIGHT,aim_tower,true)
	mouse(MOUSE_BUTTON_RIGHT,aim_tower,false)
	check(game.world.units[0].focus == tower,"Ciblage de tour")
	game._process(35.0)
	check(game.world.conquered() == 1,"Premier assaut")
	check(game.selection.size() == game.world.troops().size(),"Retrait des pertes")
	game.world.remove_unit(12)
	game.stage.sync(game)
	check(game.stage.figures[12].visible and not game.world.owned(12),"Corps non sélectionnable")
	game._process(8.2)
	check(not game.stage.figures[12].visible,"Disparition")
	check(game.edge_direction(Vector2(32,300)) == Vector2.LEFT,"Bord élargi")
	var bush := Vector2i(27,20)
	check(game.world.deposits.has(bush),"Buisson disponible")
	game.world.reserves[bush] = 4
	game.world.assign([13],bush)
	game._process(14.0)
	check(not game.world.deposits.has(bush),"Épuisement des baies")
	check(not game.stage.land.deposit_parts.has(bush),"Disparition graphique du buisson")
	check(not game.world.idle_workers().has(12),"Villageois mort exclu")
	game.world.order([13],Vector2i(16,21))
	game._process(0.1)
	var before: int = game.idle_ids.size()
	var other: int = game.idle_ids[0]
	game.world.order([other],Vector2i(16,25))
	game.world.order([13],game.world.units[13].next)
	game._process(0.4)
	check(game.idle_ids.size() == before and game.recent_idle == 13 and game.idle_alert > 0,"Nouvel inactif à effectif constant")
	key(KEY_I)
	check(game.selection == [13],"Priorité au dernier villageois libre")
	check(game.selection.size() == 1 and game.selection[0] in game.world.idle_workers(),"Villageois sans tâche")
	var chosen: int = game.selection[0]
	mouse(MOUSE_BUTTON_LEFT,game.shortcut(5).get_center(),true)
	mouse(MOUSE_BUTTON_LEFT,game.shortcut(5).get_center(),false)
	check(game.selection[0] != chosen,"Passage au villageois suivant")
	print("Fin du test de commandes")
	quit(1 if failed else 0)
