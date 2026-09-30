@tool
class_name NovaTestResource
extends Resource


@export var display_name: String = "Sin nombre"
@export var version: int = 1
@export var tags: PackedStringArray = PackedStringArray()
@export var data: Dictionary = {}


func _init() -> void:
	# Valor por defecto útil
	if display_name == "Sin nombre":
		display_name = "NovaTest %d" % version


func describe() -> String:
	return "[%s v%d] tags=%s" % [display_name, version, str(tags)]


func add_tag(tag: String) -> void:
	if not tags.has(tag):
		tags.append(tag)


func to_dict() -> Dictionary:
	return {
		"display_name": display_name,
		"version": version,
		"tags": Array(tags),
		"data": data.duplicate(true),
	}


static func from_dict(d: Dictionary) -> NovaTestResource:
	var res := NovaTestResource.new()
	res.display_name = d.get("display_name", "Sin nombre")
	res.version = d.get("version", 1)
	res.tags = PackedStringArray(d.get("tags", []))
	res.data = d.get("data", {})
	return res


func save_to(path: String) -> Error:
	return ResourceSaver.save(self, path)


static func load_from(path: String) -> NovaTestResource:
	if not ResourceLoader.exists(path):
		return null
	return ResourceLoader.load(path) as NovaTestResource
