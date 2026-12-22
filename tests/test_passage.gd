extends SceneTree

const Village = preload("res://src/simulation/village.gd")


func packed_village() -> Village:
	var v := Village.new()
	# Les douze soldats occupent les deux couronnes autour du villageois.
	var center := Vector2i(25,23)
	var cells := [center]
	for radius in [1,2]:
		for x in range(-radius,radius+1):
			for y in range(-radius,radius+1):
				if absi(x)+absi(y) == radius:
					cells.append(center+Vector2i(x,y))
	for j in cells.size():
		var id := 12 if j == 0 else j-1
		var u := v.units[id]
		v.occupied.erase(u.cell)
		u.cell = cells[j]
		u.next = u.cell
		u.goal = u.cell
	v.occupied.clear()
	for i in v.units.size():
		v.occupied[v.units[i].cell] = i
	return v


func _initialize() -> void:
	for offset in Village.DIRS:
		var a := packed_village()
		var b := packed_village()
		var dest: Vector2i = a.units[12].cell + offset*4
		for v in [a,b]:
			v.assign([12],dest)
		for t in 100:
			a.advance()
			b.advance()
			for i in a.units.size():
				var u := a.units[i]
				if a.occupied.get(u.cell) != i or a.occupied.get(u.next) != i:
					push_error("Collision")
					quit(1)
					return
		if a.units[12].cell != dest or a.fingerprint() != b.fingerprint():
			push_error("Sortie impossible vers " + str(dest))
			quit(2)
			return
	print("Sorties dans les quatre directions validées")
	quit(0)
