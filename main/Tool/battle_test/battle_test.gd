extends Control
class_name BattleTestTool
## Escena de pruebas del sistema de batalla (addons/nova_battle).
## Solo existe en Nova: NO forma parte del addon, así que no se envía a los
## proyectos creados. Permite explorar el Dex, probar tipos, calcular stats y
## jugar con el PRNG de Showdown.
##
## Se abre como pestaña "Battle Test" en la herramienta, o con F6 sobre la escena.

const DEX_TABLES: Array[String] = ["species", "moves", "abilities", "items", "conditions"]
const DEX_LABELS: Array[String] = ["Especies", "Movimientos", "Habilidades", "Objetos", "Condiciones"]
const STATUS_SOURCES: Array[String] = ["brn", "par", "psn", "tox", "powder", "sandstorm", "hail", "trapped"]

const COLOR_SUPER := Color(0.30, 0.75, 0.35)
const COLOR_RESIST := Color(0.85, 0.45, 0.25)
const COLOR_IMMUNE := Color(0.15, 0.15, 0.18)
const COLOR_NEUTRAL := Color(0.22, 0.24, 0.28)

# Dex
var dex_table: OptionButton
var dex_filter: LineEdit
var dex_list: ItemList
var dex_details: RichTextLabel
var dex_ids: Array = []

# Tipos
var type_attacker: OptionButton
var type_def1: OptionButton
var type_def2: OptionButton
var type_result: RichTextLabel

# Stats
var stat_species: LineEdit
var stat_level: SpinBox
var stat_nature: OptionButton
var stat_rows: Dictionary = {}
var stat_info: Label

# PRNG
var prng: BattlePRNG
var prng_seed: LineEdit
var prng_log: RichTextLabel
var prng_n: SpinBox
var prng_num: SpinBox
var prng_den: SpinBox


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 12)
	add_child(margin)

	var tabs := TabContainer.new()
	margin.add_child(tabs)

	tabs.add_child(_build_dex_tab(), true)
	tabs.add_child(_build_types_tab(), true)
	tabs.add_child(_build_stats_tab(), true)
	tabs.add_child(_build_prng_tab(), true)

	tabs.set_tab_title(0, "Dex")
	tabs.set_tab_title(1, "Tipos")
	tabs.set_tab_title(2, "Stats")
	tabs.set_tab_title(3, "PRNG")

	_refresh_dex_list()
	_refresh_types()
	_refresh_stats()
	_reset_prng()


# ===========================================================================
# Dex
# ===========================================================================

func _build_dex_tab() -> Control:
	var root := HBoxContainer.new()
	root.name = "Dex"
	root.add_theme_constant_override("separation", 12)

	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 300
	root.add_child(left)

	dex_table = OptionButton.new()
	for label in DEX_LABELS:
		dex_table.add_item(label)
	dex_table.item_selected.connect(func(_i: int) -> void: _refresh_dex_list())
	left.add_child(dex_table)

	dex_filter = LineEdit.new()
	dex_filter.placeholder_text = "Buscar..."
	dex_filter.clear_button_enabled = true
	dex_filter.text_changed.connect(func(_t: String) -> void: _refresh_dex_list())
	left.add_child(dex_filter)

	dex_list = ItemList.new()
	dex_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dex_list.item_selected.connect(_on_dex_selected)
	left.add_child(dex_list)

	dex_details = RichTextLabel.new()
	dex_details.bbcode_enabled = true
	dex_details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dex_details.selection_enabled = true
	root.add_child(dex_details)
	return root


func _refresh_dex_list() -> void:
	var table: String = DEX_TABLES[dex_table.selected]
	var query: String = BattleUtils.to_id(dex_filter.text)
	dex_ids = Array(BattleDex.get_all_ids(table)).filter(func(id: String) -> bool: return query.is_empty() or id.contains(query))
	dex_ids.sort()

	dex_list.clear()
	for id: String in dex_ids:
		dex_list.add_item(_dex_name(table, id))

	dex_details.text = "[color=gray]%d resultados. Elige uno de la lista.[/color]" % dex_ids.size()


func _dex_name(table: String, id: String) -> String:
	var entry: Variant = _dex_get(table, id)
	return id if entry == null else str(entry.name)


func _dex_get(table: String, id: String) -> Variant:
	match table:
		"species": return BattleDex.get_species(id)
		"moves": return BattleDex.get_move(id)
		"abilities": return BattleDex.get_ability(id)
		"items": return BattleDex.get_item(id)
		"conditions": return BattleDex.get_condition(id)
	return null


