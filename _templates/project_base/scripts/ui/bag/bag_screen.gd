class_name BagScreen
extends Control
## La mochila (pokeemerald item_menu.c + Essentials UI_Bag, con el aspecto de las últimas
## generaciones). Escena plantilla: scenes/ui/bag/bag_screen.tscn. Todo lo visual son nodos
## Control editables en el editor; lo que cambia según el juego se pone en el inspector
## (fondo, imagen de la mochila por bolsillo, iconos y nombres de bolsillos, textos, sonidos,
## qué bolsillos se ven en el mapa y en combate) y las filas/pestañas son escenas propias
## (item_row_scene, pocket_tab_scene).
##
## Dos estados principales:
##   POCKETS elegir bolsillo: ↑/↓ cambian de bolsillo (se ve su contenido), A entra, B cierra.
##   LIST    elegir objeto del bolsillo: ↑/↓ objeto, ←/→ página anterior/siguiente, A abre
##           su menú, B vuelve a la selección de bolsillo.
##
## Modos:
##   FIELD  en el mapa: Usar, Dar (equipar), Registrar, Tirar, Leer (cartas); Start ordena y
##          Select marca como favorito.
##   BATTLE en combate: solo los bolsillos de combate y lo que se puede usar en combate; lo aplica
##          BattleBagBridge (gasta el turno) y la mochila se cierra (battle_item_used).
##   GIVE   elegir un objeto para equipar a un Pokémon (item_chosen).
##   CHOOSE elegir cualquier objeto que cumpla choose_filter (item_chosen).
##
## Abrir encima de cualquier escena:
##   var bag := BagScreen.open_overlay(self, BagScreen.Mode.FIELD)
##   bag.closed.connect(...)
## Callbacks: las señales de abajo, y menu_requested para añadir opciones propias al menú de un
## objeto (entries.append({"text": "Plantar", "action": func(): ...})).

signal closed
signal item_used(item: GameItem, pokemon_index: int, result: Dictionary)
signal item_given(item: GameItem, pokemon_index: int, previous: StringName)
signal item_tossed(item: GameItem, quantity: int)
signal item_registered(item: GameItem, registered: bool)
signal item_chosen(item: GameItem)
## Objetos de campo que actúan fuera de la mochila: "escape_rope", "bicycle", "field_hook".
## La mochila se cierra antes de emitirla.
signal field_action(item: GameItem, action: String)
signal battle_item_used(item: GameItem, result: Dictionary)
signal menu_requested(item: GameItem, entries: Array)

enum Mode { FIELD, BATTLE, GIVE, CHOOSE }
enum State { POCKETS, LIST, MENU, MESSAGE, QUANTITY, CONFIRM, PARTY, MOVE, CLOSED }

const DEFAULT_SCENE := "res://scenes/ui/bag/bag_screen.tscn"
const REPEAT_DELAY := 18
const REPEAT_RATE := 4

@export_group("Aspecto")
## Imagen de fondo de toda la pantalla (vacío = color de fondo).
@export var background_texture: Texture2D
@export var background_color := Color(0.11, 0.15, 0.21)
## Imagen de la mochila por bolsillo (índice 0 = bolsillo 1). Con una sola, se usa siempre.
@export var bag_textures: Array[Texture2D] = []
## Icono de cada bolsillo en su pestaña.
@export var pocket_icons: Array[Texture2D] = []
@export var pocket_names: PackedStringArray = ["Objetos", "Medicinas", "Poké Balls", "MT y MO",
	"Bayas", "Cartas", "Obj. Batalla", "Obj. Clave"]
## Frase bajo la mochila, por bolsillo.
@export var pocket_captions: PackedStringArray = ["Siempre preparado.", "Para cuidar del equipo.",
	"Para nuevos amigos.", "Movimientos para enseñar.", "Recién cogidas.", "Palabras para enviar.",
	"Ventaja en combate.", "Objetos importantes."]
@export var title_text := "MOCHILA"
@export var show_clock := true
@export var show_money := true
@export var money_format := "%d ₽"
## Escena de cada fila de objeto (con setup(info)) y de cada pestaña (con setup(nombre, icono, sel)).
@export var item_row_scene: PackedScene
@export var pocket_tab_scene: PackedScene
## Filas visibles de la lista.
@export_range(3, 16) var rows_visible := 8

@export_group("Bolsillos")
## Bolsillos que se ven en el mapa y en combate (1-8).
@export var field_pockets: PackedInt32Array = [1, 2, 3, 4, 5, 6, 7, 8]
@export var battle_pockets: PackedInt32Array = [2, 3, 5, 7]

