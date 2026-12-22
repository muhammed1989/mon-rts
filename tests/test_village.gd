extends SceneTree

const Village = preload("res://src/simulation/village.gd")


func _initialize() -> void:
	var a := Village.new()
	var b := Village.new()
	for v in [a,b]:
		for i in 4:
			v.assign([12+i],[Vector2i(13,26),Vector2i(15,15),Vector2i(31,23),Vector2i(24,28)][i])
		for step in 340:
			v.advance()
		print(v.stock)
		if v.stock.food <= 160 or v.stock.wood <= 180 or v.stock.stone <= 80 or v.stock.gold <= 40:
			quit(1)
			return
		var ids := [12,13,14,15]
		var wood: int = v.stock.wood
		if v.build(ids,v.HALL,"house") or v.stock.wood != wood or not v.build(ids,Vector2i(14,22),"house"):
			print(v.message)
			quit(2)
			return
		for t in 220:
			v.advance()
		if v.capacity != 23 or v.stock.wood != wood-60 or not v.train():
			quit(3)
			return
		if not v.build(ids,Vector2i(26,17),"farm"):
			quit(4)
			return
		var food: int = v.stock.food
		for t in 500:
			v.advance()
		if v.units.size() != 17 or v.stock.food <= food:
			quit(5)
			return
	if a.fingerprint() != b.fingerprint():
		quit(6)
		return
	print("Récoltes, coûts, bâtiments, formation et déterminisme validés")
	quit(0)