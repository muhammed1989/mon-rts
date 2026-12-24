extends "res://src/geometry.gd"

const TIMBER := Color("66391f")
const PLASTER := Color("ffe3ad")
const IRON := Color("495566")
const BLUE := Color("174cba")
const SUN := Color("ffbe37")


func timber_house(kind: String, age: int) -> void:
	var hall := kind == "hall"
	var fort := kind == "barracks"
	var straw := Color("bd8539") if age == 1 else Color("8c5630")
	if age >= 3:
		straw = Color("5e758c")
	var h := 0.94 if hall else 0.69
	var w := 0.77 if hall else 0.66
	if age >= 2:
		box(Vector3(0,0.12,0),Vector3(2*w+0.12,0.24,1.58),Color("89817a"))
	for i in 6:
		box(Vector3(0,0.07+i*h/6,0),Vector3(2*w,h/6+0.01,1.45),Color("987047").lightened(0.055*(i%2)))
	for s in [-1,1]:
		for z in [-0.74,0.0,0.74]:
			part("drum",Vector3(w*s,h/2,z),Vector3(0.125,h+0.13,0.125),TIMBER)
		for j in 6:
			box(Vector3(0,h+0.06+j*0.12,s*0.71),Vector3(2*w*(1-j/6.0),0.14,0.06),TIMBER)
		# Bottes de chaume le long des deux versants.
		for j in 16:
			var width := w+0.18
			var col := straw.lightened(0.045*((j*7)%4))
			box(Vector3(s*width/2,h+0.34,j*0.117-0.88),Vector3(width*1.35,0.17,0.13),col,Vector3(0,0,-s*0.7))
		for z in [-0.94,0.94]:
			box(Vector3(s*0.4,h+0.39,z),Vector3(1.37,0.09,0.09),TIMBER,Vector3(0,0,-s*0.7))
		box(Vector3(0.25*s,0.39,0.77),Vector3(0.09,0.78,0.09),TIMBER)
	box(Vector3(0,h+0.77,0),Vector3(0.13,0.12,2.0),TIMBER)
	box(Vector3(0,0.36,0.765),Vector3(0.42,0.72,0.06),Color("412a1d"))
	if hall or fort:
		box(Vector3(-0.69,1.23,0.88),Vector3(0.065,2.46,0.065),TIMBER)
		box(Vector3(-0.34,2.22,0.88),Vector3(0.69,0.39,0.06),BLUE)
		box(Vector3(-0.44,2.22,0.92),Vector3(0.16,0.16,0.03),SUN,Vector3(0,0,PI/4))
	if fort:
		for i in 5:
			var x := 0.32+i*0.145
			part("drum",Vector3(x,0.48,0.94),Vector3(0.13,0.96,0.13),TIMBER)
			part("cone",Vector3(x,1.06,0.94),Vector3(0.14,0.25,0.14),PLASTER)
		for s in [-1,1]:
			box(Vector3(0.58,0.59,1.04),Vector3(0.09,0.91,0.08),Color("cedce9"),Vector3(0,0,s*0.75))
		part("drum",Vector3(0.58,0.57,1.10),Vector3(0.46,0.08,0.46),BLUE,Vector3(PI/2,0,0))
		part("drum",Vector3(0.58,0.57,1.16),Vector3(0.19,0.09,0.19),SUN,Vector3(PI/2,0,0))


