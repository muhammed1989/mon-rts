extends "res://src/geometry.gd"

const World = preload("res://src/simulation/world.gd")
const S := 48
const PITCH := 0.75
const DEPTH := 1.0 / sin(PITCH)
var river := MeshInstance3D.new()
var bed := MeshInstance3D.new()
var meadow := ShaderMaterial.new()
var water := ShaderMaterial.new()
var grass_tiles := {}
var deposit_parts := {}
var rng := RandomNumberGenerator.new()
var noise := FastNoiseLite.new()


static func ground(p: Vector2) -> Vector3:
	return Vector3(p.x,0,p.y*DEPTH)


func rand(a: float,b: float) -> float:
	return rng.randf_range(a,b)


func tree() -> void:
	var h := rand(1.18,2.04)
	var green := Color("185746").lerp(Color("638e43"),rand(0,0.86))
	var key: String = ["pine","grove","fir","oak","pine","oak"][int(100*h)%6]
	if shapes.has(key):
		var span := 1.24*h
		var t := Models.fit(shapes[key],span,true)
		var width := 1.65 if key in ["pine","fir"] else 1.08
		part(key,t.origin,t.basis.get_scale()*Vector3(width,1,width),Color.WHITE)
		return
	part("drum",Vector3(0,0.29,0),Vector3(0.19,0.6,0.19),Color("714932"))
	# Silhouettes irrégulières sans tirage supplémentaire dans la génération du décor.
	for j in 4:
		var w := (1.18-j*0.22)*h/2
		var y := h*(0.37+j*0.155)
		part("cone",Vector3(0,y,0),Vector3(w,h*0.48,w),
			green.lightened(j*0.063),Vector3(0,j*0.41,0))
		for i in 5:
			var a := i*TAU/5+j*1.52+h
			var b := Vector3(sin(a),0,cos(a))
			var r := w*(0.29+0.07*sin(8*a))
			var tint := green.lightened(0.055*j+0.045*sin(a*7))
			part("cone",b*r+Vector3.UP*(y-h*0.07),Vector3(w*0.44,h*0.31,w*0.51),
				tint,Vector3(-0.74,a,0))


func stone(gold: bool) -> void:
	var col := Color("ea9a23") if gold else Color("939795")
	if not gold and shapes.has("rock") and shapes.has("boulder"):
		for k in ["rock","boulder"]:
			var t := Models.fit(shapes[k],1.0 if k=="rock" else 0.69,false)
			part(k,t.origin,t.basis.get_scale(),Color.WHITE)
		return
	for i in 5:
		var k := 0.75 if i == 0 else rand(0.24,0.49)
		var a := i*1.57
		var r := 0.0 if i == 0 else 0.37
		var p := Vector3(r*cos(a),k*0.27,r*sin(a))
		part("ball",p,Vector3(k,k*rand(0.74,1.3),k),col.lightened(rand(0,0.32)),Vector3(rand(0,1),a,0))
		if gold:
			part("coat",p+Vector3(0,k*0.41,0),Vector3(0.22,0.24,0.24),Color("ffdc43"),Vector3(0,a,0.32))


func berries() -> void:
	for i in 5:
		var p := Vector3(0.26*cos(i*1.26),rand(0.18,0.33),0.26*sin(i*1.26))
		part("ball",p,Vector3.ONE*0.55,Color("458336").lightened(rand(0,0.12)))
		for j in 3:
			part("ball",p+Vector3(rand(-0.15,0.15),0.21,rand(0,0.19)),Vector3.ONE*0.15,Color("ef3434"))


func bank(world: World,y: int) -> int:
	for x in range(34,41):
		if world.tile(Vector2i(x,clampi(y,0,World.HEIGHT-1))) in [World.WATER,World.BRIDGE]:
			return x
	return 35


func bridge(x: int,y: int) -> void:
	at(ground(Vector2(x+1.5,y+1)))
	for i in 16:
		box(Vector3((i-7.5)*0.23,0.045,0),Vector3(0.217,0.11,2.0*DEPTH),
			Color("9b6036").lightened(rand(0,0.23)))
	for s in [-1,1]:
		var z: float = s*(DEPTH-0.09)
		box(Vector3(0,0.32,z),Vector3(3.66,0.085,0.095),Color("996342"))
		box(Vector3(0,0.01,z),Vector3(3.68,0.33,0.12),Color("70432c"))
		for i in 5:
			var p := Vector3((i-2)*0.85,0.12,z)
			box(p,Vector3(0.16,0.79,0.16),Color("593822"))
			box(p+Vector3.UP*0.37,Vector3(0.19,0.08,0.19),Color("eac089"))


func strip(st: SurfaceTool,x: float,nx: float,z: float,length: float,w: float,y: float,dy: float,col: Color) -> void:
	var a := Vector3(x,y,z)
	var b := Vector3(nx,y,z+length)
	var c := b+Vector3(w,dy,0)
	var d := a+Vector3(w,dy,0)
	st.set_color(col)
	if w > 0:
		face(st,a,d,c)
		face(st,a,c,b)
	else:
		face(st,a,c,d)
		face(st,a,b,c)


func grass_color(x: int,y: int) -> Color:
	var v := noise.get_noise_2d(x,y)*0.5+0.5
	return Color("477747").lerp(Color("bec365"),v)


func turf(st: SurfaceTool,x: int,y: int) -> void:
	st.set_normal(Vector3.UP)
	for corner in [Vector2i.ZERO,Vector2i.RIGHT,Vector2i.ONE,Vector2i.ZERO,Vector2i.ONE,Vector2i.DOWN]:
		var tile: Vector2i = Vector2i(x,y)+corner
		st.set_color(grass_color(tile.x,tile.y))
		st.add_vertex(ground(Vector2(tile)))


