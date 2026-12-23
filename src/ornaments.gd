extends RefCounted

const BRASS := Color("bd9052")
const LIGHT := Color("f5d399")
const STEEL := Color("355264")
const SLATE := Color("101b26f9")


static func frame(h: Control, r: Rect2) -> void:
	h.draw_rect(Rect2(r.position+Vector2(1,3),r.size).grow(2),Color("0a08074a"))
	h.draw_rect(r,SLATE)
	h.draw_rect(r,Color("3a281c"),false,2)
	h.draw_rect(r.grow(-1),BRASS,false,1)
	h.draw_rect(r.grow(-3),STEEL,false,2)
	h.draw_rect(Rect2(r.position+Vector2(5,5),Vector2(r.size.x-10,6)),Color("ffffff09"))
	for x in [r.position.x+4,r.end.x-4]:
		for y in [r.position.y+4,r.end.y-4]:
			var p := Vector2(x,y)
			h.draw_circle(p,3.8,Color("442f20"))
			h.draw_circle(p,2.7,BRASS)
			h.draw_circle(p-Vector2(0.5,0.5),1.5,LIGHT)


static func badge(h: Control, p: Vector2, radius: float, base: Color) -> void:
	h.draw_circle(p,radius,Color("251b18"),true,-1,true)
	h.draw_circle(p,radius-1,BRASS,true,-1,true)
	h.draw_circle(p,radius-2.5,base,true,-1,true)
	h.draw_arc(p,radius-4,PI,TAU,32,LIGHT,1,true)
	h.draw_arc(p,radius-4,0,PI,32,Color("4e3827"),1,true)


static func resource(h: Control, p: Vector2, key: String) -> void:
	h.draw_circle(p,13,Color("060d15"),true,-1,true)
	match key:
		"food":
			for q in [p+Vector2(-4,1),p+Vector2(4,3)]:
				h.draw_circle(q,6,Color("941f23"),true,-1,true)
				h.draw_circle(q-Vector2(1,1),4.8,Color("ef4933"),true,-1,true)
				h.draw_circle(q-Vector2(2,3),1.6,Color("ffbf76"))
			h.draw_line(p+Vector2(-3,-4),p+Vector2(1,-10),BRASS,2,true)
			h.draw_line(p+Vector2(0,-6),p+Vector2(7,-9),Color("9fbf4d"),4,true)
		"wood":
			for at in [Vector2(1,3),Vector2(-5,2),Vector2(-4,-4)]:
				var q: Vector2 = p+at
				h.draw_line(q-Vector2(4,4),q+Vector2(7,3),Color("844124"),7,true)
				h.draw_line(q-Vector2(4,6),q+Vector2(7,1),Color("cc854a"),2,true)
				h.draw_circle(q+Vector2(7,3),3.3,Color("efbc7c"),true,-1,true)
				h.draw_circle(q+Vector2(7,3),1.4,Color("a75d33"))
		"pop":
			for x in [-5,5,0]:
				var q := p+Vector2(x,0 if x else -3)
				var c := LIGHT if not x else Color("8ba7b6")
				h.draw_circle(q+Vector2(0,-3),3.3,c,true,-1,true)
				h.draw_circle(q+Vector2(0,6),4.6,c,true,-1,true)
		_:
			var c := Color("eda028") if key == "gold" else Color("91a2ae")
			for at in [Vector2(-5,2),Vector2(0,-4),Vector2(5,4)]:
				var q: Vector2 = p+at
				var a := q+Vector2(-6,2)
				var b := q+Vector2(-2,-6)
				var d := q+Vector2(5,-3)
				var e := q+Vector2(6,3)
				h.draw_colored_polygon(PackedVector2Array([a,b,d,e,q+Vector2(-2,6)]),c.darkened(0.38))
				h.draw_colored_polygon(PackedVector2Array([a,b,d,q]),c.lightened(0.58))
				h.draw_colored_polygon(PackedVector2Array([a,q,e]),c)
