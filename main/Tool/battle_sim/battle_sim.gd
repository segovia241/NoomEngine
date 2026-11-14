extends Control
class_name BattleSimTool
## Simulador de combates con el Showdown REAL (singles y dobles).
## Lanza `tools/battle/sim_bridge.js` con Node, recibe el protocolo línea a línea
## y lo reproduce con retardo ajustable. Cada lado puede ser un bot o controlarlo
## el usuario, con todas las mecánicas: Mega Evolución (X/Y), Ultra Burst,
## Movimientos Z, Dynamax/Gigamax y Teracristalización.
##
## Abrir con F6 sobre la escena, o como pestaña de la herramienta.

const BRIDGE := "res://tools/battle/sim_bridge.js"
const FORMATS: Array[String] = [
	# singles
	"gen9randombattle", "gen8randombattle", "gen7randombattle", "gen6randombattle",
	"gen5randombattle", "gen4randombattle", "gen3randombattle", "gen2randombattle", "gen1randombattle",
	"gen9customgame", "gen8customgame", "gen7customgame", "gen6customgame",
	# dobles
	"gen9randomdoublesbattle", "gen9doublescustomgame", "gen8doublescustomgame",
	"gen7doublescustomgame", "gen6doublescustomgame", "gen5doublescustomgame",
	"gen4doublescustomgame", "gen3doublescustomgame",
]
const NODE_PATHS: Array[String] = ["node", "/usr/bin/node", "/usr/local/bin/node"]
## Líneas del protocolo que no se muestran ni consumen tiempo de reproducción.
const QUIET: Array[String] = ["t:", "", "upkeep", "gametype", "gen", "tier", "rule", "teamsize", "clearpoke", "poke", "start", "j", "split", "request", "inactive", "inactiveoff"]
const SLOT_KEYS: Array[String] = ["a", "b"]
const TARGETS_CHOOSABLE: Array[String] = ["normal", "any", "adjacentFoe", "adjacentAlly", "adjacentAllyOrSelf"]
## Control: 0 = bot vs bot, 1 = P1, 2 = P2, 3 = ambos
const CONTROL_LABELS: Array[String] = ["Bot vs Bot", "Controlo P1", "Controlo P2", "Controlo ambos"]
const CONTROL_ARGS: Array[String] = ["", "p1", "p2", "p1,p2"]
const MECH_LABELS: Dictionary = {
	"mega": "Mega Evolución", "megax": "Mega Evolución X", "megay": "Mega Evolución Y",
	"ultra": "Ultra Burst", "zmove": "Movimiento Z", "dynamax": "Dynamax / Gigamax",
	"terastallize": "Teracristalizar",
}
const SIDE_COLORS: Dictionary = {"p1": "#6cb6ff", "p2": "#ff8c6c"}

# --- UI ---
var format_opt: OptionButton
var control_opt: OptionButton
var seed_edit: LineEdit
var speed_slider: HSlider
var speed_label: Label
var botmech_slider: HSlider
var botmech_label: Label
var start_btn: Button
var stop_btn: Button
var skip_btn: Button
var turn_label: Label
var field_label: Label
var status_label: Label
var log_view: RichTextLabel
var team_edit: Dictionary = {}     # "p1"/"p2" -> TextEdit
var side_ui: Dictionary = {}       # "p1"/"p2" -> {title, flags, conds, slots{a,b -> widgets}}
var choice_panel: PanelContainer
var choice_title: Label
var choice_msg: Label
var choice_box: VBoxContainer

# --- Proceso ---
var pid: int = -1
var pipe: FileAccess
var stderr_pipe: FileAccess
var reader: Thread
var mutex := Mutex.new()
var inbox: Array[String] = []
var queue: Array[String] = []
var finished: bool = false
var timer: float = 0.0
var lines_played: int = 0

# --- Estado del combate (reconstruido desde el protocolo) ---
var sides: Dictionary = {}
var turn: int = 0
var weather: String = ""
var fields: Array[String] = []
var is_doubles: bool = false

# --- Elección manual ---
var pending: Dictionary = {}       # lado -> request (se muestra al terminar la reproducción)
var awaiting_choice: bool = false
var rq: Dictionary = {}            # request actual
var rq_side: String = ""
var rq_idx: int = 0                # slot activo que se está decidiendo
var rq_actions: Array[String] = []
var rq_switched: Array[int] = []   # posiciones del equipo ya elegidas en este turno
var rq_used: Dictionary = {}       # mecánicas ya usadas en este turno por el lado
var rq_mech: String = ""           # mecánica seleccionada para el slot actual
var rq_preview: Array[int] = []
var _last_request: Dictionary = {}


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for s in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + s, 12)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 6)
	margin.add_child(root)
	root.add_child(_build_controls())

	turn_label = Label.new()
	turn_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	turn_label.add_theme_font_size_override("font_size", 26)
	root.add_child(turn_label)
	field_label = Label.new()
	field_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(field_label)

	var arena := HBoxContainer.new()
	arena.add_theme_constant_override("separation", 12)
	root.add_child(arena)
	arena.add_child(_build_side("p1"))
	arena.add_child(_build_side("p2"))

	choice_panel = PanelContainer.new()
	choice_panel.visible = false
	var cv := VBoxContainer.new()
	choice_panel.add_child(cv)
	choice_title = Label.new()
	choice_title.add_theme_font_size_override("font_size", 18)
	cv.add_child(choice_title)
	choice_msg = Label.new()
	choice_msg.add_theme_color_override("font_color", Color(1, 0.55, 0.4))
	cv.add_child(choice_msg)
	choice_box = VBoxContainer.new()
	cv.add_child(choice_box)
	root.add_child(choice_panel)

	var tabs := TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(tabs)
	log_view = RichTextLabel.new()
	log_view.name = "Registro"
	log_view.bbcode_enabled = true
	log_view.scroll_following = true
	log_view.selection_enabled = true
	tabs.add_child(log_view)
	tabs.add_child(_build_teams_tab())

	_apply_format()
	_reset_state()
	_set_status("Listo. Pulsa «Simular».")


# ===========================================================================
# Construcción de la UI
# ===========================================================================