@export_group("Vista previa")
## Al abrir la escena sola (F6 o la pestaña Escenas de Nova): carga la partida guardada y, si
## la mochila está vacía, la llena con objetos de ejemplo y un equipo de prueba.
@export var preview_demo_items := true
@export var preview_items: PackedStringArray = ["repel", "escaperope", "honey", "potion", "superpotion",
	"fullheal", "revive", "ether", "rarecandy", "pokeball", "greatball", "ultraball", "tm24", "tm13",
	"hm01", "oranberry", "sitrusberry", "xattack", "direhit", "leftovers", "firestone", "bicycle", "townmap"]

@export_group("Sonidos")
@export var sound_cursor: AudioStream
@export var sound_select: AudioStream
@export var sound_cancel: AudioStream
@export var sound_pocket: AudioStream
@export var sound_error: AudioStream

@export_group("Textos")
## Ayuda en la selección de bolsillo (cualquier modo).
@export var hints_pockets := "↑/↓ Bolsillo    A Entrar    B Salir"
## Ayuda en la lista de objetos, según el modo.
@export var hints_field := "A Usar    ←/→ Página    Start Ordenar    Select Favorito    B Bolsillos"
@export var hints_battle := "A Usar    ←/→ Página    B Bolsillos"
@export var hints_choose := "A Elegir    ←/→ Página    B Bolsillos"
## Texto de la descripción en la selección de bolsillo (%d = objetos distintos).
@export var pocket_count_format := "%d objetos"

var mode: Mode = Mode.FIELD
var data: PlayerData
var bridge: BattleBagBridge
## Modo CHOOSE: qué objetos se pueden elegir (func(item: GameItem) -> bool).
var choose_filter: Callable
var state: State = State.CLOSED
var pocket := 1
var cursor := 0
var scroll := 0

var _rows: Array[Node] = []
var _tabs: Array[Node] = []
var _choices: Array = []         # menú/confirmación/equipo/movimientos: [{text, action, enabled}]
var _choice_cursor := 0
var _choice_box: Container
var _choice_cancel: Callable
var _message_then: Callable
var _qty := 1
var _qty_max := 1
var _qty_then: Callable
var _prev := 0
var _hold := 0


## Abre una mochila encima de `host` (en su propia CanvasLayer, que se borra al cerrarla).
static func open_overlay(host: Node, bag_mode: Mode = Mode.FIELD, player_data: PlayerData = null,
		battle_bridge: BattleBagBridge = null, scene_path: String = DEFAULT_SCENE) -> BagScreen:
	var layer := CanvasLayer.new()
	layer.layer = 30
	host.add_child(layer)
	var bag: BagScreen = (load(scene_path) as PackedScene).instantiate()
	layer.add_child(bag)
	bag.closed.connect(layer.queue_free)
	bag.open(bag_mode, player_data, battle_bridge)
	return bag


func _ready() -> void:
	RpgInput.ensure_actions()
	if state == State.CLOSED and _is_standalone():
		_prepare_preview()
		open()   # abierta sola (F6): mochila de la partida actual


func _is_standalone() -> bool:
	return get_parent() == get_tree().root


## Escena abierta sola: partida guardada o, si no hay nada, datos de ejemplo.
func _prepare_preview() -> void:
	if FileAccess.file_exists(PlayerData.SAVE_PATH):
		PlayerData.load_game()
	var pd := PlayerData.current
	if not preview_demo_items or not pd.bag.is_empty():
		return
	for id in preview_items:
		if GameItem.get_item(StringName(id)) != null:
			pd.bag.add(StringName(id), 1 if GameItem.get_item(StringName(id)).is_important() else 5)
	if pd.party.is_empty():
		for sp in ["pikachu", "bulbasaur"]:
			var p := PartyPokemon.create(sp, 15)
			if p != null:
				p.hp = maxi(1, p.max_hp() / 2)
				pd.add_to_party(p)


func open(bag_mode: Mode = Mode.FIELD, player_data: PlayerData = null, battle_bridge: BattleBagBridge = null) -> void:
	if not is_node_ready():
		await ready
	mode = bag_mode
	data = player_data if player_data != null else PlayerData.current
	bridge = battle_bridge
	if bridge != null:
		bridge.sync_to_party()
	%Background.texture = background_texture
	%BackgroundColor.color = background_color
	%VerticalTitle.text = title_text
	%Money.visible = show_money
	%Clock.visible = show_clock
	%Money.text = money_format % data.money
	_build_rows()
	_build_tabs()
	var pockets := _pockets()
	pocket = data.bag.last_pocket if pockets.has(data.bag.last_pocket) else pockets[0]
	_enter_pocket(pocket, false)
	# El botón que ha abierto la mochila (A en un menú) no cuenta como pulsación nueva.
	_prev = RpgInput.read_held()
	state = State.POCKETS
	_hide_popups()
	_refresh()


