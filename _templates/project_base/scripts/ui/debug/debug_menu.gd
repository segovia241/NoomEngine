class_name DebugMenu
extends PanelContainer
## Menú de depuración (Start > DEBUG): añadir objetos a la mochila, Pokémon al equipo,
## cambiar datos de la partida (PlayerData.current) y preparar un combate de prueba (pestaña
## Combate: tu equipo, el del rival y «Comenzar combate»). Pensado para teclado y ratón: Tab/flechas
## para moverse, Enter para pulsar, Escape para cerrar.
##   var menu := DebugMenu.open_overlay(self); menu.closed.connect(...)

signal closed

const SCENE := "res://scenes/ui/debug/debug_menu.tscn"
const INDEX_PATH := "res://data/text/items_index.json"

var data: PlayerData
var _item_ids: PackedStringArray = []
var _item_names := {}
var _item_list: ItemList
var _item_filter: LineEdit
var _pocket_filter: OptionButton
var _qty: SpinBox
var _item_info: Label
var _bag_info: Label
var _species_ids: PackedStringArray = []
var _species_list: ItemList
var _species_filter: LineEdit
var _level: SpinBox
var _party_list: ItemList
var _status: Label
var _money: SpinBox


static func open_overlay(host: Node) -> Control:
	var layer := CanvasLayer.new()
	layer.layer = 40
	host.add_child(layer)
	var menu: Control = (load(SCENE) as PackedScene).instantiate()
	layer.add_child(menu)
	menu.closed.connect(layer.queue_free)
	return menu


func _ready() -> void:
	# Abierto solo (F6 o la pestaña Escenas de Nova): trabaja sobre la partida guardada.
	if get_parent() == get_tree().root and FileAccess.file_exists(PlayerData.SAVE_PATH):
		PlayerData.load_game()
	data = PlayerData.current
	# El tema del juego (res://themes/juego.tres, GameTheme): todos los controles de abajo lo heredan.
	if theme == null:
		GameTheme.apply(self)
	if theme_type_variation == &"":
		theme_type_variation = GameTheme.PANEL_HERRAMIENTA
	var root := VBoxContainer.new()
	add_child(root)
	var head := HBoxContainer.new()
	root.add_child(head)
	var title := Label.new()
	title.text = "DEBUG"
	title.theme_type_variation = GameTheme.TITULO
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	var close_btn := Button.new()
	close_btn.text = "Cerrar (Esc)"
	close_btn.pressed.connect(close)
	head.add_child(close_btn)
	var tabs := TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(tabs)
	tabs.add_child(_build_items_tab())
	tabs.add_child(_build_pokemon_tab())
	tabs.add_child(_build_battle_tab())
	tabs.add_child(_build_game_tab())
	tabs.add_child(_build_flags_tab())
	tabs.add_child(_build_shaders_tab())
	tabs.add_child(_build_weather_tab())
	tabs.add_child(_build_season_tab())
	tabs.add_child(_build_maps3d_tab())
	tabs.add_child(_build_mensajes_tab())
	_status = Label.new()
	_status.theme_type_variation = GameTheme.ESTADO
	root.add_child(_status)
	_load_items()
	_load_species()
	_refresh_party()
	_refresh_bag_info()
	_fill_battle_lists()
	_item_filter.grab_focus.call_deferred()


func close() -> void:
	closed.emit()
	if get_parent() == get_tree().root:
		get_tree().quit()
		return
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func _say(text: String) -> void:
	_status.text = text


# --- Objetos ----------------------------------------------------------------

func _build_items_tab() -> Control:
	var tab := HBoxContainer.new()
	tab.name = "Objetos"
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab.add_child(left)
	var row := HBoxContainer.new()
	left.add_child(row)
	_item_filter = LineEdit.new()
	_item_filter.placeholder_text = "Buscar objeto…"
	_item_filter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_item_filter.text_changed.connect(func(_t: String) -> void: _fill_items())
	_item_filter.text_submitted.connect(func(_t: String) -> void: _add_item())
	row.add_child(_item_filter)
	_pocket_filter = OptionButton.new()
	_pocket_filter.add_item("Todos", 0)
	var names := ["Objetos", "Medicinas", "Poké Balls", "MT y MO", "Bayas", "Cartas", "Obj. Batalla", "Obj. Clave"]
	for i in names.size():
		_pocket_filter.add_item(names[i], i + 1)
	_pocket_filter.item_selected.connect(func(_i: int) -> void: _fill_items())
	row.add_child(_pocket_filter)
	_item_list = ItemList.new()
	_item_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_item_list.item_selected.connect(func(_i: int) -> void: _show_item())
	_item_list.item_activated.connect(func(_i: int) -> void: _add_item())
	left.add_child(_item_list)
	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(200, 0)
	tab.add_child(right)
	_item_info = Label.new()
	_item_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_item_info.custom_minimum_size = Vector2(200, 90)
	right.add_child(_item_info)
	var qrow := HBoxContainer.new()
	right.add_child(qrow)
	var ql := Label.new()
	ql.text = "Cantidad"
	qrow.add_child(ql)
	_qty = SpinBox.new()
	_qty.min_value = 1
	_qty.max_value = PlayerBag.MAX_PER_SLOT
	_qty.value = 1
	qrow.add_child(_qty)
	_button(right, "Añadir a la mochila", _add_item).theme_type_variation = GameTheme.BOTON_PRINCIPAL
	_button(right, "99 de cada uno de la lista", _add_all_listed)
	_button(right, "Vaciar la mochila", func() -> void:
		data.bag.clear()
		_refresh_bag_info()
		_say("Mochila vacía."))
	_bag_info = Label.new()
	_bag_info.theme_type_variation = GameTheme.TENUE
	right.add_child(_bag_info)
	return tab


func _load_items() -> void:
	_item_names.clear()
	if FileAccess.file_exists(INDEX_PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(INDEX_PATH))
		if d is Dictionary:
			_item_names = d
	_item_ids = GameItem.list_ids()
	_fill_items()


func _fill_items() -> void:
	_item_list.clear()
	var f := _item_filter.text.strip_edges().to_lower()
	var pocket := _pocket_filter.get_selected_id()
	for id in _item_ids:
		var info: Array = _item_names.get(id, [id, 0])
		if pocket > 0 and int(info[1]) != pocket and int(info[1]) != 0:
			continue
		var label := "%s  (%s)" % [info[0], id]
		if not f.is_empty() and not label.to_lower().contains(f):
			continue
		_item_list.add_item(label)
		_item_list.set_item_metadata(_item_list.item_count - 1, id)
	if _item_list.item_count > 0:
		# Si se ha escrito el id o el nombre exacto, ese; si no, el primero.
		var pick := 0
		for i in _item_list.item_count:
			var id: String = _item_list.get_item_metadata(i)
			if id == f or String(_item_names.get(id, [""])[0]).to_lower() == f:
				pick = i
				break
		_item_list.select(pick)
		_item_list.ensure_current_is_visible()
		_show_item()