func _build_controls() -> Control:
	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 8)

	format_opt = OptionButton.new()
	for f in FORMATS:
		format_opt.add_item(f)
	format_opt.item_selected.connect(func(_i: int) -> void: _apply_format())
	row.add_child(format_opt)

	control_opt = OptionButton.new()
	for c in CONTROL_LABELS:
		control_opt.add_item(c)
	control_opt.select(1)
	row.add_child(control_opt)

	seed_edit = LineEdit.new()
	seed_edit.placeholder_text = "seed 1,2,3,4 (vacío = aleatoria)"
	seed_edit.custom_minimum_size.x = 230
	row.add_child(seed_edit)

	start_btn = Button.new()
	start_btn.text = "Simular"
	start_btn.pressed.connect(start_battle)
	row.add_child(start_btn)

	stop_btn = Button.new()
	stop_btn.text = "Detener"
	stop_btn.disabled = true
	stop_btn.pressed.connect(stop_battle)
	row.add_child(stop_btn)

	skip_btn = Button.new()
	skip_btn.text = "Saltar al final"
	skip_btn.disabled = true
	skip_btn.pressed.connect(skip_to_end)
	row.add_child(skip_btn)

	var l1 := Label.new()
	l1.text = "Velocidad"
	row.add_child(l1)
	speed_slider = HSlider.new()
	speed_slider.min_value = 0.0   # líneas por segundo; 0 = instantáneo
	speed_slider.max_value = 20.0
	speed_slider.step = 1.0
	speed_slider.value = 4.0
	speed_slider.custom_minimum_size = Vector2(120, 24)
	speed_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	speed_slider.value_changed.connect(func(_v: float) -> void: _update_labels())
	row.add_child(speed_slider)
	speed_label = Label.new()
	row.add_child(speed_label)

	var l2 := Label.new()
	l2.text = "Bots usan mecánicas"
	row.add_child(l2)
	botmech_slider = HSlider.new()
	botmech_slider.min_value = 0
	botmech_slider.max_value = 100
	botmech_slider.step = 5
	botmech_slider.value = 30
	botmech_slider.custom_minimum_size = Vector2(100, 24)
	botmech_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	botmech_slider.value_changed.connect(func(_v: float) -> void: _update_labels())
	row.add_child(botmech_slider)
	botmech_label = Label.new()
	row.add_child(botmech_label)
	_update_labels()

	status_label = Label.new()
	row.add_child(status_label)
	return row


func _build_side(id: String) -> Control:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var box := VBoxContainer.new()
	panel.add_child(box)

	var title := Label.new()
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color(SIDE_COLORS[id]))
	box.add_child(title)
	var flags := Label.new()   # mecánicas ya gastadas por el lado
	flags.add_theme_color_override("font_color", Color(0.7, 0.7, 0.75))
	box.add_child(flags)
	var conds := Label.new()   # condiciones de lado (hazards, pantallas…)
	conds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	conds.add_theme_color_override("font_color", Color(0.85, 0.75, 0.4))
	box.add_child(conds)

	var slots_row := HBoxContainer.new()
	slots_row.add_theme_constant_override("separation", 8)
	box.add_child(slots_row)
	var slots: Dictionary = {}
	for key in SLOT_KEYS:
		var sbox := VBoxContainer.new()
		sbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slots_row.add_child(sbox)
		var mon := Label.new()
		mon.add_theme_font_size_override("font_size", 20)
		sbox.add_child(mon)
		var tags := Label.new()
		tags.add_theme_color_override("font_color", Color(1, 0.8, 0.3))
		sbox.add_child(tags)
		var bar := ProgressBar.new()
		bar.max_value = 100.0
		bar.show_percentage = false
		bar.custom_minimum_size.y = 18
		sbox.add_child(bar)
		var hp := Label.new()
		sbox.add_child(hp)
		var status := Label.new()
		sbox.add_child(status)
		var boosts := Label.new()
		boosts.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sbox.add_child(boosts)
		slots[key] = {"box": sbox, "mon": mon, "tags": tags, "bar": bar, "hp": hp, "status": status, "boosts": boosts}

	var team := Label.new()
	box.add_child(team)
	side_ui[id] = {"title": title, "flags": flags, "conds": conds, "slots": slots, "team": team}
	return panel


func _build_teams_tab() -> Control:
	var tab := HBoxContainer.new()
	tab.name = "Equipos"
	tab.add_theme_constant_override("separation", 12)
	for id in ["p1", "p2"]:
		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var l := Label.new()
		l.text = "Equipo %s — export de Showdown (vacío = aleatorio)" % id.to_upper()
		v.add_child(l)
		var te := TextEdit.new()
		te.size_flags_vertical = Control.SIZE_EXPAND_FILL
		te.placeholder_text = "Charizard @ Charizardite X\nAbility: Blaze\n- Flare Blitz\n- Dragon Claw"
		v.add_child(te)
		team_edit[id] = te
		tab.add_child(v)
	return tab


func _update_labels() -> void:
	speed_label.text = "instantáneo" if speed_slider.value <= 0.0 else "%d líneas/s" % int(speed_slider.value)
	botmech_label.text = "%d%%" % int(botmech_slider.value)


func _apply_format() -> void:
	is_doubles = FORMATS[format_opt.selected].contains("doubles")
	for id in side_ui:
		(side_ui[id]["slots"]["b"]["box"] as Control).visible = is_doubles
	_refresh_ui()


# ===========================================================================
# Control del proceso
# ===========================================================================

func start_battle() -> void:
	stop_battle()
	_apply_format()
	_reset_state()
	log_view.clear()
	var node := _find_node()
	if node.is_empty():
		_set_status("No se encontró Node en el PATH.")
		return
	var args: PackedStringArray = [
		ProjectSettings.globalize_path(BRIDGE),
		"--format", FORMATS[format_opt.selected],
		"--botmech", str(botmech_slider.value / 100.0),
	]
	if not seed_edit.text.strip_edges().is_empty():
		args.append_array(["--seed", seed_edit.text.strip_edges()])
	for id in ["p1", "p2"]:
		var t: String = (team_edit[id] as TextEdit).text
		if not t.strip_edges().is_empty():
			args.append_array(["--" + id, t])
	var ctl := CONTROL_ARGS[control_opt.selected]
	if not ctl.is_empty():
		args.append_array(["--human", ctl])
	var info := OS.execute_with_pipe(node, args)
	if info.is_empty():
		_set_status("No se pudo lanzar Node.")
		return
	pid = info["pid"]
	pipe = info["stdio"]
	stderr_pipe = info["stderr"]
	finished = false
	inbox.clear()
	reader = Thread.new()
	reader.start(_reader_loop)
	start_btn.disabled = true
	stop_btn.disabled = false
	skip_btn.disabled = false
	_set_status("Simulando…")