func close() -> void:
	if state == State.CLOSED:
		return
	state = State.CLOSED
	data.bag.last_pocket = pocket
	closed.emit()
	if _is_standalone():
		get_tree().quit()
		return
	queue_free()


# ---------------------------------------------------------------------------
# Construcción y dibujo
# ---------------------------------------------------------------------------

func _pockets() -> PackedInt32Array:
	return battle_pockets if mode == Mode.BATTLE else field_pockets


func _build_rows() -> void:
	for r in _rows:
		r.queue_free()
	_rows.clear()
	for i in rows_visible:
		var row: Node = item_row_scene.instantiate()
		%ItemRows.add_child(row)
		_rows.append(row)


func _build_tabs() -> void:
	for t in _tabs:
		t.queue_free()
	_tabs.clear()
	for p in _pockets():
		var tab: Node = pocket_tab_scene.instantiate()
		%Pockets.add_child(tab)
		_tabs.append(tab)


func _slots() -> Array:
	return data.bag.slots(pocket)


func _current() -> GameItem:
	var s := _slots()
	return GameItem.get_item(s[cursor]["id"]) if cursor < s.size() else null


func _current_qty() -> int:
	var s := _slots()
	return int(s[cursor]["qty"]) if cursor < s.size() else 0


## ¿Se puede elegir este objeto en el modo actual?
func _enabled(it: GameItem) -> bool:
	if it == null:
		return false
	match mode:
		Mode.BATTLE:
			return it.can_use_in_battle()
		Mode.GIVE:
			return it.can_hold()
		Mode.CHOOSE:
			return not choose_filter.is_valid() or choose_filter.call(it)
	return true


func _refresh() -> void:
	var pockets := _pockets()
	for i in _tabs.size():
		var p: int = pockets[i]
		var icon: Texture2D = pocket_icons[p - 1] if p - 1 < pocket_icons.size() else null
		if _tabs[i].get_method_argument_count(&"setup") >= 4:
			_tabs[i].setup(_pocket_name(p), icon, p == pocket, state == State.POCKETS)
		else:
			_tabs[i].setup(_pocket_name(p), icon, p == pocket)
	var slots := _slots()
	for i in _rows.size():
		var idx := scroll + i
		if idx >= slots.size():
			_rows[i].setup({})
			continue
		var it := GameItem.get_item(slots[idx]["id"])
		_rows[i].setup(_row_info(it, int(slots[idx]["qty"]), idx == cursor and _in_items()))
	%EmptyLabel.visible = slots.is_empty()
	var sb: VScrollBar = %ScrollBar
	sb.max_value = maxi(slots.size(), 1)
	sb.page = mini(rows_visible, maxi(slots.size(), 1))
	sb.value = scroll
	sb.visible = slots.size() > rows_visible
	%SortLabel.text = "ORDEN: %s ▸" % PlayerBag.SORT_NAMES[data.bag.sort_modes[pocket - 1]].to_upper()
	var tex: Texture2D = null
	if not bag_textures.is_empty():
		tex = bag_textures[mini(pocket - 1, bag_textures.size() - 1)]
	%BagImage.texture = tex
	%BagPlaceholder.visible = tex == null
	%BagPlaceholder.text = _pocket_name(pocket).to_upper()
	%PocketCaption.text = pocket_captions[pocket - 1] if pocket - 1 < pocket_captions.size() else ""
	%Title.text = "■ %s        ■ %s" % [title_text, _pocket_name(pocket).to_upper()]
	if state == State.POCKETS:
		%Hints.text = hints_pockets
	else:
		%Hints.text = hints_field if mode == Mode.FIELD else (hints_battle if mode == Mode.BATTLE else hints_choose)
	_refresh_description()


## ¿El cursor está dentro de la lista de objetos (o en una ventana abierta desde ella)?
func _in_items() -> bool:
	return state != State.POCKETS and state != State.CLOSED


func _row_info(it: GameItem, qty: int, selected: bool) -> Dictionary:
	if it == null:
		return {"text": "???", "quantity": qty, "selected": selected}
	var info := {"text": it.name, "icon": it.get_icon(), "selected": selected, "enabled": _enabled(it),
		"favorite": data.bag.is_favorite(it.id), "registered": data.bag.is_registered(it.id),
		"quantity": -1 if not it.consumable or it.is_key_item() else qty}
	if it.is_machine() and it.move != &"":
		info["detail"] = ItemEffects.move_name(it.move)
	return info


