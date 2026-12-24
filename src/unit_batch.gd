extends MultiMeshInstance3D

# Un lot par pièce animée, modèle et camp. Les pivots ne portent aucun maillage.
var pivots: Array[Node3D] = []
var detailed: ArrayMesh
var distant: ArrayMesh


func setup(model) -> void:
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	if model.imported:
		multimesh.use_custom_data = true
		detailed = model.imported
		distant = simplify(detailed)
		multimesh.mesh = detailed
		gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC
		return
	detailed = combine(model,false)
	distant = combine(model,true)
	multimesh.mesh = detailed
	material_override = model.material
	gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC


func simplify(source: ArrayMesh) -> ArrayMesh:
	var importer := ImporterMesh.new()
	for i in source.get_surface_count():
		importer.add_surface(Mesh.PRIMITIVE_TRIANGLES,source.surface_get_arrays(i))
	importer.generate_lods(35,60,[])
	var result := ArrayMesh.new()
	for i in importer.get_surface_count():
		var data := importer.get_surface_arrays(i)
		if importer.get_surface_lod_count(i) > 0:
			data[Mesh.ARRAY_INDEX] = importer.get_surface_lod_indices(i,0)
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
		result.surface_set_material(i,source.surface_get_material(i))
	return result


func combine(model, coarse: bool) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for key in model.meshes:
		var pieces: MultiMesh = model.meshes[key]
		var shape := pieces.mesh
		if coarse and key in ["coat","ball","drum"]:
			shape = model.solid([0.0,0.5,0.4,0.0],[-0.48,-0.36,0.37,0.48],5)
		var data := shape.surface_get_arrays(0)
		var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
		var indices: PackedInt32Array = data[Mesh.ARRAY_INDEX] if data[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		for i in pieces.instance_count:
			var t := pieces.get_instance_transform(i)
			var n := t.basis.inverse().transposed()
			surface.set_color(pieces.get_instance_color(i))
			for j in (points.size() if indices.is_empty() else indices.size()):
				var k := j if indices.is_empty() else indices[j]
				surface.set_normal((n*normals[k]).normalized())
				surface.add_vertex(t*points[k])
	surface.index()
	return surface.commit()


func update_instances(coarse: bool, area: Rect2) -> void:
	var mesh := distant if coarse else detailed
	if multimesh.mesh != mesh:
		multimesh.mesh = mesh
	if multimesh.instance_count < pivots.size():
		multimesh.instance_count = maxi(pivots.size(),multimesh.instance_count*2)
	var count := 0
	for pivot in pivots:
		if not pivot.is_visible_in_tree():
			continue
		var t := pivot.global_transform
		if area.has_point(Vector2(t.origin.x,t.origin.z)):
			multimesh.set_instance_transform(count,t)
			if multimesh.use_custom_data:
				multimesh.set_instance_custom_data(count,Color(pivot.get_meta("step",0.0),0,0,0))
			count += 1
	multimesh.visible_instance_count = count