func thatched_hut() -> void:
	# Clayonnage circulaire, bottes de chaume étagées et liens du faîtage.
	part("drum",Vector3(0,0.31,0),Vector3(1.47,0.62,1.47),Color("b8793e"))
	for i in 12:
		var a := TAU*i/12.0
		part("drum",Vector3(sin(a)*0.71,0.32,cos(a)*0.71),Vector3(0.083,0.66,0.083),TIMBER)
	for i in 4:
		var w := 2.03-0.39*i
		part("cone",Vector3(0,1.02+i*0.115,0),Vector3(w,1.09-i*0.16,w),
			Color("c18a32").lightened(i*0.11))
	for i in 24:
		var a := TAU*i/24.0
		var axis := Vector3(sin(a),0,cos(a))
		part("drum",axis*0.82+Vector3.UP*(0.62+0.016*(i%3)),Vector3(0.082,0.52,0.082),
			Color("e1ac50").lightened((i%3)*0.09),Vector3(-0.74,a,0))
	part("coat",Vector3(0,1.65,0),Vector3(0.29,0.32,0.29),Color("f7ca70"))
	part("drum",Vector3(0,1.58,0),Vector3(0.29,0.062,0.29),TIMBER)
	box(Vector3(0,0.28,0.75),Vector3(0.42,0.55,0.06),Color("392617"))
	for s in [-1,1]:
		box(Vector3(s*0.245,0.3,0.79),Vector3(0.075,0.61,0.1),TIMBER)
	box(Vector3(0,0.62,0.84),Vector3(0.71,0.09,0.26),TIMBER)


func town_house() -> void:
	var limestone := Color("e6cfaa")
	var slate := Color("394961")
	box(Vector3(0,0.81,0),Vector3(1.61,1.62,1.42),limestone)
	for y in [0.12,0.89,1.59]:
		box(Vector3(0,y,0),Vector3(1.74,0.12,1.54),Color("a48670"))
	for side in [-1,1]:
		for i in 7:
			box(Vector3(0.76*side,0.18+i*0.21,0.68),Vector3(0.18,0.17,0.16),PLASTER)
		for y in [0.51,1.25]:
			var x: float = side*0.48
			box(Vector3(x,y,0.73),Vector3(0.29,0.42,0.05),IRON)
			box(Vector3(x,y,0.77),Vector3(0.041,0.42,0.04),PLASTER)
			box(Vector3(x,y,0.77),Vector3(0.29,0.048,0.04),PLASTER)
			box(Vector3(x,y-0.24,0.78),Vector3(0.38,0.066,0.14),PLASTER)
	box(Vector3(0,0.4,0.77),Vector3(0.39,0.78,0.08),TIMBER)
	for i in 3:
		var w := 1.99-0.48*i
		part("roof",Vector3(0,2.01+0.12*i,0),Vector3(w,0.88-0.19*i,w*0.9),slate.lightened(0.06*i))
	box(Vector3(0,1.76,0.65),Vector3(0.42,0.44,0.29),PLASTER)
	box(Vector3(0,1.8,0.81),Vector3(0.21,0.24,0.05),IRON)
	part("roof",Vector3(0,2.12,0.68),Vector3(0.62,0.33,0.57),slate)
	for x in [-0.62,0.62]:
		box(Vector3(x,2.06,-0.23),Vector3(0.23,0.86,0.23),Color("a64730"))
		box(Vector3(x,2.5,-0.23),Vector3(0.3,0.1,0.3),PLASTER)


