extends RefCounted

const WIDTH := 96
const HEIGHT := 72
const SIDE := 1024
const RATE := 20
const STRIDE := 256
const DIRS := [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]
enum { MEADOW, WATER, PINE, STONE, BRIDGE }

var links: Array[PackedInt32Array] = []
var terrain := PackedByteArray()
var units: Array[Dictionary] = []
var occupied := {}
var order_id := 0
var tick := 0
var seed_state: int


func roll(limit: int) -> int:
	seed_state = (seed_state * 48271) % 2147483647
	return seed_state % limit


func _init(map_seed := 1777) -> void:
	seed_state = map_seed
	terrain.resize(WIDTH * HEIGHT)
	for y in HEIGHT:
		var bank := 35 + absi((y - int(y in [10, 22, 33, 43, 55, 66])) % 16 - 8) / 3
		for x in WIDTH:
			var p := Vector2i(x, y)
			var kind := MEADOW
			if x >= bank and x < bank + 3:
				kind = BRIDGE if y in [9, 10, 21, 22, 32, 33, 42, 43, 54, 55, 65, 66] else WATER
			elif x >= 64 or (y >= 48 and (x < 34 or x > 40)):
				# Ne pas consommer la suite aléatoire du village historique.
				for grove in [Vector2i(12,56),Vector2i(25,63),Vector2i(49,56),
						Vector2i(58,66),Vector2i(68,10),Vector2i(86,7),Vector2i(72,29),
						Vector2i(84,39),Vector2i(68,46),Vector2i(87,61),Vector2i(71,66)]:
					if p.distance_squared_to(grove) < 10 + (x*37 + y*13) % 18:
						kind = PINE
				if x%19 in [9,10] and y%17 in [6,7]:
					kind = STONE
			elif x < 34 or x > 40:
				for center in [Vector2i(15, 13), Vector2i(30, 30), Vector2i(13, 35),
						Vector2i(44, 18), Vector2i(49, 35), Vector2i(8, 8),
						Vector2i(29, 6), Vector2i(54, 9), Vector2i(21, 41)]:
					if p.distance_squared_to(center) < 6 + roll(10):
						kind = PINE
				if p.distance_squared_to(Vector2i(31, 23)) < 4 or (
						x % 17 == 6 and y % 15 == 4):
					kind = STONE
			terrain[y * WIDTH + x] = kind
	for i in 12:
		var cell := Vector2i(22 + 2 * (i % 4), 22 + 2 * (i / 4))
		occupied[cell] = i
		units.append({"cell":cell, "next":cell, "goal":cell, "progress":0,
			"path":[], "retry":0, "face":1, "squad":0})


func inside(p: Vector2i) -> bool:
	return p.x >= 0 and p.x < WIDTH and p.y >= 0 and p.y < HEIGHT


func tile(p: Vector2i) -> int:
	return terrain[p.y * WIDTH + p.x]


func free_ground(p: Vector2i) -> bool:
	return inside(p) and tile(p) in [MEADOW, BRIDGE]


func position_of(u: Dictionary) -> Vector2i:
	var a: Vector2i = u.cell
	var b: Vector2i = u.next
	return a * SIDE + Vector2i(512, 512) + (b - a) * int(u.progress)


# Cache dérivé, invalidé quand un chantier change la grille.
func refresh_links() -> void:
	links.resize(WIDTH*HEIGHT)
	for y in HEIGHT:
		for x in WIDTH:
			var p := Vector2i(x,y)
			var neighbors := PackedInt32Array()
			for d in DIRS:
				var n: Vector2i = p+d
				if free_ground(n):
					neighbors.append(n.y*WIDTH+n.x)
			links[y*WIDTH+x] = neighbors


# A* entier. Avec quatre directions et la distance de Manhattan, le coût
# estimé reste identique ou augmente de deux à chaque pas.
func route(start: Vector2i, end: Vector2i, avoid: bool) -> Array:
	if start == end or not free_ground(end):
		return []
	if links.is_empty():
		refresh_links()
	var distance := PackedInt32Array()
	distance.resize(WIDTH*HEIGHT)
	distance.fill(2147483647)
	var parent := PackedInt32Array()
	parent.resize(WIDTH*HEIGHT)
	var origin := start.y*WIDTH+start.x
	var target := end.y*WIDTH+end.x
	var current: Array[int] = [origin]
	var later: Array[int] = []
	distance[origin] = 0
	var cost := absi(start.x-end.x)+absi(start.y-end.y)
	while not current.is_empty():
		var p: int = current.pop_back()
		if p == target:
			var path := []
			while p != origin:
				path.append(Vector2i(p%WIDTH,p/WIDTH))
				p = parent[p]
			return path
		var step := distance[p]+1
		for n in links[p]:
			if distance[n] <= step:
				continue
			var x: int = n%WIDTH
			var y: int = n/WIDTH
			if avoid and occupied.has(Vector2i(x,y)):
				continue
			distance[n] = step
			parent[n] = p
			if step+absi(x-end.x)+absi(y-end.y) <= cost:
				current.append(n)
			else:
				later.append(n)
		if current.is_empty():
			current = later
			later = []
			cost += 2
	return []