func _selected_item() -> StringName:
	var sel := _item_list.get_selected_items()
	return StringName(_item_list.get_item_metadata(sel[0])) if not sel.is_empty() else &""


func _show_item() -> void:
	var it := GameItem.get_item(_selected_item())
	if it == null:
		_item_info.text = ""
		return
	_item_info.text = "%s\n%s\nEn la mochila: %d" % [it.name, it.description, data.bag.quantity(it.id)]


func _add_item() -> void:
	var id := _selected_item()
	if id == &"":
		return
	var it := GameItem.get_item(id)
	if data.bag.add(id, int(_qty.value)):
		_say("Añadido: %d × %s" % [int(_qty.value), it.name if it else id])
	else:
		_say("No cabe más de %s." % (it.name if it else id))
	_show_item()
	_refresh_bag_info()


func _add_all_listed() -> void:
	var n := 0
	for i in _item_list.item_count:
		var id := StringName(_item_list.get_item_metadata(i))
		var it := GameItem.get_item(id)
		var qty := 99 if it != null and it.consumable and not it.is_key_item() else 1
		if data.bag.quantity(id) < qty and data.bag.add(id, qty - data.bag.quantity(id)):
			n += 1
	_say("Añadidos %d objetos." % n)
	_refresh_bag_info()


func _refresh_bag_info() -> void:
	var parts := PackedStringArray()
	for p in PlayerBag.POCKET_COUNT:
		parts.append(str(data.bag.slots(p + 1).size()))
	_bag_info.text = "Huecos por bolsillo: " + " · ".join(parts) + "\nDinero: %d" % data.money


# --- Pokémon ----------------------------------------------------------------

func _build_pokemon_tab() -> Control:
	var tab := HBoxContainer.new()
	tab.name = "Pokémon"
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab.add_child(left)
	_species_filter = LineEdit.new()
	_species_filter.placeholder_text = "Buscar especie…"
	_species_filter.text_changed.connect(func(_t: String) -> void: _fill_species())
	_species_filter.text_submitted.connect(func(_t: String) -> void: _add_pokemon())
	left.add_child(_species_filter)
	_species_list = ItemList.new()
	_species_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_species_list.item_activated.connect(func(_i: int) -> void: _add_pokemon())
	left.add_child(_species_list)
	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(220, 0)
	tab.add_child(right)
	var lrow := HBoxContainer.new()
	right.add_child(lrow)
	var ll := Label.new()
	ll.text = "Nivel"
	lrow.add_child(ll)
	_level = SpinBox.new()
	_level.min_value = 1
	_level.max_value = 100
	_level.value = 30
	lrow.add_child(_level)
	_button(right, "Añadir al equipo", _add_pokemon).theme_type_variation = GameTheme.BOTON_PRINCIPAL
	var pl := Label.new()
	pl.text = "Equipo (%d máx.)" % PlayerData.MAX_PARTY
	right.add_child(pl)
	_party_list = ItemList.new()
	_party_list.custom_minimum_size = Vector2(220, 110)
	right.add_child(_party_list)
	var brow := HBoxContainer.new()
	right.add_child(brow)
	_button(brow, "Quitar", func() -> void:
		var sel := _party_list.get_selected_items()
		if not sel.is_empty():
			data.remove_from_party(sel[0])
			_refresh_party())
	_button(brow, "Curar", func() -> void:
		data.heal_party()
		_refresh_party()
		_say("Equipo curado."))
	_button(brow, "Dañar", func() -> void:
		for p in data.party:
			p.hp = maxi(1, p.hp / 3)
			p.status = ["", "psn", "par", "brn", "slp"][randi() % 5]
		_refresh_party()
		_say("Equipo dañado (para probar las medicinas)."))
	# Pokérus del Pokémon elegido, como lo guarda B2W2 (PartyPokemon.pokerus: cepa y días).
	var prow := HBoxContainer.new()
	prow.name = "Pokerus"
	right.add_child(prow)
	var pkl := Label.new()
	pkl.text = "Pokérus: cepa"
	prow.add_child(pkl)
	_pkrs_cepa = SpinBox.new()
	_pkrs_cepa.name = "Cepa"
	_pkrs_cepa.min_value = 0
	_pkrs_cepa.max_value = 15
	_pkrs_cepa.value = 1
	_pkrs_cepa.tooltip_text = "Cepa 1-15 (0 = quitarlo)"
	prow.add_child(_pkrs_cepa)
	var pdl := Label.new()
	pdl.text = "días"
	prow.add_child(pdl)
	_pkrs_dias = SpinBox.new()
	_pkrs_dias.name = "Dias"
	_pkrs_dias.min_value = 0
	_pkrs_dias.max_value = 15
	_pkrs_dias.value = 2
	_pkrs_dias.tooltip_text = "Días que le quedan (0 = ya lo pasó: la carita)"
	prow.add_child(_pkrs_dias)
	# Los días de B2W2 para esa cepa (pokerusHandler: cepa módulo 4, más 1).
	_pkrs_cepa.value_changed.connect(func(v: float) -> void: _pkrs_dias.value = (int(v) & 3) + 1 if v > 0 else 0)
	_button(prow, "Dar Pokérus", _dar_pokerus)
	# Evoluciones del Pokémon elegido (EvolutionTree): forzar una con la escena de evolución.
	_evo_pick = OptionButton.new()
	_evo_pick.fit_to_longest_item = false
	right.add_child(_evo_pick)
	_party_list.item_selected.connect(func(_i: int) -> void: _fill_evolutions())
	var erow := HBoxContainer.new()
	right.add_child(erow)
	_button(erow, "Evolucionar", _force_evolution)
	_button(erow, "Kit Eevee + piedras", func() -> void:
		var e := PartyPokemon.create("eevee", 25)
		if e != null and data.add_to_party(e):
			for stone in [&"firestone", &"waterstone", &"thunderstone", &"leafstone", &"icestone"]:
				data.bag.add(stone, 1)
			_refresh_party()
			_refresh_bag_info()
			_say("Eevee Nv.25 y una de cada piedra: úsalas desde la mochila."))
	return tab


var _evo_pick: OptionButton
var _evo_options: Array = []
var _pkrs_cepa: SpinBox
var _pkrs_dias: SpinBox


## Da el Pokérus (cepa y días de los SpinBox) al Pokémon elegido en la lista del equipo; cepa 0 lo quita.
func _dar_pokerus() -> void:
	var sel := _party_list.get_selected_items()
	if sel.is_empty():
		_say("Elige un Pokémon del equipo.")
		return
	var p := data.party[sel[0]]
	if p.is_egg():
		_say("Un Huevo no puede tener Pokérus.")
		return
	p.dar_pokerus(int(_pkrs_cepa.value), int(_pkrs_dias.value))
	_refresh_party()
	_party_list.select(sel[0])
	if p.pokerus == 0:
		_say("%s ya no tiene Pokérus." % p.display_name())
	elif p.pokerus_activo():
		_say("%s tiene Pokérus (cepa %d, %d días)." % [p.display_name(), p.pokerus_cepa(), p.pokerus_dias()])
	else:
		_say("%s ya pasó el Pokérus (cepa %d)." % [p.display_name(), p.pokerus_cepa()])