func stop_battle() -> void:
	if pid > 0 and OS.is_process_running(pid):
		OS.kill(pid)
	pid = -1
	_join_reader()
	stderr_pipe = null
	queue.clear()
	pending.clear()
	awaiting_choice = false
	if choice_panel:
		choice_panel.visible = false
	if start_btn:
		start_btn.disabled = false
		stop_btn.disabled = true
		skip_btn.disabled = true


func _join_reader() -> void:
	## Tras matar Node el pipe se cierra y get_line() devuelve; entonces se une el hilo.
	var t := reader
	reader = null
	if t != null and t.is_started():
		t.wait_to_finish()
	pipe = null


func skip_to_end() -> void:
	## Vuelca todo lo recibido; con lados manuales se detiene en la próxima elección.
	if not CONTROL_ARGS[control_opt.selected].is_empty():
		_read_pipe()
		while not queue.is_empty():
			_on_line(queue.pop_front())
		_maybe_show_choice()
		return
	var guard := 0
	while pid > 0 and not finished and guard < 20000:
		_read_pipe()
		OS.delay_msec(5)
		guard += 1
		if pid > 0 and not OS.is_process_running(pid):
			_read_pipe()
			break
	while not queue.is_empty():
		_on_line(queue.pop_front())
	_finish()


func _find_node() -> String:
	for candidate in NODE_PATHS:
		var out: Array = []
		if OS.execute(candidate, ["--version"], out) == 0:
			return candidate
	return ""


func _exit_tree() -> void:
	stop_battle()


func _reader_loop() -> void:
	## Hilo lector: get_line() bloquea mientras Node siga vivo sin escribir.
	while true:
		if pipe == null:
			break
		var line := pipe.get_line()
		if line.is_empty() and pipe.get_error() != OK:
			break
		if not line.is_empty():
			mutex.lock()
			inbox.append(line)
			mutex.unlock()


func _read_pipe() -> void:
	mutex.lock()
	var lines := inbox.duplicate()
	inbox.clear()
	mutex.unlock()
	for l in lines:
		_handle_json(l)


func _process(delta: float) -> void:
	if pid <= 0:
		return
	_read_pipe()
	var lps := speed_slider.value
	if lps <= 0.0:
		while not queue.is_empty():
			_on_line(queue.pop_front())
	else:
		timer += delta
		var step := 1.0 / lps
		while timer >= step and not queue.is_empty():
			timer -= step
			var line: String = queue.pop_front()
			_on_line(line)
			if _is_quiet(line):
				timer += step  # las líneas "mudas" no consumen tiempo
	_maybe_show_choice()
	if finished and queue.is_empty():
		_finish()
	elif not finished and not awaiting_choice and not OS.is_process_running(pid) and queue.is_empty():
		_read_pipe()
		if queue.is_empty():
			_report_stderr()
			_finish()


func _handle_json(raw: String) -> void:
	var data: Variant = JSON.parse_string(raw)
	if not (data is Dictionary):
		return
	match data.get("type", ""):
		"log":
			queue.append(String(data["text"]))
		"end":
			finished = true
		"request":
			pending[data["side"]] = data["request"]
		"choice_error":
			choice_msg.text = String(data["text"])
			_log_raw("[color=orange]%s: %s[/color]" % [String(data["side"]).to_upper(), String(data["text"]).xml_escape()])
			# Vuelve a pedir la elección con el último request (si llega uno actualizado lo sustituye).
			pending[data["side"]] = _last_request.get(data["side"], {})
			awaiting_choice = false
		"info":
			_log_raw("[color=gray]formato %s · seed %s[/color]" % [data["format"], data["seed"]])
			if seed_edit.text.strip_edges().is_empty():
				seed_edit.placeholder_text = "usada: " + String(data["seed"])
		"error":
			_log_raw("[color=red]%s[/color]" % String(data["text"]).xml_escape())
			finished = true


func _report_stderr() -> void:
	if stderr_pipe == null:
		return
	var text := ""
	while stderr_pipe.get_error() == OK:
		var l := stderr_pipe.get_line()
		if l.is_empty():
			break
		text += l + "\n"
	if not text.is_empty():
		_log_raw("[color=red]%s[/color]" % text.xml_escape())


func _finish() -> void:
	if pid > 0 and OS.is_process_running(pid):
		OS.kill(pid)
	pid = -1
	_join_reader()
	awaiting_choice = false
	choice_panel.visible = false
	start_btn.disabled = false
	stop_btn.disabled = true
	skip_btn.disabled = true
	_set_status("Combate terminado (%d líneas)." % lines_played)


# ===========================================================================
# Elección manual
# ===========================================================================

func _maybe_show_choice() -> void:
	if awaiting_choice or not queue.is_empty() or pending.is_empty():
		return
	var side: String = "p1" if pending.has("p1") else "p2"
	var req: Dictionary = pending[side]
	pending.erase(side)
	if req.is_empty() or req.has("wait"):
		return
	_last_request[side] = req
	awaiting_choice = true
	begin_choice(side, req)


func begin_choice(side: String, req: Dictionary) -> void:
	rq = req
	rq_side = side
	rq_idx = 0
	rq_actions = []
	rq_switched = []
	rq_used = {}
	rq_mech = ""
	rq_preview = []
	_advance()


func _team() -> Array:
	return rq.get("side", {}).get("pokemon", [])


func _is_fainted(p: Dictionary) -> bool:
	return String(p.get("condition", "")).ends_with("fnt")


