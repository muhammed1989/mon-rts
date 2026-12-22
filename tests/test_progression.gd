extends SceneTree

const Battle = preload("res://src/simulation/battle.gd")


func _initialize() -> void:
	var v := Battle.new()
	if v.request("bow") or v.stock.gold != 40 or v.age != 1:
		quit(1)
		return
	if v.request("age2") or v.request("guard"):
		quit(8)
		return
	v.add_site(Vector2i(26,17),"farm",0)
	v.add_site(Vector2i(24,19),"barracks",1)
	if v.request("age2") or v.request("guard"):
		quit(9)
		return
	v.sites[Vector2i(24,19)].left = 0
	v.stock.wood = 39
	if v.request("age2") or v.stock.food != 160:
		quit(10)
		return
	v.stock.wood = 180
	if not v.request("age2") or v.request("steel") or v.stock.food != 70:
		quit(2)
		return
	for t in 120:
		v.advance()
	if v.age != 2 or not v.request("bow") or not v.request("guard") or v.train():
		quit(3)
		return
	v.capacity = 32
	for k in v.stock:
		v.stock[k] = 1000
	for key in ["steel","mail","age3","sights","age4"]:
		if not v.request(key):
			quit(4)
			return
		for t in int(v.rules[key].ticks):
			v.advance()
	if v.age != 4 or v.request("steel") or not v.request("rider") or not v.request("engine"):
		quit(5)
		return
	for t in 260:
		v.advance()
	var engine: Dictionary = v.units.back()
	var tower := v.units[v.camps[0]]
	if v.population() != 20 or v.troops().size() != 16 or v.reach(engine) != 11 or v.damage(engine,tower) != 156 or v.damage(tower,engine) != 8:
		quit(6)
		return
	for camp in v.camps:
		var start := Time.get_ticks_msec()
		v.assault(v.troops(),camp)
		print("Ordre ",Time.get_ticks_msec()-start," ms")
		for t in 1400:
			v.advance()
			if v.units[camp].hp <= 0:
				break
		print("Tours ",v.conquered()," armée ",v.troops().size()," pas ",v.tick)
		if v.units[camp].hp > 0:
			quit(7)
			return
	print("Âges, améliorations et trois assauts validés")
	quit(0)