extends Resource
class_name map_entity


@export var map_name: String
@export var region: region_entity
@export var layout: layout_entity
@export var group: group_map_entity
@export var location: location_entity

@export_file("*.png", "*.jpg", "*.jpeg", "*.webp")
var preview_image_path: String


func get_map_name() -> String:
	return map_name


func set_map_name(value: String) -> void:
	map_name = value


func get_region() -> region_entity:
	return region


func set_region(value: region_entity) -> void:
	region = value


func get_layout() -> layout_entity:
	return layout


func set_layout(value: layout_entity) -> void:
	layout = value


func get_group() -> group_map_entity:
	return group


func set_group(value: group_map_entity) -> void:
	group = value


func get_location() -> location_entity:
	return location


func set_location(value: location_entity) -> void:
	location = value


func get_preview_image_path() -> String:
	return preview_image_path


func set_preview_image_path(value: String) -> void:
	preview_image_path = value
