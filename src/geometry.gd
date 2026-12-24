extends Node3D

const Models = preload("res://src/models.gd")
var imported: ArrayMesh
var accent_color := Color("174cba")

# Une série d'instances par forme. Les dimensions sont en cases de terrain.
var batches := {}
var meshes := {}
var frame := Transform3D.IDENTITY
var shapes := {}
var material := StandardMaterial3D.new()


func _init() -> void:
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 0.94
	shapes.box = BoxMesh.new()
	shapes.ball = solid([0.0,0.39,0.5,0.36,0.0],[-0.5,-0.32,0.0,0.35,0.5],8)
	shapes.cone = solid([0.0,0.5,0.0],[-0.5,-0.5,0.5],8)
	shapes.drum = solid([0.0,0.5,0.5,0.0],[-0.5,-0.5,0.5,0.5],10)
	shapes.roof = solid([0.0,0.707,0.0],[-0.5,-0.5,0.5],4)
	shapes.coat = solid([0.0,0.5,0.32,0.0],[-0.5,-0.5,0.5,0.5],8)


func face(st: SurfaceTool,a: Vector3,b: Vector3,c: Vector3) -> void:
	var n := (c-a).cross(b-a)
	if n.length_squared() < 0.000001:
		return
	st.set_normal(n.normalized())
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)


func solid(r: Array, y: Array, sides: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in sides:
		var angle := TAU*(i+0.5)/sides
		var p := Vector3(cos(angle),0,sin(angle))
		var q := p.rotated(Vector3.UP,-TAU/sides)
		for j in range(1,r.size()):
			var a := p*float(r[j-1])+Vector3.UP*float(y[j-1])
			var b := q*float(r[j-1])+Vector3.UP*float(y[j-1])
			var c := q*float(r[j])+Vector3.UP*float(y[j])
			var d := p*float(r[j])+Vector3.UP*float(y[j])
			face(st,a,b,c)
			face(st,a,c,d)
	return st.commit()


func part(shape: String,p: Vector3,dimensions: Vector3,color: Color,angles := Vector3.ZERO) -> void:
	if not batches.has(shape):
		batches[shape] = []
	var basis := Basis.from_euler(angles)*Basis.from_scale(dimensions)
	batches[shape].append([frame*Transform3D(basis,p),color])


func box(p: Vector3,d: Vector3,c: Color,rot := Vector3.ZERO) -> void:
	part("box",p,d,c,rot)


func bake() -> void:
	for key in batches:
		var items: Array = batches[key]
		var mesh := MultiMesh.new()
		mesh.transform_format = MultiMesh.TRANSFORM_3D
		mesh.use_colors = true
		mesh.mesh = shapes[key]
		mesh.instance_count = items.size()
		for i in items.size():
			mesh.set_instance_transform(i,items[i][0])
			mesh.set_instance_color(i,items[i][1])
		var node := MultiMeshInstance3D.new()
		node.multimesh = mesh
		meshes[key] = mesh
		if not Models.catalog.nature.has(key):
			node.material_override = material
		add_child(node)
	batches.clear()


func at(p: Vector3, yaw := 0.0) -> void:
	frame = Transform3D(Basis(Vector3.UP,yaw),p)