func _slot_count() -> int:
	if rq.has("forceSwitch"):
		return (rq["forceSwitch"] as Array).size()
	return (rq.get("active", []) as Array).size()


## Avanza al siguiente slot que necesite decisión; los fainted/commanding pasan solos.
func _advance() -> void:
	if rq.has("teamPreview"):
		_show_team_preview()
		return
	var n := _slot_count()
	var team := _team()
	while rq_idx < n:
		var i := rq_idx
		var mon: Dictionary = team[i] if i < team.size() else {}
		if rq.has("forceSwitch"):
			if not bool(rq["forceSwitch"][i]) or _switch_candidates(i, true).is_empty():
				rq_actions.append("pass")
				rq_idx += 1
				continue
			rq_mech = ""
			_show_switch_only(i)
			return
		if mon.is_empty() or _is_fainted(mon) or bool(mon.get("commanding", false)):
			rq_actions.append("pass")
			rq_idx += 1
			continue
		rq_mech = ""
		_show_actions(i)
		return
	_submit()


func _switch_candidates(slot: int, forced: bool) -> Array[int]:
	var out: Array[int] = []
	var team := _team()
	var n := _slot_count()
	var reviving: bool = slot < team.size() and bool(team[slot].get("reviving", false))
	for j in team.size():
		var p: Dictionary = team[j]
		if rq_switched.has(j + 1):
			continue
		if forced and not reviving and j < n:
			continue
		if not forced and bool(p.get("active", false)):
			continue
		if _is_fainted(p) != reviving:
			continue
		out.append(j + 1)
	return out


func _clear_choice_ui() -> void:
	for c in choice_box.get_children():
		choice_box.remove_child(c)
		c.queue_free()


func _slot_label(i: int) -> String:
	var team := _team()
	var nm := String(team[i].get("details", "?")).split(",")[0] if i < team.size() else "?"
	if is_doubles or _slot_count() > 1:
		return "%s (%s)" % [nm, SLOT_KEYS[i]]
	return nm


func _title(text: String) -> void:
	choice_title.text = "%s — %s" % ["%s (%s)" % [rq_side.to_upper(), sides[rq_side]["name"]], text]
	choice_panel.visible = true


func _add_button(parent: Control, text: String, nm: String, disabled: bool, cb: Callable, tip: String = "") -> Button:
	var b := Button.new()
	b.text = text
	b.name = nm
	b.disabled = disabled
	b.tooltip_text = tip
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


func _add_row(label: String = "") -> HBoxContainer:
	var row := HBoxContainer.new()
	if not label.is_empty():
		var l := Label.new()
		l.text = label
		l.custom_minimum_size.x = 90
		row.add_child(l)
	choice_box.add_child(row)
	return row


func _add_undo_button() -> void:
	if rq_idx > 0 or not rq_actions.is_empty():
		var row := _add_row()
		_add_button(row, "↺ Rehacer elecciones de este turno", "undo", false, func() -> void: begin_choice(rq_side, rq))


func _show_team_preview() -> void:
	_clear_choice_ui()
	var team := _team()
	var max_team: int = int(rq.get("maxChosenTeamSize", team.size()))
	max_team = clampi(max_team, 1, team.size())
	_title("vista previa — elige el orden (%d/%d)" % [rq_preview.size(), max_team])
	var row := _add_row()
	for j in team.size():
		var p: Dictionary = team[j]
		var picked := rq_preview.has(j + 1)
		_add_button(row, "%s%s" % [("%d. " % (rq_preview.find(j + 1) + 1)) if picked else "", String(p.get("details", "?")).split(",")[0]],
			"preview_%d" % (j + 1), picked, _pick_preview.bind(j + 1, max_team))
	var row2 := _add_row()
	_add_button(row2, "Orden por defecto", "preview_default", false, _send_choice.bind("default"))
	_add_button(row2, "Reiniciar", "preview_reset", false, func() -> void:
		rq_preview = []
		_show_team_preview())


func _pick_preview(pos: int, max_team: int) -> void:
	rq_preview.append(pos)
	if rq_preview.size() >= max_team:
		var s := ""
		for v in rq_preview:
			s += str(v)
		_send_choice("team " + s)
	else:
		_show_team_preview()


func _show_switch_only(i: int) -> void:
	_clear_choice_ui()
	var reviving: bool = i < _team().size() and bool(_team()[i].get("reviving", false))
	_title(("elige a quién revivir" if reviving else "elige el reemplazo") + " para %s" % _slot_label(i))
	var row := _add_row("Equipo")
	for j in _switch_candidates(i, true):
		_add_switch_button(row, j, false)
	_add_undo_button()


func _add_switch_button(row: Control, pos: int, disabled: bool) -> void:
	var p: Dictionary = _team()[pos - 1]
	var cond := String(p.get("condition", ""))
	_add_button(row, "%s  %s" % [String(p.get("details", "?")).split(",")[0], _cond_pct(cond)],
		"switch_%d" % pos, disabled, _commit.bind("switch %d" % pos), String(p.get("details", "")) + "\n" + cond)


func _cond_pct(cond: String) -> String:
	var parts := cond.split(" ")
	var hp := parts[0].split("/")
	var st := (" " + parts[1]) if parts.size() > 1 else ""
	if hp.size() == 2 and int(hp[1]) > 0:
		return "%d%%%s" % [roundi(100.0 * int(hp[0]) / int(hp[1])), st]
	return cond


func _available_mechs(act: Dictionary) -> Array[String]:
	var out: Array[String] = [""]
	if act.get("canMegaEvo", false) and not rq_used.get("mega", false):
		out.append("mega")
	if act.get("canMegaEvoX", false) and not rq_used.get("mega", false):
		out.append("megax")
	if act.get("canMegaEvoY", false) and not rq_used.get("mega", false):
		out.append("megay")
	if act.get("canUltraBurst", false) and not rq_used.get("ultra", false):
		out.append("ultra")
	if act.get("canZMove", null) is Array and not rq_used.get("zmove", false):
		out.append("zmove")
	if act.get("canDynamax", false) and not rq_used.get("dynamax", false):
		out.append("dynamax")
	if act.get("canTerastallize", null) != null and not rq_used.get("terastallize", false):
		out.append("terastallize")
	return out


