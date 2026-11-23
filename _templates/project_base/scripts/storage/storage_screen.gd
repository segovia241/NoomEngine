class_name StorageScreen
extends Control
## Sistema de almacenamiento (PC) (scenes/storage/storage_screen.tscn). Todas sus piezas son
## escenas aparte que se cambian en el editor: la caja (StorageBoxView, con sus StorageSlot), el
## equipo (StoragePartyView), los datos del Pokémon (StorageInfoPanel) y el menú de acciones
## (StorageActionMenu, con botones TranslatedButton). Los textos salen del CSV de idiomas
## (res://translations/nova.csv).
##
## Estados:
##   GRID     moverse por la caja, el equipo y la cabecera (←/→ en la cabecera o L/R: otra caja).
##            A sobre un Pokémon abre ACTION; con uno en la mano, A lo deja (o lo cambia por el que
##            haya) y B lo devuelve. Select coge el de la casilla directamente. B sale.
##            A en la cabecera: ponerle nombre a la caja (NameInputScreen.open_box, como B2W2).
##   ACTION   elegir qué hacer con el Pokémon: Mover, Datos, Mote, Quitar objeto, Liberar, Cancelar
##            (`actions_for` cambia la lista; `on_action` añade las tuyas). Mote abre
##            NameInputScreen.open_pokemon (vacío = sin mote).
##   CONFIRM  Sí / No (liberar).
##   NAMING   la pantalla de nombres está abierta encima (no se hace nada hasta que se cierra).
## No se puede dejar el equipo sin un Pokémon capaz de combatir.
##
##   var pc := StorageScreen.open_overlay(self)
##   pc.closed.connect(func(): ...)

signal opened
signal closed
signal state_changed(state: State)
## El cursor cambia de casilla: area "box" / "party" / "header".
signal cursor_moved(area: String, index: int)
## El Pokémon bajo el cursor (o null).
signal pokemon_hovered(pokemon: PartyPokemon)
signal box_changed(index: int)
signal action_chosen(action: String, pokemon: PartyPokemon)
## Se coge un Pokémon para moverlo / se deja (from y to: {"area", "box", "index"}).
signal pokemon_picked(pokemon: PartyPokemon, from: Dictionary)
signal pokemon_moved(pokemon: PartyPokemon, from: Dictionary, to: Dictionary)
signal pokemon_released(pokemon: PartyPokemon)
signal summary_requested(pokemon: PartyPokemon)
signal item_taken(pokemon: PartyPokemon, item: StringName)
## Se ha cambiado el nombre de una caja ("" = el de por defecto, «Caja N») o el mote de un Pokémon.
signal box_renamed(index: int, name: String)
signal pokemon_renamed(pokemon: PartyPokemon, nickname: String)

enum State { GRID, ACTION, CONFIRM, CLOSED, NAMING }

const DEFAULT_SCENE := "res://scenes/storage/storage_screen.tscn"
const REPEAT_DELAY := 18
const REPEAT_RATE := 5

## Acciones del menú (claves del CSV) para un Pokémon: func(pkmn: PartyPokemon, where: Dictionary)
## -> Array. Vacío: DEFAULT_ACTIONS.
var actions_for: Callable
## Acciones propias: func(action: String, pkmn: PartyPokemon, where: Dictionary) -> bool (true si la
## ha hecho; se llama antes que las de serie).
var on_action: Callable
## ¿Se puede liberar? func(pkmn) -> bool.
var can_release: Callable
## Qué hacer con «Datos»: func(pkmn) -> void (si no, solo emite summary_requested).
var summary_handler: Callable

const DEFAULT_ACTIONS := ["STORAGE_MOVE", "STORAGE_SUMMARY", "STORAGE_NICKNAME", "STORAGE_TAKE_ITEM", "STORAGE_RELEASE", "STORAGE_CANCEL"]

