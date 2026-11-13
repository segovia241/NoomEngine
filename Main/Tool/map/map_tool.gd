extends Control
class_name map_tool

@onready var maps_container: VBoxContainer = %MapsContainer

var db_maps_data: db_maps = db_maps.new()
var buttons_maps: Array[option_map_button] = []

func _ready() -> void:
	_load_maps()
	buttons_maps = maps_container.build_map_options(db_maps_data.database_maps)
	pass

func _load_maps() -> void:
	var resources: Array[Resource] = NovaProject.load_resources_from_folder(NovaProject.PATH_MAP)
	var maps: Array[map_entity] = []

	for resource: Resource in resources:
		if resource is map_entity:
			maps.append(resource)

	db_maps_data.database_maps = maps