func _refresh_description() -> void:
	if state == State.POCKETS:
		%ItemName.text = _pocket_name(pocket)
		%ItemIcon.texture = pocket_icons[pocket - 1] if pocket - 1 < pocket_icons.size() else null
		%PocketTag.visible = false
		%ItemDescription.text = pocket_captions[pocket - 1] if pocket - 1 < pocket_captions.size() else ""
		%ItemQuantity.text = pocket_count_format % _slots().size()
		return
	var it := _current()
	%ItemName.text = it.name if it else ""
	%ItemIcon.texture = it.get_icon() if it else null
	%PocketTag.text = _pocket_name(pocket).to_upper()
	%PocketTag.visible = it != null
	var desc := it.description if it else ""
	if it != null and it.is_machine() and it.move != &"":
		var mv := BattleDex.get_move(it.move)
		if mv != null:
			desc = "%s · %s · Pot. %s · PP %d\n%s" % [ItemEffects.move_name(it.move), ItemEffects.TYPE_NAMES.get(mv.get_type_name(), mv.get_type_name()),
				str(mv.base_power) if mv.base_power > 0 else "—", mv.pp, desc]
	%ItemDescription.text = desc
	var q := _current_qty()
	%ItemQuantity.text = ("× %d" % q) if it != null and it.consumable and not it.is_key_item() else ""


func _pocket_name(p: int) -> String:
	return pocket_names[p - 1] if p - 1 < pocket_names.size() else "Bolsillo %d" % p


func _process(_d: float) -> void:
	if show_clock and state != State.CLOSED:
		var t := Time.get_time_dict_from_system()
		%Clock.text = "%02d:%02d" % [t["hour"], t["minute"]]


# ---------------------------------------------------------------------------
# Entrada
# ---------------------------------------------------------------------------

func _physics_process(_d: float) -> void:
	if state == State.CLOSED:
		return
	var held := RpgInput.read_held()
	var keys := held & ~_prev
	# Repetición al mantener una flecha.
	var dirs := RpgInput.UP | RpgInput.DOWN | RpgInput.LEFT | RpgInput.RIGHT
	if held & dirs and held == _prev:
		_hold += 1
		if _hold > REPEAT_DELAY and (_hold - REPEAT_DELAY) % REPEAT_RATE == 0:
			keys |= held & dirs
	else:
		_hold = 0
	_prev = held
	if keys == 0:
		return
	match state:
		State.POCKETS:
			_input_pockets(keys)
		State.LIST:
			_input_list(keys)
		State.MENU, State.CONFIRM, State.PARTY, State.MOVE:
			_input_choices(keys)
		State.MESSAGE:
			if keys & (RpgInput.A | RpgInput.B):
				_play(sound_select)
				_end_message()
		State.QUANTITY:
			_input_quantity(keys)


## Estado 1: elegir bolsillo.
func _input_pockets(keys: int) -> void:
	if keys & (RpgInput.UP | RpgInput.DOWN):
		var pockets := _pockets()
		var i := pockets.find(pocket)
		i = (i + (1 if keys & RpgInput.DOWN else -1) + pockets.size()) % pockets.size()
		_play(sound_pocket)
		_enter_pocket(pockets[i])
	elif keys & RpgInput.A:
		if _slots().is_empty():
			_play(sound_error)
			return
		_play(sound_select)
		state = State.LIST
		_refresh()
	elif keys & RpgInput.B:
		_play(sound_cancel)
		close()


## Estado 2: elegir objeto dentro del bolsillo.
func _input_list(keys: int) -> void:
	var slots := _slots()
	if keys & RpgInput.UP and not slots.is_empty():
		_move_cursor(-1)
	elif keys & RpgInput.DOWN and not slots.is_empty():
		_move_cursor(1)
	elif keys & (RpgInput.LEFT | RpgInput.RIGHT) and not slots.is_empty():
		_page(-1 if keys & RpgInput.LEFT else 1)
	elif keys & RpgInput.B:
		_play(sound_cancel)
		state = State.POCKETS
		_refresh()
	elif keys & RpgInput.START and mode == Mode.FIELD:
		_play(sound_select)
		var id: StringName = slots[cursor]["id"] if cursor < slots.size() else &""
		data.bag.cycle_sort(pocket)
		_select_id(id)
		_refresh()
	elif keys & RpgInput.SELECT and mode == Mode.FIELD and _current() != null:
		_play(sound_select)
		var id := _current().id
		data.bag.toggle_favorite(id)
		_select_id(id)
		_refresh()
	elif keys & RpgInput.A:
		var it := _current()
		if it == null:
			return
		if not _enabled(it):
			_play(sound_error)
			_message(ItemEffects.NOT_NOW if mode == Mode.BATTLE else "No puedes elegir eso.")
			return
		_play(sound_select)
		_on_item_selected(it)


