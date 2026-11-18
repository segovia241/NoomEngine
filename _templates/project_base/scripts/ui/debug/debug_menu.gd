class_name DebugMenu
extends PanelContainer
## Menú de depuración (Start > DEBUG): añadir objetos a la mochila, Pokémon al equipo y
## cambiar datos de la partida (PlayerData.current). Pensado para teclado y ratón: Tab/flechas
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
	if theme == null:
		theme = Theme.new()
		theme.default_font_size = 11
	var root := VBoxContainer.new()
	add_child(root)
	var head := HBoxContainer.new()
	root.add_child(head)
	var title := Label.new()
	title.text = "DEBUG"
	title.add_theme_color_override("font_color", Color(0.95, 0.55, 0.2))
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
	tabs.add_child(_build_game_tab())
	tabs.add_child(_build_flags_tab())
	tabs.add_child(_build_shaders_tab())
	tabs.add_child(_build_weather_tab())
	_status = Label.new()
	_status.add_theme_font_size_override("font_size", 11)
	_status.add_theme_color_override("font_color", Color(0.6, 0.9, 0.6))
	root.add_child(_status)
	_load_items()
	_load_species()
	_refresh_party()
	_refresh_bag_info()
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
	_item_list.add_theme_font_size_override("font_size", 11)
	_item_list.item_selected.connect(func(_i: int) -> void: _show_item())
	_item_list.item_activated.connect(func(_i: int) -> void: _add_item())
	left.add_child(_item_list)
	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(200, 0)
	tab.add_child(right)
	_item_info = Label.new()
	_item_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_item_info.custom_minimum_size = Vector2(200, 90)
	_item_info.add_theme_font_size_override("font_size", 10)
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
	_button(right, "Añadir a la mochila", _add_item)
	_button(right, "99 de cada uno de la lista", _add_all_listed)
	_button(right, "Vaciar la mochila", func() -> void:
		data.bag.clear()
		_refresh_bag_info()
		_say("Mochila vacía."))
	_bag_info = Label.new()
	_bag_info.add_theme_font_size_override("font_size", 10)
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
	_species_list.add_theme_font_size_override("font_size", 11)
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
	_button(right, "Añadir al equipo", _add_pokemon)
	var pl := Label.new()
	pl.text = "Equipo (%d máx.)" % PlayerData.MAX_PARTY
	right.add_child(pl)
	_party_list = ItemList.new()
	_party_list.custom_minimum_size = Vector2(220, 110)
	_party_list.add_theme_font_size_override("font_size", 10)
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
	# Evoluciones del Pokémon elegido (EvolutionTree): forzar una con la escena de evolución.
	_evo_pick = OptionButton.new()
	_evo_pick.add_theme_font_size_override("font_size", 10)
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
		_party_list.add_item("%s Nv.%d  PS %d/%d %s %s" % [p.display_name(), p.level, p.hp, p.max_hp(),
			p.status.to_upper(), ("◆ " + held.name) if held else ""])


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
	lang_label.add_theme_font_size_override("font_size", 11)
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
	_fill_flag_list(_flag_box, func(n: String) -> bool: return not n.begins_with("shader_") and not n.begins_with("weather_"))


# --- Shaders ----------------------------------------------------------------

var _shader_box: VBoxContainer


## Flags de shaders (los que empiezan por «shader_»): se aplican en vivo al mapa de debajo.
func _build_shaders_tab() -> Control:
	var tab := VBoxContainer.new()
	tab.name = "Shaders"
	var info := Label.new()
	info.text = "Efectos de pantalla. Se ven al momento en el mapa de debajo y se guardan con la partida."
	info.add_theme_font_size_override("font_size", 11)
	info.modulate = Color(1, 1, 1, 0.7)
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
	info.add_theme_font_size_override("font_size", 11)
	info.modulate = Color(1, 1, 1, 0.7)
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
		b.add_theme_font_size_override("font_size", 11)
		b.tooltip_text = "B2W2: WEATHER_%s" % RpgWeather.B2W2[k]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void: _set_weather(k))
		grid.add_child(b)
		_weather_buttons[k] = b
	var row := HBoxContainer.new()
	tab.add_child(row)
	_button(row, "Usar el del mapa", func() -> void: _set_weather(-1))
	var lab := Label.new()
	lab.text = "Intensidad (%)"
	lab.add_theme_font_size_override("font_size", 11)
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
	_weather_info.add_theme_font_size_override("font_size", 11)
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
	for k in _weather_buttons:
		_weather_buttons[k].button_pressed = k == current
	if _weather_info != null:
		_weather_info.text = ("Forzado: %s" % RpgWeather.NAMES[forced]) if forced >= 0 else "El del mapa%s" % ((": " + RpgWeather.NAMES[current]) if current >= 0 else "")


func _refresh_map_weather() -> void:
	var scene := get_tree().current_scene
	if scene != null and scene.has_method("refresh_weather"):
		scene.refresh_weather()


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
			lab.add_theme_font_size_override("font_size", 11)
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
		cb.add_theme_font_size_override("font_size", 11)
		cb.button_pressed = GameFlags.is_on(n)
		var custom := PlayerData.current != null and PlayerData.current.flags.has(GameFlags.PREFIX + n)
		cb.tooltip_text = "Valor de la partida" if custom else "Valor del proyecto"
		cb.name = "Flag_" + n
		cb.toggled.connect(func(on: bool) -> void:
			GameFlags.set_flag(n, on)
			_refresh_map_shaders()
			_say("%s: %s" % [GameFlags.label(n), "sí" if on else "no"]))
		box.add_child(cb)


func _button(parent: Control, text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", 11)
	b.pressed.connect(action)
	parent.add_child(b)
	return b