func _on_dex_selected(index: int) -> void:
	var table: String = DEX_TABLES[dex_table.selected]
	var id: String = dex_ids[index]
	var entry: Variant = _dex_get(table, id)
	var text: String = "[b][font_size=22]%s[/font_size][/b]  [color=gray](%s)[/color]\n\n" % [entry.name, id]

	match table:
		"species":
			text += "Tipos: %s\n" % ", ".join(entry.get_type_names())
			var stats: PackedStringArray = []
			for s in BattleUtils.STAT_IDS:
				stats.append("%s %d" % [s.to_upper(), int(entry.resolved().base_stats.get(s, 0))])
			text += "Base: %s  (BST %d)\n" % [" / ".join(stats), entry.get_base_stat_total()]
			text += "Habilidades: %s\n" % ", ".join(entry.abilities.values().map(func(a: BattleAbility) -> String: return a.name))
			text += "Peso: %s kg   Altura: %s m\n" % [entry.weight_kg, entry.height_m]
			if not entry.prevo.is_empty():
				text += "Evoluciona de: %s\n" % entry.prevo
			if not entry.evos.is_empty():
				text += "Evoluciona a: %s\n" % ", ".join(entry.evos)
		"moves":
			text += "Tipo: %s   Categoría: %s\n" % [entry.get_type_name(), entry.category]
			text += "Poder: %d   Precisión: %s   PP: %d (máx %d)\n" % [entry.base_power, "—" if entry.always_hits else str(entry.accuracy), entry.pp, entry.get_max_pp()]
			text += "Prioridad: %d   Objetivo: %s   Crítico: %d\n" % [entry.priority, entry.target, entry.crit_ratio]
			text += "Flags: %s\n" % ", ".join(entry.flags)
			for sec: BattleSecondary in entry.secondaries:
				text += "Secundario: %d%% %s %s %s\n" % [sec.chance, sec.status, sec.volatile_status, JSON.stringify(sec.boosts) if not sec.boosts.is_empty() else ""]
			if not entry.boosts.is_empty():
				text += "Boosts: %s\n" % JSON.stringify(entry.boosts)
		"abilities":
			text += "Valoración: %s\n" % entry.rating
		"items":
			text += "Baya: %s   Gema: %s\n" % [entry.is_berry, entry.is_gem]
			if not entry.fling.is_empty():
				text += "Lanzar: %s\n" % JSON.stringify(entry.fling)
		"conditions":
			text += "Duración: %d\n" % entry.duration

	var callbacks := BattleDex.get_callback_names(table, id)
	text += "\n[b]Callbacks de Showdown (%d)[/b] [color=gray]— lo que falta portar a GDScript[/color]\n" % callbacks.size()
	text += "[color=orange]%s[/color]\n" % (", ".join(callbacks) if not callbacks.is_empty() else "ninguno")
	var script_path: String = entry.get_script().resource_path
	if not script_path.begins_with("res://addons/nova_battle/data/"):
		text += "\n[b]Script propio:[/b] %s\n" % script_path
	if not entry.effects.is_empty():
		text += "[b]Componentes:[/b] %s\n" % ", ".join(entry.effects.map(func(e: BattleEffect) -> String: return e.describe()))
	if not entry.extra.is_empty():
		text += "\n[color=gray]Otros datos de Showdown:[/color]\n[code]%s[/code]\n" % JSON.stringify(entry.extra, "  ")
	text += "\n[color=gray]Resource: %s[/color]" % entry.resource_path
	dex_details.text = text


# ===========================================================================
# Tipos
# ===========================================================================

func _build_types_tab() -> Control:
	var root := VBoxContainer.new()
	root.name = "Tipos"
	root.add_theme_constant_override("separation", 10)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	root.add_child(row)

	var types: Array[String] = []
	for t in BattleDex.get_all_types():
		types.append(t.name)
	types.sort()

	type_attacker = OptionButton.new()
	for t in types:
		type_attacker.add_item(t)
	for s in STATUS_SOURCES:
		type_attacker.add_item(s)
	type_def1 = OptionButton.new()
	type_def2 = OptionButton.new()
	type_def2.add_item("(sin segundo tipo)")
	for t in types:
		type_def1.add_item(t)
		type_def2.add_item(t)

	for pair in [["Ataque:", type_attacker], ["Defensor:", type_def1], ["+", type_def2]]:
		var label := Label.new()
		label.text = pair[0]
		row.add_child(label)
		row.add_child(pair[1])
		pair[1].item_selected.connect(func(_i: int) -> void: _refresh_types())

	type_result = RichTextLabel.new()
	type_result.bbcode_enabled = true
	type_result.fit_content = true
	root.add_child(type_result)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(scroll)
	scroll.add_child(_build_type_matrix(types))
	return root


func _selected_defenders() -> Array[String]:
	var d: Array[String] = [type_def1.get_item_text(type_def1.selected)]
	if type_def2.selected > 0:
		d.append(type_def2.get_item_text(type_def2.selected))
	return d


