extends VBoxContainer
class_name BattleTeamEditor
## Editor de un equipo para el Battle Lab: modo aleatorio (lo genera el formato al empezar)
## o personalizado (hasta 6 miembros editables). Trabaja con los sets de Showdown
## ({species, item, ability, moves, nature, evs, ivs, level, gender, shiny, teraType…})
## usando el Dex nativo de la generación elegida. Importa/exporta texto de Showdown,
## guarda/carga el equipo como recurso `BattleTeam` (.tres) y lo valida contra un formato.

signal changed

const STATS: Array[String] = ["hp", "atk", "def", "spa", "spd", "spe"]
const STAT_LABELS: Dictionary = {"hp": "PS", "atk": "Atk", "def": "Def", "spa": "SpA", "spd": "SpD", "spe": "Vel"}
const MAX_MEMBERS := 6
const TEAMS_DIR := "res://data/teams"
const HIDDEN_NONSTANDARD: Array[String] = ["Custom", "Future"]

## Catálogos por generación (compartidos por todos los editores).
static var _catalogs: Dictionary = {}

var title: String = "Equipo"
var accent: Color = Color.WHITE
var gen: int = 9
var doubles: bool = false
var sets: Array = []            # sets de Showdown (Dictionary)

var _cur: int = -1
var _loading: bool = false

# --- UI ---
var mode_opt: OptionButton
var random_box: Control
var custom_box: Control
var slots_row: HBoxContainer
var slot_buttons: Array[Button] = []
var editor_box: Control
var msg_label: Label
var validate_opt: OptionButton
var w: Dictionary = {}          # widgets del miembro
var _io_dialog: AcceptDialog
var _io_text: TextEdit
var _file_dialog: FileDialog


# ===========================================================================
# Catálogo del Dex
# ===========================================================================

static func to_id(s: Variant) -> String:
	var out := ""
	for c in String(s).to_lower():
		if (c >= "a" and c <= "z") or (c >= "0" and c <= "9"):
			out += c
	return out


static func dex_for(g: int) -> Variant:
	return PSDexMod.Dex.forGen(g)


static func catalog(g: int) -> Dictionary:
	if _catalogs.has(g):
		return _catalogs[g]
	var dex: Variant = dex_for(g)
	var c := {"species": [], "moves": [], "items": [], "abilities": [], "natures": [], "types": []}
	for s in dex.species.all():
		if not JS.truthy(JS.getp(s, "exists")) or HIDDEN_NONSTANDARD.has(str(JS.getp(s, "isNonstandard"))):
			continue
		var nm := String(JS.getp(s, "name"))
		var ns: Variant = JS.getp(s, "isNonstandard")
		c["species"].append({"id": nm, "text": nm, "key": BattleSearchPicker.key_of(nm),
			"hint": "/".join(PackedStringArray(JS.getp(s, "types"))) + ("  [%s]" % ns if JS.truthy(ns) else "")})
	for m in dex.moves.all():
		if not JS.truthy(JS.getp(m, "exists")) or HIDDEN_NONSTANDARD.has(str(JS.getp(m, "isNonstandard"))):
			continue
		if JS.truthy(JS.getp(m, "isZ")) or JS.truthy(JS.getp(m, "isMax")):
			continue
		var nm := String(JS.getp(m, "name"))
		var bp := int(JS.to_num(JS.getp(m, "basePower")))
		c["moves"].append({"id": nm, "text": nm, "key": BattleSearchPicker.key_of(nm), "mid": String(JS.getp(m, "id")),
			"hint": "%s · %s%s" % [JS.getp(m, "type"), JS.getp(m, "category"), (" · %d" % bp) if bp > 0 else ""]})
	for it in dex.items.all():
		if not JS.truthy(JS.getp(it, "exists")) or HIDDEN_NONSTANDARD.has(str(JS.getp(it, "isNonstandard"))):
			continue
		var nm := String(JS.getp(it, "name"))
		c["items"].append({"id": nm, "text": nm, "key": BattleSearchPicker.key_of(nm)})
	for a in dex.abilities.all():
		if not JS.truthy(JS.getp(a, "exists")) or HIDDEN_NONSTANDARD.has(str(JS.getp(a, "isNonstandard"))):
			continue
		var nm := String(JS.getp(a, "name"))
		c["abilities"].append({"id": nm, "text": nm, "key": BattleSearchPicker.key_of(nm)})
	for n in dex.natures.all():
		c["natures"].append(String(JS.getp(n, "name")))
	for t in dex.types.all():
		if JS.truthy(JS.getp(t, "exists")) and not JS.truthy(JS.getp(t, "isNonstandard")):
			c["types"].append(String(JS.getp(t, "name")))
	for k in ["species", "moves", "items", "abilities"]:
		(c[k] as Array).sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return String(a["text"]) < String(b["text"]))
	(c["natures"] as Array).sort()
	(c["types"] as Array).sort()
	_catalogs[g] = c
	return c