func _move_cursor(d: int) -> void:
	var n := _slots().size()
	cursor = (cursor + d + n) % n
	_scroll_to_cursor()


## ←/→: salta una página (sin dar la vuelta).
func _page(d: int) -> void:
	var n := _slots().size()
	var target := clampi(cursor + d * rows_visible, 0, n - 1)
	if target == cursor:
		return
	cursor = target
	scroll = clampi(scroll + d * rows_visible, 0, maxi(0, n - rows_visible))
	_scroll_to_cursor()


func _scroll_to_cursor() -> void:
	if cursor < scroll:
		scroll = cursor
	elif cursor >= scroll + rows_visible:
		scroll = cursor - rows_visible + 1
	data.bag.cursors[pocket - 1] = cursor
	_play(sound_cursor)
	_refresh()


func _enter_pocket(p: int, redraw: bool = true) -> void:
	pocket = p
	data.bag.last_pocket = p
	cursor = clampi(data.bag.cursors[p - 1], 0, maxi(0, _slots().size() - 1))
	scroll = clampi(cursor - rows_visible + 1, 0, cursor)
	if redraw:
		_refresh()


func _select_id(id: StringName) -> void:
	var slots := _slots()
	for i in slots.size():
		if slots[i]["id"] == id:
			cursor = i
			break
	cursor = clampi(cursor, 0, maxi(0, slots.size() - 1))
	scroll = clampi(scroll, maxi(0, cursor - rows_visible + 1), cursor)


# ---------------------------------------------------------------------------
# Acciones
# ---------------------------------------------------------------------------

func _on_item_selected(it: GameItem) -> void:
	match mode:
		Mode.GIVE, Mode.CHOOSE:
			item_chosen.emit(it)
			close()
			return
		Mode.BATTLE:
			_show_menu(it, [{"text": "Usar", "action": _use_in_battle.bind(it)}])
			return
	var entries: Array = []
	if it.is_mail():
		entries.append({"text": "Leer", "action": func() -> void: _message(it.description)})
	elif it.can_use_in_field():
		entries.append({"text": "Usar", "action": _use_in_field.bind(it)})
	if it.can_hold() and not data.party.is_empty():
		entries.append({"text": "Dar", "action": _give.bind(it)})
	if it.is_key_item() and it.field_use == GameItem.FieldUse.DIRECT:
		entries.append({"text": "No registrar" if data.bag.is_registered(it.id) else "Registrar", "action": _register.bind(it)})
	if not it.is_important():
		entries.append({"text": "Tirar", "action": _toss.bind(it)})
	menu_requested.emit(it, entries)
	_show_menu(it, entries)


func _show_menu(it: GameItem, entries: Array) -> void:
	entries = entries.duplicate()
	entries.append({"text": "Cancelar", "action": _back_to_list})
	%MessageLabel.text = "¿Qué quieres hacer con %s?" % it.name
	%MessagePanel.visible = true
	_open_choices(State.MENU, %ContextMenu, %ContextItems, entries, _back_to_list)


func _use_in_field(it: GameItem) -> void:
	var why := ItemEffects.usable_in(it, ItemEffects.Context.FIELD)
	if not why.is_empty():
		_message(why)
		return
	if ItemEffects.needs_pokemon(it, ItemEffects.Context.FIELD):
		if data.party.is_empty():
			_message("No tienes ningún Pokémon.")
			return
		var title := "¿A qué Pokémon se lo enseñas?" if it.is_machine() else "¿En qué Pokémon quieres usarlo?"
		_pick_pokemon(title, it, func(i: int) -> void: _use_on_pokemon(it, i))
		return
	var r := ItemEffects.use_direct(it, data, ItemEffects.Context.FIELD)
	if not r["ok"]:
		_message(r["message"])
		return
	if r["consume"]:
		data.bag.remove(it.id)
	item_used.emit(it, -1, r)
	var action := String(r.get("action", ""))
	if not action.is_empty():
		# Bici, Cuerda Huida...: se cierra la mochila y actúa el mapa (como en los juegos).
		close()
		field_action.emit(it, action)
		return
	_message(r["message"])


