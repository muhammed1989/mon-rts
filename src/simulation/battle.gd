extends "res://src/simulation/village.gd"

const CORPS := ["guard","bow","rider","engine","champion"]
const TECH := ["steel","mail","sights","tradition"]
const CAMPS := [Vector2i(60,30),Vector2i(78,17),Vector2i(72,55)]
const PURSUIT_RADIUS := 18
var army: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/unites.json"))
var studies: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/technologies.json"))
var known := []
var research := ""
var study_left := 0
var recruits := []
var muster_points := []
var training := 0
var shots := []
var camps := []


var nation: Dictionary


func _init(map_seed := 1777, civilization := {}) -> void:
	super(map_seed)
	nation = civilization.duplicate(true)
	if not nation.is_empty():
		for k in nation.bonus:
			stock[k] += int(nation.bonus[k])
		army.champion = nation.unit
		studies.tradition = nation.tech
		rules.landmark = nation.building
	rules.merge(army)
	rules.merge(studies)
	for i in units.size():
		equip(units[i],"worker" if units[i].has("worker") else "guard",0)
	for n in CAMPS.size():
		var p: Vector2i = CAMPS[n]
		camps.append(units.size())
		create(p,"tower",1)
		units.back().camp = n
		for j in 3+n*2:
			var offset: Vector2i = [Vector2i(-2,1),Vector2i(-2,-1),Vector2i(1,1),
				Vector2i(1,-1),Vector2i(-3,0),Vector2i(0,2),Vector2i(0,-2)][j]
			create(p+offset,"guard" if j < 2 else "bow",1)
			units.back().camp = n
	refresh_links()


func equip(u: Dictionary, kind: String, team: int) -> void:
	var spec: Dictionary = army[kind]
	u.kind = kind
	u.model = spec.get("model",kind)
	u.team = team
	u.hp = int(spec.hp)
	u.stride = int(spec.get("stride",STRIDE))
	u.fixed = kind == "tower"
	u.cool = 0
	u.focus = -1
	u.last_hit = -100
	u.last_fire = -100
	u.aim = Vector2i.ZERO


func spawn(p: Vector2i) -> void:
	super(p)
	equip(units.back(),"worker",0)


func create(p: Vector2i,kind: String,team: int) -> void:
	spawn(p)
	var u: Dictionary = units.back()
	u.erase("worker")
	equip(u,kind,team)


func owned(id: int) -> bool:
	return units[id].team == 0 and units[id].hp > 0


func troops() -> Array:
	return range(units.size()).filter(func(i): return owned(i) and not units[i].has("worker"))


func population() -> int:
	var total := 0
	for i in units.size():
		if owned(i):
			total += 1
	return total


func reserved_population() -> int:
	return population()+queued+recruits.size()


func conquered() -> int:
	var count := 0
	for id in camps:
		if units[id].hp == 0:
			count += 1
	return count


func finished(kind: String) -> Vector2i:
	for p in sites:
		if sites[p].kind == kind and sites[p].left == 0:
			return p
	return NONE


func can_pay(key: String) -> bool:
	for k in rules[key].cost:
		if stock[k] < int(rules[key].cost[k]):
			return false
	return true


func can_advance() -> bool:
	return age < 4 and research == "" and finished("farm") != NONE and (
		finished("barracks") != NONE and can_pay("age"+str(age+1)))


func request(key: String, origin := NONE) -> bool:
	if not key in CORPS and not key in TECH and key != "age"+str(age+1):
		return false
	if not rules.has(key) or age < int(rules[key].age):
		message = "Âge requis non atteint"
		return false
	if key.begins_with("age") and not can_advance():
		message = "Il faut une ferme, une caserne, les ressources et une recherche libre"
		return false
	if key in CORPS:
		if origin == NONE:
			origin = finished("barracks")
		if not sites.has(origin) or sites[origin].kind != "barracks" or sites[origin].left > 0:
			message = "Construis d’abord une caserne avec un villageois"
			return false
		if reserved_population() >= capacity:
			message = "Construis une maison pour accueillir plus de troupes"
			return false
		if not pay(key):
			return false
		if recruits.is_empty():
			training = int(rules[key].ticks)
		recruits.append(key)
		muster_points.append(origin)
		message = "Formation • " + rules[key].name
	else:
		if research != "" or key in known:
			message = "Recherche en cours ou déjà terminée"
			return false
		if not pay(key):
			return false
		research = key
		study_left = int(rules[key].ticks)
		message = "Recherche • " + rules[key].name
	return true


func progress_queues() -> void:
	if research != "":
		study_left -= 1
		if study_left == 0:
			if research.begins_with("age"):
				age += 1
			known.append(research)
			research = ""
	if recruits.is_empty():
		return
	training = maxi(0,training-1)
	if training > 0:
		return
	var cell := exit_cell(muster_points[0])
	if cell != NONE:
		create(cell,recruits.pop_front(),0)
		muster_points.pop_front()
		if not recruits.is_empty():
			training = int(rules[recruits[0]].ticks)


func order(ids: Array,target: Vector2i) -> Array:
	var live := ids.filter(owned)
	for id in live:
		units[id].focus = -1
	return super(live,target)


