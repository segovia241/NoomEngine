class_name PlayerBag
extends RefCounted
## La mochila del jugador (PokemonBag de Essentials / bag.c de pokeemerald): un bolsillo por
## tipo de objeto (GameItem.pocket) con huecos {id, cantidad}, objetos registrados para Select,
## favoritos y la posición del cursor de cada bolsillo.

signal changed

const POCKET_COUNT := 8
## Máximo por hueco (BAG_MAX_PER_SLOT de Essentials).
const MAX_PER_SLOT := 999
## Modos de orden (Start en la mochila).
enum Sort { MANUAL, NAME, NUMBER, QUANTITY }
const SORT_NAMES := ["Manual", "Nombre", "Número", "Cantidad"]

## pockets[i] = Array de {"id": StringName, "qty": int} (i = bolsillo - 1).
var pockets: Array = []
## Huecos máximos por bolsillo (-1 = sin límite).
var pocket_limits: PackedInt32Array = [-1, -1, -1, -1, -1, -1, -1, -1]
## Objetos registrados (se usan con Select en el mapa).
var registered: Array[StringName] = []
var favorites: Array[StringName] = []
var sort_modes: PackedInt32Array = [0, 0, 0, 0, 0, 0, 0, 0]
## Último bolsillo abierto y cursor/scroll de cada uno (la mochila vuelve donde estaba).
var last_pocket := 1
var cursors: PackedInt32Array = [0, 0, 0, 0, 0, 0, 0, 0]


func _init() -> void:
	clear()


func clear() -> void:
	pockets.clear()
	for i in POCKET_COUNT:
		pockets.append([])
	registered.clear()
	favorites.clear()
	changed.emit()


func pocket_of(item_id: StringName) -> int:
	var it := GameItem.get_item(item_id)
	return clampi(it.pocket, 1, POCKET_COUNT) if it else 1


func slots(pocket: int) -> Array:
	return pockets[clampi(pocket, 1, POCKET_COUNT) - 1]


func quantity(item_id: StringName) -> int:
	var total := 0
	for s in slots(pocket_of(item_id)):
		if s["id"] == item_id:
			total += int(s["qty"])
	return total


func has(item_id: StringName, qty: int = 1) -> bool:
	return quantity(item_id) >= qty


## ¿No hay ningún objeto en ningún bolsillo?
func is_empty() -> bool:
	for p in range(1, POCKET_COUNT + 1):
		if not slots(p).is_empty():
			return false
	return true


## ¿Cabe? (sin añadir)
func can_add(item_id: StringName, qty: int = 1) -> bool:
	if GameItem.get_item(item_id) == null or qty <= 0:
		return false
	var pocket := pocket_of(item_id)
	var room := 0
	for s in slots(pocket):
		if s["id"] == item_id:
			room += MAX_PER_SLOT - int(s["qty"])
	var limit := pocket_limits[pocket - 1]
	var free_slots := (limit - slots(pocket).size()) if limit >= 0 else 1 << 20
	room += maxi(0, free_slots) * MAX_PER_SLOT
	return room >= qty


## Añade objetos. Devuelve false (y no añade nada) si no caben o el objeto no existe.
func add(item_id: StringName, qty: int = 1) -> bool:
	if not can_add(item_id, qty):
		return false
	var list := slots(pocket_of(item_id))
	for s in list:
		if qty <= 0:
			break
		if s["id"] == item_id and int(s["qty"]) < MAX_PER_SLOT:
			var n := mini(qty, MAX_PER_SLOT - int(s["qty"]))
			s["qty"] = int(s["qty"]) + n
			qty -= n
	while qty > 0:
		var n := mini(qty, MAX_PER_SLOT)
		list.append({"id": item_id, "qty": n})
		qty -= n
	_resort(pocket_of(item_id))
	changed.emit()
	return true


