extends "res://src/geometry.gd"

const TIMBER := Color("66391f")
const PLASTER := Color("ffe3ad")
const IRON := Color("495566")
const BLUE := Color("174cba")
const SUN := Color("ffbe37")


func building(kind: String) -> void:
	at(Vector3.ZERO,-0.26)
	box(Vector3(0,0.012,0),Vector3(1.86,0.036,2.1),Color("b69055"))
	if kind == "site":
		for x in [-0.77,0.77]:
			for z in [-0.8,0.8]:
				box(Vector3(x,0.47,z),Vector3(0.13,0.94,0.13),TIMBER)
			for y in [0.32,0.74]:
				box(Vector3(x,y,0),Vector3(0.08,0.12,1.81),Color("ddae6c"))
		for i in 5:
			box(Vector3(0,0.1,0.32*i-0.66),Vector3(1.55,0.14,0.22),Color("eac38e"))
	elif kind == "farm":
		for j in 6:
			var x := j*0.28-0.7
			box(Vector3(x,0.04,0),Vector3(0.25,0.08,1.9),Color("875130"))
			for k in 10:
				var p := Vector3(x,0.2,0.18*k-0.81)
				part("coat",p,Vector3(0.21,0.24,0.19),Color("c99828"))
				part("ball",p+Vector3.UP*(0.14+0.07*sin(k*7+j)),Vector3(0.18,0.29,0.14),Color("ffd44c"))
		for s in [-1,1]:
			for j in 4:
				box(Vector3(s*0.92,0.24,j*0.64-0.96),Vector3(0.09,0.48,0.09),TIMBER)
			box(Vector3(s*0.92,0.32,0),Vector3(0.06,0.1,2.05),Color("d9a673"))
	else:
		var hall := kind == "hall"
		var roof := Color("26619a") if hall else Color("be4526")
		box(Vector3(0,0.16,0),Vector3(1.72,0.28,1.57),Color("8b847d"))
		box(Vector3(0,0.65,0),Vector3(1.61,0.84,1.48),PLASTER)
		for s in [-1,1]:
			for i in 5:
				box(Vector3(s*0.8,0.62,0.37*i-0.74),Vector3(0.08,0.91,0.09),TIMBER)
				box(Vector3(i*0.4-0.8,0.62,s*0.74),Vector3(0.09,0.91,0.09),TIMBER)
			box(Vector3(s*0.57,0.66,0.76),Vector3(0.21,0.31,0.06),IRON)
			box(Vector3(s*0.57,0.66,0.8),Vector3(0.035,0.31,0.04),SUN)
			box(Vector3(s*0.23,0.51,0.77),Vector3(0.065,0.91,0.1),TIMBER)
		for y in [0.3,0.94]:
			box(Vector3(0,y,0),Vector3(1.7,0.085,1.57),TIMBER)
		box(Vector3(0,0.45,0.81),Vector3(0.4,0.78,0.12),Color("8f4723"))
		box(Vector3(0.11,0.45,0.9),Vector3.ONE*0.07,SUN)
		box(Vector3(0,0.09,0.91),Vector3(0.65,0.13,0.32),Color("c3b294"))
		for i in 4:
			var w := 2.03-0.39*i
			part("roof",Vector3(0,1.4+i*0.116,0),Vector3(w,w*0.44,w*0.95),roof.lightened(i*0.053))
		if hall:
			box(Vector3(0,1.95,0),Vector3(0.59,0.69,0.59),PLASTER)
			for s in [-1,1]:
				box(Vector3(s*0.17,2.1,0.3),Vector3(0.11,0.26,0.05),IRON)
			part("roof",Vector3(0,2.51,0),Vector3(0.94,0.73,0.94),roof)
			box(Vector3(0,3.01,0),Vector3(0.045,0.67,0.045),TIMBER)
			box(Vector3(0.33,3.14,0),Vector3(0.66,0.33,0.045),BLUE)
			box(Vector3(0.21,3.14,0),Vector3(0.16,0.16,0.06),SUN,Vector3(0,0,0.78))
		else:
			box(Vector3(-0.49,1.57,-0.25),Vector3(0.27,0.89,0.29),Color("965444"))
			box(Vector3(-0.49,2,-0.25),Vector3(0.33,0.13,0.34),Color("e1b794"))
	bake()


