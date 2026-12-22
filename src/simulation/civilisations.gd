extends RefCounted

const PATH := "res://data/civilisations/"


static func catalog() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	var files := DirAccess.get_files_at(PATH)
	files.sort()
	for file in files:
		if file.get_extension() != "json":
			continue
		var data = JSON.parse_string(FileAccess.get_file_as_string(PATH+file))
		if not data is Dictionary or not valid(data):
			push_warning("Civilisation invalide ignorée : "+file)
			continue
		data.id = file.get_basename()
		list.append(data)
	return list


static func whole(value: Variant, minimum := 0) -> bool:
	return (value is float or value is int) and value >= minimum and int(value) == value


static func valid(data: Dictionary) -> bool:
	if not data.has_all(["name","color","bonus","unit","building","tech"]):
		return false
	if not data.bonus is Dictionary or not data.name is String or not data.color is String:
		return false
	for group in ["unit","building","tech"]:
		var rule = data[group]
		if not rule is Dictionary or not rule.get("name") is String or not rule.get("cost") is Dictionary:
			return false
		if not whole(rule.get("ticks"),1) or not whole(rule.get("age"),1) or rule.age > 4:
			return false
	const RESOURCES := ["food","gold","stone","wood"]
	for amounts in [data.bonus,data.unit.cost,data.building.cost,data.tech.cost]:
		for key in amounts:
			if key not in RESOURCES or not whole(amounts[key]):
				return false
	for stat in ["hp","damage","delay","reach","stride"]:
		if not whole(data.unit.get(stat),1):
			return false
	if data.unit.stride > 1024 or not whole(data.unit.get("vs_tower",1),1):
		return false
	if not data.building.get("accepts") is Array or not whole(data.building.get("beds")):
		return false
	for resource in data.building.accepts:
		if resource not in RESOURCES:
			return false
	var active := false
	for stat in ["reach","damage","armor"]:
		if not whole(data.tech.get(stat,0)):
			return false
		active = active or data.tech.get(stat,0) > 0
	return active and data.unit.get("family") is String and (
		data.unit.get("model") in ["guard","rider","bow"]) and (
		data.building.get("model") in ["dome","gable"]) and (
		data.building.get("effect") is String and data.tech.get("effect") is String) and (
		data.tech.get("target","") in ["","guard","rider","bow","engine"])
