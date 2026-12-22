extends SceneTree

const Village = preload("res://src/simulation/village.gd")


func _initialize() -> void:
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
			if v.build([12],pos,item[0]):
				quit(3)
				return
			v.age += 1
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
		for task in [[Vector2i(15,15),Vector2i(16,18)],[Vector2i(31,23),Vector2i(26,17)]]:
			v.assign([12],task[0])
			var reached := false
			for i in 600:
				v.advance()
				if v.units[12].drop == task[1]:
					reached = true
			if not reached:
				quit(7)
				return
	if a.fingerprint() != b.fingerprint():
		quit(8)
		return
	print("Sorties, déblocages, dépôts et manoir validés")
	quit(0)
