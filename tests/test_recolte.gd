extends SceneTree

const Village = preload("res://src/simulation/village.gd")


func _initialize() -> void:
	var a := Village.new()
	var b := Village.new()
	for v in [a,b]:
		for pair in [[Vector2i(15,15),Vector2i(15,14),100],[Vector2i(31,23),Vector2i(31,24),350],
				[Vector2i(24,28),Vector2i(25,28),800]]:
			for step in v.RATE:
				v.harvest(13,pair[0])
			if v.reserves[pair[0]] != pair[2]-4 or v.reserves[pair[1]] != pair[2]:
				quit(8)
				return
			v.units[13].load = 0
			v.units[13].cargo = ""
		var bush := Vector2i(13,26)
		var food: int = v.stock.food
		v.assign([12],bush)
		var carried := false
		for i in 6000:
			v.advance()
			var u: Dictionary = v.units[12]
			if u.drop == v.HALL and v.stock.food == food:
				carried = true
			if v.stock.food + u.load + v.reserves.get(bush,0) != food+125 or v.reserves[Vector2i(14,26)] != 125:
				quit(1)
				return
		if not carried or v.stock.food != food+125 or v.deposits.has(bush) or not v.free_ground(bush):
			quit(2)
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