func _use_on_pokemon(it: GameItem, index: int, move_index: int = -1, replace_index: int = -1) -> void:
	var p := data.party[index]
	var ctx := ItemEffects.Context.BATTLE if mode == Mode.BATTLE else ItemEffects.Context.FIELD
	if ItemEffects.needs_move(it) and move_index < 0:
		var why := ItemEffects.check_on(it, p, ctx)
		if not why.is_empty():
			_message(why)
			return
		_pick_move(p, "¿En qué movimiento?", func(m: int) -> void: _use_on_pokemon(it, index, m), it)
		return
	var r: Dictionary
	if mode == Mode.BATTLE:
		r = bridge.use_item(it, index, move_index)
	else:
		r = ItemEffects.use_on(it, p, ctx, move_index, replace_index)
	if r.get("needs_replace", false):
		# MT con cuatro movimientos: la secuencia de B2W2 (olvidar uno en la ficha o desistir).
		_aprender_mt(it, index)
		return
	if not r["ok"]:
		_play(sound_error)
		_message(r["message"])
		return
	if r["consume"]:
		data.bag.remove(it.id)
	if mode == Mode.BATTLE:
		_message(r["message"], func() -> void:
			close()
			battle_item_used.emit(it, r))
		return
	item_used.emit(it, index, r)
	var evo: Evolution = r.get("evolve", null)
	var pendientes: Array = r.get("aprender", [])
	if not pendientes.is_empty():
		# Caramelo con movimientos que no caben: tras los mensajes, aprender (u olvidar) cada uno y
		# luego la evolución si toca.
		_aprender_pendientes(p, r, pendientes, evo)
		return
	if evo != null:
		# Piedra evolutiva, Caramelo Raro...: primero los mensajes y luego la escena de evolución.
		var after := func() -> void:
			_hide_popups()
			var scene := EvolutionScene.open_overlay(self, p, evo, {"party": data.party, "bag": data.bag,
				"party_data": data}, 0 if r.get("message", "") == "" else -1)
			scene.finished.connect(func(_ok: bool) -> void:
				_prev = RpgInput.read_held()
				_back_to_list(), CONNECT_ONE_SHOT)
			state = State.CLOSED   # la mochila no lee botones mientras se ve la evolución
		if String(r["message"]).is_empty():
			after.call()
		else:
			_message(r["message"], after)
		return
	_message(r["message"])


## Cómo se ven en la mochila los mensajes de aprender un movimiento (AprenderMovimiento): su caja de
## mensajes, su Sí / No y la ficha en modo olvidar (la mochila no lee botones mientras está abierta).
func _ui_aprender() -> Dictionary:
	return {
		"decir": func(t: String) -> void:
			await AprenderMovimiento.esperar(func(fin: Callable) -> void: _message(t, fin)),
		"preguntar": func(t: String) -> bool:
			return bool(await AprenderMovimiento.esperar(func(fin: Callable) -> void: _ask_confirm(t, fin))),
		"elegir": func(p: PartyPokemon, mv: String) -> int:
			_hide_popups()
			state = State.CLOSED
			var i := await AprenderMovimiento.elegir_con_ficha(self, p, mv)
			_prev = RpgInput.read_held()
			state = State.MESSAGE
			return i,
	}


## Una MT sobre un Pokémon con cuatro movimientos.
func _aprender_mt(it: GameItem, index: int) -> void:
	var p := data.party[index]
	if await AprenderMovimiento.aprender(self, p, String(it.move), _ui_aprender()):
		if it.consumable:
			data.bag.remove(it.id)
		item_used.emit(it, index, {"ok": true, "consume": it.consumable, "message": ""})
	_back_to_list()


## Tras un caramelo: su mensaje, los movimientos pendientes y la evolución (o volver a la lista).
func _aprender_pendientes(p: PartyPokemon, r: Dictionary, pendientes: Array, evo: Evolution) -> void:
	if not String(r.get("message", "")).is_empty():
		await AprenderMovimiento.esperar(func(fin: Callable) -> void: _message(r["message"], fin))
	await AprenderMovimiento.aprender_varios(self, p, pendientes, _ui_aprender())
	if evo == null:
		_back_to_list()
		return
	_hide_popups()
	var scene := EvolutionScene.open_overlay(self, p, evo, {"party": data.party, "bag": data.bag,
		"party_data": data}, 0)
	scene.finished.connect(func(_ok: bool) -> void:
		_prev = RpgInput.read_held()
		_back_to_list(), CONNECT_ONE_SHOT)
	state = State.CLOSED


