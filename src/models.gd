extends RefCounted

static var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/modeles.json"))
static var cache := {}


static func heraldry(nation: Dictionary) -> Color:
	return Color.from_string(nation.get("color",catalog.palette.get(nation.get("id",""),"437ade")),Color.BLUE)


# Un modèle statique est réuni en un seul maillage pour toutes les instances.
static func mesh(path: String) -> ArrayMesh:
	if cache.has(path):
		return cache[path]
	if not ResourceLoader.exists(path):
		push_warning("Modèle absent : "+path)
		return null
	var scene := load(path) as PackedScene
	if scene == null:
		return null
	var root := scene.instantiate()
	var parts := root.find_children("*","MeshInstance3D",true,false)
	if root is MeshInstance3D:
		parts.append(root)
	var result := ArrayMesh.new()
	for part in parts:
		if not part.mesh:
			continue
		var t: Transform3D = part.transform
		var parent = part.get_parent()
		while parent is Node3D:
			t = parent.transform*t
			parent = parent.get_parent()
		for i in part.mesh.get_surface_count():
			var surface := SurfaceTool.new()
			surface.append_from(part.mesh,i,t)
			var mat := part.get_active_material(i) as StandardMaterial3D
			if mat:
				prepare(mat,path)
			if mat and mat.resource_name.begins_with("leafs"):
				var leaves := ShaderMaterial.new()
				leaves.shader = preload("res://src/foliage.gdshader")
				leaves.set_shader_parameter("foliage",mat.albedo_color)
				surface.set_material(leaves)
			else:
				surface.set_material(mat)
			surface.commit(result)
	root.free()
	if result.get_surface_count() == 0:
		return null
	cache[path] = result
	return result


static func prepare(mat: StandardMaterial3D, path: String) -> void:
	if mat.albedo_texture:
		var img := mat.albedo_texture.get_image()
		if not img.has_mipmaps() and img.generate_mipmaps() == OK:
			mat.albedo_texture = ImageTexture.create_from_image(img)
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if "/nature/" in path:
		var color: String = {"grass":"658540","leafsDark":"255947","leafsGreen":"679438",
			"woodBarkDark":"583718","woodBark":"85502d"}.get(mat.resource_name,"767575")
		if "pineTallA" in path and mat.resource_name == "leafsDark":
			color = "42733b"
		if "rock_large" in path:
			color = "808487" if mat.resource_name == "grass" else "aaa7a1"
		if "ground_grass" in path:
			color = "526539"
		mat.albedo_color = Color(color)


static func fit(source: ArrayMesh, extent: float, vertical: bool) -> Transform3D:
	var bounds := source.get_aabb()
	var span := bounds.size.y if vertical else maxf(bounds.size.x,bounds.size.z)
	var factor := extent/maxf(0.001,span)
	var base := bounds.get_center()
	base.y = bounds.position.y
	return Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*factor),-base*factor)


static func attach(parent: Node3D, key: String, offset := Vector3.ZERO, yaw := -0.5) -> bool:
	var spec: Array = catalog.buildings[key]
	var source := mesh(spec[0])
	if source == null:
		return false
	var node := MeshInstance3D.new()
	node.mesh = source
	node.transform = Transform3D(Basis(Vector3.UP,yaw),offset)*fit(source,spec[1],false)
	parent.add_child(node)
	return true


static func soldier(kind: String, accent: Color, elite: bool) -> ArrayMesh:
	var spec: Array = catalog.units[kind]
	var key := kind+accent.to_html()+str(elite)
	if cache.has(key):
		return cache[key]
	var source := mesh(spec[0])
	if source == null:
		return null
	var result := ArrayMesh.new()
	var t := fit(source,spec[1],true)
	for i in source.get_surface_count():
		var old := source.surface_get_material(i) as StandardMaterial3D
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://src/cloth.gdshader")
		mat.set_shader_parameter("team",accent)
		mat.set_shader_parameter("height",float(spec[1]))
		mat.set_shader_parameter("mounted",kind == "rider")
		mat.set_shader_parameter("worker",kind == "worker")
		mat.set_shader_parameter("archer",kind == "bow")
		mat.set_shader_parameter("elite",elite)
		if old:
			mat.set_shader_parameter("dye",old.albedo_color)
			mat.set_shader_parameter("metal",old.metallic)
			mat.set_shader_parameter("rough",old.roughness)
			if old.albedo_texture:
				mat.set_shader_parameter("fabric",old.albedo_texture)
		var surface := SurfaceTool.new()
		surface.append_from(source,i,t)
		surface.set_material(mat)
		surface.commit(result)
	if kind == "worker":
		disc(result,Vector3(0,1.01,0),0.179,0.038,Color("c18a32"))
		disc(result,Vector3(0,1.054,0),0.11,0.086,Color("f6c361"))
	elif kind in ["guard","rider"]:
		var center := Vector3(-0.21,0.56,0.138) if kind == "guard" else Vector3(-0.255,1.06,0.11)
		for i in 3:
			disc(result,center+Vector3(0,0,0.025*i),[0.206,0.182,0.056][i],0.042,[Color("ab772e"),accent,Color("ecb957")][i],true)
	cache[key] = result
	return result


static func disc(result: ArrayMesh, center: Vector3, radius: float, thickness: float, color: Color, shield := false) -> void:
	var ring := CylinderMesh.new()
	ring.radial_segments = 12
	ring.rings = 0
	ring.top_radius = radius
	ring.bottom_radius = radius
	ring.height = thickness
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	var part := SurfaceTool.new()
	var basis := Basis(Vector3.RIGHT,PI/2) if shield else Basis.IDENTITY
	part.append_from(ring,0,Transform3D(basis,center))
	part.set_material(mat)
	part.commit(result)
