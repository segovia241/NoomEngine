
extends RefCounted
class_name NovaLayerData

var name_layer: String = ""
var index: int = 0
var unique_id: int = 0
var tile_set_id: String = ""
var tile_set_path: String = ""
var tile_map_data: PackedByteArray = PackedByteArray()
var tile_map_layer: TileMapLayer
var locked: bool = false
## Nombre con el que la capa existe en el .tscn guardado (para renombrar).
var saved_name: String = ""


func _init(data: Dictionary = {}) -> void:
	name_layer = data.get("name", "")
	index = data.get("index", 0)
	unique_id = data.get("unique_id", 0)
	tile_set_id = data.get("tile_set_id", "")
	tile_set_path = data.get("tile_set_path", "")
	tile_map_data = data.get("tile_map_data", PackedByteArray())


func to_dictionary() -> Dictionary:
	return {
		"name": name_layer,
		"index": index,
		"unique_id": unique_id,
		"tile_set_id": tile_set_id,
		"tile_set_path": tile_set_path,
		"tile_map_data": tile_map_data
	}
