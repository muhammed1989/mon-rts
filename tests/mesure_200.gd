extends SceneTree

# Lancer en mode graphique. Cette scène temporaire ne modifie aucune partie.
func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var game = load("res://src/play.tscn").instantiate()
	root.add_child(game)
	await process_frame
	var choose := InputEventKey.new()
	choose.keycode = KEY_1
	choose.pressed = true
	root.push_input(choose,true)
	await process_frame
	var v = game.world
	# -- 0, -- 1 ou -- 2 pour comparer sans modifier les préférences.
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		game.stage.set_quality(int(args[0]))
	game.set_process_input(false)
	game.pointer_inside = false
	game.zoom = 0.66
	game.center = Vector2(21,24)*48
	game.update_camera()
	# Former des paires de cases libres pour des allers-retours simultanés.
	var starts := {}
	var corps := ["guard","rider","bow","engine"]
	for y in range(15,34):
		for x in range(3,35,2):
			var p := Vector2i(x,y)
			if not v.free_ground(p) or not v.free_ground(p+Vector2i.RIGHT):
				continue
			if v.occupied.has(p) or v.occupied.has(p+Vector2i.RIGHT):
				continue
			if v.population() >= 200:
				break
			var id: int = v.units.size()
			v.create(p,corps[id%4],0)
			starts[id] = p
	print("Profil ",game.stage.light.LEVELS[game.stage.light.quality]," • population ",v.population(), " • marcheurs ",starts.size())
	if v.population() < 200:
		quit(1)
		return
	var start := Time.get_ticks_usec()
	var samples := PackedInt64Array()
	var last := start
	while last-start < 7000000:
		game.center = Vector2(21,24)*48
		game.update_camera()
		for id in starts:
			var u: Dictionary = v.units[id]
			if u.next == u.cell:
				u.goal = starts[id]+Vector2i.RIGHT if u.cell == starts[id] else starts[id]
				u.path = [u.goal]
		await process_frame
		var now := Time.get_ticks_usec()
		if last-start >= 2000000:
			samples.append(now-last)
		last = now
	if samples.is_empty():
		quit(2)
		return
	var elapsed := 0
	for duration in samples:
		elapsed += duration
	samples.sort()
	print("Résolution ",root.size," ; FPS moyens ",snappedf(1000000.0*samples.size()/elapsed,0.1),
		" ; 95e centile (ms) ",samples[int(samples.size()*0.95)]/1000.0)
	game.sound.finish()
