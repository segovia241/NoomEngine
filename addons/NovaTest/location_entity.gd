extends Resource
class_name location_entity

@export var location_name: String
@export var location_display_name: String
@export var location_description: String
@export var region: region_entity


func get_location_name() -> String:
	return location_name


func set_location_name(value: String) -> void:
	location_name = value


func get_location_display_name() -> String:
	return location_display_name


func set_location_display_name(value: String) -> void:
	location_display_name = value


func get_location_description() -> String:
	return location_description


func set_location_description(value: String) -> void:
	location_description = value


func get_region() -> region_entity:
	return region


func set_region(value: region_entity) -> void:
	region = value