func _already_dynamaxed(act: Dictionary) -> bool:
	return act.has("maxMoves") and not act.get("canDynamax", false)


func _show_actions(i: int) -> void:
	_clear_choice_ui()
	var act: Dictionary = rq["active"][i]
	var mechs := _available_mechs(act)
	if not mechs.has(rq_mech):
		rq_mech = ""
	_title("elige acción de %s (turno %d)" % [_slot_label(i), turn])

	# Selector de mecánica (exclusivas entre sí: solo una por acción).
	if mechs.size() > 1:
		var mrow := _add_row("Mecánica")
		var group := ButtonGroup.new()
		for m in mechs:
			var label: String = "Normal" if m.is_empty() else String(MECH_LABELS[m])
			if m == "terastallize":
				label += " (%s)" % str(act["canTerastallize"])
			var b := Button.new()
			b.text = label
			b.name = "mech_" + (m if not m.is_empty() else "none")
			b.toggle_mode = true
			b.button_group = group
			b.button_pressed = (m == rq_mech)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.pressed.connect(_set_mech.bind(i, m))
			mrow.add_child(b)

	# Movimientos según la mecánica elegida.
	var entries: Array = _move_entries(act)
	var mv_row := _add_row("Movimientos")
	for e in entries:
		var d: Dictionary = e
		_add_button(mv_row, String(d["text"]), "move_%d" % int(d["slot"]), bool(d["disabled"]),
			_on_move.bind(i, d), String(d["tip"]))

	# Cambios
	var trapped: bool = bool(act.get("trapped", false))
	var cands := _switch_candidates(i, false)
	if not cands.is_empty():
		var srow := _add_row("Cambiar")
		for j in cands:
			_add_switch_button(srow, j, trapped)
	_add_undo_button()


func _set_mech(i: int, m: String) -> void:
	rq_mech = m
	_show_actions(i)


## Lista de movimientos mostrados con sus datos de elección, según la mecánica activa.
func _move_entries(act: Dictionary) -> Array:
	var out: Array = []
	var moves: Array = act.get("moves", [])
	var max_moves: Array = act.get("maxMoves", {}).get("maxMoves", []) as Array
	var zmoves: Array = []
	if act.get("canZMove", null) is Array:
		zmoves = act["canZMove"]
	var use_max: bool = rq_mech == "dynamax" or _already_dynamaxed(act)
	for k in moves.size():
		var m: Dictionary = moves[k]
		# Los movimientos bloqueados (Outrage en curso, Recarga…) llegan sin `target`:
		# Showdown rechaza que se elija objetivo para ellos.
		var e: Dictionary = {"slot": k + 1, "suffix": "", "target": String(m.get("target", ""))}
		if rq_mech == "zmove":
			var z: Variant = zmoves[k] if k < zmoves.size() else null
			if z is Dictionary:
				e["text"] = "%s ★ (%s)" % [z["move"], m.get("move", "?")]
				e["disabled"] = false
				e["target"] = String(z.get("target", "normal"))
				e["tip"] = "Movimiento Z basado en " + String(m.get("move", ""))
			else:
				e["text"] = "%s (sin Z)" % m.get("move", "?")
				e["disabled"] = true
				e["tip"] = "Este movimiento no tiene versión Z"
			e["suffix"] = "zmove"
		elif use_max and k < max_moves.size():
			var mm: Dictionary = max_moves[k]
			e["text"] = "%s  (%s)" % [_move_name(String(mm.get("move", "?"))), m.get("move", "?")]
			e["disabled"] = bool(mm.get("disabled", false))
			e["target"] = String(mm.get("target", "adjacentFoe"))
			e["tip"] = "Max Move basado en " + String(m.get("move", ""))
			e["suffix"] = "dynamax" if rq_mech == "dynamax" else ""
		else:
			e["text"] = "%s  %d/%d" % [m.get("move", "?"), int(m.get("pp", 0)), int(m.get("maxpp", 0))]
			e["disabled"] = bool(m.get("disabled", false)) or (m.has("pp") and int(m["pp"]) <= 0 and m.get("id", "") != "recharge")
			e["tip"] = "Objetivo: " + String(m.get("target", ""))
			if rq_mech in ["mega", "megax", "megay", "ultra", "terastallize"]:
				e["suffix"] = rq_mech
		out.append(e)
	return out


func _move_name(id: String) -> String:
	## Los Max Moves llegan como id (p. ej. "gmaxwildfire"); se muestra el nombre del dex.
	var mv: BattleMove = BattleDex.get_move(id)
	return mv.name if mv != null and not mv.name.is_empty() else id


func _on_move(i: int, e: Dictionary) -> void:
	var base := "move %d" % int(e["slot"])
	var suffix: String = String(e["suffix"])
	var ttype: String = String(e["target"])
	if _slot_count() >= 2 and TARGETS_CHOOSABLE.has(ttype):
		_show_targets(i, base, suffix, ttype)
		return
	_commit(base + ((" " + suffix) if not suffix.is_empty() else ""))


func _show_targets(i: int, base: String, suffix: String, ttype: String) -> void:
	_clear_choice_ui()
	_title("elige objetivo para %s" % _slot_label(i))
	var opp: String = "p2" if rq_side == "p1" else "p1"
	var options: Array = []   # [loc, texto]
	var foes := ttype in ["normal", "any", "adjacentFoe"]
	var allies := ttype in ["normal", "any", "adjacentAlly", "adjacentAllyOrSelf"]
	if foes:
		for k in _slot_count():
			options.append([k + 1, "Rival: " + _mon_summary(opp, k)])
	if allies:
		for k in _slot_count():
			var is_self := (k == i)
			if is_self and ttype != "adjacentAllyOrSelf":
				continue
			options.append([-(k + 1), ("Tú: " if is_self else "Aliado: ") + _mon_summary(rq_side, k)])
	var row := _add_row("Objetivo")
	for o in options:
		var loc: int = o[0]
		var txt := "%s%d" % ["+" if loc > 0 else "", loc]
		var choice := "%s %s" % [base, txt]
		if not suffix.is_empty():
			choice += " " + suffix
		_add_button(row, String(o[1]), "target_%s" % txt, false, _commit.bind(choice))
	var row2 := _add_row()
	_add_button(row2, "← Volver", "back", false, func() -> void: _show_actions(i))


