extends "res://src/simulation/world.gd"

const HALL := Vector2i(18,23)
const NONE := Vector2i(-1,-1)
const FOOT := [Vector2i.ZERO,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.ONE]
var rules: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/economie.json"))
var stock := {"food":160,"wood":180,"stone":80,"gold":40}
var deposits := {}
var reserves := {}
var sites := {}
var footprint := {}
var jobs := {}
var queued := 0
var remaining := 0
var age := 1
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
	for p in [Vector2i(13,26),Vector2i(14,26),Vector2i(27,20),Vector2i(43,27),Vector2i(64,14),Vector2i(75,49),Vector2i(27,58),Vector2i(89,25)]:
		deposits[p] = "food"
	for p in [Vector2i(24,28),Vector2i(25,28),Vector2i(33,18),Vector2i(45,28),Vector2i(61,56),Vector2i(78,9),Vector2i(74,38),Vector2i(22,52)]:
		deposits[p] = "gold"
	# Filons compacts supplémentaires dans les clairières.
	for origin in [Vector2i(23,28),Vector2i(30,18),Vector2i(9,24),Vector2i(27,41),
			Vector2i(58,25),Vector2i(70,13),Vector2i(81,48),Vector2i(14,63),
			Vector2i(54,58),Vector2i(88,31),Vector2i(81,65)]:
		for x in 3:
			for y in 2:
				var p: Vector2i = origin+Vector2i(x,y)
				if free_ground(p):
					deposits[p] = "gold"
	for p in deposits:
		reserves[p] = int(rules.reserves[deposits[p]])
	add_site(HALL,"hall",0)
	for y in range(22,26):
		spawn(Vector2i(20,y))


func spawn(p: Vector2i) -> void:
	occupied[p] = units.size()
	units.append({"cell":p,"next":p,"goal":p,"progress":0,"path":[],
		"retry":0,"face":1,"squad":-units.size(),"worker":true,"load":0,"cargo":"","drop":NONE,"work_ticks":0})


func workers(ids: Array) -> Array:
	return ids.filter(func(i): return units[i].has("worker") and units[i].get("hp",1) > 0)


func free_ground(p: Vector2i) -> bool:
	if footprint.has(p):
		var site: Dictionary = sites[footprint[p]]
		return site.kind == "farm" and site.left == 0
	return super(p) and not deposits.has(p)


func add_site(p: Vector2i, kind: String, work: int) -> void:
	links.clear()
	sites[p] = {"kind":kind,"left":work}
	for d in FOOT:
		footprint[p+d] = p


func valid(p: Vector2i) -> bool:
	for d in FOOT:
		var cell: Vector2i = p+d
		if footprint.has(cell) or not free_ground(cell) or tile(cell) != MEADOW or occupied.has(cell):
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
	if not rules.has(kind) or not rules[kind].has("beds") or age < int(rules[kind].get("age",1)):
		message = "Bâtiment indisponible à cet âge"
		return false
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


func source(p: Vector2i) -> String:
	if sites.has(p) and sites[p].kind == "farm" and sites[p].left == 0:
		return "food"
	return deposits.get(p,"")


func assign(ids: Array, p: Vector2i) -> Array:
	var target: Vector2i = footprint.get(p,p)
	var crew := workers(ids)
	var construction: bool = sites.has(target) and sites[target].left > 0
	if not crew.is_empty() and (construction or source(target) != ""):
		var slots := order(crew,target)
		for id in crew:
			var u := units[id]
			jobs[id] = target
			if deposits.has(target) and u.goal.distance_squared_to(target) > 2:
				# Depuis le centre d'un bosquet, exploiter la lisière la plus proche.
				for y in range(-1,2):
					for x in range(-1,2):
						var edge: Vector2i = u.goal+Vector2i(x,y)
						if deposits.get(edge) == deposits[target] and u.goal.distance_squared_to(edge) < u.goal.distance_squared_to(jobs[id]):
							jobs[id] = edge
			if u.load > 0 and not construction:
				send_load(id)
		return slots
	if sites.has(target) and sites[target].left == 0 and (target == HALL or rules[sites[target].kind].has("accepts")):
		for id in crew:
			var u := units[id]
			if u.load > 0 and (target == HALL or u.cargo in rules[sites[target].kind].accepts):
				jobs[id] = NONE
				send_load(id,target)
		return []
	return order(ids,p)


func order(ids: Array, target: Vector2i) -> Array:
	for id in ids:
		jobs.erase(id)
		if units[id].has("worker"):
			units[id].drop = NONE
			units[id].work_ticks = 0
	return super(ids,target)