## Quita objetos. Devuelve false (y no quita nada) si no hay suficientes.
func remove(item_id: StringName, qty: int = 1) -> bool:
	if qty <= 0 or not has(item_id, qty):
		return false
	var list := slots(pocket_of(item_id))
	for i in range(list.size() - 1, -1, -1):
		if qty <= 0:
			break
		var s: Dictionary = list[i]
		if s["id"] != item_id:
			continue
		var n := mini(qty, int(s["qty"]))
		s["qty"] = int(s["qty"]) - n
		qty -= n
		if int(s["qty"]) <= 0:
			list.remove_at(i)
	if not has(item_id):
		registered.erase(item_id)
	changed.emit()
	return true


func is_registered(item_id: StringName) -> bool:
	return registered.has(item_id)


func toggle_registered(item_id: StringName) -> void:
	if registered.has(item_id):
		registered.erase(item_id)
	else:
		registered.append(item_id)
	changed.emit()


func is_favorite(item_id: StringName) -> bool:
	return favorites.has(item_id)


func toggle_favorite(item_id: StringName) -> void:
	if favorites.has(item_id):
		favorites.erase(item_id)
	else:
		favorites.append(item_id)
	_resort(pocket_of(item_id))
	changed.emit()


## Cambia el modo de orden de un bolsillo (al siguiente si no se indica).
func cycle_sort(pocket: int, mode: int = -1) -> int:
	var i := clampi(pocket, 1, POCKET_COUNT) - 1
	sort_modes[i] = (sort_modes[i] + 1) % SORT_NAMES.size() if mode < 0 else mode
	_resort(pocket)
	changed.emit()
	return sort_modes[i]


## Mueve un hueco a otra posición (orden manual, Select en pokeemerald).
func move_slot(pocket: int, from: int, to: int) -> void:
	var list := slots(pocket)
	if from < 0 or from >= list.size() or to < 0 or to >= list.size() or from == to:
		return
	var s = list[from]
	list.remove_at(from)
	list.insert(to, s)
	sort_modes[pocket - 1] = Sort.MANUAL
	changed.emit()


## Los favoritos van siempre arriba; el resto según el modo del bolsillo.
func _resort(pocket: int) -> void:
	var mode := sort_modes[pocket - 1]
	var list := slots(pocket)
	var order := {}
	for i in list.size():
		order[list[i]] = i
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var fa := favorites.has(a["id"])
		var fb := favorites.has(b["id"])
		if fa != fb:
			return fa
		match mode:
			Sort.NAME:
				var na := _item_name(a["id"])
				var nb := _item_name(b["id"])
				if na != nb:
					return na.naturalnocasecmp_to(nb) < 0
			Sort.NUMBER:
				if a["id"] != b["id"]:
					return String(a["id"]).naturalnocasecmp_to(String(b["id"])) < 0
			Sort.QUANTITY:
				if a["qty"] != b["qty"]:
					return int(a["qty"]) > int(b["qty"])
		return order[a] < order[b])


func _item_name(item_id: StringName) -> String:
	var it := GameItem.get_item(item_id)
	return it.name if it else String(item_id)


func to_dict() -> Dictionary:
	var p: Array = []
	for list in pockets:
		var l: Array = []
		for s in list:
			l.append([String(s["id"]), int(s["qty"])])
		p.append(l)
	return {"pockets": p, "registered": registered.map(func(x): return String(x)),
		"favorites": favorites.map(func(x): return String(x)), "sort_modes": Array(sort_modes),
		"last_pocket": last_pocket}


func from_dict(d: Dictionary) -> void:
	clear()
	var p: Array = d.get("pockets", [])
	for i in mini(p.size(), POCKET_COUNT):
		for s in p[i]:
			pockets[i].append({"id": StringName(s[0]), "qty": int(s[1])})
	for x in d.get("registered", []):
		registered.append(StringName(x))
	for x in d.get("favorites", []):
		favorites.append(StringName(x))
	var sm: Array = d.get("sort_modes", [])
	for i in mini(sm.size(), POCKET_COUNT):
		sort_modes[i] = int(sm[i])
	last_pocket = int(d.get("last_pocket", 1))
	changed.emit()