@export_group("Distribución")
## Columnas de la caja (B2W2: 6).
@export var box_columns := 6
## Enseñar el equipo al lado (se llega con → desde la última columna).
@export var show_party := true
## Columnas del equipo.
@export var party_columns := 2
@export_group("Nombres")
## A en la cabecera abre la pantalla de nombres para la caja (B2W2: «Nombre» en el menú de la caja).
@export var allow_box_rename := true
## La opción «Mote» del menú de acciones (no sale con los huevos).
@export var allow_nickname := true
@export_group("Sonidos")
@export var sound_cursor: AudioStream
@export var sound_select: AudioStream
@export var sound_cancel: AudioStream

var state: State = State.CLOSED
var data: PlayerData
var storage: PCStorage
## Dónde está el cursor: "box", "party" o "header".
var area := "box"
var index := 0
## El Pokémon que se lleva en la mano: {"pokemon", "area", "box", "index"} (vacío si no).
var held: Dictionary = {}
var _pending_release: Dictionary = {}
var _prev := 0
var _hold := 0

@onready var box_view: StorageBoxView = %BoxView
@onready var party_view: StoragePartyView = %PartyView
@onready var info_panel: StorageInfoPanel = %InfoPanel
@onready var action_menu: StorageActionMenu = %ActionMenu
@onready var _message: Label = %MessageLabel
@onready var _help: Label = %HelpLabel
@onready var _held_icon: TextureRect = %HeldIcon


static func open_overlay(host: Node, player_data: PlayerData = null, scene_path: String = DEFAULT_SCENE) -> StorageScreen:
	var layer := CanvasLayer.new()
	layer.layer = 30
	host.add_child(layer)
	var pc: StorageScreen = (load(scene_path) as PackedScene).instantiate()
	layer.add_child(pc)
	pc.closed.connect(layer.queue_free)
	pc.open(player_data)
	return pc


## Para NovaScript.register_screen("pc", StorageScreen.open_for_script) (el PC del Centro Pokémon).
static func open_for_script(map: Node, _args: Array) -> Object:
	return open_overlay(map)


func _ready() -> void:
	RpgInput.ensure_actions()
	NovaLanguage.ensure()
	box_view.columns = box_columns
	party_view.columns = party_columns
	party_view.visible = show_party
	action_menu.close()
	action_menu.chosen.connect(_on_action_menu_chosen)
	(%Title as Label).text = tr("STORAGE_TITLE")
	if get_tree().current_scene == self:
		# Abierta sola (F6 o la pestaña Escenas de Nova): la partida guardada o una de ejemplo.
		open.call_deferred(_preview_data())


## Abre con la partida (por defecto la actual).
func open(player_data: PlayerData = null) -> void:
	data = player_data if player_data != null else PlayerData.current
	storage = data.storage
	area = "box"
	index = 0
	held = {}
	_prev = RpgInput.read_held()
	_set_state(State.GRID)
	_refresh_all()
	opened.emit()


func close() -> void:
	if state == State.CLOSED:
		return
	_cancel_held()
	_set_state(State.CLOSED)
	visible = false
	closed.emit()


func _set_state(s: State) -> void:
	state = s
	_help.text = tr({State.GRID: "STORAGE_HELP_HOLD" if not held.is_empty() else "STORAGE_HELP_GRID",
		State.ACTION: "STORAGE_HELP_ACTION", State.CONFIRM: "STORAGE_HELP_ACTION"}.get(s, "STORAGE_HELP_GRID"))
	state_changed.emit(s)


# ---------------------------------------------------------------------------
# Lo que se ve
# ---------------------------------------------------------------------------

func _refresh_all() -> void:
	box_view.show_box(storage, storage.current_box)
	party_view.show_party(data.party)
	_mark_held_origin()
	_update_cursor()


## Casilla bajo el cursor (null en la cabecera).
func current_slot() -> StorageSlot:
	if area == "box":
		return box_view.slot(index)
	if area == "party":
		return party_view.slot(index)
	return null