func _fill_evolutions() -> void:
	_evo_pick.clear()
	_evo_options.clear()
	var sel := _party_list.get_selected_items()
	if sel.is_empty():
		return
	var p := data.party[sel[0]]
	for e in Evolutions.branches(p):
		_evo_options.append(e)
		_evo_pick.add_item("→ %s (%s)" % [e.into, e.describe()])
	if _evo_options.is_empty():
		_evo_pick.add_item("(no evoluciona)")


func _force_evolution() -> void:
	var sel := _party_list.get_selected_items()
	if sel.is_empty() or _evo_options.is_empty() or _evo_pick.selected < 0:
		_say("Elige un Pokémon que pueda evolucionar.")
		return
	var p := data.party[sel[0]]
	var e: Evolution = _evo_options[_evo_pick.selected]
	var scene := EvolutionScene.open_overlay(self, p, e, {"party": data.party, "bag": data.bag, "party_data": data}, 1)
	scene.finished.connect(func(ok: bool) -> void:
		_refresh_party()
		_fill_evolutions()
		_say("Ha evolucionado." if ok else "Evolución cancelada."))


func _load_species() -> void:
	_species_ids = BattleDex.get_all_ids("species")
	_fill_species()


func _fill_species() -> void:
	_species_list.clear()
	var f := BattleUtils.to_id(_species_filter.text)
	for id in _species_ids:
		if f.is_empty() or id.contains(f):
			_species_list.add_item(id)
	if _species_list.item_count > 0:
		var pick := 0
		for i in _species_list.item_count:
			if _species_list.get_item_text(i) == f:
				pick = i
				break
		_species_list.select(pick)


func _add_pokemon() -> void:
	var sel := _species_list.get_selected_items()
	if sel.is_empty():
		return
	if data.party.size() >= PlayerData.MAX_PARTY:
		_say("El equipo está lleno.")
		return
	var p := PartyPokemon.create(_species_list.get_item_text(sel[0]), int(_level.value))
	if p == null or not data.add_to_party(p):
		_say("No se pudo añadir.")
		return
	_say("Añadido %s Nv.%d (%s)." % [p.display_name(), p.level, ", ".join(p.moves)])
	_refresh_party()


func _refresh_party() -> void:
	_party_list.clear()
	for p in data.party:
		var held := GameItem.get_item(p.item)
		var pkrs := ""
		if p.pokerus_activo():
			pkrs = "PKRS %d/%d " % [p.pokerus_cepa(), p.pokerus_dias()]
		elif p.pokerus_curado():
			pkrs = "PKRS ya pasado "
		_party_list.add_item("%s Nv.%d  PS %d/%d %s %s%s" % [p.display_name(), p.level, p.hp, p.max_hp(),
			p.status.to_upper(), pkrs, ("◆ " + held.name) if held else ""])


# --- Combate de prueba ---------------------------------------------------------

## El rival del combate de prueba: [{species, level}]. Se recuerda mientras se juega.
static var battle_foe: Array = []
static var battle_kind := 1          # 0 salvaje, 1 entrenador
static var battle_double := false
static var battle_trainer_name := "Rival de prueba"
## Lo que dice el rival de prueba al perder.
static var battle_trainer_lose_text := "¡Vaya! ¡Me has ganado!"
## Clase del rival de prueba (data/trainer_classes.json): su sprite y su dinero base.
const DEBUG_TRAINER_CLASS := "pkmn_trainer_rival"
## Dificultad (0-255) de los Pokémon del rival de prueba: IV = dificultad × 31 / 255 (tr_tool.c).
## 255 = IV 31 en todo, como antes de que los IVs fueran aleatorios.
const DEBUG_TRAINER_DIFFICULTY := 255

const BATTLE_SINGLE_FORMAT := "gen9randombattle"
const BATTLE_DOUBLE_FORMAT := "gen9randomdoublesbattle"

var _battle_species: ItemList
var _battle_filter: LineEdit
var _battle_level: SpinBox
var _battle_mine: ItemList
var _battle_foe_list: ItemList
var _battle_kind: OptionButton
var _battle_double_check: CheckBox
var _battle_name: LineEdit


## Pestaña Combate: una lista de especies (buscar, nivel) que se añade a tu equipo (el de la
## partida) o al del rival, las dos listas y «Comenzar combate».
## Pestaña Combate: dos subpestañas para que quepa en 640 × 360: «Equipos» (especies, mi equipo y el
## rival) y «Mecánicas» (los flags de MecanicasCombate).
func _build_battle_tab() -> Control:
	var wrap := TabContainer.new()
	wrap.name = "Combate"
	wrap.add_child(_build_battle_teams())
	wrap.add_child(_build_mecanicas())
	wrap.set_tab_title(1, "Mecánicas")   # el nodo se llama «Mecanicas» (sin tilde, para buscarlo)
	return wrap


func _build_battle_teams() -> Control:
	var tab := HBoxContainer.new()
	tab.name = "Equipos"
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab.add_child(left)
	_battle_filter = LineEdit.new()
	_battle_filter.placeholder_text = "Buscar especie…"
	_battle_filter.text_changed.connect(func(_t: String) -> void: _fill_battle_species())
	left.add_child(_battle_filter)
	_battle_species = ItemList.new()
	_battle_species.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(_battle_species)
	var lrow := HBoxContainer.new()
	left.add_child(lrow)
	var ll := Label.new()
	ll.text = "Nivel"
	lrow.add_child(ll)
	_battle_level = SpinBox.new()
	_battle_level.min_value = 1
	_battle_level.max_value = 100
	_battle_level.value = 30
	lrow.add_child(_battle_level)
	_battle_gmax = CheckBox.new()
	_battle_gmax.text = "Factor Gigamax"
	_battle_gmax.tooltip_text = "Al añadirlo a tu equipo: con el Dinamax sale en su forma Gigamax (si la especie la tiene)"
	lrow.add_child(_battle_gmax)
	var addrow := HBoxContainer.new()
	left.add_child(addrow)
	_button(addrow, "→ Mi equipo", _battle_add_mine)
	_button(addrow, "→ Rival", _battle_add_foe)
	# Mi equipo (la partida)
	var mid := VBoxContainer.new()
	mid.custom_minimum_size = Vector2(190, 0)
	tab.add_child(mid)
	var ml := Label.new()
	ml.text = "Mi equipo (el de la partida)"
	mid.add_child(ml)
	_battle_mine = ItemList.new()
	_battle_mine.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid.add_child(_battle_mine)
	var mrow := HBoxContainer.new()
	mid.add_child(mrow)
	_button(mrow, "Quitar", func() -> void:
		var sel := _battle_mine.get_selected_items()
		if not sel.is_empty():
			data.remove_from_party(sel[0])
			_fill_battle_lists())
	_button(mrow, "Curar", func() -> void:
		data.heal_party()
		_fill_battle_lists())
	# Rival
	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(190, 0)
	tab.add_child(right)
	var rl := Label.new()
	rl.text = "Rival"
	right.add_child(rl)
	_battle_foe_list = ItemList.new()
	_battle_foe_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(_battle_foe_list)
	var rrow := HBoxContainer.new()
	right.add_child(rrow)
	_button(rrow, "Quitar", func() -> void:
		var sel := _battle_foe_list.get_selected_items()
		if not sel.is_empty():
			battle_foe.remove_at(sel[0])
			_fill_battle_lists())
	_button(rrow, "Vaciar", func() -> void:
		battle_foe.clear()
		_fill_battle_lists())
	_battle_kind = OptionButton.new()
	_battle_kind.add_item("Salvaje")
	_battle_kind.add_item("Entrenador")
	_battle_kind.selected = battle_kind
	_battle_kind.item_selected.connect(func(i: int) -> void: battle_kind = i)
	right.add_child(_battle_kind)
	_battle_name = LineEdit.new()
	_battle_name.text = battle_trainer_name
	_battle_name.placeholder_text = "Nombre del entrenador"
	_battle_name.text_changed.connect(func(t: String) -> void: battle_trainer_name = t)
	right.add_child(_battle_name)
	_battle_double_check = CheckBox.new()
	_battle_double_check.text = "Combate doble"
	_battle_double_check.button_pressed = battle_double
	_battle_double_check.toggled.connect(func(on: bool) -> void: battle_double = on)
	right.add_child(_battle_double_check)
	_button(right, "Comenzar combate", start_battle).theme_type_variation = GameTheme.BOTON_PRINCIPAL
	return tab