func building(kind: String, age := 1) -> void:
	var key := "house"+str(age) if kind == "house" else kind
	if Models.catalog.buildings.has(key) and Models.attach(self,key):
		at(Vector3.ZERO,-0.5)
		if kind == "hall" or kind == "barracks":
			var high := 2.45 if kind == "hall" else 2.15
			box(Vector3(-0.74,high/2,0.55),Vector3(0.06,high,0.06),TIMBER)
			box(Vector3(-0.32,high-0.18,0.55),Vector3(0.84,0.43,0.055),accent_color)
			box(Vector3(-0.49,high-0.18,0.59),Vector3(0.21,0.21,0.04),SUN,Vector3(0,0,PI/4))
			for j in age:
				box(Vector3(-0.71+j*0.12,high-0.43,0.56),Vector3(0.08,0.09,0.05),SUN)
			if kind == "hall":
				box(Vector3(0.33,1.3,-0.14),Vector3(0.52,0.93,0.52),PLASTER)
				for s in [-1,1]:
					box(Vector3(s*0.24+0.33,1.43,0.12),Vector3(0.07,0.6,0.07),TIMBER)
					box(Vector3(0.33+s*0.09,1.54,0.13),Vector3(0.11,0.23,0.03),IRON)
				for j in 3:
					var w := 0.87-0.18*j
					part("roof",Vector3(0.33,1.97+0.08*j,-0.14),Vector3(w,0.58-j*0.12,w),accent_color.darkened(0.38-j*0.09))
		elif kind == "quarry":
			Models.attach(self,"wagon",Vector3(-0.45,0,0.97),1.2)
			for j in 5:
				part("ball",Vector3(0.22+0.145*j,0.12,0.81),Vector3(0.24,0.32,0.22),SUN if j < 2 else IRON)
		elif kind == "mill":
			box(Vector3(0,0.31,0.43),Vector3(0.28,0.62,0.07),TIMBER)
			for j in 3:
				part("drum",Vector3(0,0.12+j*0.43,0),Vector3(1.02-0.18*j,0.077,1.02-0.18*j),TIMBER)
			for s in [-1,1]:
				box(Vector3(s*0.19,0.78,0.27),Vector3(0.11,0.19,0.05),IRON)
		elif kind == "house":
			for j in age:
				part("drum",Vector3(-0.68,0.07+j*0.08,0.69),Vector3(0.12,0.54,0.12),TIMBER,Vector3(0,0,PI/2))
		bake()
		return
	at(Vector3.ZERO,-0.48 if kind in ["hall","barracks","house","manor"] else -0.26)
	box(Vector3(0,0.012,0),Vector3(1.86,0.036,2.1),Color("b69055"))
	if kind == "house" and age == 1:
		thatched_hut()
	elif kind == "house" and age >= 4:
		town_house()
	elif kind == "dome":
		var jade := Color("158478")
		box(Vector3(0,0.5,0),Vector3(1.7,1,1.66),PLASTER)
		box(Vector3(0,1.04,0),Vector3(1.84,0.12,1.8),jade)
		part("ball",Vector3(0,1.08,0),Vector3(1.58,1.55,1.58),jade)
		part("cone",Vector3(0,1.97,0),Vector3(0.16,0.45,0.16),SUN)
		for s in [-1,1]:
			for z in [-0.75,0.75]:
				part("drum",Vector3(0.74*s,0.61,z),Vector3(0.35,1.22,0.35),PLASTER)
				part("cone",Vector3(0.74*s,1.41,z),Vector3(0.42,0.47,0.42),jade)
		box(Vector3(0,0.32,0.84),Vector3(0.61,0.64,0.06),TIMBER)
		part("ball",Vector3(0,0.62,0.84),Vector3(0.61,0.6,0.07),TIMBER)
	elif kind == "gable":
		box(Vector3(0,0.56,0),Vector3(1.64,1.08,1.7),PLASTER)
		box(Vector3(0,1.19,0),Vector3(1.05,0.63,1.69),TIMBER)
		for s in [-1,1]:
			box(Vector3(s*0.49,1.38,0),Vector3(1.37,0.15,1.97),Color("325690"),Vector3(0,0,-s*0.74))
			box(Vector3(s*0.22,0.42,0.88),Vector3(0.42,0.81,0.06),TIMBER)
			box(Vector3(s*0.65,0.2,0.88),Vector3(0.36,0.41,0.27),SUN)
			box(Vector3(s*0.76,0.55,0.86),Vector3(0.1,1.05,0.1),TIMBER)
		box(Vector3(0,1.23,0.87),Vector3(0.32,0.3,0.1),SUN)
	elif kind == "sawmill":
		for s in [-1,1]:
			for z in [-0.62,0.62]:
				box(Vector3(s*0.68,0.59,z),Vector3(0.13,1.19,0.13),TIMBER)
			box(Vector3(s*0.43,1.36,0),Vector3(1.09,0.14,1.84),Color("aa5831"),Vector3(0,0,-s*0.52))
		for y in 3:
			for i in range(4-y):
				var center := Vector3((i-1.5+y*0.5)*0.32,0.21+y*0.29,0.23)
				part("drum",center,Vector3(0.32,1.47,0.32),TIMBER,Vector3(PI/2,0,0))
				part("drum",center+Vector3(0,0,0.74),Vector3(0.26,0.03,0.26),Color("f6c575"),Vector3(PI/2,0,0))
	elif kind == "quarry":
		Models.attach(self,"wagon",Vector3(-0.38,0,0.89),1.2)
		box(Vector3(0,0.44,-0.23),Vector3(1.65,0.88,1.24),Color("817f79"))
		part("roof",Vector3(0,1.21,-0.23),Vector3(1.9,0.76,1.63),Color("4b5c72"))
		for i in range(3,6):
			part("ball",Vector3(-0.74+0.29*i,0.21,0.63),Vector3(0.42,0.53,0.49),SUN if i < 3 else Color("b8bcc2"))
		box(Vector3(0.68,1.12,-0.63),Vector3(0.34,2.24,0.34),Color("924f32"))
		box(Vector3(0.68,2.2,-0.63),Vector3(0.43,0.15,0.43),TIMBER)
	elif kind == "manor":
		box(Vector3(0,0.91,0),Vector3(1.67,1.82,1.5),PLASTER)
		part("roof",Vector3(0,2.18,0),Vector3(2.07,0.95,1.94),Color("325078"))
		for s in [-1,1]:
			part("drum",Vector3(0.7*s,1.07,0.64),Vector3(0.57,2.14,0.57),Color("d9b786"))
			part("cone",Vector3(0.7*s,2.49,0.64),Vector3(0.85,1.05,0.85),BLUE)
			box(Vector3(0.7*s,1.55,0.92),Vector3(0.12,0.41,0.06),IRON)
		box(Vector3(0,0.53,0.77),Vector3(0.57,1.04,0.09),TIMBER)
		box(Vector3(0,1.45,0.78),Vector3(0.35,0.35,0.09),SUN,Vector3(0,0,PI/4))
	elif kind == "mill":
		part("coat",Vector3(0,0.82,0),Vector3(1.48,1.63,1.48),PLASTER)
		part("cone",Vector3(0,1.93,0),Vector3(1.49,0.86,1.49),Color("ad512a"))
		box(Vector3(0,0.34,0.68),Vector3(0.45,0.68,0.1),TIMBER)
		for j in 4:
			var a := PI/4+j*PI/2
			var d := Vector3(cos(a),sin(a),0)
			box(Vector3(0,1.48,0.86)+d*0.57,Vector3(1.2,0.07,0.08),TIMBER,Vector3(0,0,a))
			box(Vector3(0,1.48,0.87)+d*0.78,Vector3(0.72,0.23,0.045),Color("ffedba"),Vector3(0,0,a))
		part("ball",Vector3(0,1.48,0.91),Vector3.ONE*0.33,TIMBER)
	elif kind == "site":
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
	elif kind == "hall" and age <= 2:
		# Grande salle à soubassement de pierre, galerie et beffroi en bois.
		var roof := Color("75452a") if age == 1 else Color("285e84")
		box(Vector3(0,0.22,0),Vector3(1.9,0.44,1.74),Color("968474"))
		for row in 3:
			for j in 6:
				var stone := Color("958777").lightened(0.055*((j*5+row)%4))
				box(Vector3(0.95,0.10+row*0.14,j*0.28-0.70),Vector3(0.06,0.128,0.266),stone)
				box(Vector3(j*0.311-0.78,0.10+row*0.14,0.87),Vector3(0.30,0.128,0.06),stone)
		box(Vector3(0,0.88,0),Vector3(1.68,1.02,1.43),Color("eac28a"))
		for i in 5:
			box(Vector3(-0.83+0.415*i,0.86,0.81),Vector3(0.105,1.12,0.11),TIMBER)
		for s in [-1,1]:
			box(Vector3(s*0.84,0.85,0),Vector3(0.09,1.02,1.49),Color("90603d"))
			box(Vector3(s*0.6,0.98,0.74),Vector3(0.26,0.45,0.1),BLUE)
			box(Vector3(s*0.6,0.99,0.8),Vector3(0.14,0.14,0.05),SUN,Vector3(0,0,PI/4))
		box(Vector3(0,0.67,0.77),Vector3(0.56,0.94,0.12),TIMBER)
		for j in 4:
			box(Vector3(0.88,0.86,j*0.45-0.675),Vector3(0.11,0.98,0.075),TIMBER)
		for j in 3:
			box(Vector3(0.91,0.87,j*0.45-0.45),Vector3(0.05,0.43,0.28),IRON)
			box(Vector3(0.94,0.87,j*0.45-0.45),Vector3(0.03,0.38,0.075),SUN)
		for y in [0.47,1.26]:
			box(Vector3(0,y,0),Vector3(1.89,0.09,1.73),TIMBER)
		for j in 5:
			box(Vector3(j*0.1-0.2,0.71,0.84),Vector3(0.085,0.73,0.04),Color("945632"))
		for y in [0.50,0.94]:
			box(Vector3(0,y,0.88),Vector3(0.52,0.045,0.05),IRON)
		for j in 3:
			box(Vector3(0,0.08+0.1*j,1.04-0.09*j),Vector3(0.84,0.14,0.23),Color("ccb495"))
			part("roof",Vector3(0,1.65+j*0.135,0),Vector3(2.28-j*0.5,0.85-j*0.18,2.14-j*0.48),roof.lightened(j*0.08))
		box(Vector3(0,2.12,0),Vector3(0.72,0.76,0.72),TIMBER)
		for j in 4:
			var w := 2.26-j*0.39
			box(Vector3(0,1.23+j*0.15,0),Vector3(w,0.062,w*0.94),roof.darkened(0.28))
		box(Vector3(0,2.42,0),Vector3(0.86,0.075,0.86),Color("d89b41"))
		for j in [-1,1]:
			box(Vector3(0.37,2.22,j*0.16),Vector3(0.05,0.28,0.14),SUN)
		for s in [-1,1]:
			box(Vector3(s*0.16,2.26,0.37),Vector3(0.14,0.31,0.05),SUN)
		part("roof",Vector3(0,2.79,0),Vector3(1.09,0.74,1.09),roof)
		box(Vector3(0,3.32,0),Vector3(0.06,0.93,0.06),TIMBER)
		box(Vector3(0.43,3.54,0),Vector3(0.86,0.45,0.06),BLUE)
		box(Vector3(0.23,3.54,0.04),Vector3(0.21,0.21,0.06),SUN,Vector3(0,0,PI/4))
	elif age <= 2 or kind == "barracks":
		timber_house(kind,age)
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


func body(kind: String, enemy: bool, accent := BLUE, elite := false) -> void:
	var worker := kind == "worker"
	var heraldry := Color("d22226") if enemy else accent
	if Models.catalog.units.has(kind):
		imported = Models.soldier(kind,heraldry,elite)
		if imported:
			var portrait := MeshInstance3D.new()
			portrait.mesh = imported
			add_child(portrait)
			return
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
		if elite:
			box(Vector3(0,0.46,-0.23),Vector3(0.47,0.55,0.06),accent,Vector3(0.24,0,0))
			part("cone",Vector3(0,1.18,0),Vector3(0.23,0.42,0.22),SUN)
		part("ball",Vector3(0,0.855,0),Vector3(0.48,0.36,0.48),SUN if elite else Color("bacfdd"))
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