func pokemon_at(where: Dictionary) -> PartyPokemon:
	if where.get("area") == "box":
		return storage.get_at(int(where["box"]), int(where["index"]))
	if where.get("area") == "party":
		var i := int(where["index"])
		return data.party[i] if i < data.party.size() else null
	return null


func _cursor_where() -> Dictionary:
	if area == "box":
		return {"area": "box", "box": storage.current_box, "index": index}
	return {"area": area, "index": index}


func _update_cursor() -> void:
	for s in box_view.slots:
		s.set_hovered(false)
	for s in party_view.slots:
		s.set_hovered(false)
	box_view.set_header_highlight(area == "header")
	var slot := current_slot()
	if slot != null:
		slot.set_hovered(true)
	var p := pokemon_at(_cursor_where())
	if not held.is_empty():
		info_panel.show_pokemon(held["pokemon"])
	else:
		info_panel.show_pokemon(p)
	_place_held_icon()
	if state == State.GRID:
		_message.text = (tr("STORAGE_HOLDING") % held["pokemon"].display_name()) if not held.is_empty() else ""
	cursor_moved.emit(area, index)
	pokemon_hovered.emit(p)


## El Pokémon que se lleva va dibujado encima de la casilla del cursor.
func _place_held_icon() -> void:
	if held.is_empty():
		_held_icon.visible = false
		return
	var frames := StorageSlot.icon_frames(held["pokemon"])
	_held_icon.texture = frames[0] if not frames.is_empty() else null
	_held_icon.visible = true
	var slot := current_slot()
	var target: Control = slot if slot != null else box_view.get_node("%Header")
	var r := target.get_global_rect()
	_held_icon.global_position = Vector2(r.position.x + r.size.x / 2.0 - _held_icon.size.x / 2.0, r.position.y - _held_icon.size.y * 0.55)


func _mark_held_origin() -> void:
	for s in box_view.slots + party_view.slots:
		var w: Dictionary = s.where
		var on: bool = not held.is_empty() and w.get("area") == held["area"] and int(w.get("index", -1)) == int(held["index"]) \
			and (w.get("area") != "box" or int(w.get("box", -1)) == int(held.get("box", -1)))
		s.set_picked(on)


# ---------------------------------------------------------------------------
# Entrada
# ---------------------------------------------------------------------------

func _physics_process(_d: float) -> void:
	if state == State.CLOSED:
		return
	var h := RpgInput.read_held()
	var keys := h & ~_prev
	var dirs := RpgInput.UP | RpgInput.DOWN | RpgInput.LEFT | RpgInput.RIGHT
	if h & dirs and h == _prev:
		_hold += 1
		if _hold > REPEAT_DELAY and (_hold - REPEAT_DELAY) % REPEAT_RATE == 0:
			keys |= h & dirs
	else:
		_hold = 0
	_prev = h
	if keys == 0:
		return
	match state:
		State.GRID:
			_grid_input(keys)
		State.ACTION, State.CONFIRM:
			_menu_input(keys)


func _grid_input(keys: int) -> void:
	if keys & RpgInput.L:
		change_box(-1)
	elif keys & RpgInput.R:
		change_box(1)
	elif keys & (RpgInput.UP | RpgInput.DOWN | RpgInput.LEFT | RpgInput.RIGHT):
		_move_cursor(keys)
	elif keys & RpgInput.A:
		_on_accept()
	elif keys & RpgInput.SELECT and held.is_empty():
		if pokemon_at(_cursor_where()) != null:
			pick_up()
	elif keys & RpgInput.B:
		if not held.is_empty():
			_cancel_held()
			_play(sound_cancel)
		else:
			_play(sound_cancel)
			close()


