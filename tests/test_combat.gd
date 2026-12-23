extends SceneTree

const Battle = preload("res://src/simulation/battle.gd")


func siege_test(upgraded: bool) -> String:
	var v := Battle.new()
	if upgraded:
		v.known.append("sights")
	var tower: int = v.camps[0]
	var cell: Vector2i = v.units[tower].cell-Vector2i(11 if upgraded else 9,0)
	if not v.free_ground(cell):
		push_error("Position du canon indisponible")
		return ""
	var cannon := v.units.size()
	v.create(cell,"engine",0)
	v.assault([cannon],tower)
	for step in 300:
		v.advance()
		if v.units[cannon].hp <= 0:
			break
	print("Portée ",v.reach(v.units[cannon])," • PV du canon ",v.units[cannon].hp)
	if v.units[cannon].hp > 0 or v.units[tower].last_fire >= 0:
		return ""
	for i in range(v.camps[1],cannon):
		if v.units[i].focus >= 0 or v.units[i].last_fire >= 0:
			return ""
	return v.fingerprint()


func _initialize() -> void:
	for upgrade in [false,true]:
		var state := siege_test(upgrade)
		if state.is_empty() or state != siege_test(upgrade):
			quit(4)
			return
	var a := Battle.new()
	var b := Battle.new()
	for i in a.units.size():
		if not a.free_ground(a.units[i].cell) or a.occupied[a.units[i].cell] != i:
			print("Position invalide ",i," ",a.units[i].cell)
			quit(1)
			return
	for v in [a,b]:
		v.assault(v.troops(),v.camps[0])
	for t in 700:
		a.advance()
		b.advance()
		if t%50 == 0 and a.fingerprint() != b.fingerprint():
			quit(2)
			return
	print("Tours détruites ",a.conquered()," population ",a.population())
	if a.conquered() != 1 or a.population() >= 16:
		quit(3)
		return
	quit(0)
