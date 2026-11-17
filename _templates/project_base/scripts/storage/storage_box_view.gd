@tool
class_name StorageBoxView
extends VBoxContainer
## Una caja del PC (scenes/storage/storage_box_view.tscn): cabecera con su nombre y flechas
## (%Header, %BoxName) y la cuadrícula de casillas (%Grid, un GridContainer). Crea las casillas
## con `slot_scene`; `columns` las ordena (B2W2: 6 × 5).

## La cabecera se marca (cursor encima: se cambia de caja con ←/→).
signal header_highlighted(on: bool)

@export var slot_scene: PackedScene = preload("res://scenes/storage/storage_slot.tscn")
@export var columns := 6:
	set(v):
		columns = maxi(1, v)
		if is_node_ready():
			(%Grid as GridContainer).columns = columns
@export var header_style: StyleBox
@export var header_highlight_style: StyleBox

var slots: Array[StorageSlot] = []
var box_index := 0


func _ready() -> void:
	(%Grid as GridContainer).columns = columns
	set_header_highlight(false)


## Crea las casillas (si hace falta) y enseña la caja `index` de `storage`.
func show_box(storage: PCStorage, index: int) -> void:
	box_index = index
	_ensure_slots(storage.box_size)
	for i in slots.size():
		slots[i].setup(storage.get_at(index, i))
		slots[i].where = {"area": "box", "box": index, "index": i}
	var name := storage.box_name(index)
	(%BoxName as Label).text = name if not name.is_empty() else tr("STORAGE_BOX") % (index + 1)
	(%Count as Label).text = "%d/%d" % [storage.box_used(index), storage.box_size]


func _ensure_slots(n: int) -> void:
	var grid: GridContainer = %Grid
	while slots.size() < n:
		var s: StorageSlot = slot_scene.instantiate()
		grid.add_child(s)
		slots.append(s)
	while slots.size() > n:
		slots.pop_back().queue_free()


func slot(i: int) -> StorageSlot:
	return slots[i] if i >= 0 and i < slots.size() else null


func set_header_highlight(on: bool) -> void:
	var st: StyleBox = header_highlight_style if on else header_style
	if st != null:
		(%Header as PanelContainer).add_theme_stylebox_override("panel", st)
	header_highlighted.emit(on)