func _move_cursor(keys: int) -> void:
	var cols := box_columns
	var rows := ceili(float(storage.box_size) / cols)
	var pcols := party_columns
	var before := [area, index]
	match area:
		"header":
			if keys & RpgInput.LEFT:
				change_box(-1)
				return
			if keys & RpgInput.RIGHT:
				change_box(1)
				return
			if keys & RpgInput.DOWN:
				area = "box"
				index = clampi(index, 0, cols - 1)
		"box":
			var c := index % cols
			var r := index / cols
			if keys & RpgInput.UP:
				if r == 0:
					area = "header"
				else:
					index -= cols
			elif keys & RpgInput.DOWN and r < rows - 1:
				index = mini(index + cols, storage.box_size - 1)
			elif keys & RpgInput.LEFT and c > 0:
				index -= 1
			elif keys & RpgInput.RIGHT:
				if c < cols - 1:
					index += 1
				elif show_party:
					# A la fila del equipo que queda a la misma altura, primera columna.
					area = "party"
					var prows := ceili(float(party_view.size_max) / pcols)
					index = mini(int(float(r) / rows * prows) * pcols, party_view.size_max - 1)
		"party":
			var pc := index % pcols
			var pr := index / pcols
			var prow_count := ceili(float(party_view.size_max) / pcols)
			if keys & RpgInput.UP and pr > 0:
				index -= pcols
			elif keys & RpgInput.DOWN and pr < prow_count - 1:
				index = mini(index + pcols, party_view.size_max - 1)
			elif keys & RpgInput.RIGHT and pc < pcols - 1:
				index += 1
			elif keys & RpgInput.LEFT:
				if pc > 0:
					index -= 1
				else:
					area = "box"
					var row := mini(int(float(pr) / prow_count * rows), rows - 1)
					index = row * cols + cols - 1
	if [area, index] != before:
		_play(sound_cursor)
		_update_cursor()


func change_box(step: int) -> void:
	storage.current_box = (storage.current_box + step + storage.box_count()) % storage.box_count()
	box_view.show_box(storage, storage.current_box)
	_mark_held_origin()
	_play(sound_cursor)
	_update_cursor()
	box_changed.emit(storage.current_box)


func _on_accept() -> void:
	if area == "header":
		if allow_box_rename and held.is_empty():
			_play(sound_select)
			rename_box()
		return
	var where := _cursor_where()
	if not held.is_empty():
		place_held(where)
		return
	var p := pokemon_at(where)
	if p == null:
		return
	_play(sound_select)
	var actions: Array = actions_for.call(p, where) if actions_for.is_valid() else DEFAULT_ACTIONS
	if not allow_nickname or p.is_egg():
		actions = actions.filter(func(a) -> bool: return a != "STORAGE_NICKNAME")
	action_menu.open(actions, "STORAGE_WHAT", [p.display_name()])
	_place_menu.call_deferred()
	_set_state(State.ACTION)


## El menú crece hacia arriba desde la barra de abajo (quepan las opciones que quepan).
func _place_menu() -> void:
	action_menu.reset_size()
	var bottom := (get_node("Bottom") as Control).position.y
	action_menu.position.y = bottom - action_menu.size.y - 4.0


func _menu_input(keys: int) -> void:
	if keys & RpgInput.UP:
		action_menu.move(-1)
		_play(sound_cursor)
	elif keys & RpgInput.DOWN:
		action_menu.move(1)
		_play(sound_cursor)
	elif keys & RpgInput.A:
		_on_action_menu_chosen(action_menu.current())
	elif keys & RpgInput.B:
		_play(sound_cancel)
		_back_to_grid()


func _back_to_grid() -> void:
	action_menu.close()
	_pending_release = {}
	_set_state(State.GRID)
	_update_cursor()


# ---------------------------------------------------------------------------
# Acciones
# ---------------------------------------------------------------------------