func _refresh_types() -> void:
	var attacker: String = type_attacker.get_item_text(type_attacker.selected)
	var defenders: Array[String] = _selected_defenders()
	var level: int = BattleType.get_effectiveness(attacker, defenders)
	var immune: bool = not BattleType.get_immunity(attacker, defenders)
	var mult: float = BattleType.get_damage_multiplier(attacker, defenders)
	var verdict: String = "[color=gray]neutral[/color]"
	if immune:
		verdict = "[color=gray]INMUNE[/color]"
	elif level > 0:
		verdict = "[color=#4db859]súper eficaz[/color]"
	elif level < 0:
		verdict = "[color=#d97340]poco eficaz[/color]"
	type_result.text = "[font_size=26][b]%s → %s[/b][/font_size]\nMultiplicador: [b]x%s[/b]  (%s)\nNivel de efectividad (Dex.getEffectiveness): %+d    Inmunidad: %s" % [
		attacker, " / ".join(defenders), mult, verdict, level, "sí" if immune else "no"]


func _build_type_matrix(types: Array[String]) -> Control:
	var grid := GridContainer.new()
	grid.columns = types.size() + 1
	grid.add_theme_constant_override("h_separation", 2)
	grid.add_theme_constant_override("v_separation", 2)

	grid.add_child(_cell("ATK \\ DEF", Color.TRANSPARENT, 90))
	for t in types:
		grid.add_child(_cell(t.left(4), Color.TRANSPARENT, 38))
	for atk in types:
		grid.add_child(_cell(atk, Color.TRANSPARENT, 90))
		for def in types:
			var m: float = BattleType.get_damage_multiplier(atk, def)
			var color: Color = COLOR_NEUTRAL
			var txt: String = ""
			if m == 0.0:
				color = COLOR_IMMUNE
				txt = "0"
			elif m > 1.0:
				color = COLOR_SUPER
				txt = "2"
			elif m < 1.0:
				color = COLOR_RESIST
				txt = "½"
			grid.add_child(_cell(txt, color))
	return grid


func _cell(text: String, color: Color, min_width: int = 38) -> Control:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(min_width, 26)
	var style := StyleBoxFlat.new()
	style.bg_color = color
	panel.add_theme_stylebox_override("panel", style)
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 12)
	panel.add_child(label)
	return panel


# ===========================================================================
# Stats
# ===========================================================================

func _build_stats_tab() -> Control:
	var root := VBoxContainer.new()
	root.name = "Stats"
	root.add_theme_constant_override("separation", 10)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	root.add_child(top)

	stat_species = LineEdit.new()
	stat_species.text = "garchomp"
	stat_species.placeholder_text = "Especie"
	stat_species.custom_minimum_size.x = 200
	stat_species.text_changed.connect(func(_t: String) -> void: _refresh_stats())
	top.add_child(_labeled("Especie", stat_species))

	stat_level = SpinBox.new()
	stat_level.min_value = 1
	stat_level.max_value = 100
	stat_level.value = 100
	stat_level.value_changed.connect(func(_v: float) -> void: _refresh_stats())
	top.add_child(_labeled("Nivel", stat_level))

	stat_nature = OptionButton.new()
	var natures: Array[BattleNature] = BattleDex.get_all_natures()
	natures.sort_custom(func(a: BattleNature, b: BattleNature) -> bool: return a.name < b.name)
	for n in natures:
		var suffix: String = "" if n.is_neutral() else "  (+%s −%s)" % [n.plus, n.minus]
		stat_nature.add_item(n.name + suffix)
		stat_nature.set_item_metadata(stat_nature.item_count - 1, n.id)
	stat_nature.item_selected.connect(func(_i: int) -> void: _refresh_stats())
	top.add_child(_labeled("Naturaleza", stat_nature))

	var grid := GridContainer.new()
	grid.columns = 7
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 6)
	root.add_child(grid)
	for h in ["Stat", "Base", "IV (0-31)", "EV (0-252)", "Etapa (-6..+6)", "Final", "Con etapa"]:
		var l := Label.new()
		l.text = h
		l.add_theme_color_override("font_color", Color.GRAY)
		grid.add_child(l)

	for s in BattleUtils.STAT_IDS:
		var row: Dictionary = {}
		var name_label := Label.new()
		name_label.text = s.to_upper()
		grid.add_child(name_label)
		row["base"] = Label.new()
		grid.add_child(row["base"])
		row["iv"] = _spin(0, 31, 31)
		grid.add_child(row["iv"])
		row["ev"] = _spin(0, 252, 0, 4)
		grid.add_child(row["ev"])
		row["boost"] = _spin(-6, 6, 0)
		row["boost"].editable = s != "hp"
		grid.add_child(row["boost"])
		row["final"] = Label.new()
		row["final"].add_theme_font_size_override("font_size", 20)
		grid.add_child(row["final"])
		row["boosted"] = Label.new()
		grid.add_child(row["boosted"])
		stat_rows[s] = row

	stat_info = Label.new()
	root.add_child(stat_info)
	return root