func _mon_summary(side: String, k: int) -> String:
	var m: Dictionary = sides[side]["slots"][SLOT_KEYS[k]]
	if String(m["species"]).is_empty():
		return "—"
	var ko := " (KO)" if bool(m["fainted"]) else ""
	return "%s %d%%%s" % [m["species"], roundi(_pct(m)), ko]


## Guarda la acción del slot actual y pasa al siguiente.
func _commit(choice: String) -> void:
	rq_actions.append(choice)
	var parts := choice.split(" ")
	if parts[0] == "switch":
		rq_switched.append(int(parts[1]))
	for m in ["mega", "megax", "megay"]:
		if parts.has(m):
			rq_used["mega"] = true
	for m in ["ultra", "zmove", "dynamax", "terastallize"]:
		if parts.has(m):
			rq_used[m] = true
	rq_idx += 1
	_advance()


func _submit() -> void:
	_send_choice(", ".join(rq_actions))


func _send_choice(choice: String) -> void:
	if pipe == null:
		return
	pipe.store_line(JSON.stringify({"side": rq_side, "choice": choice}))
	pipe.flush()
	choice_panel.visible = false
	choice_msg.text = ""
	awaiting_choice = false
	_log_raw("[color=gray]%s elige: %s[/color]" % [rq_side.to_upper(), choice])


# ===========================================================================
# Protocolo de Showdown
# ===========================================================================

func _is_quiet(line: String) -> bool:
	var parts := line.split("|")
	return parts.size() < 2 or QUIET.has(parts[1])


func _new_mon() -> Dictionary:
	return {"nick": "", "species": "", "hp": 0, "max": 1, "status": "", "boosts": {},
		"tera": "", "dmax": false, "gmax": false, "form": "", "fainted": false}


func _mon(ident: String) -> Dictionary:
	## Devuelve el diccionario vivo del slot del ident ("p1a: Nick"), o {}.
	if ident.length() < 3 or not sides.has(ident.substr(0, 2)):
		return {}
	var key := ident.substr(2, 1)
	if not SLOT_KEYS.has(key):
		return {}
	return sides[ident.substr(0, 2)]["slots"][key]


func _side_of(ident: String) -> String:
	var id := ident.substr(0, 2)
	return id if sides.has(id) else ""