func _on_action_menu_chosen(action: String) -> void:
	if state == State.CONFIRM:
		if action == "STORAGE_YES":
			_do_release()
		else:
			_back_to_grid()
		return
	var where := _cursor_where()
	var p := pokemon_at(where)
	_play(sound_select)
	action_chosen.emit(action, p)
	if on_action.is_valid() and bool(on_action.call(action, p, where)):
		_back_to_grid()
		return
	match action:
		"STORAGE_MOVE":
			_back_to_grid()
			pick_up()
		"STORAGE_SUMMARY":
			summary_requested.emit(p)
			if summary_handler.is_valid():
				summary_handler.call(p)
			_back_to_grid()
		"STORAGE_NICKNAME":
			_back_to_grid()
			rename_pokemon(where)
		"STORAGE_TAKE_ITEM":
			_back_to_grid()
			take_item(where)
		"STORAGE_RELEASE":
			if can_release.is_valid() and not bool(can_release.call(p)):
				_back_to_grid()
				return
			if where["area"] == "party" and not _party_ok_without(int(where["index"])):
				_back_to_grid()
				_message.text = tr("STORAGE_LAST")
				return
			_pending_release = where
			action_menu.open(["STORAGE_NO", "STORAGE_YES"], "STORAGE_CONFIRM_RELEASE", [p.display_name()])
			_place_menu.call_deferred()
			_set_state(State.CONFIRM)
		_:
			_back_to_grid()


## Coge el Pokémon del cursor para moverlo.
func pick_up() -> void:
	var where := _cursor_where()
	var p := pokemon_at(where)
	if p == null:
		return
	held = where.duplicate()
	held["pokemon"] = p
	_mark_held_origin()
	_set_state(State.GRID)
	_update_cursor()
	pokemon_picked.emit(p, where)


## Deja el Pokémon que se lleva en `to` (si hay otro, se cambian el sitio).
func place_held(to: Dictionary) -> void:
	if held.is_empty():
		return
	var from := {"area": held["area"], "box": held.get("box", -1), "index": held["index"]}
	var p: PartyPokemon = held["pokemon"]
	if from.get("area") == to.get("area") and int(from["index"]) == int(to["index"]) \
			and (to["area"] != "box" or int(from["box"]) == int(to["box"])):
		_cancel_held()
		return
	if not _swap(from, to):
		_message.text = tr("STORAGE_LAST")
		return
	held = {}
	_play(sound_select)
	_refresh_all()
	_set_state(State.GRID)
	pokemon_moved.emit(p, from, to)


## Intercambia lo que hay en dos sitios (el equipo no deja huecos). false si el equipo se quedaría
## sin un Pokémon capaz de combatir.
func _swap(a: Dictionary, b: Dictionary) -> bool:
	var pa := pokemon_at(a)
	var pb := pokemon_at(b)
	var party := data.party.duplicate()
	var boxes := {}   # [box, index] -> pkmn
	var put := func(w: Dictionary, p: PartyPokemon) -> void:
		if w["area"] == "box":
			boxes[[int(w["box"]), int(w["index"])]] = p
		else:
			var i := int(w["index"])
			if i < party.size():
				party[i] = p
			elif p != null:
				party.append(p)
	put.call(a, pb)
	put.call(b, pa)
	party = party.filter(func(x) -> bool: return x != null)
	var ok := false
	for p in party:
		if not (p as PartyPokemon).is_fainted() and not (p as PartyPokemon).is_egg():
			ok = true
	if not ok:
		return false
	data.party.assign(party)
	for k in boxes:
		storage.set_at(k[0], k[1], boxes[k])
	return true


func _cancel_held() -> void:
	held = {}
	_mark_held_origin()
	if state != State.CLOSED:
		_set_state(State.GRID)
		_update_cursor()


func _party_ok_without(i: int) -> bool:
	for j in data.party.size():
		if j != i and not data.party[j].is_fainted() and not data.party[j].is_egg():
			return true
	return false


