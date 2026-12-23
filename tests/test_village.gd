extends SceneTree

const Village = preload("res://src/simulation/village.gd")


func check_queue(v: Village) -> bool:
	v.stock.wood = 300
	for i in 5:
		var p := Vector2i(14+2*i,20)
		if not v.build([12],p,"house"):
			print(p,v.message)
			return false
		if i == 0:
			for step in 80:
				v.advance()
		if v.jobs[12] != Vector2i(14,20) or v.build_queues[12].size() != i+1:
			return false
	if v.stock.wood != 0 or v.build([12],Vector2i(24,20),"house"):
		return false
	for step in 1200:
		v.advance()
	if v.capacity != 43 or not v.build_queues.is_empty() or v.jobs.has(12):
		print(v.capacity,v.jobs,v.build_queues)
		return false
	# Un second ouvrier achève le chantier suivant avant le premier.
	v.stock.wood = 120
	var first := Vector2i(14,23)
	var second := Vector2i(16,23)
	if not v.build([12],first,"house") or not v.build([12,13,14],second,"house"):
		return false
	v.assign([12],second)
	if v.build_queues[12].size() != 2:
		return false
	for step in 500:
		v.advance()
	if v.capacity != 53 or not v.jobs.is_empty() or not v.build_queues.is_empty():
		return false
	# Un ordre de déplacement explicite libère le constructeur.
	v.stock.wood = 120
	if not v.build([12],Vector2i(24,20),"house") or not v.build([12],Vector2i(26,17),"house"):
		return false
	v.order([12],Vector2i(17,26))
	return not v.jobs.has(12) and not v.build_queues.has(12)


func _initialize() -> void:
	var left := Village.new()
	var right := Village.new()
	if not check_queue(left) or not check_queue(right) or left.fingerprint() != right.fingerprint():
		quit(7)
		return
	print("Cinq maisons contiguës et chantiers partagés validés")
	var a := Village.new()
	var b := Village.new()
	for v in [a,b]:
		for i in 4:
			v.assign([12+i],[Vector2i(13,26),Vector2i(15,15),Vector2i(31,23),Vector2i(24,28)][i])
		for step in 760:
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
		for t in 800:
			v.advance()
		if v.units.size() != 17 or v.stock.food <= food:
			quit(5)
			return
	if a.fingerprint() != b.fingerprint():
		quit(6)
		return
	print("Récoltes, coûts, bâtiments, formation et déterminisme validés")
	quit(0)
