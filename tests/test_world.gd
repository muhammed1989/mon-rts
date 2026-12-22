extends SceneTree

const World = preload("res://src/simulation/world.gd")


func _initialize() -> void:
	var a := World.new()
	var b := World.new()
	var ids := range(12)
	for sim in [a,b]:
		sim.order(ids, Vector2i(16, 20))
		for step in 7:
			sim.advance()
	for target in [Vector2i(41,24),Vector2i(24,22),Vector2i(31,23),Vector2i(36,24),Vector2i(2,3)]:
		a.order(ids,target)
		b.order(ids,target)
		for t in 900:
			a.advance()
			b.advance()
			var cells := {}
			var done := true
			for u in a.units:
				if cells.has(u.cell) or not a.free_ground(u.cell) or not a.free_ground(u.next):
					push_error("Collision")
					quit(1)
					return
				cells[u.cell] = true
				if u.next != u.cell:
					if cells.has(u.next):
						push_error("Réservation partagée")
						quit(1)
						return
					cells[u.next] = true
				done = done and u.cell == u.goal and u.next == u.goal
			if (done or t % 20 == 0) and a.fingerprint() != b.fingerprint():
				push_error("Divergence")
				quit(1)
				return
			if done:
				break
		print(target, " ", a.tick)
		for u in a.units:
			if u.goal != u.cell or u.next != u.cell:
				print(u.cell," -> ",u.goal)
				quit(1)
				return
	quit(0)
