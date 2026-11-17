class_name PCStorage
extends RefCounted
## Cajas del PC (el sistema de almacenamiento): `box_count` cajas de `box_size` casillas (B2W2:
## 24 cajas de 30, en 6 × 5). Cada casilla es un PartyPokemon o null. Se guarda con la partida
## (PlayerData.storage). La pantalla es StorageScreen (scenes/storage/storage_screen.tscn).
##
##   var pc := PlayerData.current.storage
##   pc.deposit(pkmn)                 # en el primer hueco libre (desde la caja actual)
##   pc.get_at(0, 5); pc.set_at(0, 5, pkmn)

const DEFAULT_BOXES := 24
const DEFAULT_SIZE := 30

var box_size := DEFAULT_SIZE
## [{"name": String ("" = «Caja N»), "slots": Array}]
var boxes: Array = []
## Caja que se abre al entrar.
var current_box := 0


func _init(count: int = DEFAULT_BOXES, size: int = DEFAULT_SIZE) -> void:
	box_size = size
	for i in count:
		boxes.append(_new_box())


func _new_box() -> Dictionary:
	var slots: Array = []
	slots.resize(box_size)
	return {"name": "", "slots": slots}


func box_count() -> int:
	return boxes.size()


func get_at(box: int, index: int) -> PartyPokemon:
	if box < 0 or box >= boxes.size() or index < 0 or index >= box_size:
		return null
	return boxes[box]["slots"][index]


func set_at(box: int, index: int, p: PartyPokemon) -> void:
	if box >= 0 and box < boxes.size() and index >= 0 and index < box_size:
		boxes[box]["slots"][index] = p


func box_name(box: int) -> String:
	return String(boxes[box].get("name", "")) if box >= 0 and box < boxes.size() else ""


func set_box_name(box: int, name: String) -> void:
	if box >= 0 and box < boxes.size():
		boxes[box]["name"] = name


## Primer hueco libre desde `from_box` (y luego en las siguientes). Vector2i(-1, -1) si está lleno.
func first_free(from_box: int = 0) -> Vector2i:
	for k in boxes.size():
		var b := (from_box + k) % boxes.size()
		for i in box_size:
			if boxes[b]["slots"][i] == null:
				return Vector2i(b, i)
	return Vector2i(-1, -1)


## Deja un Pokémon en el primer hueco libre. Devuelve dónde (o (-1, -1) si no cabe).
func deposit(p: PartyPokemon, from_box: int = -1) -> Vector2i:
	var at := first_free(current_box if from_box < 0 else from_box)
	if at.x >= 0:
		set_at(at.x, at.y, p)
	return at


## Pokémon en todas las cajas.
func count() -> int:
	var n := 0
	for b in boxes:
		for s in b["slots"]:
			if s != null:
				n += 1
	return n


func box_used(box: int) -> int:
	var n := 0
	for s in boxes[box]["slots"]:
		if s != null:
			n += 1
	return n


func to_dict() -> Dictionary:
	var out: Array = []
	for b in boxes:
		var slots: Array = []
		for s in b["slots"]:
			slots.append((s as PartyPokemon).to_dict() if s != null else null)
		out.append({"name": b["name"], "slots": slots})
	return {"box_size": box_size, "current_box": current_box, "boxes": out}


static func from_dict(d: Dictionary) -> PCStorage:
	var size := int(d.get("box_size", DEFAULT_SIZE))
	var list: Array = d.get("boxes", [])
	var pc := PCStorage.new(maxi(list.size(), DEFAULT_BOXES) if not list.is_empty() else DEFAULT_BOXES, size)
	for i in list.size():
		var b: Dictionary = list[i]
		pc.boxes[i]["name"] = String(b.get("name", ""))
		var slots: Array = b.get("slots", [])
		for j in mini(slots.size(), size):
			if slots[j] is Dictionary:
				pc.boxes[i]["slots"][j] = PartyPokemon.from_dict(slots[j])
	pc.current_box = clampi(int(d.get("current_box", 0)), 0, pc.boxes.size() - 1)
	return pc