func assault(ids: Array,enemy: int) -> Array:
	if enemy < 0 or units[enemy].team != 1 or units[enemy].hp <= 0:
		return []
	var group := ids.filter(func(i): return owned(i) and not units[i].has("worker"))
	var slots := order(group,units[enemy].cell)
	for i in group:
		units[i].focus = enemy
	return slots


func tradition(model: String, stat: String) -> int:
	if "tradition" not in known or studies.tradition.get("target",model) != model:
		return 0
	return int(studies.tradition.get(stat,0))


func attack(kind: String) -> int:
	var spec: Dictionary = army[kind]
	var extra := int(studies.steel.damage) if "steel" in known else 0
	return int(spec.damage)+extra+tradition(spec.get("model",kind),"damage")


func reach(u: Dictionary) -> int:
	var r := int(army[u.kind].reach)
	if u.team == 0 and r > 1:
		r += tradition(u.model,"reach")
		if "sights" in known:
			r += int(studies.sights.reach)
	return r


func damage(u: Dictionary,v: Dictionary) -> int:
	var spec: Dictionary = army[u.kind]
	var power := attack(u.kind) if u.team == 0 else int(spec.damage)
	if v.fixed:
		power *= int(spec.get("vs_tower",1))
	if v.team == 0:
		power -= tradition(v.model,"armor")
		if "mail" in known:
			power -= int(studies.mail.armor)
	return maxi(1,power)


func remove_unit(id: int) -> void:
	var u := units[id]
	occupied.erase(u.cell)
	occupied.erase(u.next)
	jobs.erase(id)
	build_queues.erase(id)
	u.fallen_at = tick
	u.hp = 0
	u.next = u.cell
	u.goal = u.cell
	u.progress = 0
	u.path = []


# Approche locale sans traverser les alliés ni réserver une case ennemie.
func approach(u: Dictionary,p: Vector2i,r2: int, budget := 192) -> void:
	var queue := [u.cell]
	var parent := {u.cell:u.cell}
	var head := 0
	while head < queue.size() and head < budget:
		var here: Vector2i = queue[head]
		head += 1
		if here.distance_squared_to(p) <= r2:
			u.goal = here
			u.path = []
			while here != u.cell:
				u.path.append(here)
				here = parent[here]
			u.retry = 0
			return
		for d in DIRS:
			var q: Vector2i = here+d
			if not parent.has(q) and free_ground(q) and not occupied.has(q):
				parent[q] = here
				queue.append(q)


func alert_camp(victim: Dictionary, attacker: int) -> void:
	if not victim.has("camp"):
		return
	for defender in units:
		if defender.get("camp",-1) != victim.camp or defender.fixed or defender.hp <= 0:
			continue
		if defender.focus < 0 or units[defender.focus].hp <= 0:
			defender.focus = attacker


func fight(id: int,opponents: Array,hits: Dictionary) -> void:
	var u := units[id]
	if u.has("worker") or u.cell != u.next:
		return
	var r := reach(u)
	var limit := maxi(2,r*r)
	var best := -1
	var distance := maxi(100,limit+1)
	if u.focus >= 0 and units[u.focus].hp <= 0:
		u.focus = -1
	if u.has("camp") and u.focus >= 0:
		var target: Vector2i = units[u.focus].cell
		if target.distance_squared_to(CAMPS[u.camp]) > PURSUIT_RADIUS*PURSUIT_RADIUS:
			u.focus = -1
			u.goal = u.cell
			u.path.clear()
	for j in opponents:
		var d: int = u.cell.distance_squared_to(units[j].cell)
		if d < distance:
			distance = d
			best = j
		if j == u.focus and d <= limit:
			distance = d
			best = j
			break
	# Une escorte à portée peut intercepter les défenseurs en route vers le canon.
	if u.has("camp") and u.focus >= 0 and distance > limit:
		if u.goal == u.cell and (tick+id)%8 == 0:
			approach(u,units[u.focus].cell,limit,WIDTH*HEIGHT)
		return
	if best == -1:
		return
	if distance > limit:
		if not u.fixed and u.goal == u.cell and distance <= 49 and (tick+id)%8 == 0:
			approach(u,units[best].cell,limit)
		return
	# Un ordre de repli explicite reste prioritaire.
	if u.goal != u.cell and u.focus == -1:
		return
	u.goal = u.cell
	u.path.clear()
	var victim := units[best]
	u.aim = victim.cell-u.cell
	if tick < u.cool:
		return
	u.cool = tick+int(army[u.kind].delay)
	u.last_fire = tick
	hits[best] = hits.get(best,0)+damage(u,victim)
	if u.team == 0 and r > 1:
		alert_camp(victim,id)
	if r > 1:
		shots.append([tick,u.cell,victim.cell,u.kind,u.team])


func advance() -> void:
	super()
	progress_queues()
	while not shots.is_empty() and tick-shots[0][0] > 6:
		shots.pop_front()
	var sides := [[],[]]
	for i in units.size():
		if units[i].hp > 0:
			sides[units[i].team].append(i)
	var hits := {}
	for team in 2:
		for i in sides[team]:
			fight(i,sides[1-team],hits)
	for i in hits:
		var u := units[i]
		u.hp -= hits[i]
		u.last_hit = tick
		if u.hp <= 0:
			remove_unit(i)


func fingerprint() -> String:
	return var_to_bytes([super(),nation,age,known,research,study_left,recruits,muster_points,training,shots]).hex_encode().sha256_text()
