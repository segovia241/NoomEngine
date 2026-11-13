extends Resource
class_name region_entity

@export var region_name: String
@export var region_display_name: String
@export var region_description: String
@export var locations: Array[location_entity] = []
@export var groups: Array[group_map_entity] = []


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


func get_locations() -> Array[location_entity]:
	return locations


func set_locations(value: Array[location_entity]) -> void:
	locations = value


func get_groups() -> Array[group_map_entity]:
	return groups


func set_groups(value: Array[group_map_entity]) -> void:
	groups = value

func add_location(value: location_entity) -> void:
	if value == null:
		return

	if locations.has(value):
		return

	locations.append(value)


func add_group(value: group_map_entity) -> void:
	if value == null:
		return

	if groups.has(value):
		return

	groups.append(value)
