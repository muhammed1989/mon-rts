extends SceneTree

const Village = preload("res://src/simulation/village.gd")


func check_detour() -> bool:
	var v := Village.new()
	var near := Vector2i(23,10)
	var far := Vector2i(20,4)
	v.add_site(near,"quarry",0)
	v.add_site(far,"quarry",0)
	# Terrain de test isolé. Le dépôt de droite est derrière une falaise.
	v.deposits.clear()
	v.terrain.fill(v.MEADOW)
	v.spawn(Vector2i(20,10))
	var id := v.units.size()-1
	var u: Dictionary = v.units[id]
	u.cargo = "gold"
	u.load = 10
	v.send_load(id)
	if u.drop != near:
		return false
	for y in range(1,21):
		v.terrain[y*v.WIDTH+21] = v.STONE
	v.links.clear()
	v.send_load(id)
	if u.drop != far:
		return false
	v.sites[far].left = 10
	v.send_load(id)
	return u.drop == v.HALL


func _initialize() -> void:
	if not check_detour():
		quit(9)
		return
	var a := Village.new()
	var b := Village.new()
	for v in [a,b]:
		if not v.train() or not v.train():
			quit(1)
			return
		for i in 200:
			v.advance()
		if v.units.size() != 18 or v.units[16].cell != v.HALL+Vector2i(1,2) or v.units[17].cell != v.HALL+Vector2i(0,2):
			quit(2)
			return
		v.stock.wood = 500
		v.stock.stone = 500
		for item in [["sawmill",Vector2i(16,18)],["quarry",Vector2i(26,17)],["manor",Vector2i(16,28)]]:
			var pos: Vector2i = item[1]
			if item[0] == "manor":
				if v.build([12],pos,item[0]):
					quit(3)
					return
				v.age = 4
			if not v.build([12],pos,item[0]):
				print(item, v.message)
				quit(4)
				return
			for i in 600:
				v.advance()
			if v.sites[pos].left != 0:
				quit(5)
				return
		if v.capacity != 30:
			quit(6)
			return
		for task in [[Vector2i(15,15),Vector2i(16,18)],[Vector2i(31,23),Vector2i(26,17)],[Vector2i(30,18),Vector2i(26,17)]]:
			var kind: String = v.source(task[0])
			var initial: int = v.stock[kind]
			v.assign([12],task[0])
			var source_cell: Vector2i = v.jobs[12]
			var reached := false
			for i in 800:
				v.advance()
				if v.units[12].drop == task[1]:
					reached = true
				if reached and v.stock[kind] > initial:
					break
			if not reached or v.stock[kind] <= initial or v.jobs[12] != source_cell:
				print(task, v.jobs, v.units[12].drop)
				quit(7)
				return
	if a.fingerprint() != b.fingerprint():
		quit(8)
		return
	print("Sorties, déblocages, dépôts et manoir validés")
	quit(0)