func _spin(min_v: int, max_v: int, value: int, step: int = 1) -> SpinBox:
	var spin := SpinBox.new()
	spin.min_value = min_v
	spin.max_value = max_v
	spin.step = step
	spin.value = value
	spin.value_changed.connect(func(_v: float) -> void: _refresh_stats())
	return spin


func _labeled(text: String, control: Control) -> Control:
	var box := VBoxContainer.new()
	var label := Label.new()
	label.text = text
	label.add_theme_color_override("font_color", Color.GRAY)
	box.add_child(label)
	box.add_child(control)
	return box


func _refresh_stats() -> void:
	if stat_rows.is_empty():
		return

	var species: BattleSpecies = BattleDex.get_species(stat_species.text)
	if species == null:
		stat_info.text = "Especie no encontrada: '%s'" % stat_species.text
		return

	var nature: BattleNature = BattleDex.get_nature(stat_nature.get_item_metadata(stat_nature.selected))
	var ivs: Dictionary = {}
	var evs: Dictionary = {}
	var ev_total: int = 0
	for s in BattleUtils.STAT_IDS:
		ivs[s] = int(stat_rows[s]["iv"].value)
		evs[s] = int(stat_rows[s]["ev"].value)
		ev_total += evs[s]

	var stats: Dictionary = BattleStats.calculate_all(species.resolved().base_stats, ivs, evs, int(stat_level.value), nature)
	for s in BattleUtils.STAT_IDS:
		var row: Dictionary = stat_rows[s]
		row["base"].text = str(int(species.resolved().base_stats[s]))
		row["final"].text = str(stats[s])
		row["boosted"].text = "—" if s == "hp" else str(BattleStats.with_boost(stats[s], int(row["boost"].value)))

	stat_info.text = "%s  [%s]   EVs usados: %d / 510%s" % [
		species.name, "/".join(species.resolved().get_type_names()), ev_total, "   ⚠ supera el máximo" if ev_total > 510 else ""]


# ===========================================================================
# PRNG
# ===========================================================================

func _build_prng_tab() -> Control:
	var root := VBoxContainer.new()
	root.name = "PRNG"
	root.add_theme_constant_override("separation", 8)

	var seed_row := HBoxContainer.new()
	seed_row.add_theme_constant_override("separation", 8)
	root.add_child(seed_row)

	prng_seed = LineEdit.new()
	prng_seed.text = "sodium,00000001000000020000000300000004"
	prng_seed.custom_minimum_size.x = 520
	seed_row.add_child(_labeled("Semilla (sodium,<hex> | gen5,<hex> | a,b,c,d)", prng_seed))
	seed_row.add_child(_button("Reiniciar", _reset_prng))
	seed_row.add_child(_button("Semilla aleatoria", func() -> void:
		prng_seed.text = BattlePRNG.generate_seed()
		_reset_prng()))

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	root.add_child(actions)

	prng_n = _spin(1, 1000, 6)
	prng_num = _spin(0, 1000, 217)
	prng_den = _spin(1, 1000, 256)
	actions.add_child(_button("next (u32)", func() -> void: _log("next_u32() = %d" % prng.next_u32())))
	actions.add_child(_labeled("n", prng_n))
	actions.add_child(_button("random_int(n)", func() -> void: _log("random_int(%d) = %d" % [prng_n.value, prng.random_int(int(prng_n.value))])))
	actions.add_child(_labeled("num", prng_num))
	actions.add_child(_labeled("den", prng_den))
	actions.add_child(_button("random_chance", func() -> void:
		_log("random_chance(%d, %d) = %s" % [prng_num.value, prng_den.value, prng.random_chance(int(prng_num.value), int(prng_den.value))])))
	actions.add_child(_button("shuffle [1..6]", func() -> void:
		var arr: Array = [1, 2, 3, 4, 5, 6]
		prng.shuffle(arr)
		_log("shuffle([1..6]) = %s" % str(arr))))
	actions.add_child(_button("clone", func() -> void:
		var c: BattlePRNG = prng.clone()
		_log("clone: next=%d (el original sigue en %s)" % [c.next_u32(), prng.get_seed().left(20)])))

	prng_log = RichTextLabel.new()
	prng_log.bbcode_enabled = true
	prng_log.scroll_following = true
	prng_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(prng_log)
	return root


func _button(text: String, callback: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.pressed.connect(callback)
	return b


func _reset_prng() -> void:
	prng = BattlePRNG.new(prng_seed.text.strip_edges())
	prng_log.clear()
	_log("[color=gray]Semilla inicial: %s[/color]" % prng.starting_seed)


func _log(text: String) -> void:
	prng_log.append_text(text + "\n")