func _on_line(line: String) -> void:
	var p := line.split("|")
	if p.size() < 2 or QUIET.has(p[1]):
		if p.size() >= 2 and p[1] == "start":
			_log_raw("[color=gray]— comienza el combate —[/color]")
		return
	lines_played += 1
	var kind: String = p[1]
	match kind:
		"player":
			if p.size() > 3 and sides.has(p[2]):
				sides[p[2]]["name"] = p[3]
		"switch", "drag":
			_on_switch(p)
		"replace":
			var m := _mon(p[2])
			if not m.is_empty():
				m["species"] = _species_of(p[3])
			_log_raw("[color=violet]%s: ¡era una ilusión! (%s)[/color]" % [_name(p[2]), _species_of(p[3])])
		"swap":
			_on_swap(p)
		"detailschange", "-formechange":
			_on_forme(p, kind)
		"turn":
			turn = int(p[2])
			_log_raw("\n[b][color=skyblue]── Turno %d ──[/color][/b]" % turn)
		"move":
			_log_raw("%s usa [b]%s[/b]%s" % [_name(p[2]), p[3].xml_escape(), _tail(p, 4)])
		"cant":
			_log_raw("[color=orange]%s no puede actuar (%s)[/color]" % [_name(p[2]), p[3] if p.size() > 3 else "?"])
		"-damage", "-heal", "-sethp":
			_on_hp(p)
		"faint":
			var m := _mon(p[2])
			if not m.is_empty():
				m["hp"] = 0
				m["fainted"] = true
				m["dmax"] = false
				sides[_side_of(p[2])]["fainted"] += 1
			_log_raw("[color=red][b]%s se debilita[/b][/color]" % _name(p[2]))
		"-status":
			var m := _mon(p[2])
			if not m.is_empty():
				m["status"] = p[3]
			_log_raw("%s: estado [b]%s[/b]" % [_name(p[2]), p[3]])
		"-curestatus":
			var m := _mon(p[2])
			if not m.is_empty():
				m["status"] = ""
			_log_raw("%s se cura de %s" % [_name(p[2]), p[3] if p.size() > 3 else ""])
		"-boost", "-unboost":
			var m := _mon(p[2])
			var n := int(p[4])
			if kind == "-unboost":
				n = -n
			if not m.is_empty():
				m["boosts"][p[3]] = int(m["boosts"].get(p[3], 0)) + n
			_log_raw("%s: %s %s%d" % [_name(p[2]), p[3], "+" if n > 0 else "", n])
		"-setboost":
			var m := _mon(p[2])
			if not m.is_empty():
				m["boosts"][p[3]] = int(p[4])
		"-clearboost":
			var m := _mon(p[2])
			if not m.is_empty():
				m["boosts"] = {}
		"-clearnegativeboost", "-clearpositiveboost":
			var m := _mon(p[2])
			if not m.is_empty():
				var keep_positive := kind == "-clearnegativeboost"
				for k in m["boosts"].keys():
					if (int(m["boosts"][k]) < 0) == keep_positive:
						m["boosts"][k] = 0
		"-invertboost":
			var m := _mon(p[2])
			if not m.is_empty():
				for k in m["boosts"].keys():
					m["boosts"][k] = -int(m["boosts"][k])
		"-copyboost":
			# |-copyboost|SOURCE|TARGET: SOURCE copia los boosts de TARGET.
			var m := _mon(p[2])
			var from := _mon(p[3]) if p.size() > 3 else {}
			if not m.is_empty() and not from.is_empty():
				m["boosts"] = (from["boosts"] as Dictionary).duplicate()
		"-swapboost":
			# |-swapboost|SOURCE|TARGET|STATS (vacío o [from] = todas)
			var a := _mon(p[2])
			var b := _mon(p[3]) if p.size() > 3 else {}
			if not a.is_empty() and not b.is_empty():
				var stats: Array = []
				if p.size() > 4 and not p[4].is_empty() and not p[4].begins_with("["):
					for s in p[4].split(","):
						stats.append(s.strip_edges())
				else:
					stats = ["atk", "def", "spa", "spd", "spe", "accuracy", "evasion"]
				for s in stats:
					var tmp: int = int(a["boosts"].get(s, 0))
					a["boosts"][s] = int(b["boosts"].get(s, 0))
					b["boosts"][s] = tmp
		"-clearallboost":
			for sd in sides:
				for k in SLOT_KEYS:
					sides[sd]["slots"][k]["boosts"] = {}
		"-weather":
			weather = "" if p[2] == "none" else p[2]
			if p[2] != "none" and not (p.size() > 3 and p[3] == "[upkeep]"):
				_log_raw("[color=gold]Clima: %s[/color]" % p[2])
		"-fieldstart":
			var f := p[2].replace("move: ", "")
			if not fields.has(f):
				fields.append(f)
			_log_raw("[color=gold]Campo: %s[/color]" % f)
		"-fieldend":
			var f := p[2].replace("move: ", "")
			fields.erase(f)
			_log_raw("[color=gray]Termina: %s[/color]" % f)
		"-sidestart", "-sideend":
			var sd := p[2].substr(0, 2)
			var c := p[3].replace("move: ", "")
			if sides.has(sd):
				var arr: Array = sides[sd]["conds"]
				if kind == "-sidestart" and not arr.has(c):
					arr.append(c)
				elif kind == "-sideend":
					arr.erase(c)
			_log_raw("[color=gray]%s %s: %s[/color]" % [sd.to_upper(), "→" if kind == "-sidestart" else "fin", c])
		# --- mecánicas especiales ---
		"-mega":
			var m := _mon(p[2])
			if not m.is_empty():
				m["form"] = "MEGA"
			_mark_used(p[2], "mega")
			_log_raw("[color=#ff66cc][b]¡%s Mega Evoluciona!%s[/b][/color]" % [_name(p[2]), (" (%s)" % p[4]) if p.size() > 4 else ""])
		"-primal":
			var m := _mon(p[2])
			if not m.is_empty():
				m["form"] = "PRIMAL"
			_log_raw("[color=#ff66cc][b]¡%s sufre la Regresión Primigenia![/b][/color]" % _name(p[2]))
		"-burst":
			var m := _mon(p[2])
			if not m.is_empty():
				m["form"] = "ULTRA"
			_mark_used(p[2], "ultra")
			_log_raw("[color=#ffd23f][b]¡%s hace Ultra Burst![/b][/color]" % _name(p[2]))
		"-zpower":
			_mark_used(p[2], "zmove")
			_log_raw("[color=#ffb347][b]¡%s rodea su cuerpo con Poder Z![/b][/color]" % _name(p[2]))
		"-terastallize":
			var m := _mon(p[2])
			if not m.is_empty():
				m["tera"] = p[3]
			_mark_used(p[2], "terastallize")
			_log_raw("[color=#4de0d0][b]¡%s se teracristaliza al tipo %s![/b][/color]" % [_name(p[2]), p[3]])
		"-start":
			if p.size() > 3 and p[3] == "Dynamax":
				var m := _mon(p[2])
				if not m.is_empty():
					m["dmax"] = true
					m["gmax"] = p.size() > 4 and p[4] == "Gmax"
				_mark_used(p[2], "dynamax")
				_log_raw("[color=#ff5577][b]¡%s %s![/b][/color]" % [_name(p[2]), "se Gigamaximiza" if (p.size() > 4 and p[4] == "Gmax") else "se Dinamaximiza"])
			else:
				_log_raw("[color=gray]%s[/color]" % line.substr(1).replace("|", " · ").xml_escape())
		"-end":
			if p.size() > 3 and p[3] == "Dynamax":
				var m := _mon(p[2])
				if not m.is_empty():
					m["dmax"] = false
					m["gmax"] = false
				_log_raw("[color=#ff5577]%s vuelve a su tamaño normal[/color]" % _name(p[2]))
			else:
				_log_raw("[color=gray]%s[/color]" % line.substr(1).replace("|", " · ").xml_escape())
		"-crit":
			_log_raw("[color=orange]¡Golpe crítico![/color]")
		"-supereffective":
			_log_raw("[color=green]¡Es muy eficaz![/color]")
		"-resisted":
			_log_raw("[color=gray]No es muy eficaz…[/color]")
		"-immune":
			_log_raw("[color=gray]%s es inmune[/color]" % _name(p[2]))
		"-miss":
			_log_raw("[color=gray]%s esquiva el ataque[/color]" % (_name(p[3]) if p.size() > 3 else "El objetivo"))
		"win":
			_log_raw("\n[b][color=lime]★ Gana %s ★[/color][/b]" % p[2].xml_escape())
			_set_status("Ganador: " + p[2])
		"tie":
			_log_raw("\n[b]Empate[/b]")
		_:
			_log_raw("[color=gray]%s[/color]" % line.substr(1).replace("|", " · ").xml_escape())
	_refresh_ui()


func _mark_used(ident: String, mech: String) -> void:
	var sd := _side_of(ident)
	if sd != "":
		sides[sd]["used"][mech] = true


func _on_switch(p: PackedStringArray) -> void:
	var m := _mon(p[2])
	if m.is_empty():
		return
	var fresh := _new_mon()
	fresh["nick"] = p[2].get_slice(": ", 1)
	fresh["species"] = _species_of(p[3])
	_apply_forme_tags(fresh, p[3])
	_apply_condition(fresh, p[4] if p.size() > 4 else "100/100")
	var sd := _side_of(p[2])
	sides[sd]["slots"][p[2].substr(2, 1)] = fresh
	_log_raw("[b]%s[/b] envía a [b]%s[/b]" % [sides[sd]["name"], fresh["species"]])