func _do_release() -> void:
	var where := _pending_release
	var p := pokemon_at(where)
	action_menu.close()
	_pending_release = {}
	if p != null:
		if where["area"] == "box":
			storage.set_at(int(where["box"]), int(where["index"]), null)
		else:
			data.party.remove_at(int(where["index"]))
		_refresh_all()
		var name := p.display_name()
		_set_state(State.GRID)
		_message.text = tr("STORAGE_RELEASED") % [name, name]
		pokemon_released.emit(p)
	else:
		_set_state(State.GRID)


## Ponerle nombre a una caja (la actual si `box` < 0) con la pantalla de nombres de B2W2
## (NameInputScreen.open_box: icono de caja, 8 letras, empieza con su nombre; vacío = se queda como
## estaba). Devuelve la pantalla (o null si no hay).
func rename_box(box: int = -1) -> NameInputScreen:
	if box < 0:
		box = storage.current_box
	var s := NameInputScreen.open_box(self, storage, box)
	_wait_naming(s, func(_n: String) -> void:
		var n := storage.box_name(box)
		box_view.show_box(storage, storage.current_box)
		box_renamed.emit(box, n))
	return s


## Cambiar el mote del Pokémon de `where` (el del cursor si está vacío) con la pantalla de nombres
## (NameInputScreen.open_pokemon: su icono y su especie; vacío = sin mote).
func rename_pokemon(where: Dictionary = {}) -> NameInputScreen:
	if where.is_empty():
		where = _cursor_where()
	var p := pokemon_at(where)
	if p == null or p.is_egg():
		return null
	var s := NameInputScreen.open_pokemon(self, p)
	_wait_naming(s, func(n: String) -> void:
		p.nickname = n
		_refresh_all()
		pokemon_renamed.emit(p, n))
	return s


func _wait_naming(s: NameInputScreen, done: Callable) -> void:
	_set_state(State.NAMING)
	s.finished.connect(func(n: String) -> void:
		done.call(n)
		if state == State.NAMING:
			_prev = RpgInput.read_held()
			_set_state(State.GRID)
			_update_cursor())


## Quita el objeto del Pokémon y lo guarda en la mochila.
func take_item(where: Dictionary) -> void:
	var p := pokemon_at(where)
	if p == null:
		return
	if String(p.item).is_empty():
		_message.text = tr("STORAGE_NO_ITEM") % p.display_name()
		return
	var item := p.item
	data.bag.add(item, 1)
	p.item = &""
	_refresh_all()
	var it := GameItem.get_item(item)
	_message.text = tr("STORAGE_ITEM_TAKEN") % (it.name if it != null else String(item))
	item_taken.emit(p, item)


func _play(stream: AudioStream) -> void:
	if stream == null:
		return
	var sfx := get_node_or_null("%Sfx") as AudioStreamPlayer
	if sfx != null:
		sfx.stream = stream
		sfx.play()


# ---------------------------------------------------------------------------
# Abierta sola: partida guardada o una de ejemplo
# ---------------------------------------------------------------------------

func _preview_data() -> PlayerData:
	var pd := PlayerData.load_game() if FileAccess.file_exists(PlayerData.SAVE_PATH) else null
	if pd == null:
		pd = PlayerData.new_game()
	if pd.party.is_empty():
		for s in ["pikachu", "charizard", "garchomp"]:
			pd.add_to_party(PartyPokemon.create(s, 30))
	if pd.storage.count() == 0:
		var samples := ["eevee", "vaporeon", "jolteon", "flareon", "espeon", "umbreon", "leafeon", "glaceon", "sylveon",
			"gengar", "lucario", "gyarados", "bulbasaur", "squirtle"]
		for i in samples.size():
			var p := PartyPokemon.create(samples[i], 5 + i * 3)
			if p != null:
				if i % 4 == 0:
					p.item = &"oranberry"
				pd.storage.set_at(0, i + (i / 5), p)
	return pd