func body(kind: String, enemy: bool) -> void:
	var worker := kind == "worker"
	var heraldry := Color("d22226") if enemy else BLUE
	if kind == "tower":
		part("coat",Vector3(0,0.82,0),Vector3(1.48,1.64,1.48),Color("ab9380"))
		part("drum",Vector3(0,1.56,0),Vector3(1.39,0.26,1.39),TIMBER)
		for j in 8:
			var a := j*PI/4
			box(Vector3(0.55*sin(a),1.83,0.55*cos(a)),Vector3(0.24,0.39,0.25),PLASTER,Vector3(0,a,0))
		box(Vector3(0,1.99,0),Vector3(0.067,1.6,0.067),TIMBER)
		box(Vector3(0.37,2.54,0),Vector3(0.76,0.45,0.065),heraldry)
		box(Vector3(0,0.97,0.63),Vector3(0.48,0.79,0.08),heraldry)
		box(Vector3(0,1.02,0.69),Vector3(0.22,0.22,0.05),SUN,Vector3(0,0,PI/4))
		bake()
		return
	if kind == "engine":
		box(Vector3(0,0.32,0),Vector3(0.63,0.25,1.04),TIMBER)
		for s in [-1,1]:
			for z in [-0.29,0.29]:
				part("drum",Vector3(s*0.36,0.25,z),Vector3(0.52,0.16,0.52),IRON,Vector3(0,0,PI/2))
				part("drum",Vector3(s*0.45,0.25,z),Vector3(0.26,0.06,0.26),SUN,Vector3(0,0,PI/2))
			box(Vector3(s*0.24,0.52,0),Vector3(0.13,0.33,0.5),BLUE)
		bake()
		return
	if kind == "rider":
		var bay := Color("914a26")
		part("ball",Vector3(0,0.56,0),Vector3(0.54,0.56,1.12),bay)
		part("ball",Vector3(0,0.84,0.37),Vector3(0.38,0.68,0.39),bay,Vector3(0.4,0,0))
		part("ball",Vector3(0,1.04,0.56),Vector3(0.34,0.35,0.54),bay)
		box(Vector3(0,0.99,0.68),Vector3(0.37,0.29,0.055),SUN)
		box(Vector3(0,0.91,0.17),Vector3(0.16,0.53,0.12),TIMBER,Vector3(0.38,0,0))
		box(Vector3(0,0.64,-0.05),Vector3(0.55,0.24,0.52),BLUE)
		for s in [-1,1]:
			part("cone",Vector3(s*0.11,1.25,0.46),Vector3(0.11,0.19,0.13),bay)
		at(Vector3(0,0.48,-0.12))
	var cloth := Color("f68818") if worker else heraldry
	var skin := Color("f3af74")
	part("coat",Vector3(0,0.41,0),Vector3(0.46,0.42,0.37),cloth)
	part("drum",Vector3(0,0.4,0),Vector3(0.43,0.075,0.36),TIMBER)
	box(Vector3(0,0.4,0.18),Vector3(0.09,0.075,0.04),SUN)
	for s in [-1,1]:
		part("ball",Vector3(s*0.202,0.55,0),Vector3.ONE*0.21,cloth if worker else IRON)
		part("ball",Vector3(s*0.238,0.455,0.115),Vector3.ONE*0.155,skin)
	part("ball",Vector3(0,0.763,0),Vector3(0.42,0.45,0.41),skin)
	part("ball",Vector3(0,0.69,0.188),Vector3(0.1,0.1,0.11),skin)
	for s in [-1,1]:
		box(Vector3(s*0.08,0.745,0.18),Vector3(0.04,0.055,0.038),Color("412819"))
	if worker:
		part("drum",Vector3(0,0.85,0),Vector3(0.6,0.06,0.6),SUN)
		part("coat",Vector3(0,0.935,0),Vector3(0.41,0.16,0.41),Color("ffa329"))
		part("drum",Vector3(0,0.89,0),Vector3(0.42,0.045,0.42),TIMBER)
		box(Vector3(0,0.48,-0.18),Vector3(0.32,0.36,0.21),Color("89401b"))
	else:
		part("ball",Vector3(0,0.855,0),Vector3(0.48,0.36,0.48),Color("bacfdd"))
		part("drum",Vector3(0,0.81,0),Vector3(0.54,0.064,0.54),IRON)
		part("ball",Vector3(0,1.065,-0.07),Vector3(0.11,0.16,0.34),heraldry)
		for i in (0 if kind == "bow" else 3):
			var d: float = [0.48,0.4,0.14][i]
			part("drum",Vector3(-0.25,0.44,0.23+i*0.045),Vector3(d,0.07,d),[SUN,heraldry,SUN][i],Vector3(PI/2,-0.31,0))
	bake()


func tool(kind: String) -> void:
	if kind == "tower":
		return
	if kind == "engine":
		part("drum",Vector3.ZERO,Vector3(0.36,1.44,0.36),Color("a96d30"),Vector3(PI/2,0,0))
		part("drum",Vector3(0,0,0.7),Vector3(0.42,0.12,0.42),SUN,Vector3(PI/2,0,0))
		part("drum",Vector3(0,0,0.77),Vector3(0.28,0.04,0.28),Color("201e23"),Vector3(PI/2,0,0))
	elif kind == "bow":
		for s in [-1,1]:
			box(Vector3(0,s*0.225,0),Vector3(0.064,0.53,0.064),TIMBER,Vector3(-s*0.55,0,0))
		box(Vector3(0,0,-0.13),Vector3(0.018,0.89,0.018),PLASTER)
		box(Vector3(0,0,0.19),Vector3(0.03,0.03,0.69),SUN)
	elif kind == "worker":
		box(Vector3(0,0.08,0),Vector3(0.055,0.65,0.055),TIMBER)
		box(Vector3(0,0.37,0),Vector3(0.16,0.16,0.32),IRON)
	else:
		box(Vector3(0,0.23,0),Vector3(0.047,1.29,0.047),TIMBER)
		part("cone",Vector3(0,0.98,0),Vector3(0.15,0.32,0.15),Color("dbe7ee"))
	bake()


func boot() -> void:
	box(Vector3(0,-0.11,0),Vector3(0.139,0.22,0.14),Color("573827"))
	box(Vector3(0,-0.21,0.036),Vector3(0.15,0.11,0.22),Color("342825"))
	bake()