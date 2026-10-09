extends Resource
class_name layout_entity


@export var layout_name: String
@export var size_map: Vector2i = Vector2i(20, 15)

@export_file("*.tscn")
var scene_path: String


func get_layout_name() -> String:
	return layout_name


func set_layout_name(value: String) -> void:
	layout_name = value


func get_size_map() -> Vector2i:
	return size_map


func set_size_map(value: Vector2i) -> void:
	size_map = value


func get_map_width() -> int:
	return size_map.x


func get_map_height() -> int:
	return size_map.y


func set_map_width(value: int) -> void:
	size_map.x = value


func set_map_height(value: int) -> void:
	size_map.y = value


func get_scene_path() -> String:
	return scene_path


func set_scene_path(value: String) -> void:
	scene_path = value