func _use_in_battle(it: GameItem) -> void:
	if ItemEffects.needs_pokemon(it, ItemEffects.Context.BATTLE):
		_pick_pokemon("¿En qué Pokémon quieres usarlo?", it, func(i: int) -> void: _use_on_pokemon(it, i))
		return
	var r: Dictionary = bridge.use_item(it) if bridge != null else {"ok": false, "message": ItemEffects.NOT_NOW}
	if not r["ok"]:
		_play(sound_error)
		_message(r["message"])
		return
	if r["consume"]:
		data.bag.remove(it.id)
	var after := func() -> void:
		close()
		battle_item_used.emit(it, r)
	# Sin mensaje (las Poké Balls contra salvajes: lo cuenta el combate), se cierra ya.
	if String(r["message"]).is_empty():
		after.call()
	else:
		_message(r["message"], after)


func _give(it: GameItem) -> void:
	_pick_pokemon("¿A qué Pokémon se lo das?", it, func(i: int) -> void:
		var p := data.party[i]
		if p.item == &"":
			data.bag.remove(it.id)
			p.item = it.id
			item_given.emit(it, i, &"")
			_message("Le has dado %s a %s." % [it.name, p.display_name()])
			return
		var old := GameItem.get_item(p.item)
		var old_name := old.name if old else String(p.item)
		_message("%s ya lleva %s." % [p.display_name(), old_name], func() -> void:
			_ask_confirm("¿Quieres intercambiar los objetos?", func(yes: bool) -> void:
				if not yes:
					_back_to_list()
					return
				data.bag.remove(it.id)
				data.bag.add(p.item)
				var prev := p.item
				p.item = it.id
				item_given.emit(it, i, prev)
				_message("Has guardado %s en la mochila y le has dado %s a %s." % [old_name, it.name, p.display_name()]))))


func _register(it: GameItem) -> void:
	data.bag.toggle_registered(it.id)
	var on := data.bag.is_registered(it.id)
	item_registered.emit(it, on)
	_message(("Has registrado %s. Úsalo con Select." if on else "Ya no está registrado %s.") % it.name)


func _toss(it: GameItem) -> void:
	var have := data.bag.quantity(it.id)
	var ask := func(qty: int) -> void:
		_ask_confirm("¿Tirar %d %s?" % [qty, it.display_name(qty)], func(yes: bool) -> void:
			if not yes:
				_back_to_list()
				return
			data.bag.remove(it.id, qty)
			item_tossed.emit(it, qty)
			_message("Has tirado %d %s." % [qty, it.display_name(qty)]))
	if have <= 1:
		ask.call(1)
	else:
		%MessageLabel.text = "¿Cuántos quieres tirar?"
		%MessagePanel.visible = true
		_ask_quantity(have, ask)


func _back_to_list() -> void:
	_hide_popups()
	# Si el bolsillo se ha quedado vacío (se tiró o gastó lo último), vuelve a los bolsillos.
	state = State.POCKETS if _slots().is_empty() else State.LIST
	_select_id(_current().id if _current() else &"")
	_refresh()


# ---------------------------------------------------------------------------
# Ventanas: menú, mensajes, cantidad, sí/no, equipo, movimientos
# ---------------------------------------------------------------------------

func _hide_popups() -> void:
	for n in [%ContextMenu, %ConfirmPanel, %QuantityPanel, %PartyPanel, %MovePanel, %MessagePanel]:
		n.visible = false


func _message(text: String, then: Callable = Callable()) -> void:
	_hide_popups()
	%MessageLabel.text = text
	%MessagePanel.visible = true
	_message_then = then
	state = State.MESSAGE


func _end_message() -> void:
	var then := _message_then
	_message_then = Callable()
	if then.is_valid():
		then.call()
	else:
		_back_to_list()


func _open_choices(new_state: State, panel: Control, box: Container, entries: Array, on_cancel: Callable) -> void:
	for n in [%ContextMenu, %ConfirmPanel, %QuantityPanel, %PartyPanel, %MovePanel]:
		if n != panel:
			n.visible = false
	_choices = entries
	_choice_cursor = 0
	while _choice_cursor < entries.size() - 1 and not entries[_choice_cursor].get("enabled", true):
		_choice_cursor += 1
	_choice_box = box
	_choice_cancel = on_cancel
	panel.visible = true
	state = new_state
	_draw_choices()
	panel.reset_size()


func _draw_choices() -> void:
	for c in _choice_box.get_children():
		c.queue_free()
	for i in _choices.size():
		var e: Dictionary = _choices[i]
		var l := Label.new()
		l.add_theme_font_size_override("font_size", 12)
		var enabled: bool = e.get("enabled", true)
		l.add_theme_color_override("font_color", Color(0.12, 0.16, 0.22) if enabled else Color(0.6, 0.62, 0.66))
		l.text = ("▶ " if i == _choice_cursor else "   ") + String(e["text"])
		_choice_box.add_child(l)


