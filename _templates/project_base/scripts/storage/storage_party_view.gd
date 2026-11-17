@tool
class_name StoragePartyView
extends PanelContainer
## El equipo junto a las cajas (scenes/storage/storage_party_view.tscn): título (%Title, clave
## STORAGE_PARTY del CSV) y sus casillas en %Grid (`columns` columnas; 6 casillas).

@export var slot_scene: PackedScene = preload("res://scenes/storage/storage_slot.tscn")
@export var columns := 2:
	set(v):
		columns = maxi(1, v)
		if is_node_ready():
			(%Grid as GridContainer).columns = columns
@export var size_max := 6

var slots: Array[StorageSlot] = []


func _ready() -> void:
	(%Grid as GridContainer).columns = columns
	(%Title as Label).text = tr("STORAGE_PARTY")


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		(%Title as Label).text = tr("STORAGE_PARTY")


func show_party(party: Array) -> void:
	var grid: GridContainer = %Grid
	while slots.size() < size_max:
		var s: StorageSlot = slot_scene.instantiate()
		grid.add_child(s)
		slots.append(s)
	for i in slots.size():
		slots[i].setup(party[i] if i < party.size() else null)
		slots[i].where = {"area": "party", "index": i}


func slot(i: int) -> StorageSlot:
	return slots[i] if i >= 0 and i < slots.size() else null