## Flags de las mecánicas de combate (MecanicasCombate): un selector No / Normal / Forzada por
## mecánica, la zona Dinamax y la carga del Teraorbe. Son los mismos que VAR_MECANICA_* de los .pks.
var _mecanica_opts := {}
var _battle_gmax: CheckBox
var _mecanica_estado: Label
var _zona_dinamax_check: CheckBox
var _teraorbe_check: CheckBox


func _build_mecanicas() -> Control:
	# Página «Mecánicas»: a la izquierda un selector por mecánica, la zona Dinamax, la carga del
	# Teraorbe y «Dar objetos clave»; a la derecha, qué se ofrecerá en combate y por qué no.
	var page := HBoxContainer.new()
	page.name = "Mecanicas"
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_child(col)
	var grid := GridContainer.new()
	grid.columns = 2
	col.add_child(grid)
	for k in MecanicasCombate.FLAGS:
		var l := Label.new()
		l.text = MecanicasCombate.NOMBRES[k]
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(l)
		var o := OptionButton.new()
		o.name = "Mecanica_" + k
		for txt in ["No", "Normal", "Forzada"]:
			o.add_item(txt)
		o.custom_minimum_size = Vector2(96, 0)
		o.item_selected.connect(func(i: int) -> void:
			MecanicasCombate.set_modo(k, i)
			_refresh_mecanicas())
		grid.add_child(o)
		_mecanica_opts[k] = o
	_zona_dinamax_check = CheckBox.new()
	_zona_dinamax_check.text = "Zona Dinamax"
	_zona_dinamax_check.tooltip_text = "FLAG_ZONA_DINAMAX: cuenta como zona Dinamax aunque el mapa no lo sea"
	_zona_dinamax_check.toggled.connect(func(on: bool) -> void:
		NovaScript.set_flag(MecanicasCombate.FLAG_ZONA_DINAMAX, on)
		_refresh_mecanicas())
	col.add_child(_zona_dinamax_check)
	_teraorbe_check = CheckBox.new()
	_teraorbe_check.text = "Teraorbe con carga"
	_teraorbe_check.toggled.connect(func(on: bool) -> void:
		NovaScript.set_flag(MecanicasCombate.FLAG_TERAORBE_SIN_CARGA, not on)
		_refresh_mecanicas())
	col.add_child(_teraorbe_check)
	var row2 := HBoxContainer.new()
	col.add_child(row2)
	_button(row2, "Dar objetos clave", func() -> void:
		for id in ["megaring", "zring", "dynamaxband", "teraorb"]:
			if GameItem.get_item(StringName(id)) != null and not data.bag.has(StringName(id)):
				data.bag.add(StringName(id), 1)
		_refresh_mecanicas())
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_child(right)
	var t := Label.new()
	t.text = "En el combate se ofrecerá:"
	right.add_child(t)
	_mecanica_estado = Label.new()
	_mecanica_estado.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mecanica_estado.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(_mecanica_estado)
	_refresh_mecanicas()
	return page


## Pone los selectores como están los flags y dice, por mecánica, si se ofrecerá y por qué no.
func _refresh_mecanicas() -> void:
	if _mecanica_estado == null:
		return
	var lines: PackedStringArray = []
	for k in _mecanica_opts:
		(_mecanica_opts[k] as OptionButton).set_block_signals(true)
		(_mecanica_opts[k] as OptionButton).selected = MecanicasCombate.modo(k)
		(_mecanica_opts[k] as OptionButton).set_block_signals(false)
		var m := MecanicasCombate.motivo(k)
		lines.append("%s: %s" % [MecanicasCombate.NOMBRES[k], "sí (si el Pokémon puede)" if m.is_empty() else "no, " + m])
	_zona_dinamax_check.set_pressed_no_signal(NovaScript.get_flag(MecanicasCombate.FLAG_ZONA_DINAMAX))
	_teraorbe_check.set_pressed_no_signal(MecanicasCombate.teraorbe_cargado())
	_mecanica_estado.text = "\n".join(lines)


func _fill_battle_species() -> void:
	if _battle_species == null:
		return
	_battle_species.clear()
	var f := BattleUtils.to_id(_battle_filter.text)
	for id in _species_ids:
		if f.is_empty() or id.contains(f):
			_battle_species.add_item(id)
	if _battle_species.item_count > 0:
		var pick := 0
		for i in _battle_species.item_count:
			if _battle_species.get_item_text(i) == f:
				pick = i
				break
		_battle_species.select(pick)


func _fill_battle_lists() -> void:
	if _battle_mine == null:
		return
	if _battle_species.item_count == 0:
		_fill_battle_species()
	_battle_mine.clear()
	for p in data.party:
		_battle_mine.add_item("%s Nv.%d  PS %d/%d" % [p.display_name(), p.level, p.hp, p.max_hp()])
	_battle_foe_list.clear()
	for e in battle_foe:
		_battle_foe_list.add_item("%s Nv.%d" % [e["species"], e["level"]])


func _battle_pick() -> String:
	var sel := _battle_species.get_selected_items()
	return _battle_species.get_item_text(sel[0]) if not sel.is_empty() else ""


