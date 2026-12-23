extends SceneTree

const Village = preload("res://src/simulation/village.gd")


func logging_run() -> String:
	var v := Village.new()
	var start: int = v.stock.wood
	var trees := [Vector2i(17,24),Vector2i(16,24),Vector2i(15,24)]
	for tree in trees:
		v.deposits[tree] = "wood"
		v.reserves[tree] = 100
	v.links.clear()
	v.assign([12,13],trees[0])
	for tick in 11000:
		v.advance()
		var total: int = v.stock.wood-start+v.units[12].load+v.units[13].load
		for tree in trees:
			total += v.reserves.get(tree,0)
		if total != 300:
			push_error("Écart de bois au pas "+str(tick))
			return ""
	if v.stock.wood != start+300 or not v.jobs.is_empty():
		push_error("Coupe interrompue ou sortie du bosquet "+str(v.jobs))
		return ""
	return v.fingerprint()


func gathering_run(kind: String, first: Vector2i) -> String:
	var v := Village.new()
	var start: int = v.stock[kind]
	var nearby := []
	for cell in v.deposits:
		if v.deposits[cell] == kind and first.distance_squared_to(cell) <= 9:
			nearby.append(cell)
			v.reserves[cell] = 7
	var other := first+Vector2i.UP*2
	if not v.deposits.has(other):
		v.deposits[other] = "stone" if kind == "gold" else "gold"
		v.reserves[other] = 80
	var untouched: Dictionary = v.reserves.duplicate()
	for cell in nearby:
		untouched.erase(cell)
	if nearby.size() < 2:
		return ""
	v.assign([12,13],first)
	for step in 6000:
		v.advance()
		if v.jobs.is_empty():
			break
	if not v.jobs.is_empty() or v.reserves != untouched or v.stock[kind] != start+7*nearby.size():
		push_error("Récolte incomplète "+kind+" "+str(v.jobs)+" "+str(v.stock[kind]-start))
		return ""
	return v.fingerprint()


func _initialize() -> void:
	var starts := {"food":Vector2i(13,26),"gold":Vector2i(24,28),"stone":Vector2i(31,23)}
	for kind in starts:
		var fingerprint := gathering_run(kind,starts[kind])
		if fingerprint.is_empty() or fingerprint != gathering_run(kind,starts[kind]):
			quit(12)
			return
	print("Buissons, or et pierre épuisés par groupes sans changement de ressource")
	var result := logging_run()
	if result.is_empty() or logging_run() != result:
		quit(9)
		return
	print("Deux bûcherons, trois arbres, 300 bois livrés sans nouvel ordre")
	var forest := Village.new()
	forest.assign([12],Vector2i(15,15))
	var first: Vector2i = forest.jobs[12]
	for step in 5000:
		forest.advance()
	if forest.reserves.has(first) or forest.stock.wood <= 280 or not forest.jobs.has(12):
		quit(10)
		return
	forest.order([12],Vector2i(17,26))
	if forest.jobs.has(12):
		quit(11)
		return
	var a := Village.new()
	var b := Village.new()
	for v in [a,b]:
		for pair in [[Vector2i(15,15),Vector2i(15,14),100],[Vector2i(31,23),Vector2i(31,24),350],
				[Vector2i(24,28),Vector2i(25,28),800]]:
			for step in v.RATE*5:
				v.harvest(13,pair[0])
			if v.reserves[pair[0]] != pair[2]-3 or v.reserves[pair[1]] != pair[2]:
				quit(8)
				return
			v.units[13].work_ticks = 0
			v.units[13].load = 0
			v.units[13].cargo = ""
		var bush := Vector2i(13,26)
		var food: int = v.stock.food
		v.assign([12],bush)
		var carried := false
		for i in 8000:
			v.advance()
			var u: Dictionary = v.units[12]
			if u.drop == v.HALL and v.stock.food == food:
				carried = true
			if v.stock.food + u.load + v.reserves.get(bush,0) != food+125 or v.reserves[Vector2i(14,26)] != 125:
				quit(1)
				return
			if v.stock.food == food+125:
				break
		if not carried or v.stock.food != food+125 or v.deposits.has(bush) or not v.free_ground(bush):
			quit(2)
			return
		if v.jobs.get(12) != Vector2i(12,26):
			quit(13)
			return
		var mill := Vector2i(25,17)
		var farm := Vector2i(28,17)
		if not v.build([12],mill,"mill"):
			quit(3)
			return
		for i in 400:
			v.advance()
		if v.sites[mill].left > 0 or not v.build([13],farm,"farm"):
			quit(4)
			return
		var delivered := false
		var worked := false
		for i in 650:
			v.advance()
			var farmer: Dictionary = v.units[13]
			if farmer.drop == mill:
				delivered = true
			if v.working(13) and v.footprint.get(farmer.cell) == farm:
				worked = true
		if not delivered or not worked or v.stock.food <= food+125 or v.valid(farm):
			quit(5)
			return
		v.order([13],Vector2i(26,21))
		food = v.stock.food
		for i in 300:
			v.advance()
		if v.stock.food != food:
			quit(6)
			return
	if a.fingerprint() != b.fingerprint():
		quit(7)
		return
	print("Réserve finie, transport, moulin, culture et arrêt de production validés")
	quit(0)