func order(ids: Array, target: Vector2i) -> Array:
	order_id += 1
	var pending := ids.duplicate()
	pending.sort()
	var taken := {}
	for i in units.size():
		if not pending.has(i) and units[i].get("hp",1) > 0:
			taken[units[i].goal] = true
	var slots := []
	if not inside(target):
		return slots
	# Chercher les places proches, y compris si le clic tombe dans l'eau.
	var queue := [target]
	var seen := {target:true}
	var head := 0
	while head < queue.size() and not pending.is_empty():
		var p: Vector2i = queue[head]
		head += 1
		if free_ground(p) and not taken.has(p):
			var best := -1
			var distance := 999999
			for i in pending:
				var origin: Vector2i = units[i].next
				var score := origin.distance_squared_to(p)
				if score < distance:
					distance = score
					best = i
			var u := units[best]
			u.squad = order_id
			u.goal = p
			u.path = route(u.next, p, false)
			u.retry = 0
			slots.append(p)
			pending.erase(best)
		for d in DIRS:
			var n: Vector2i = p + d
			if inside(n) and not seen.has(n):
				seen[n] = true
				queue.append(n)
	return slots



# Remonter depuis la première case libre et décaler toute la file.
# Chaque allié attend la libération de la case suivante avant de partir.
func clear_lane(first: Vector2i, destination: Vector2i, team: int) -> void:
	var reserved := {destination:true}
	for u in units:
		reserved[u.goal] = true
	var queue := [first]
	var parent := {first:first}
	var head := 0
	while head < queue.size():
		var p: Vector2i = queue[head]
		head += 1
		if not occupied.has(p):
			if reserved.has(p):
				continue
			var delay := 0
			while p != first:
				var previous: Vector2i = parent[p]
				var ally := units[occupied[previous]]
				ally.goal = p
				ally.path = [p]
				ally.retry = tick + 1 + delay
				delay += SIDE / STRIDE
				p = previous
			return
		var blocker := units[occupied[p]]
		if blocker.get("team",0) != team or blocker.get("fixed",false):
			continue
		if blocker.cell != blocker.next or blocker.cell != blocker.goal:
			continue
		for d in DIRS:
			var n: Vector2i = p+d
			if free_ground(n) and not parent.has(n):
				parent[n] = p
				queue.append(n)


func unblock(u: Dictionary) -> void:
	# En file, attendre la libération de la case au lieu de changer de pont.
	if not u.path.is_empty() and occupied.has(u.path.back()):
		var other := units[occupied[u.path.back()]]
		if other.cell != other.next:
			u.retry = tick + 2
			return
		# Une place au cœur du groupe est encerclée. Le voisin avance
		# vers cette place et laisse la sienne au marcheur.
		if other.squad == u.squad and (other.cell == other.goal or (
				not other.path.is_empty() and other.path.back() == u.cell)):
			var dest: Vector2i = u.goal
			u.goal = other.goal
			other.goal = dest
			other.path = route(other.cell, dest, false)
			other.retry = 0
			u.path = route(u.cell, u.goal, false)
			u.retry = tick + 2
			return
	var detour := route(u.cell, u.goal, true) if not occupied.has(u.goal) else []
	# Ouvrir un passage si un marcheur est enfermé dans un groupe au repos.
	if detour.is_empty() and not u.path.is_empty() and occupied.has(u.path.back()):
		clear_lane(u.path.back(),u.goal,u.get("team",0))
	var long_way: bool = not u.path.is_empty() and detour.size() > u.path.size()+8
	var wait_for_group: bool = long_way and occupied.has(u.path.back()) and (
		units[occupied[u.path.back()]].squad == u.squad)
	if detour.is_empty() or wait_for_group:
		u.retry = tick + 5
	else:
		u.path = detour


func advance() -> void:
	tick += 1
	for i in units.size():
		var u := units[i]
		if u.cell == u.next:
			if u.goal == u.cell or u.retry > tick:
				continue
			if u.path.is_empty() or occupied.has(u.path.back()):
				unblock(u)
				if u.retry > tick or u.path.is_empty():
					continue
			u.next = u.path.pop_back()
			occupied[u.next] = i
			if u.next.x != u.cell.x:
				u.face = signi(u.next.x - u.cell.x)
		u.progress += int(u.get("stride",STRIDE))
		if u.progress >= SIDE:
			occupied.erase(u.cell)
			u.cell = u.next
			u.progress = 0


func fingerprint() -> String:
	return var_to_bytes([tick, order_id, seed_state, terrain, units, occupied]).hex_encode().sha256_text()