func _battle_add_mine() -> void:
	var sp := _battle_pick()
	if sp.is_empty():
		return
	if data.party.size() >= PlayerData.MAX_PARTY:
		_say("Tu equipo está lleno.")
		return
	var p := PartyPokemon.create(sp, int(_battle_level.value))
	if p != null and _battle_gmax != null:
		p.gigantamax = _battle_gmax.button_pressed
	if p == null or not data.add_to_party(p):
		_say("No se pudo añadir.")
		return
	_say("A tu equipo: %s Nv.%d%s." % [p.display_name(), p.level, " (Gigamax)" if p.gigantamax else ""])
	_fill_battle_lists()
	_refresh_party()


func _battle_add_foe() -> void:
	var sp := _battle_pick()
	if sp.is_empty():
		return
	if battle_foe.size() >= PlayerData.MAX_PARTY:
		_say("El equipo del rival está lleno (6).")
		return
	battle_foe.append({"species": sp, "level": int(_battle_level.value)})
	_say("Al rival: %s Nv.%d." % [sp, int(_battle_level.value)])
	_fill_battle_lists()


## Lo que se le pide al mapa (RpgMap.request_battle, como los scripts .pks): salvaje con los
## Pokémon del rival o entrenador con ese equipo (texto de Showdown) y nombre.
func battle_info() -> Dictionary:
	var fmt := BATTLE_DOUBLE_FORMAT if battle_double else BATTLE_SINGLE_FORMAT
	if battle_kind == 0:
		var mons: Array = []
		for e in battle_foe:
			mons.append({"species": e["species"], "level": e["level"]})
		return {"kind": "wild", "pokemon": mons, "double": battle_double, "format": fmt}
	var sets := PackedStringArray()
	for e in battle_foe:
		var pk := PartyPokemon.create(String(e["species"]), int(e["level"]))
		if pk != null:
			# Los de un entrenador llevan el mismo IV en todo, según la dificultad de su ficha (tr_tool.c).
			pk.set_all_ivs(PartyPokemon.trainer_iv(DEBUG_TRAINER_DIFFICULTY))
			sets.append(pk.to_showdown_set())
	# Como un TrainerData de la clase del rival (sprite y dinero base de data/trainer_classes.json):
	# premio = nivel del último × base × 4 (BtlCalc_GetTrainerPrizeMoney).
	var td := TrainerData.new()
	td.class_id = DEBUG_TRAINER_CLASS
	td.team = "\n\n".join(sets)
	td.lose_text = battle_trainer_lose_text
	return {"kind": "trainer", "name": battle_trainer_name, "team": td.team, "prize": td.prize(),
		"lose_text": td.lose_text, "format": fmt, "sprite": td.battle_sprite(),
		"battle_music": td.battle_track(), "win_music": td.victory_track()}


## «Comenzar combate»: con los dos equipos. Desde el mapa, se lo pide (con su transición); abierto
## solo (F6), abre la escena de combate.
func start_battle() -> void:
	if battle_foe.is_empty():
		_say("Añade al menos un Pokémon al rival.")
		return
	if data.party.filter(func(p: PartyPokemon) -> bool: return not p.is_fainted()).is_empty():
		_say("Tu equipo necesita al menos un Pokémon que pueda luchar.")
		return
	if battle_double and (battle_foe.size() < 2 or data.party.filter(func(p: PartyPokemon) -> bool: return not p.is_fainted()).size() < 2):
		_say("Un combate doble necesita al menos dos Pokémon en cada equipo.")
		return
	var info := battle_info()
	var map := get_tree().current_scene as RpgMap
	var tree := get_tree()
	close()
	if map != null and map.request_battle(info):
		return
	# Mapa 3D: el campo lo lanza con su transición y vuelve a él al acabar (si no, el combate no
	# sabría a qué mapa volver y acabaría en el 2D de reserva).
	var actual := tree.current_scene
	var campo: Node = actual.get("campo") if actual != null and "campo" in actual else null
	if campo != null and campo.has_method("pedir_combate") and campo.pedir_combate(info):
		return
	# Sin mapa: la escena de combate directamente.
	var battle: Node = (load("res://scenes/battle/battle_scene.tscn") as PackedScene).instantiate()
	if info["kind"] == "wild":
		battle.encounter = battle.Encounter.WILD
		var sets := PackedStringArray()
		var salvajes: Array[PartyPokemon] = []
		for m in info["pokemon"]:
			var pk := PartyPokemon.create(String(m["species"]), int(m["level"]))
			salvajes.append(pk)
			sets.append(pk.to_showdown_set())
		battle.wild_team = "\n\n".join(sets)
		battle.wild_party = salvajes
	else:
		battle.encounter = battle.Encounter.TRAINER
		battle.trainer_name = info["name"]
		battle.trainer_team = info["team"]
		battle.trainer_sprite = String(info.get("sprite", ""))
		battle.prize_money = int(info.get("prize", 0))
		battle.trainer_lose_text = String(info.get("lose_text", ""))
	battle.battle_format = info["format"]
	tree.change_scene_to_node(battle)


# --- Partida ----------------------------------------------------------------

func _build_game_tab() -> Control:
	var tab := VBoxContainer.new()
	tab.name = "Partida"
	var mrow := HBoxContainer.new()
	tab.add_child(mrow)
	var ml := Label.new()
	ml.text = "Dinero"
	mrow.add_child(ml)
	_money = SpinBox.new()
	_money.max_value = PlayerData.MAX_MONEY
	_money.value = data.money
	mrow.add_child(_money)
	_button(mrow, "Fijar", func() -> void:
		data.money = int(_money.value)
		_refresh_bag_info()
		_say("Dinero: %d" % data.money))
	_button(tab, "Guardar partida (user://save.json)", func() -> void:
		var scene := get_tree().current_scene
		_say("Guardada." if GameState.save_game(scene as RpgMap if scene is RpgMap else null) == OK else "No se pudo guardar."))
	_button(tab, "Cargar partida", func() -> void:
		var pd := PlayerData.load_game()
		if pd == null:
			_say("No hay partida guardada.")
			return
		data = pd
		_refresh_party()
		_refresh_bag_info()
		_say("Partida cargada."))
	var drow := HBoxContainer.new()
	tab.add_child(drow)
	_button(drow, "Pokédex: ver todos", func() -> void:
		for id in Pokedex.national_list():
			data.pokedex.register_seen(id)
		_say("Pokédex: %d vistos." % data.pokedex.seen_count()))
	_button(drow, "Capturar todos", func() -> void:
		for id in Pokedex.national_list():
			data.pokedex.register_caught(id)
		_say("Pokédex: %d capturados." % data.pokedex.caught_count()))
	_button(drow, "Vaciar", func() -> void:
		data.pokedex = PokedexState.new()
		for p in data.party:
			data.pokedex.register_pokemon(p)
		_say("Pokédex vacía (solo el equipo)."))
	_button(tab, "Partida nueva (vacía)", func() -> void:
		data = PlayerData.new_game()
		_refresh_party()
		_refresh_bag_info()
		_say("Partida nueva."))
	return tab