func _input_choices(keys: int) -> void:
	var n := _choices.size()
	if keys & (RpgInput.UP | RpgInput.DOWN):
		_choice_cursor = (_choice_cursor + (1 if keys & RpgInput.DOWN else -1) + n) % n
		_play(sound_cursor)
		_draw_choices()
	elif keys & RpgInput.B:
		_play(sound_cancel)
		var c := _choice_cancel
		_hide_popups()
		if c.is_valid():
			c.call()
	elif keys & RpgInput.A:
		var e: Dictionary = _choices[_choice_cursor]
		if not e.get("enabled", true):
			_play(sound_error)
			return
		_play(sound_select)
		_hide_popups()
		(e["action"] as Callable).call()


func _ask_confirm(text: String, then: Callable) -> void:
	_hide_popups()
	%MessageLabel.text = text
	%MessagePanel.visible = true
	_open_choices(State.CONFIRM, %ConfirmPanel, %ConfirmItems, [
		{"text": "Sí", "action": then.bind(true)}, {"text": "No", "action": then.bind(false)}],
		then.bind(false))


func _ask_quantity(max_qty: int, then: Callable) -> void:
	_qty = 1
	_qty_max = max_qty
	_qty_then = then
	%QuantityPanel.visible = true
	state = State.QUANTITY
	_draw_quantity()


func _draw_quantity() -> void:
	%QuantityLabel.text = "▲ × %02d ▼" % _qty


func _input_quantity(keys: int) -> void:
	if keys & RpgInput.UP:
		_qty = _qty % _qty_max + 1
	elif keys & RpgInput.DOWN:
		_qty = (_qty - 2 + _qty_max) % _qty_max + 1
	elif keys & RpgInput.RIGHT:
		_qty = mini(_qty + 10, _qty_max)
	elif keys & RpgInput.LEFT:
		_qty = maxi(_qty - 10, 1)
	elif keys & RpgInput.B:
		_play(sound_cancel)
		_back_to_list()
		return
	elif keys & RpgInput.A:
		_play(sound_select)
		%QuantityPanel.visible = false
		_qty_then.call(_qty)
		return
	_play(sound_cursor)
	_draw_quantity()


## Lista del equipo para elegir un Pokémon (con una nota por fila según el objeto: APTO, etc.).
func _pick_pokemon(title: String, it: GameItem, then: Callable) -> void:
	_hide_popups()
	%PartyTitle.text = title
	var entries: Array = []
	for i in data.party.size():
		var p := data.party[i]
		var line := "%-12s Nv.%-3d PS %3d/%-3d" % [p.display_name(), p.level, maxi(p.hp, 0), p.max_hp()]
		if p.is_fainted():
			line += "  DEB"
		elif not p.status.is_empty():
			line += "  " + String({"brn": "QUE", "par": "PAR", "slp": "DOR", "frz": "CON", "psn": "ENV", "tox": "ENV"}.get(p.status, ""))
		var note := _party_note(it, p)
		if not note.is_empty():
			line += "   " + note
		elif p.item != &"":
			var held := GameItem.get_item(p.item)
			line += "   ◆ " + (held.name if held else String(p.item))
		var enabled := true
		if mode == Mode.BATTLE and bridge != null and bridge.sim_of(i) == null:
			enabled = false   # no está en el combate
		entries.append({"text": line, "action": then.bind(i), "enabled": enabled})
	_open_choices(State.PARTY, %PartyPanel, %PartyRows, entries, _back_to_list)


func _party_note(it: GameItem, p: PartyPokemon) -> String:
	if it == null:
		return ""
	if it.is_machine() and it.move != &"":
		if p.knows_move(it.move):
			return "APRENDIDO"
		return "APTO" if p.can_learn(it.move) else "NO APTO"
	if ItemEffects.effect_of(it) == &"evolution_item":
		return "APTO" if ItemEffects.evolution_for(p, it) != null else "NO APTO"
	return ""


func _pick_move(p: PartyPokemon, title: String, then: Callable, it: GameItem = null) -> void:
	_hide_popups()
	%MoveTitle.text = title
	var entries: Array = []
	for i in p.moves.size():
		var line := "%-16s PP %2d/%-2d" % [ItemEffects.move_name(p.moves[i]), p.move_pp[i], p.move_max_pp(i)]
		entries.append({"text": line, "action": then.bind(i)})
	_open_choices(State.MOVE, %MovePanel, %MoveRows, entries, _back_to_list)


func _play(stream: AudioStream) -> void:
	if stream != null:
		%Sfx.stream = stream
		%Sfx.play()
