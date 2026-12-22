extends "res://src/simulation/world.gd"

const HALL := Vector2i(18,23)
const NONE := Vector2i(-1,-1)
const FOOT := [Vector2i.ZERO,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.ONE]
var rules: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/economie.json"))
var stock := {"food":160,"wood":180,"stone":80,"gold":40}
var deposits := {}
var sites := {}
var footprint := {}
var jobs := {}
var queued := 0
var remaining := 0
var capacity := 18
var message := ""


func _init(map_seed := 1777) -> void:
	super(map_seed)
	for y in HEIGHT:
		for x in WIDTH:
			var p := Vector2i(x,y)
			match tile(p):
				PINE: deposits[p] = "wood"
				STONE: deposits[p] = "stone"
	for p in [Vector2i(17,26),Vector2i(18,26),Vector2i(27,20),Vector2i(43,27),Vector2i(64,14),Vector2i(75,49),Vector2i(27,58),Vector2i(89,25)]:
		deposits[p] = "food"
	for p in [Vector2i(24,28),Vector2i(25,28),Vector2i(33,18),Vector2i(45,28),Vector2i(61,56),Vector2i(78,9),Vector2i(74,38),Vector2i(22,52)]:
		deposits[p] = "gold"
	add_site(HALL,"hall",0)
	for y in range(22,26):
		spawn(Vector2i(20,y))


func spawn(p: Vector2i) -> void:
	occupied[p] = units.size()
	units.append({"cell":p,"next":p,"goal":p,"progress":0,"path":[],
		"retry":0,"face":1,"squad":-units.size(),"worker":true})


func workers(ids: Array) -> Array:
	return ids.filter(func(i): return units[i].has("worker") and units[i].get("hp",1) > 0)


func free_ground(p: Vector2i) -> bool:
	return super(p) and not footprint.has(p) and not deposits.has(p)


func add_site(p: Vector2i, kind: String, work: int) -> void:
	links.clear()
	sites[p] = {"kind":kind,"left":work}
	for d in FOOT:
		footprint[p+d] = p


func valid(p: Vector2i) -> bool:
	for d in FOOT:
		var cell: Vector2i = p+d
		if not free_ground(cell) or tile(cell) != MEADOW or occupied.has(cell):
			return false
		for u in units:
			if u.goal == cell and u.get("hp",1) > 0:
				return false
	return true


func pay(kind: String) -> bool:
	for k in rules[kind].cost:
		if stock[k] < int(rules[kind].cost[k]):
			message = "Ressources insuffisantes"
			return false
	for k in rules[kind].cost:
		stock[k] -= int(rules[kind].cost[k])
	return true


func build(ids: Array, p: Vector2i, kind: String) -> bool:
	var crew := workers(ids)
	if crew.is_empty():
		message = "Sélectionne un villageois"
		return false
	if not valid(p):
		message = "Emplacement occupé ou interdit"
		return false
	add_site(p,kind,int(rules[kind].ticks))
	# Refuser une construction qui couperait la route d'une unité.
	var possible := false
	for id in crew:
		for d in [Vector2i.LEFT,Vector2i.UP,Vector2i(2,0),Vector2i(0,2),Vector2i(1,2),Vector2i(2,1),Vector2i(-1,1),Vector2i(1,-1)]:
			var slot: Vector2i = p+d
			if free_ground(slot) and (units[id].next == slot or not route(units[id].next,slot,false).is_empty()):
				possible = true
				break
		if possible:
			break
	for u in units:
		if u.next != u.goal and route(u.next,u.goal,false).is_empty():
			possible = false
			break
	if not possible:
		message = "Aucun accès au chantier ou chemin bloqué"
	if not possible or not pay(kind):
		links.clear()
		sites.erase(p)
		for d in FOOT:
			footprint.erase(p+d)
		return false
	for u in units:
		u.path = route(u.next,u.goal,false)
	assign(crew,p)
	message = "Construction en cours"
	return true


func assign(ids: Array, p: Vector2i) -> Array:
	var target: Vector2i = footprint.get(p,p)
	var crew := workers(ids)
	var task: bool = deposits.has(target) or (sites.has(target) and sites[target].left > 0)
	if task and not crew.is_empty():
		var slots := order(crew,target)
		for id in crew:
			jobs[id] = target
			# Au cœur d'un bosquet, travailler sur la lisière accessible.
			if deposits.has(target):
				var place: Vector2i = units[id].goal
				var distance := place.distance_squared_to(target)
				for offset in [Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP,
						Vector2i(1,1),Vector2i(-1,1),Vector2i(-1,-1),Vector2i(1,-1)]:
					var edge: Vector2i = place + offset
					if deposits.get(edge) == deposits[target] and place.distance_squared_to(edge) < distance:
						jobs[id] = edge
						distance = place.distance_squared_to(edge)
		return slots
	return order(ids,p)


func order(ids: Array, target: Vector2i) -> Array:
	for id in ids:
		jobs.erase(id)
	return super(ids,target)


func population() -> int:
	return units.size()


func reserved_population() -> int:
	return population()+queued


func train() -> bool:
	if reserved_population() >= capacity:
		message = "Population maximale • Construis une maison"
		return false
	if not pay("worker"):
		return false
	if queued == 0:
		remaining = int(rules.worker.ticks)
	queued += 1
	message = "Formation lancée"
	return true


func working(id: int) -> bool:
	if not jobs.has(id):
		return false
	var u := units[id]
	var target: Vector2i = jobs[id]
	return u.cell == u.next and u.cell == u.goal and u.cell.distance_squared_to(target) <= 9


func advance() -> void:
	super()
	for id in jobs.keys():
		if not working(id):
			continue
		var p: Vector2i = jobs[id]
		if deposits.has(p):
			if tick % RATE == 0:
				stock[deposits[p]] += int(rules.worker.yield_per_second)
		elif sites[p].left > 0:
			sites[p].left -= 1
			if sites[p].left == 0:
				capacity += int(rules[sites[p].kind].beds)
				for other in jobs.keys():
					if jobs[other] == p:
						jobs.erase(other)
	if tick % RATE == 0:
		for site in sites.values():
			if site.kind == "farm" and site.left == 0:
				stock.food += int(rules.farm.yield_per_second)
	if queued > 0:
		remaining = maxi(0,remaining-1)
		if remaining == 0:
			for ring in range(1,6):
				for y in range(-ring,ring+2):
					for x in range(-ring,ring+2):
						var cell := HALL + Vector2i(x,y)
						if free_ground(cell) and not occupied.has(cell) and not units.any(func(u): return u.goal == cell and u.get("hp",1) > 0):
							spawn(cell)
							queued -= 1
							remaining = int(rules.worker.ticks) if queued else 0
							return


func fingerprint() -> String:
	return var_to_bytes([super(),stock,deposits,sites,jobs,queued,remaining,capacity]).hex_encode().sha256_text()