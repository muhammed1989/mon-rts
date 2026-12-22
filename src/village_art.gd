extends Node2D

const S := 48
var world


func box(x: int,y: int,w: int,h: int,c: String) -> void:
	draw_rect(Rect2(x,y,w,h),Color(c))


func _draw() -> void:
	for cell in world.deposits:
		var kind: String = world.deposits[cell]
		if kind not in ["food","gold"]:
			continue
		draw_set_transform((Vector2(cell)+Vector2(0.5,0.5))*S)
		draw_circle(Vector2(2,4),20,Color("52422570"))
		if kind == "food":
			draw_circle(Vector2.ZERO,19,Color("27603b"))
			for q in [Vector2(-9,-5),Vector2(7,-7),Vector2(1,7)]:
				draw_circle(q,10,Color("518a36"))
				draw_circle(q,6,Color("bd312d"))
				draw_circle(q-Vector2(1,2),3,Color("ff8360"))
		else:
			for q in [Vector2(-10,4),Vector2(10,6),Vector2(0,-8)]:
				draw_circle(q,12,Color("886134"))
				draw_circle(q-Vector2(1,2),10,Color("f9b618"))
				draw_circle(q-Vector2(4,5),5,Color("fff089"))
	for p in world.sites:
		var site: Dictionary = world.sites[p]
		var kind: String = site.kind
		draw_set_transform((Vector2(p)+Vector2.ONE)*S)
		box(-43,-40,91,88,"57412875")
		box(-46,-44,90,88,"926239")
		if site.left:
			box(-41,-39,80,78,"b08a53")
			for x in [-40,0,38]:
				box(x,-44,5,84,"593c2c")
			for y in [-35,19,26]:
				box(-44,y,88,5,"edd29a")
			box(-42,-15,84,12,"133036")
			box(-40,-13,80-80*int(site.left)/int(world.rules[kind].ticks),8,"ffcc61")
			continue
		if kind == "farm":
			for x in range(-38,40,13):
				box(x,-39,9,76,"764225")
				for y in range(-33,40,11):
					draw_line(Vector2(x,y),Vector2(x+5,y-9),Color("ffdc61"),5)
			continue
		var hall := kind == "hall"
		box(-39,-15,78,53,"ffe1a3")
		for x in [-39,-14,10,34]:
			box(x,-15,5,54,"61392c")
		box(-39,-8,78,5,"77402a")
		box(-11,6,22,32,"4c312a")
		for x in [-31,19]:
			box(x,5,12,15,"30505a")
			box(x+5,5,2,15,"fff3bc")
		box(20,-51,12,31,"714531")
		for i in 6:
			box(-31-3*i,-46+i*6,62+6*i,7,"25486d" if hall else "ac4831")
			box(-31-3*i,-46+i*6,62+6*i,2,"6694ad" if hall else "eb8856")
		if hall:
			box(-3,-74,4,36,"553629")
			box(1,-73,28,16,"2252ae")
			box(6,-68,9,6,"ffd568")
			box(-15,36,30,6,"c29760")
	draw_set_transform(Vector2.ZERO)