func _on_swap(p: PackedStringArray) -> void:
	var sd := _side_of(p[2])
	if sd == "" or p.size() < 4:
		return
	var from_key := p[2].substr(2, 1)
	var to_key: String = SLOT_KEYS[clampi(int(p[3]), 0, 1)]
	var slots: Dictionary = sides[sd]["slots"]
	var tmp: Dictionary = slots[from_key]
	slots[from_key] = slots[to_key]
	slots[to_key] = tmp
	_log_raw("[color=gray]%s intercambia posiciones[/color]" % _name(p[2]))


func _on_forme(p: PackedStringArray, kind: String) -> void:
	var m := _mon(p[2])
	if m.is_empty() or p.size() < 4:
		return
	m["species"] = _species_of(p[3])
	_apply_forme_tags(m, p[3])
	if kind == "detailschange":
		_log_raw("[color=gold]%s cambia de forma → %s[/color]" % [_name(p[2]), _species_of(p[3]).xml_escape()])


func _apply_forme_tags(m: Dictionary, details: String) -> void:
	var sp := _species_of(details)
	if sp.contains("-Mega"):
		m["form"] = "MEGA"
	elif sp.contains("-Primal"):
		m["form"] = "PRIMAL"
	elif sp.contains("-Ultra"):
		m["form"] = "ULTRA"
	if sp.ends_with("-Gmax"):
		m["gmax"] = true
		m["dmax"] = true


func _on_hp(p: PackedStringArray) -> void:
	var m := _mon(p[2])
	if m.is_empty():
		return
	var before := _pct(m)
	_apply_condition(m, p[3])
	var after := _pct(m)
	var color := "red" if p[1] == "-damage" else "lime"
	var verb := "pierde" if p[1] == "-damage" else "recupera"
	var extra := ""
	if p.size() > 4:
		extra = " [color=gray](%s)[/color]" % p[4].replace("[from] ", "").xml_escape()
	if p[1] == "-sethp":
		verb = "HP →"
	_log_raw("  [color=%s]%s %s %.0f%% → %.0f%%[/color]%s" % [color, _name(p[2]), verb, before, after, extra])


func _apply_condition(d: Dictionary, cond: String) -> void:
	# "278/278", "45/278 par" o "0 fnt"
	var parts := cond.split(" ")
	var hp_part := parts[0].split("/")
	d["hp"] = int(hp_part[0])
	d["max"] = int(hp_part[1]) if hp_part.size() > 1 else maxi(int(d.get("max", 100)), 1)
	d["status"] = parts[1] if parts.size() > 1 and parts[1] != "fnt" else ""
	d["fainted"] = parts.size() > 1 and parts[1] == "fnt"


func _pct(d: Dictionary) -> float:
	return 100.0 * float(d["hp"]) / float(maxi(int(d["max"]), 1))


func _name(ident: String) -> String:
	var sd := _side_of(ident)
	var nick := ident.get_slice(": ", 1) if ": " in ident else ident
	return "[color=%s]%s[/color]" % [SIDE_COLORS.get(sd, "#ffffff"), nick.xml_escape()]


func _species_of(details: String) -> String:
	return details.split(",")[0]


func _tail(p: PackedStringArray, from: int) -> String:
	var out := ""
	if p.size() > from and not p[from].begins_with("[") and not p[from].is_empty():
		out += " → " + _name(p[from])
	return out


# ===========================================================================
# Estado / UI
# ===========================================================================

func _reset_state() -> void:
	sides = {}
	for id in ["p1", "p2"]:
		sides[id] = {"name": "—", "fainted": 0, "conds": [], "used": {},
			"slots": {"a": _new_mon(), "b": _new_mon()}}
	turn = 0
	weather = ""
	fields = []
	lines_played = 0
	queue.clear()
	timer = 0.0
	_refresh_ui()


func _refresh_ui() -> void:
	if turn_label == null or sides.is_empty():
		return
	turn_label.text = "Turno %d" % turn if turn > 0 else "—"
	var env: Array[String] = []
	if weather != "":
		env.append("Clima: " + weather)
	env.append_array(fields)
	field_label.text = " · ".join(env)
	for id in ["p1", "p2"]:
		var d: Dictionary = sides[id]
		var ui: Dictionary = side_ui[id]
		ui["title"].text = String(d["name"])
		var used: Array[String] = []
		for k in ["mega", "ultra", "zmove", "dynamax", "terastallize"]:
			if d["used"].get(k, false):
				used.append(String(MECH_LABELS[k]) + " ✓")
		ui["flags"].text = "Usadas: " + ", ".join(used) if not used.is_empty() else ""
		ui["conds"].text = ", ".join(d["conds"])
		ui["team"].text = "Debilitados: %d" % d["fainted"]
		for key in SLOT_KEYS:
			_refresh_slot(ui["slots"][key], d["slots"][key])


func _refresh_slot(w: Dictionary, m: Dictionary) -> void:
	var has_mon := not String(m["species"]).is_empty()
	w["mon"].text = m["species"] if has_mon else "—"
	var tags: Array[String] = []
	if m["form"] != "":
		tags.append(m["form"])
	if m["gmax"]:
		tags.append("GMAX")
	elif m["dmax"]:
		tags.append("DMAX")
	if m["tera"] != "":
		tags.append("TERA " + String(m["tera"]))
	w["tags"].text = " · ".join(tags)
	var pct := _pct(m)
	w["bar"].value = pct if has_mon else 0.0
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.3, 0.8, 0.35) if pct > 50.0 else (Color(0.95, 0.75, 0.2) if pct > 20.0 else Color(0.9, 0.3, 0.25))
	w["bar"].add_theme_stylebox_override("fill", fill)
	w["hp"].text = ("HP %d / %d  (%.0f%%)" % [m["hp"], m["max"], pct]) if has_mon else ""
	w["status"].text = ("Estado: " + String(m["status"]).to_upper()) if m["status"] != "" else ""
	var bs: Array[String] = []
	for k in m["boosts"]:
		var v: int = m["boosts"][k]
		if v != 0:
			bs.append("%s %s%d" % [k, "+" if v > 0 else "", v])
	w["boosts"].text = "Boosts: " + ", ".join(bs) if not bs.is_empty() else ""


func _log_raw(bbcode: String) -> void:
	log_view.append_text(bbcode + "\n")


func _set_status(text: String) -> void:
	status_label.text = text
