extends SceneTree

const Battle = preload("res://src/simulation/battle.gd")


func _initialize() -> void:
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