# --- Flags ------------------------------------------------------------------

## Interruptores de GameFlags (experiencia, evolución en combate, cámara...). Se guardan con la
## partida; «Por defecto» vuelve al valor del proyecto.
func _build_flags_tab() -> Control:
	var tab := VBoxContainer.new()
	tab.name = "Flags"
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tab.add_child(scroll)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(box)
	_flag_box = box
	# Idioma de los textos del CSV (res://translations/nova.csv).
	var lang_row := HBoxContainer.new()
	lang_row.name = "LanguageRow"
	var lang_label := Label.new()
	lang_label.text = tr("DEBUG_LANGUAGE")
	lang_row.add_child(lang_label)
	var lang := OptionButton.new()
	lang.name = "Language"
	var codes: Array = NovaLanguage.LOCALES.keys()
	for c in codes:
		lang.add_item(NovaLanguage.LOCALES[c])
	lang.selected = maxi(0, codes.find(NovaLanguage.current()))
	lang.item_selected.connect(func(i: int) -> void:
		NovaLanguage.set_language(codes[i])
		_say("%s: %s" % [tr("DEBUG_LANGUAGE"), NovaLanguage.LOCALES[codes[i]]]))
	lang_row.add_child(lang)
	tab.add_child(lang_row)
	tab.move_child(lang_row, 0)
	_fill_flags()
	var row := HBoxContainer.new()
	tab.add_child(row)
	_button(row, "Todos por defecto", func() -> void:
		for n in GameFlags.names():
			GameFlags.reset(n)
			if GameFlags.is_int(n):
				GameFlags.set_value(n, int(GameFlags.default_value_of(n)))
			else:
				GameFlags.set_flag(n, GameFlags.default_of(n))
			GameFlags.reset(n)
		_fill_flags()
		_say("Flags con los valores del proyecto."))
	return tab


var _flag_box: VBoxContainer


func _fill_flags() -> void:
	_fill_flag_list(_flag_box, func(n: String) -> bool: return not n.begins_with("shader_") and not n.begins_with("weather_") and not n.begins_with("season_") and not n.begins_with("mecanica_"))


# --- Shaders ----------------------------------------------------------------

var _shader_box: VBoxContainer


## Flags de shaders (los que empiezan por «shader_»): se aplican en vivo al mapa de debajo.
func _build_shaders_tab() -> Control:
	var tab := VBoxContainer.new()
	tab.name = "Shaders"
	var info := Label.new()
	info.text = "Efectos de pantalla. Se ven al momento en el mapa de debajo y se guardan con la partida."
	info.theme_type_variation = GameTheme.TENUE
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tab.add_child(info)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tab.add_child(scroll)
	_shader_box = VBoxContainer.new()
	_shader_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_shader_box)
	_fill_flag_list(_shader_box, func(n: String) -> bool: return n.begins_with("shader_"))
	return tab


# --- Clima -------------------------------------------------------------------

var _weather_buttons := {}
var _weather_info: Label


## Climas de Black 2 / White 2 (RpgWeather): uno forzado o el del mapa, y su intensidad.
func _build_weather_tab() -> Control:
	var tab := VBoxContainer.new()
	tab.name = "Clima"
	var info := Label.new()
	info.text = "Climas de Black 2 / White 2. Se ven al momento en el mapa y se guardan con la partida."
	info.theme_type_variation = GameTheme.TENUE
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tab.add_child(info)
	var grid := GridContainer.new()
	grid.name = "Weathers"
	grid.columns = 2
	tab.add_child(grid)
	for k in RpgWeather.NAMES:
		var b := Button.new()
		b.name = "Weather_%d" % k
		b.text = RpgWeather.NAMES[k]
		b.toggle_mode = true
		b.theme_type_variation = GameTheme.BOTON_ALTERNAR
		b.tooltip_text = "WEATHER_%s" % RpgWeather.B2W2[k]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void: _set_weather(k))
		grid.add_child(b)
		_weather_buttons[k] = b
	var row := HBoxContainer.new()
	tab.add_child(row)
	_button(row, "Usar el del mapa", func() -> void: _set_weather(-1))
	var lab := Label.new()
	lab.text = "Intensidad (%)"
	row.add_child(lab)
	var spin := SpinBox.new()
	spin.name = "Intensity"
	spin.min_value = 0
	spin.max_value = 100
	spin.step = 10
	spin.value = GameFlags.value("weather_intensity")
	spin.value_changed.connect(func(v: float) -> void:
		GameFlags.set_value("weather_intensity", int(v))
		_refresh_map_weather())
	row.add_child(spin)
	_weather_info = Label.new()
	_weather_info.theme_type_variation = GameTheme.TENUE
	tab.add_child(_weather_info)
	_mark_weather()
	return tab


func _set_weather(k: int) -> void:
	GameFlags.set_value("weather_override", k)
	_refresh_map_weather()
	_mark_weather()
	_say("Clima: %s" % (RpgWeather.NAMES[k] if k >= 0 else "el del mapa"))


func _mark_weather() -> void:
	var forced := GameFlags.value("weather_override")
	var scene := get_tree().current_scene if is_inside_tree() else null
	var current: int = forced
	if forced < 0 and scene is RpgMap:
		current = (scene as RpgMap).weather
	elif forced < 0 and scene is Mapa3DBW2:
		current = (scene as Mapa3DBW2).clima_del_mapa()
	for k in _weather_buttons:
		_weather_buttons[k].button_pressed = k == current
	if _weather_info != null:
		_weather_info.text = ("Forzado: %s" % RpgWeather.NAMES[forced]) if forced >= 0 else "El del mapa%s" % ((": " + RpgWeather.NAMES[current]) if current >= 0 else "")


func _refresh_map_weather() -> void:
	var scene := get_tree().current_scene
	if scene != null and scene.has_method("refresh_weather"):
		scene.refresh_weather()


# --- Estación -----------------------------------------------------------------

var _season_buttons := {}
var _season_info: Label
var _season_banner_check: CheckButton