func _species_obj(name: String) -> Variant:
	if name.is_empty():
		return null
	var s: Variant = dex_for(gen).species.get_(name)
	return s if JS.truthy(JS.getp(s, "exists")) else null


# ===========================================================================
# UI
# ===========================================================================

func _ready() -> void:
	add_theme_constant_override("separation", 6)
	var head := HBoxContainer.new()
	add_child(head)
	var t := Label.new()
	t.text = title
	t.add_theme_font_size_override("font_size", 20)
	t.add_theme_color_override("font_color", accent)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	mode_opt = OptionButton.new()
	mode_opt.add_item("Aleatorio")
	mode_opt.add_item("Personalizado")
	mode_opt.item_selected.connect(func(_i: int) -> void:
		_update_mode()
		changed.emit())
	head.add_child(mode_opt)

	random_box = Label.new()
	(random_box as Label).text = "Se generará un equipo aleatorio del formato al empezar el combate.\nCambia a «Personalizado» para crearlo o editarlo."
	(random_box as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	random_box.add_theme_color_override("font_color", Color(0.7, 0.7, 0.75))
	add_child(random_box)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	custom_box = scroll
	var cv := VBoxContainer.new()
	cv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(cv)

	var tools := HFlowContainer.new()
	cv.add_child(tools)
	_tool_button(tools, "🎲 Equipo aleatorio", "randomize_team", randomize_team, "Rellena el equipo con uno aleatorio del formato (después puedes editarlo)")
	_tool_button(tools, "Importar", "import", _open_import, "Pegar un equipo en formato de Showdown")
	_tool_button(tools, "Exportar", "export", _open_export, "Ver el equipo en formato de Showdown")
	_tool_button(tools, "Cargar .tres", "load", _open_load, "Cargar un recurso BattleTeam")
	_tool_button(tools, "Guardar .tres", "save", _open_save, "Guardar como recurso BattleTeam en " + TEAMS_DIR)
	_tool_button(tools, "Vaciar", "clear", func() -> void: set_sets([]), "Quitar todos los miembros")
	var vrow := HBoxContainer.new()
	cv.add_child(vrow)
	_tool_button(vrow, "Validar contra", "validate", _validate, "Comprobar el equipo con el validador de Showdown")
	validate_opt = OptionButton.new()
	validate_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	validate_opt.fit_to_longest_item = false
	vrow.add_child(validate_opt)

	slots_row = HBoxContainer.new()
	cv.add_child(slots_row)
	for i in MAX_MEMBERS:
		var b := Button.new()
		b.toggle_mode = true
		b.name = "slot_%d" % i
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.clip_text = true
		b.custom_minimum_size.x = 40
		b.pressed.connect(_on_slot.bind(i))
		slots_row.add_child(b)
		slot_buttons.append(b)

	editor_box = _build_member_editor()
	cv.add_child(editor_box)

	msg_label = Label.new()
	msg_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cv.add_child(msg_label)

	_io_dialog = AcceptDialog.new()
	_io_dialog.min_size = Vector2i(520, 420)
	_io_text = TextEdit.new()
	_io_dialog.add_child(_io_text)
	_io_dialog.confirmed.connect(_on_io_confirmed)
	add_child(_io_dialog)

	_update_mode()
	_refresh_slots()


func _tool_button(parent: Control, text: String, nm: String, cb: Callable, tip: String = "") -> Button:
	var b := Button.new()
	b.text = text
	b.name = nm
	b.tooltip_text = tip
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


func _labeled(grid: GridContainer, label: String, ctl: Control) -> Control:
	var l := Label.new()
	l.text = label
	grid.add_child(l)
	ctl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_child(ctl)
	return ctl


func _build_member_editor() -> Control:
	var box := VBoxContainer.new()
	var grid := GridContainer.new()
	grid.columns = 4
	box.add_child(grid)

	w["species"] = _labeled(grid, "Especie", _picker("species", "(elige especie)", false))
	w["nick"] = _labeled(grid, "Mote", LineEdit.new())
	(w["nick"] as LineEdit).text_changed.connect(func(t: String) -> void: _set_field("name", t))
	var lvl := SpinBox.new()
	lvl.min_value = 1
	lvl.max_value = 100
	lvl.value_changed.connect(func(v: float) -> void:
		_set_field("level", int(v))
		_refresh_stats())
	w["level"] = _labeled(grid, "Nivel", lvl)
	var gender := OptionButton.new()
	for g in ["Auto", "M", "F"]:
		gender.add_item(g)
	gender.item_selected.connect(func(i: int) -> void: _set_field("gender", ["", "M", "F"][i]))
	w["gender"] = _labeled(grid, "Género", gender)
	w["ability"] = _labeled(grid, "Habilidad", _picker("ability", "(ninguna)", true))
	w["item"] = _labeled(grid, "Objeto", _picker("item", "(ninguno)", true))
	var nature := OptionButton.new()
	nature.item_selected.connect(func(i: int) -> void:
		_set_field("nature", nature.get_item_text(i))
		_refresh_stats())
	w["nature"] = _labeled(grid, "Naturaleza", nature)
	var tera := OptionButton.new()
	tera.item_selected.connect(func(i: int) -> void: _set_field("teraType", "" if i == 0 else tera.get_item_text(i)))
	w["tera"] = _labeled(grid, "Teratipo", tera)
	var shiny := CheckBox.new()
	shiny.text = "Shiny"
	shiny.toggled.connect(func(on: bool) -> void: _set_field("shiny", on))
	w["shiny"] = _labeled(grid, "", shiny)
	var gmax := CheckBox.new()
	gmax.text = "Gigamax"
	gmax.toggled.connect(func(on: bool) -> void: _set_field("gigantamax", on))
	w["gmax"] = _labeled(grid, "", gmax)

	var mhead := HBoxContainer.new()
	box.add_child(mhead)
	var ml := Label.new()
	ml.text = "Movimientos (✓ = los que aprende; en gris: el resto)"
	ml.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mhead.add_child(ml)
	_tool_button(mhead, "🎲 Movimientos", "random_moves", randomize_moves, "4 movimientos al azar de los que aprende")
	var mgrid := GridContainer.new()
	mgrid.columns = 2
	box.add_child(mgrid)
	var moves: Array = []
	for k in 4:
		var p := _picker("move%d" % k, "—", true)
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mgrid.add_child(p)
		moves.append(p)
	w["moves"] = moves

	var sgrid := GridContainer.new()
	sgrid.columns = 7
	box.add_child(sgrid)
	sgrid.add_child(Label.new())
	for s in STATS:
		var l := Label.new()
		l.text = STAT_LABELS[s]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sgrid.add_child(l)
	for row in [["evs", 0, 252, 4], ["ivs", 0, 31, 1]]:
		var rl := Label.new()
		rl.text = String(row[0]).to_upper()
		sgrid.add_child(rl)
		var spins: Dictionary = {}
		for s in STATS:
			var sp := SpinBox.new()
			sp.min_value = row[1]
			sp.max_value = row[2]
			sp.step = row[3]
			sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			sp.value_changed.connect(_on_stat.bind(String(row[0]), s))
			sgrid.add_child(sp)
			spins[s] = sp
		w[row[0]] = spins
	var stats := Label.new()
	stats.add_theme_color_override("font_color", Color(0.75, 0.85, 1.0))
	stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(stats)
	w["stats"] = stats

	var actions := HBoxContainer.new()
	box.add_child(actions)
	_tool_button(actions, "◀ Mover", "move_left", func() -> void: _move_member(-1))
	_tool_button(actions, "Mover ▶", "move_right", func() -> void: _move_member(1))
	_tool_button(actions, "Duplicar", "duplicate", _duplicate_member)
	_tool_button(actions, "Quitar", "remove", _remove_member)
	return box


func _picker(field: String, empty: String, allow_empty: bool) -> BattleSearchPicker:
	var p := BattleSearchPicker.new()
	p.name = "pick_" + field
	p.empty_text = empty
	p.allow_empty = allow_empty
	p.set_value("", "")
	p.picked.connect(_on_picked.bind(field))
	return p


# ===========================================================================
# API
# ===========================================================================

func is_random() -> bool:
	return mode_opt.selected == 0


func set_random(on: bool) -> void:
	mode_opt.select(0 if on else 1)
	_update_mode()


## Generación y modo; recalcula catálogos y listas de validación.
func configure(g: int, is_doubles: bool) -> void:
	gen = g
	doubles = is_doubles
	_fill_validate_formats()
	_load_member()


## Texto para PSBattleRunner: "" = aleatorio; si no, el equipo empaquetado.
func get_team_for_battle() -> String:
	if is_random():
		return ""
	return PSTeamsMod.Teams.pack(_clean_sets())


## Problemas que impiden empezar ("" = listo).
func check_ready() -> String:
	if is_random():
		return ""
	if sets.is_empty():
		return "%s: el equipo está vacío (añade un Pokémon o usa «Aleatorio»)." % title
	for i in sets.size():
		var s: Dictionary = sets[i]
		if String(s.get("species", "")).is_empty():
			return "%s: el miembro %d no tiene especie." % [title, i + 1]
		if _clean_moves(s).is_empty():
			return "%s: %s no tiene movimientos." % [title, s["species"]]
	return ""


func set_sets(new_sets: Array) -> void:
	sets = []
	for s in new_sets.slice(0, MAX_MEMBERS):
		sets.append(_normalize(s))
	_cur = 0 if not sets.is_empty() else -1
	_refresh_slots()
	_load_member()
	changed.emit()


func export_text() -> String:
	return String(PSTeamsMod.Teams.export(_clean_sets()))


func import_text(text: String) -> bool:
	var imported: Variant = PSTeamsMod.Teams.call("import", text)
	if not imported is Array or (imported as Array).is_empty():
		_msg("No se pudo leer el equipo.", true)
		return false
	set_random(false)
	set_sets(imported)
	_msg("Importados %d Pokémon." % sets.size())
	return true


## Genera un equipo aleatorio del formato y lo carga para editarlo.
func randomize_team(seed: String = "") -> void:
	var prng := PSPRNG.new(seed if not seed.is_empty() else PSPRNG.generateSeed())
	var fmt := random_format(gen, doubles)
	var team: Variant = PSTeamsMod.Teams.generate(fmt, {"seed": prng})
	set_random(false)
	set_sets(team if team is Array else [])
	_msg("Equipo aleatorio de %s (editable)." % fmt)


static func random_format(g: int, is_doubles: bool) -> String:
	return "gen9randomdoublesbattle" if g == 9 and is_doubles else "gen%drandombattle" % g


func randomize_moves() -> void:
	if _cur < 0:
		return
	var s: Dictionary = sets[_cur]
	var pool: Array = _move_pool(String(s.get("species", "")))
	pool.shuffle()
	var dex: Variant = dex_for(gen)
	var out: Array = []
	for id in pool:
		var m: Variant = dex.moves.get_(id)
		if JS.truthy(JS.getp(m, "exists")) and not JS.truthy(JS.getp(m, "isZ")) and not JS.truthy(JS.getp(m, "isMax")):
			out.append(String(JS.getp(m, "name")))
		if out.size() >= 4:
			break
	s["moves"] = out
	_load_member()
	changed.emit()


func validate(format_id: String) -> Array:
	var v: Variant = PSTeamValidator.get_(format_id)
	var problems: Variant = v.validateTeam(_clean_sets())
	return problems if problems is Array else []


## Equipo como recurso BattleTeam (para guardarlo como .tres).
func to_battle_team(team_name: String) -> BattleTeam:
	var team := BattleTeam.new()
	team.name = team_name
	for s in _clean_sets():
		var d: Dictionary = s
		var ps := PokemonSet.new()
		ps.species = BattleDex.get_species(to_id(d["species"]))
		ps.nickname = String(d.get("name", ""))
		ps.level = int(d.get("level", 100))
		ps.gender = String(d.get("gender", ""))
		ps.shiny = bool(d.get("shiny", false))
		if not String(d.get("ability", "")).is_empty():
			ps.ability = BattleDex.get_ability(to_id(d["ability"]))
		if not String(d.get("item", "")).is_empty():
			ps.item = BattleDex.get_item(to_id(d["item"]))
		if not String(d.get("nature", "")).is_empty():
			ps.nature = BattleDex.get_nature(to_id(d["nature"]))
		if not String(d.get("teraType", "")).is_empty():
			ps.tera_type = BattleDex.get_type(to_id(d["teraType"]))
		ps.gigantamax = bool(d.get("gigantamax", false))
		var mv: Array[BattleMove] = []
		for m in d.get("moves", []):
			var bm := BattleDex.get_move(to_id(m))
			if bm != null:
				mv.append(bm)
		ps.moves = mv
		var evs: Dictionary[String, int] = {}
		var ivs: Dictionary[String, int] = {}
		for st in STATS:
			evs[st] = int(d.get("evs", {}).get(st, 0))
			ivs[st] = int(d.get("ivs", {}).get(st, 31))
		ps.evs = evs
		ps.ivs = ivs
		team.members.append(ps)
	return team


func load_battle_team(team: BattleTeam) -> void:
	import_text(team.to_showdown_text())


# ===========================================================================
# Sets
# ===========================================================================

func _normalize(src: Variant) -> Dictionary:
	var s: Dictionary = {}
	var dex: Variant = dex_for(gen)
	for k in ["name", "species", "item", "ability", "gender", "nature", "teraType"]:
		s[k] = String(JS.getp(src, k)) if JS.getp(src, k) != null and not JS.nullish(JS.getp(src, k)) else ""
	if s["name"] == s["species"]:
		s["name"] = ""
	# Los equipos aleatorios traen ids ("irontail"): se pasan a nombre.
	for k in ["item", "ability"]:
		if not String(s[k]).is_empty():
			var e: Variant = dex.items.get_(s[k]) if k == "item" else dex.abilities.get_(s[k])
			if JS.truthy(JS.getp(e, "exists")):
				s[k] = String(JS.getp(e, "name"))
	var moves: Array = []
	var src_moves: Variant = JS.getp(src, "moves")
	if src_moves is Array:
		for m in src_moves:
			var mo: Variant = dex.moves.get_(m)
			moves.append(String(JS.getp(mo, "name")) if JS.truthy(JS.getp(mo, "exists")) else String(m))
	s["moves"] = moves
	s["level"] = int(JS.to_num(JS.getp(src, "level"))) if JS.truthy(JS.getp(src, "level")) else 100
	s["shiny"] = JS.truthy(JS.getp(src, "shiny"))
	s["gigantamax"] = JS.truthy(JS.getp(src, "gigantamax"))
	for key in ["evs", "ivs"]:
		var table: Dictionary = {}
		var src_t: Variant = JS.getp(src, key)
		for st in STATS:
			var v: Variant = JS.getp(src_t, st) if src_t != null and not JS.nullish(src_t) else null
			table[st] = int(JS.to_num(v)) if v != null and not JS.nullish(v) else (0 if key == "evs" else 31)
		s[key] = table
	return s


func _clean_moves(s: Dictionary) -> Array:
	return (s.get("moves", []) as Array).filter(func(m: Variant) -> bool: return not String(m).is_empty())


## Sets listos para Teams.pack/export/validador (sin campos vacíos).
func _clean_sets() -> Array:
	var out: Array = []
	for s in sets:
		var d: Dictionary = (s as Dictionary).duplicate(true)
		d["moves"] = _clean_moves(d)
		for k in ["teraType", "gender", "nature", "item", "ability"]:
			if String(d.get(k, "")).is_empty():
				d.erase(k)
		if not d.get("gigantamax", false):
			d.erase("gigantamax")
		out.append(d)
	return out


func _new_set(species_name: String) -> Dictionary:
	var s := {"name": "", "species": species_name, "item": "", "ability": "", "gender": "", "nature": "Hardy",
		"teraType": "", "moves": [], "level": 100, "shiny": false, "gigantamax": false,
		"evs": {}, "ivs": {}}
	for st in STATS:
		s["evs"][st] = 0
		s["ivs"][st] = 31
	_apply_species_defaults(s)
	return s


func _apply_species_defaults(s: Dictionary) -> void:
	var sp: Variant = _species_obj(String(s["species"]))
	if sp == null:
		return
	var abilities: Variant = JS.getp(sp, "abilities")
	var valid: Array = []
	for k in JS.keys(abilities):
		valid.append(String(JS.getp(abilities, k)))
	if not valid.is_empty() and not valid.has(String(s.get("ability", ""))):
		s["ability"] = valid[0]
	var types: Array = JS.getp(sp, "types")
	if gen == 9 and String(s.get("teraType", "")).is_empty() and not types.is_empty():
		s["teraType"] = String(types[0])
	var g := String(JS.getp(sp, "gender"))
	if g in ["M", "F", "N"]:
		s["gender"] = "" if g == "N" else g
	if not JS.truthy(JS.getp(sp, "canGigantamax")):
		s["gigantamax"] = false


func _move_pool(species_name: String) -> Array:
	var sp: Variant = _species_obj(species_name)
	if sp == null:
		return []
	var pool: Variant = dex_for(gen).species.getMovePool(String(JS.getp(sp, "id")))
	return pool.values() if pool is JSSet else []


# ===========================================================================
# Edición
# ===========================================================================

func _update_mode() -> void:
	random_box.visible = is_random()
	custom_box.visible = not is_random()


func _refresh_slots() -> void:
	for i in MAX_MEMBERS:
		var b := slot_buttons[i]
		if i < sets.size():
			var s: Dictionary = sets[i]
			b.text = String(s["species"]) if not String(s["species"]).is_empty() else "?"
			b.disabled = false
		elif i == sets.size():
			b.text = "+"
			b.disabled = false
		else:
			b.text = ""
			b.disabled = true
		b.set_pressed_no_signal(i == _cur)
	editor_box.visible = _cur >= 0 and _cur < sets.size()


func _on_slot(i: int) -> void:
	if i == sets.size():
		sets.append(_new_set(""))
		_cur = i
		_refresh_slots()
		_load_member()
		(w["species"] as BattleSearchPicker).call_deferred("emit_signal", "pressed")
		changed.emit()
		return
	_cur = i
	_refresh_slots()
	_load_member()


func _set_field(key: String, v: Variant) -> void:
	if _loading or _cur < 0 or _cur >= sets.size():
		return
	sets[_cur][key] = v
	changed.emit()


func _on_stat(v: float, table: String, stat: String) -> void:
	if _loading or _cur < 0:
		return
	sets[_cur][table][stat] = int(v)
	if table == "evs":
		var total := 0
		for st in STATS:
			total += int(sets[_cur]["evs"][st])
		if total > 510:
			_msg("EVs: %d / 510 (Showdown recorta el exceso en formatos con reglas)." % total, true)
		else:
			_msg("")
	_refresh_stats()
	changed.emit()


func _on_picked(id: String, field: String) -> void:
	if _cur < 0:
		return
	var s: Dictionary = sets[_cur]
	match field:
		"species":
			if id.is_empty():
				return
			s["species"] = id
			_apply_species_defaults(s)
			_refresh_slots()
			_load_member()
		"ability":
			s["ability"] = id
		"item":
			s["item"] = id
		_:
			var k := int(field.substr(4))
			var moves: Array = s["moves"]
			while moves.size() <= k:
				moves.append("")
			moves[k] = id
	changed.emit()


func _move_member(delta: int) -> void:
	var j := _cur + delta
	if _cur < 0 or j < 0 or j >= sets.size():
		return
	var tmp: Dictionary = sets[_cur]
	sets[_cur] = sets[j]
	sets[j] = tmp
	_cur = j
	_refresh_slots()
	changed.emit()


func _duplicate_member() -> void:
	if _cur < 0 or sets.size() >= MAX_MEMBERS:
		return
	sets.insert(_cur + 1, (sets[_cur] as Dictionary).duplicate(true))
	_cur += 1
	_refresh_slots()
	_load_member()
	changed.emit()


func _remove_member() -> void:
	if _cur < 0:
		return
	sets.remove_at(_cur)
	_cur = mini(_cur, sets.size() - 1)
	_refresh_slots()
	_load_member()
	changed.emit()


## Rellena los widgets con el miembro actual.
func _load_member() -> void:
	if editor_box == null:
		return
	_refresh_slots()
	if _cur < 0 or _cur >= sets.size():
		return
	_loading = true
	var c := catalog(gen)
	var s: Dictionary = sets[_cur]
	var sp: Variant = _species_obj(String(s["species"]))

	var spp: BattleSearchPicker = w["species"]
	spp.entries = c["species"]
	spp.set_value(String(s["species"]), "")
	(w["nick"] as LineEdit).text = String(s.get("name", ""))
	(w["level"] as SpinBox).value = int(s.get("level", 100))

	var gopt: OptionButton = w["gender"]
	gopt.select(["", "M", "F"].find(String(s.get("gender", ""))) if ["", "M", "F"].has(String(s.get("gender", ""))) else 0)
	var fixed_gender := sp != null and String(JS.getp(sp, "gender")) in ["M", "F", "N"]
	gopt.disabled = fixed_gender

	# Habilidades: primero las de la especie.
	var own: Array = []
	if sp != null:
		var ab: Variant = JS.getp(sp, "abilities")
		for k in JS.keys(ab):
			own.append(String(JS.getp(ab, k)))
	var ap: BattleSearchPicker = w["ability"]
	ap.entries = (c["abilities"] as Array).map(func(e: Dictionary) -> Dictionary:
		var d := e.duplicate()
		d["top"] = own.has(e["id"])
		return d)
	ap.set_value(String(s.get("ability", "")), "")
	ap.disabled = gen < 3

	var ip: BattleSearchPicker = w["item"]
	ip.entries = c["items"]
	ip.set_value(String(s.get("item", "")), "")
	ip.disabled = gen < 2

	var nopt: OptionButton = w["nature"]
	nopt.clear()
	for n in c["natures"]:
		nopt.add_item(n)
	var ni: int = (c["natures"] as Array).find(String(s.get("nature", "")))
	nopt.select(maxi(ni, 0))
	nopt.disabled = gen < 3

	var topt: OptionButton = w["tera"]
	topt.clear()
	topt.add_item("—")
	for t in c["types"]:
		topt.add_item(t)
	topt.select(maxi((c["types"] as Array).find(String(s.get("teraType", ""))) + 1, 0))
	topt.disabled = gen != 9
	(w["shiny"] as CheckBox).set_pressed_no_signal(bool(s.get("shiny", false)))
	var gm: CheckBox = w["gmax"]
	gm.set_pressed_no_signal(bool(s.get("gigantamax", false)))
	gm.disabled = gen != 8 or sp == null or not JS.truthy(JS.getp(sp, "canGigantamax"))

	var learn: Dictionary = {}
	for id in _move_pool(String(s["species"])):
		learn[id] = true
	var entries: Array = (c["moves"] as Array).map(func(e: Dictionary) -> Dictionary:
		var d := e.duplicate()
		d["top"] = learn.has(e["mid"])
		return d)
	var moves: Array = s.get("moves", [])
	for k in 4:
		var mp: BattleSearchPicker = w["moves"][k]
		mp.entries = entries
		mp.set_value(String(moves[k]) if k < moves.size() else "", "")

	for table in ["evs", "ivs"]:
		for st in STATS:
			(w[table][st] as SpinBox).value = int(s[table].get(st, 0 if table == "evs" else 31))
	_loading = false
	_refresh_stats()


func _refresh_stats() -> void:
	if _cur < 0 or _cur >= sets.size():
		return
	var s: Dictionary = sets[_cur]
	var sp: Variant = _species_obj(String(s["species"]))
	if sp == null:
		(w["stats"] as Label).text = ""
		return
	var base: Variant = JS.getp(sp, "baseStats")
	var nat: Variant = dex_for(gen).natures.get_(String(s.get("nature", "Hardy")))
	var plus := String(JS.getp(nat, "plus")) if JS.truthy(JS.getp(nat, "plus")) else ""
	var minus := String(JS.getp(nat, "minus")) if JS.truthy(JS.getp(nat, "minus")) else ""
	var lvl := int(s.get("level", 100))
	var parts: Array[String] = []
	for st in STATS:
		var b := int(JS.to_num(JS.getp(base, st)))
		var core := floori((2 * b + int(s["ivs"][st]) + floori(int(s["evs"][st]) / 4.0)) * lvl / 100.0)
		var v: int
		if st == "hp":
			v = 1 if String(JS.getp(sp, "id")) == "shedinja" else core + lvl + 10
		else:
			v = core + 5
			if st == plus:
				v = floori(v * 1.1)
			elif st == minus:
				v = floori(v * 0.9)
		parts.append("%s %d" % [STAT_LABELS[st], v])
	(w["stats"] as Label).text = "Tipos: %s   ·   Stats: %s" % ["/".join(PackedStringArray(JS.getp(sp, "types"))), "  ".join(parts)]


func _msg(text: String, warn: bool = false) -> void:
	msg_label.text = text
	msg_label.add_theme_color_override("font_color", Color(1, 0.6, 0.4) if warn else Color(0.6, 0.9, 0.6))


# ===========================================================================
# Importar / exportar / recursos / validar
# ===========================================================================

func _open_import() -> void:
	_io_dialog.title = "Importar equipo (formato Showdown)"
	_io_dialog.ok_button_text = "Importar"
	_io_dialog.set_meta("mode", "import")
	_io_text.text = ""
	_io_text.editable = true
	_io_dialog.popup_centered()


func _open_export() -> void:
	_io_dialog.title = "Equipo en formato Showdown"
	_io_dialog.ok_button_text = "Cerrar"
	_io_dialog.set_meta("mode", "export")
	_io_text.text = export_text()
	_io_text.editable = true
	_io_dialog.popup_centered()


func _on_io_confirmed() -> void:
	if _io_dialog.get_meta("mode", "") == "import":
		import_text(_io_text.text)


func _file_dlg(mode: FileDialog.FileMode, cb: Callable) -> void:
	if _file_dialog != null:
		_file_dialog.queue_free()
	DirAccess.make_dir_recursive_absolute(TEAMS_DIR)
	_file_dialog = FileDialog.new()
	_file_dialog.access = FileDialog.ACCESS_RESOURCES
	_file_dialog.file_mode = mode
	_file_dialog.filters = PackedStringArray(["*.tres ; BattleTeam"])
	_file_dialog.current_dir = TEAMS_DIR
	_file_dialog.min_size = Vector2i(560, 400)
	_file_dialog.file_selected.connect(cb)
	add_child(_file_dialog)
	_file_dialog.popup_centered()


func _open_save() -> void:
	if sets.is_empty():
		_msg("No hay nada que guardar.", true)
		return
	_file_dlg(FileDialog.FILE_MODE_SAVE_FILE, save_team)


func _open_load() -> void:
	_file_dlg(FileDialog.FILE_MODE_OPEN_FILE, load_team)


func save_team(path: String) -> Error:
	var team := to_battle_team(path.get_file().get_basename())
	var err := ResourceSaver.save(team, path)
	if err == OK:
		_msg("Guardado en " + path)
	else:
		_msg("No se pudo guardar (%s)." % error_string(err), true)
	return err


func load_team(path: String) -> void:
	var team := load(path) as BattleTeam
	if team == null:
		_msg("%s no es un BattleTeam." % path, true)
		return
	load_battle_team(team)


func _fill_validate_formats() -> void:
	validate_opt.clear()
	var prefix := "gen%d" % gen
	var game_type := "doubles" if doubles else "singles"
	for f in PSDexMod.Dex.formats.all():
		var id := String(JS.getp(f, "id"))
		if not id.begins_with(prefix) or id.substr(prefix.length(), 1).is_valid_int():
			continue
		if JS.truthy(JS.getp(f, "team")) or String(JS.getp(f, "gameType")) != game_type:
			continue
		if String(JS.getp(f, "effectType")) != "Format":
			continue
		validate_opt.add_item(String(JS.getp(f, "name")))
		validate_opt.set_item_metadata(validate_opt.item_count - 1, id)
	var preferred := "%s%s" % [prefix, "doublesou" if doubles else "ou"]
	for i in validate_opt.item_count:
		if validate_opt.get_item_metadata(i) == preferred:
			validate_opt.select(i)


func _validate() -> void:
	if sets.is_empty() or validate_opt.selected < 0:
		_msg("No hay equipo o formato para validar.", true)
		return
	var fmt := String(validate_opt.get_item_metadata(validate_opt.selected))
	var problems := validate(fmt)
	if problems.is_empty():
		_msg("✓ Equipo válido en %s." % validate_opt.get_item_text(validate_opt.selected))
	else:
		_msg("✗ %s:\n• %s" % [validate_opt.get_item_text(validate_opt.selected), "\n• ".join(PackedStringArray(problems))], true)
