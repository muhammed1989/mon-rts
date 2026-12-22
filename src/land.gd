extends Node2D

const World = preload("res://src/simulation/world.gd")
const S := 48
var world: World
var rng := RandomNumberGenerator.new()


func oval(p: Vector2, r: Vector2, color: Color) -> void:
	draw_set_transform(p, 0, r)
	draw_circle(Vector2.ZERO, 1, color)
	draw_set_transform(Vector2.ZERO)


func pine(p: Vector2) -> void:
	var k := rng.randf_range(0.75, 1.14)
	oval(p + Vector2(6, 8), Vector2(23, 10), Color("432e2550"))
	draw_set_transform(p, 0, Vector2.ONE * k)
	draw_rect(Rect2(-4, -15, 8, 24), Color("664932"))
	var tint := rng.randf_range(0.0, 0.19)
	for i in 3:
		var y := 2 - i * 14
		var w := 25 - i * 4
		var c := Color("174c42").lightened(tint + i * 0.055)
		draw_colored_polygon(PackedVector2Array([Vector2(-w,y-4),Vector2(0,y-39),
			Vector2(w,y-4),Vector2(5,y+2),Vector2(-9,y+1)]),c)
		draw_colored_polygon(PackedVector2Array([Vector2(-w,y-4),Vector2(0,y-39),
			Vector2(-5,y-12),Vector2(1,y-7),Vector2(-10,y-9)]),c.lerp(Color("b2ca60"),0.48))
	draw_set_transform(Vector2.ZERO)


func rock(p: Vector2) -> void:
	oval(p + Vector2(4,8),Vector2(23,11),Color("47362360"))
	draw_set_transform(p)
	draw_colored_polygon(PackedVector2Array([Vector2(-20,5),Vector2(-14,-14),Vector2(2,-23),
		Vector2(15,-13),Vector2(21,5),Vector2(6,12),Vector2(-11,10)]), Color("58616a"))
	draw_colored_polygon(PackedVector2Array([Vector2(-20,5),Vector2(-14,-14),Vector2(2,-23),
		Vector2(15,-13),Vector2(-2,-8),Vector2(-9,6)]),Color("b8b8a4"))
	draw_colored_polygon(PackedVector2Array([Vector2(-14,-14),Vector2(2,-23),
		Vector2(15,-13),Vector2(-2,-8)]),Color("ede1bd"))
	draw_set_transform(Vector2.ZERO)


func _draw() -> void:
	rng.seed = 190
	draw_rect(Rect2(0,0,World.WIDTH*S,World.HEIGHT*S),Color("99b966"))
	for i in 2400:
		var p := Vector2(rng.randf()*World.WIDTH*S,rng.randf()*World.HEIGHT*S)
		oval(p,Vector2(rng.randf_range(24,92),rng.randf_range(12,40)),
			Color("f4d97320") if i%2 else Color("367e5217"))
	for i in 14500:
		var p := Vector2(rng.randf()*World.WIDTH*S,rng.randf()*World.HEIGHT*S)
		draw_line(p,p+Vector2(-2,-5),Color("4a814b70"),2)
		draw_line(p,p+Vector2(3,-4),Color("d8dd7670"),2)
		if i % 8 == 0:
			draw_circle(p-Vector2(1,5),1.8,Color("ffe79b"))
	for y in World.HEIGHT:
		for x in World.WIDTH:
			var tile := world.tile(Vector2i(x,y))
			var p := Vector2(x,y)*S
			if tile in [World.WATER,World.BRIDGE]:
				draw_rect(Rect2(p,Vector2(49,49)),Color("328fa1"))
				for i in 6:
					var f := p + Vector2(rng.randf_range(1,34),rng.randf_range(1,46))
					draw_line(f,f+Vector2(12,0),Color("a7eceb80"),2)
				for d in World.DIRS:
					var n: Vector2i = Vector2i(x,y)+d
					if not world.inside(n) or world.tile(n) in [World.WATER,World.BRIDGE]:
						continue
					var mid := p+Vector2(24,24)+Vector2(d)*24
					var edge := Vector2(d).orthogonal()*24
					draw_line(mid-edge,mid+edge,Color("79d2bf"),19)
					draw_line(mid-edge,mid+edge,Color("f1d390"),10)
	for y in World.HEIGHT:
		for x in World.WIDTH:
			var p := Vector2(x,y)*S+Vector2(24,24)
			match world.tile(Vector2i(x,y)):
				World.BRIDGE:
					draw_rect(Rect2(p-Vector2(24,24),Vector2(48,48)),Color("623f2a"))
					for j in 4:
						draw_rect(Rect2(p+Vector2(j*12-23,-23),Vector2(10,46)),Color("dca563"))
						draw_circle(p+Vector2(j*12-18,-18),1.6,Color("754c33"))
				World.PINE:
					pine(p+Vector2(rng.randf_range(-6,6),4))
				World.STONE:
					rock(p)