## Estaciones de Black 2 / White 2 (RpgSeason): una forzada o la del reloj (por mes, como B2W2), con
## o sin el cartel. El cambio se ve al momento en el mapa de debajo y se guarda con la partida.
func _build_season_tab() -> Control:
	var tab := VBoxContainer.new()
	tab.name = "Estación"
	var info := Label.new()
	info.text = "Estaciones de Black 2 / White 2: cambian cada mes (enero primavera, febrero verano...). " \
		+ "Forzar una la pone ya en el mapa; en el juego cambia al entrar por una puerta a un exterior."
	info.theme_type_variation = GameTheme.TENUE
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tab.add_child(info)
	var grid := GridContainer.new()
	grid.name = "Seasons"
	grid.columns = 2
	tab.add_child(grid)
	for k in RpgSeason.COUNT:
		var b := Button.new()
		b.name = "Season_%d" % k
		b.text = RpgSeason.name_of(k)
		b.toggle_mode = true
		b.theme_type_variation = GameTheme.BOTON_ALTERNAR
		b.tooltip_text = "SEASON_%s" % RpgSeason.FILE_NAMES[k].to_upper()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void: _set_season(k))
		grid.add_child(b)
		_season_buttons[k] = b
	var row := HBoxContainer.new()
	tab.add_child(row)
	_button(row, "La del reloj (por mes)", func() -> void: _set_season(-1))
	_button(row, "Ver el cartel", func() -> void:
		var scene := get_tree().current_scene
		if scene is RpgMap:
			close()
			var s := RpgSeason.current()
			(scene as RpgMap).show_season_banner(s, s))
	_season_banner_check = CheckButton.new()
	_season_banner_check.name = "Banner"
	_season_banner_check.text = "Cartel al cambiar"
	_season_banner_check.button_pressed = GameFlags.is_on("season_banner")
	_season_banner_check.toggled.connect(func(on: bool) -> void: GameFlags.set_flag("season_banner", on))
	row.add_child(_season_banner_check)
	_season_info = Label.new()
	_season_info.theme_type_variation = GameTheme.TENUE
	tab.add_child(_season_info)
	_mark_season()
	return tab


## Fuerza la estación `k` (-1 = la del reloj) y la pone ya en el mapa; con el cartel marcado, se
## cierra el menú para verlo (con las estaciones intermedias, como en B2W2).
func _set_season(k: int) -> void:
	RpgSeason.force(k)
	var scene := get_tree().current_scene if is_inside_tree() else null
	var banner := GameFlags.is_on("season_banner") and scene is RpgMap and RpgSeason.has_pending()
	if scene is RpgMap:
		(scene as RpgMap).refresh_season(banner)
	else:
		RpgSeason.set_current(RpgSeason.target())
	_mark_season()
	_say("Estación: %s" % (RpgSeason.name_of(k) if k >= 0 else "la del reloj (%s)" % RpgSeason.name_of(RpgSeason.target())))
	if banner:
		close()


func _mark_season() -> void:
	var forced := GameFlags.value("season_override")
	var current := RpgSeason.current()
	for k in _season_buttons:
		_season_buttons[k].button_pressed = k == current
	if _season_info != null:
		_season_info.text = "Ahora: %s (%s). Por el reloj: %s (mes %d)." % [RpgSeason.name_of(current),
			"forzada" if forced >= 0 else "la del reloj", RpgSeason.name_of(RpgSeason.real_time()), RpgSeason.month()]


## El mapa de debajo vuelve a mirar los flags de shaders.
func _refresh_map_shaders() -> void:
	var scene := get_tree().current_scene
	if scene != null and scene.has_method("refresh_post_fx"):
		scene.refresh_post_fx()


func _fill_flag_list(box: VBoxContainer, include: Callable) -> void:
	for c in box.get_children():
		c.queue_free()
	for n in GameFlags.names():
		if not include.call(n):
			continue
		var custom_value := PlayerData.current != null and PlayerData.current.flags.has(GameFlags.PREFIX + n)
		if GameFlags.is_int(n):
			# Valor entero (p. ej. seguidores 0..6): etiqueta y SpinBox.
			var row := HBoxContainer.new()
			row.name = "Flag_" + n
			var lab := Label.new()
			lab.text = "%s  (%s)" % [GameFlags.label(n), n]
			lab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(lab)
			var spin := SpinBox.new()
			spin.name = "Value"
			var r := GameFlags.int_range(n)
			spin.min_value = r.x
			spin.max_value = r.y
			spin.step = 1
			spin.value = GameFlags.value(n)
			spin.tooltip_text = "Valor de la partida" if custom_value else "Valor del proyecto"
			spin.value_changed.connect(func(v: float) -> void:
				GameFlags.set_value(n, int(v))
				_refresh_map_shaders()
				_say("%s: %d" % [GameFlags.label(n), int(v)]))
			row.add_child(spin)
			box.add_child(row)
			continue
		var cb := CheckButton.new()
		cb.text = "%s  (%s)" % [GameFlags.label(n), n]
		cb.button_pressed = GameFlags.is_on(n)
		var custom := PlayerData.current != null and PlayerData.current.flags.has(GameFlags.PREFIX + n)
		cb.tooltip_text = "Valor de la partida" if custom else "Valor del proyecto"
		cb.name = "Flag_" + n
		cb.toggled.connect(func(on: bool) -> void:
			GameFlags.set_flag(n, on)
			_refresh_map_shaders()
			_say("%s: %s" % [GameFlags.label(n), "sí" if on else "no"]))
		box.add_child(cb)


# --- Mensajes ------------------------------------------------------------------

var _msg_estilo: OptionButton
var _msg_campos: Dictionary = {}
var _msg_prueba: RpgMessageBox

## El diseño de la caja de mensajes (EstiloMensajeBW2, docs/MENSAJES.md): elegir un estilo de
## data/mensajes, cambiar su marco, colores, líneas, sitio y animaciones, probarlo encima del menú,
## usarlo por defecto en todo el juego y guardarlo en su .tres.
func _build_mensajes_tab() -> Control:
	var tab := VBoxContainer.new()
	tab.name = "Mensajes"
	var info := Label.new()
	info.text = "El diseño de la caja de mensajes (como B2W2). Los cambios valen ya en todo el juego; «Guardar» los deja en el .tres del estilo."
	info.theme_type_variation = GameTheme.TENUE
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tab.add_child(info)
	var fila := HBoxContainer.new()
	tab.add_child(fila)
	var l := Label.new()
	l.text = "Estilo"
	fila.add_child(l)
	_msg_estilo = OptionButton.new()
	_msg_estilo.name = "EstiloMensaje"
	for n in RpgMessageBox.estilos_disponibles():
		_msg_estilo.add_item(n)
		if n == RpgMessageBox.estilo_defecto:
			_msg_estilo.select(_msg_estilo.item_count - 1)
	_msg_estilo.item_selected.connect(func(_i: int) -> void: _llenar_mensajes())
	fila.add_child(_msg_estilo)
	var grid := GridContainer.new()
	grid.columns = 2
	tab.add_child(grid)
	var marco := OptionButton.new()
	for t in ["Diálogo normal", "Diálogo de pinchos (grito)", "Diálogo ondulado (pensamiento)", "Cartel", "Sistema (3×3)"]:
		marco.add_item(t)
	marco.item_selected.connect(func(i: int) -> void: _msg_poner("marco", i))
	_msg_fila(grid, "Marco", marco, "marco")
	var posicion := OptionButton.new()
	for t in ["Abajo", "Arriba", "Automática (según quién habla)"]:
		posicion.add_item(t)
	posicion.item_selected.connect(func(i: int) -> void: _msg_poner("posicion", i))
	_msg_fila(grid, "Sitio", posicion, "posicion")
	for c in [["color_fondo", "Fondo"], ["color_letra", "Letra"], ["color_sombra", "Sombra"], ["color_borde_cola", "Borde de la cola"]]:
		var cp := ColorPickerButton.new()
		cp.custom_minimum_size = Vector2(60, 0)
		var clave: String = c[0]
		cp.color_changed.connect(func(col: Color) -> void: _msg_poner(clave, col))
		_msg_fila(grid, c[1], cp, clave)
	var lineas := SpinBox.new()
	lineas.min_value = 1
	lineas.max_value = 6
	lineas.value_changed.connect(func(v: float) -> void: _msg_poner("lineas", int(v)))
	_msg_fila(grid, "Líneas", lineas, "lineas")
	var ancho := SpinBox.new()
	ancho.min_value = 0
	ancho.max_value = 40
	ancho.value_changed.connect(func(v: float) -> void: _msg_poner("ancho_piezas", int(v)))
	_msg_fila(grid, "Ancho (piezas, 0 = todo)", ancho, "ancho_piezas")
	for c in [["con_cola", "Cola hacia quien habla"], ["abrir_creciendo", "Abrir creciendo desde la cola"], ["deslizar", "Entrar deslizándose"]]:
		var cb := CheckBox.new()
		cb.text = c[1]
		var clave: String = c[0]
		cb.toggled.connect(func(v: bool) -> void: _msg_poner(clave, v))
		_msg_fila(grid, "", cb, clave)
	var botones := HBoxContainer.new()
	tab.add_child(botones)
	_button(botones, "Probar", func() -> void: probar_mensaje())
	_button(botones, "Usar por defecto", func() -> void:
		RpgMessageBox.estilo_defecto = _msg_nombre()
		_say("Estilo de mensajes por defecto: %s" % _msg_nombre()))
	_button(botones, "Guardar", func() -> void:
		var ruta := RpgMessageBox.ESTILOS.path_join(_msg_nombre() + ".tres")
		var err := ResourceSaver.save(_msg_actual(), ruta)
		_say("Guardado %s." % ruta if err == OK else "No se pudo guardar %s (%s)." % [ruta, error_string(err)]))
	_llenar_mensajes()
	return tab


