extends Resource
class_name region_entity

@export var region_name: String
@export var region_display_name: String
@export var region_description: String

func get_region_name() -> String:
	return region_name

func set_region_name(value: String) -> void:
	region_name = value

func get_region_display_name() -> String:
	return region_display_name

func set_region_display_name(value: String) -> void:
	region_display_name = value

func get_region_description() -> String:
	return region_description

func set_region_description(value: String) -> void:
	region_description = value