func send_load(id: int, forced := NONE) -> void:
	var u := units[id]
	var depot := HALL
	if not u.cargo.is_empty():
		for p in sites:
			if u.cargo in rules[sites[p].kind].get("accepts",[]) and sites[p].left == 0 and u.cell.distance_squared_to(p) < u.cell.distance_squared_to(depot):
				for offset in [Vector2i.LEFT,Vector2i.UP,Vector2i(2,0),Vector2i(0,2),Vector2i(1,2),Vector2i(2,1),Vector2i(-1,1),Vector2i(1,-1)]:
					if u.next == p+offset or not route(u.next,p+offset,false).is_empty():
						depot = p
						break
	if forced != NONE:
		depot = forced
	u.drop = depot
	super.order([id],depot)


func at_site(p: Vector2i, cell: Vector2i) -> bool:
	return cell.x >= p.x-1 and cell.x <= p.x+2 and cell.y >= p.y-1 and cell.y <= p.y+2


func deposit_load(id: int) -> void:
	var u := units[id]
	if u.cell != u.next:
		return
	if not at_site(u.drop,u.cell):
		if u.cell == u.goal and tick%RATE == id%RATE:
			super.order([id],u.drop)
		return
	stock[u.cargo] += u.load
	u.load = 0
	u.cargo = ""
	u.drop = NONE
	var origin: Vector2i = jobs[id]
	if source(origin) != "":
		super.order([id],origin)
	else:
		jobs.erase(id)


func harvest(id: int,p: Vector2i) -> void:
	var u := units[id]
	var kind := source(p)
	if kind == "":
		if u.load > 0:
			send_load(id)
		else:
			jobs.erase(id)
		return
	u.work_ticks += 1
	if u.work_ticks < RATE:
		return
	u.work_ticks = 0
	var rate := int(rules.farm.yield_per_second if sites.has(p) else rules.worker.yield_per_second)
	if kind == "food" and reserves.has(p):
		rate = int(rules.worker.berry_rate)
	var amount := mini(rate,int(rules.worker.capacity)-int(u.load))
	if reserves.has(p):
		amount = mini(amount,reserves[p])
		reserves[p] -= amount
		if reserves[p] == 0:
			reserves.erase(p)
			deposits.erase(p)
			terrain[p.y*WIDTH+p.x] = MEADOW
			links.clear()
	u.load += amount
	u.cargo = kind
	if u.load >= int(rules.worker.capacity) or source(p) == "":
		send_load(id)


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
	var p: Vector2i = jobs[id]
	if u.cell != u.next or u.drop != NONE or u.cell != u.goal:
		return false
	return at_site(p,u.cell) if sites.has(p) else u.cell.distance_squared_to(p) <= 9


func advance() -> void:
	super()
	for id in jobs.keys():
		if not jobs.has(id):
			continue
		var u := units[id]
		var p: Vector2i = jobs[id]
		if u.drop != NONE:
			deposit_load(id)
		elif not working(id):
			if u.cell == u.next and u.cell == u.goal and tick%RATE == id%RATE:
				super.order([id],p)
		elif sites.has(p) and sites[p].left > 0:
			sites[p].left -= 1
			if sites[p].left == 0:
				capacity += int(rules[sites[p].kind].beds)
				if sites[p].kind == "farm":
					links.clear()
				for other in jobs.keys():
					if jobs[other] == p:
						if sites[p].kind != "farm":
							jobs.erase(other)
						elif units[other].load > 0:
							send_load(other)
						else:
							super.order([other],p)
		else:
			harvest(id,p)
	if queued > 0:
		remaining = maxi(0,remaining-1)
		if remaining == 0:
			var cell := exit_cell(HALL)
			if cell != NONE:
				spawn(cell)
				queued -= 1
				remaining = int(rules.worker.ticks) if queued else 0


# Départ devant la porte, puis sur les côtés si le parvis est encombré.
func exit_cell(origin: Vector2i) -> Vector2i:
	var queue := [origin+Vector2i(1,2),origin+Vector2i(0,2)]
	var reserved := {}
	for u in units:
		if u.get("hp",1) > 0:
			reserved[u.goal] = true
	for depth in range(3,6):
		for x in [1,0,2,-1,3,-2]:
			queue.append(origin+Vector2i(x,depth))
	for side in [-1,2]:
		for y in [2,1,0]:
			queue.append(origin+Vector2i(side,y))
	for cell in queue:
		if not free_ground(cell) or occupied.has(cell) or reserved.has(cell) or footprint.has(cell):
			continue
		var front: Vector2i = cell+Vector2i.DOWN
		if footprint.has(front) or (inside(front) and tile(front) == PINE):
			continue
		for door in [Vector2i(1,2),Vector2i(0,2),Vector2i(-1,1),Vector2i(2,1),Vector2i.UP]:
			var p: Vector2i = origin+door
			if free_ground(p) and (p == cell or not route(p,cell,false).is_empty()):
				return cell
	return NONE


func fingerprint() -> String:
	return var_to_bytes([super(),age,stock,deposits,reserves,sites,jobs,queued,remaining,capacity]).hex_encode().sha256_text()