func _msg_fila(grid: GridContainer, texto: String, control: Control, clave: String) -> void:
	var l := Label.new()
	l.text = texto
	grid.add_child(l)
	control.name = "Msg_" + clave
	grid.add_child(control)
	_msg_campos[clave] = control


func _msg_nombre() -> String:
	return _msg_estilo.get_item_text(_msg_estilo.selected) if _msg_estilo.selected >= 0 else RpgMessageBox.ESTILO_DEFECTO


func _msg_actual() -> EstiloMensajeBW2:
	return RpgMessageBox.estilo_por_nombre(_msg_nombre())


func _llenar_mensajes() -> void:
	var e := _msg_actual()
	for clave: String in _msg_campos:
		var c: Control = _msg_campos[clave]
		var v: Variant = e.get(clave)
		if c is OptionButton:
			(c as OptionButton).select(int(v))
		elif c is ColorPickerButton:
			(c as ColorPickerButton).color = v
		elif c is SpinBox:
			(c as SpinBox).set_value_no_signal(float(v))
		elif c is CheckBox:
			(c as CheckBox).set_pressed_no_signal(bool(v))


## Cambia una propiedad del estilo elegido (vale ya: las cajas usan el mismo recurso).
func _msg_poner(clave: String, valor: Variant) -> void:
	_msg_actual().set(clave, valor)
	if _msg_prueba != null and _msg_prueba.is_open():
		probar_mensaje()


## Enseña un mensaje de ejemplo con el estilo elegido, encima del menú.
func probar_mensaje() -> void:
	if _msg_prueba == null:
		_msg_prueba = RpgMessageBox.new()
		_msg_prueba.name = "PruebaMensaje"
		add_child(_msg_prueba)
		_msg_prueba.layer = 128
	var punto := get_viewport().get_visible_rect().size * Vector2(0.5, 0.25)
	_msg_prueba.show_message("¡Hola! Así se ve la caja de mensajes con el estilo «%s».\nPulsa A para seguir." % _msg_nombre(),
		false, _msg_nombre(), func() -> Vector2: return punto)


func _process(_delta: float) -> void:
	if _msg_prueba != null and _msg_prueba.is_open():
		var a := RpgInput.A if Input.is_action_just_pressed(&"nova_a") else 0
		_msg_prueba.update(a)


# --- Mapas 3D -----------------------------------------------------------------

const MAPS3D_DATA := "res://data/mapas3d"
const MAPS3D_SCENES := "res://scenes/maps3d"

## Mapas 3D de B2W2 recreados con sus recursos (Mapa3DBW2, docs/MAPA_3D_BW2.md): un botón por
## cada data/mapas3d/<zona>.json que tenga su escena. Esc en el mapa vuelve a la escena de antes.
func _build_maps3d_tab() -> Control:
	var tab := VBoxContainer.new()
	tab.name = "Mapas 3D"
	var info := Label.new()
	info.text = "Mapas de Black 2 / White 2 en 3D, con sus modelos, texturas y cámara. " \
		+ "Cruceta para andar, B para correr, Esc para volver."
	info.theme_type_variation = GameTheme.TENUE
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tab.add_child(info)
	var list := VBoxContainer.new()
	list.name = "Maps3D"
	tab.add_child(list)
	for zona in maps3d_list():
		var nombre := zona
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(MAPS3D_DATA.path_join(zona + ".json")))
		if parsed is Dictionary:
			nombre = str((parsed as Dictionary).get("nombre", zona))
		var b := _button(list, "%s (%s)" % [nombre, zona], func() -> void: open_map3d(zona))
		b.name = "Map3D_" + zona
	if list.get_child_count() == 0:
		var none := Label.new()
		none.text = "No hay mapas 3D (tools/rpg/build_bw2_mapa3d.py)."
		list.add_child(none)
	return tab


## Zonas con mapa 3D: las de data/mapas3d/*.json con su escena en scenes/maps3d/.
static func maps3d_list() -> PackedStringArray:
	var out := PackedStringArray()
	for f in DirAccess.get_files_at(MAPS3D_DATA):
		if f.ends_with(".json"):
			var zona := f.get_basename()
			if ResourceLoader.exists(MAPS3D_SCENES.path_join(zona + ".tscn")):
				out.append(zona)
	out.sort()
	return out


## Cierra el menú y abre el mapa 3D de `zona`; Esc en él vuelve a la escena actual.
func open_map3d(zona: String) -> void:
	var tree := get_tree()
	var actual := tree.current_scene
	# Abierto solo (F6, pestaña Escenas), el menú es la escena actual: close() cerraría el juego.
	var suelto := get_parent() == tree.root
	Mapa3DBW2.volver_a = actual.scene_file_path if actual != null and actual != self else ""
	if suelto:
		Mapa3DBW2.volver_a = SCENE
	else:
		closed.emit()
		queue_free()
	tree.change_scene_to_file(MAPS3D_SCENES.path_join(zona + ".tscn"))


func _button(parent: Control, text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.pressed.connect(action)
	parent.add_child(b)
	return b