func set_materials(legacy: bool) -> void:
	river.material_override = material if legacy else water
	bed.material_override = material if legacy else meadow


func terrain(world: World) -> void:
	var stream := SurfaceTool.new()
	stream.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_color(Color.WHITE)
	var wet := false
	var last := float(bank(world,0))
	for y in World.HEIGHT:
		var x := bank(world,y)
		var crossing := world.tile(Vector2i(x,y)) == World.BRIDGE
		if crossing and not wet:
			bridge(x,y)
		wet = crossing
		for j in 4:
			var z := (y+j*0.25)*DEPTH
			var next := lerpf(float(x),float(bank(world,y+1)),maxf(0,(j-1)/4.0))+rand(-0.08,0.08)
			strip(stream,last,next,z,DEPTH/4,3.0,0.012,0,Color("287f98").lightened(rand(0,0.045)))
			for s in [0,1]:
				var edge: float = s*3
				var direction: float = 1-2*s
				var offset := edge-direction*0.2
				strip(st,last+offset,next+offset,z,DEPTH/4,0.3*direction,0.048,-0.025,Color("d9bc79"))
				strip(st,last+edge+0.08*direction,next+edge+0.08*direction,z,DEPTH/4,0.20*direction,0.029,-0.012,Color("72d3bb"))
				if not crossing and rng.randi_range(0,3) == 0:
					at(Vector3(last+edge-direction*0.1,0.055,z))
					for k in 3:
						part("cone",Vector3(k*0.05,0.14,0),Vector3(0.065,rand(0.27,0.52),0.075),Color("617e32"),Vector3(0,0,rand(-0.4,0.4)))
					part("ball",Vector3(0,0.04,0.13),Vector3(0.23,0.16,0.28),Color("aa9b78"))
			last = next
			at(Vector3.ZERO)
			box(Vector3(next+rand(0.25,2.6),0.022,z),Vector3(rand(0.09,0.48),0.008,0.023),Color("9ce1d7"))
	for y in World.HEIGHT:
		for x in World.WIDTH:
			var c := grass_color(x,y)
			var p := ground(Vector2(x,y))
			turf(st,x,y)
			var cell := Vector2i(x,y)
			var kind := world.tile(cell)
			if kind in [World.WATER,World.BRIDGE]:
				continue
			var zone := Vector2i(x/10,y/10)
			if not grass_tiles.has(zone):
				grass_tiles[zone] = {}
			var resources := batches
			batches = grass_tiles[zone]
			if shapes.has("grass") and (x*37+y*13)%11 == 0:
				at(p+Vector3(0.5,0,0.5),float(x+y))
				part("grass",Vector3.ZERO,Vector3.ONE*0.68,Color.WHITE)
			for i in 4:
				var pos := p+Vector3(rand(0.06,0.94),0.002,rand(0.08,1.35))
				at(pos,rand(-0.6,0.6))
				var pebble := Vector3(rand(0.04,0.17),0.007,rand(0.03,0.12))
				part("drum",Vector3.ZERO,pebble,c.lightened(rand(0.02,0.17)))
				if i == 0:
					for k in 3:
						part("cone",Vector3(k*0.044,0.05,0),Vector3(0.048,rand(0.08,0.19),0.054),
							Color("628832") if k else Color("e9cf75"),Vector3(0,0,k*0.38))
			batches = resources
			if world.deposits.has(cell):
				var starts := {}
				for k in shapes:
					starts[k] = batches.get(k,[]).size()
				at(ground(Vector2(cell)+Vector2(rand(0.41,0.59),rand(0.4,0.6))),rand(0,TAU))
				if shapes.has("ground") and world.deposits[cell] == "wood":
					part("ground",Vector3(0,0.009,0),Vector3(0.68,1,0.68),Color.WHITE)
				match world.deposits[cell]:
					"wood": tree()
					"stone": stone(false)
					"gold": stone(true)
					"food": berries()
				var parts := []
				for k in shapes:
					for index in range(starts[k],batches.get(k,[]).size()):
						parts.append([k,index])
				deposit_parts[cell] = parts
	water.shader = preload("res://src/river.gdshader")
	river.mesh = stream.commit()
	river.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(river)
	meadow.shader = preload("res://src/meadow.gdshader")
	var hall := ground(Vector2(world.HALL)+Vector2.ONE)
	meadow.set_shader_parameter("hall",Vector2(hall.x,hall.z))
	bed.gi_mode = GeometryInstance3D.GI_MODE_STATIC
	bed.mesh = st.commit()
	bed.material_override = material
	bed.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(bed)


func setup(world: World) -> void:
	for key in Models.catalog.nature:
		var model := Models.mesh(Models.catalog.nature[key])
		if model:
			shapes[key] = model
	rng.seed = 19234
	noise.seed = 326
	noise.frequency = 0.13
	terrain(world)
	bake()
	# Les brins et taches d’herbe ne projettent pas d’ombres. Des lots locaux
	# permettent au moteur de rejeter les zones hors du champ de la caméra.
	var resources := meshes
	var start := get_child_count()
	meshes = {}
	for zone in grass_tiles.values():
		batches = zone
		bake()
	for i in range(start,get_child_count()):
		get_child(i).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	meshes = resources
	grass_tiles.clear()


func refresh_deposits(world: World) -> void:
	if deposit_parts.size() == world.deposits.size():
		return
	for p in deposit_parts.keys():
		if not world.deposits.has(p):
			for part_id in deposit_parts[p]:
				meshes[part_id[0]].set_instance_transform(part_id[1],Transform3D(Basis.IDENTITY,Vector3(0,-200,0)))
			deposit_parts.erase(p)
