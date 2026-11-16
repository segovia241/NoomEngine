extends Control
## Simulación de batalla del RPG base: un combate individual con equipos aleatorios
## (gen9randombattle) contra la IA, jugado con el motor nativo de Showdown (addons/nova_battle,
## PSBattleRunner). Se abre desde el menú de Start del mapa y, al terminar, vuelve al mapa
## (GameState guarda dónde estaba el jugador).
##
## Controles: arriba/abajo eligen, A confirma, B vuelve atrás. Los mensajes avanzan solos o con A.
##
## El escenario (fondo, suelos, música y cámara) es un BattleStage dibujado por BattleStageView:
## `stage` en el inspector, o GameState.battle_stage_id desde el mapa, o `stage_id`.

const FORMAT := "gen9randombattle"
const MESSAGE_TICKS := 50
const STATUS_NAMES := {"brn": "QUE", "par": "PAR", "slp": "DOR", "frz": "CON", "psn": "ENV", "tox": "ENV"}
const STATUS_TEXT := {"brn": "se ha quemado", "par": "está paralizado", "slp": "se ha dormido",
	"frz": "se ha congelado", "psn": "ha sido envenenado", "tox": "ha sido gravemente envenenado"}
const STAT_NAMES := {"atk": "Ataque", "def": "Defensa", "spa": "At. Esp.", "spd": "Def. Esp.",
	"spe": "Velocidad", "accuracy": "Precisión", "evasion": "Evasión"}

enum Mode { LOADING, MESSAGES, MAIN, MOVES, PARTY, END, BAG }

## Escena a la que volver si no la indica GameState (p. ej. al abrirla con F6).
@export_file("*.tscn") var fallback_scene: String = "res://scenes/maps/map_test.tscn"
## Semilla del combate ("" = aleatoria).
@export var battle_seed: String = ""
## Escenario del combate. Vacío: el de GameState.battle_stage_id o, si no, `stage_id`.
@export var stage: BattleStage
## Escenario por defecto (id en res://data/battle_stages/).
@export var stage_id: String = "field"

var runner: PSBattleRunner
## La mochila en este combate (PS/estado/PP del equipo de la partida y uso de objetos).
var bridge: BattleBagBridge
var mode: Mode = Mode.LOADING
var events: Array = []          # [texto, Callable o null]
var pending_request: Dictionary = {}
var request: Dictionary = {}
var cursor: int = 0
var forced_switch: bool = false
var message_timer: int = 0
var winner: String = ""
var active := {"p1": {}, "p2": {}}   # nombre, nivel, hp, max, estado

var view: BattleStageView
var _msg_label: Label
var _menu_box: VBoxContainer
var _menu_panel: PanelContainer
var _panels := {}
var _prev_keys: int = 0


func _ready() -> void:
	RpgInput.ensure_actions()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	_say("Cargando el combate…")
	_start_battle.call_deferred()


# ---------------------------------------------------------------------------
# Interfaz
# ---------------------------------------------------------------------------

func _build_ui() -> void:
	# El escenario va primero (debajo de todo); la cámara solo mueve su contenido.
	view = BattleStageView.new()
	view.name = "Stage"
	view.visible_height = 258.0
	view.stage = _pick_stage()
	add_child(view)
	var bar := ColorRect.new()
	bar.color = Color(0.12, 0.14, 0.2)
	bar.position = Vector2(0, 258)
	bar.size = Vector2(640, 102)
	add_child(bar)
	for side in ["p2", "p1"]:
		_panels[side] = _make_panel(side)
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", _style(Color(0.17, 0.24, 0.33), Color(0.85, 0.65, 0.3)))
	box.position = Vector2(4, 262)
	box.size = Vector2(404, 94)
	add_child(box)
	_msg_label = Label.new()
	_msg_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_msg_label.add_theme_font_size_override("font_size", 14)
	_msg_label.add_theme_color_override("font_color", Color.WHITE)
	box.add_child(_msg_label)
	_menu_panel = PanelContainer.new()
	_menu_panel.add_theme_stylebox_override("panel", _style(Color(0.97, 0.97, 0.97), Color(0.29, 0.39, 0.53)))
	_menu_panel.position = Vector2(412, 262)
	_menu_panel.custom_minimum_size = Vector2(224, 94)
	add_child(_menu_panel)
	_menu_box = VBoxContainer.new()
	_menu_box.add_theme_constant_override("separation", 1)
	_menu_panel.add_child(_menu_box)
	_menu_panel.visible = false


func _pick_stage() -> BattleStage:
	if stage != null:
		return stage
	var s: BattleStage = null
	if not GameState.battle_stage_id.is_empty():
		s = BattleStage.load_id(GameState.battle_stage_id)
	if s == null:
		s = BattleStage.load_id(stage_id)
	return s


## Puesto de Essentials de un ident ("p1a: X" -> 0, "p2a" -> 1, "p1b" -> 2, "p2b" -> 3...).
func _slot_of(ident: String) -> int:
	if ident.length() < 2:
		return -1
	var side := 0 if ident.begins_with("p1") else 1
	var pos := 0
	if ident.length() > 2 and ident[2] >= "a" and ident[2] <= "c":
		pos = ident.unicode_at(2) - "a".unicode_at(0)
	return pos * 2 + side


func _style(bg: Color, border: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(2)
	s.set_corner_radius_all(4)
	s.set_content_margin_all(8)
	return s


func _make_panel(side: String) -> Dictionary:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(Color(0.98, 0.97, 0.9), Color(0.3, 0.3, 0.3)))
	panel.position = Vector2(20, 20) if side == "p2" else Vector2(392, 180)
	panel.custom_minimum_size = Vector2(230, 0)
	add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	panel.add_child(v)
	var name := Label.new()
	name.add_theme_font_size_override("font_size", 13)
	name.add_theme_color_override("font_color", Color(0.2, 0.2, 0.2))
	v.add_child(name)
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(200, 8)
	bar.max_value = 1.0
	bar.step = 0.0
	v.add_child(bar)
	var hp := Label.new()
	hp.add_theme_font_size_override("font_size", 11)
	hp.add_theme_color_override("font_color", Color(0.3, 0.3, 0.3))
	hp.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(hp)
	panel.visible = false
	return {"panel": panel, "name": name, "bar": bar, "hp": hp}


func _refresh_panel(side: String) -> void:
	var a: Dictionary = active[side]
	var p: Dictionary = _panels[side]
	p["panel"].visible = not a.is_empty()
	if a.is_empty():
		return
	var status: String = STATUS_NAMES.get(a.get("status", ""), "")
	p["name"].text = "%s  Nv.%d  %s" % [a["name"], a["level"], status]
	var ratio: float = float(a["hp"]) / maxf(1.0, float(a["max"]))
	var bar: ProgressBar = p["bar"]
	bar.value = ratio
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.3, 0.8, 0.4) if ratio > 0.5 else (Color(0.95, 0.8, 0.2) if ratio > 0.2 else Color(0.9, 0.3, 0.25))
	bar.add_theme_stylebox_override("fill", fill)
	p["hp"].text = ("PS %d/%d" % [a["hp"], a["max"]]) if side == "p1" else ("%d%%" % roundi(ratio * 100.0))


func _say(text: String) -> void:
	_msg_label.text = text


func _show_menu(entries: Array) -> void:
	for c in _menu_box.get_children():
		c.queue_free()
	for i in entries.size():
		var e: Dictionary = entries[i]
		var l := Label.new()
		l.add_theme_font_size_override("font_size", 13)
		var col := Color(0.25, 0.25, 0.25) if not e.get("disabled", false) else Color(0.65, 0.65, 0.65)
		l.add_theme_color_override("font_color", col)
		l.text = ("▶ " if i == cursor else "   ") + String(e["text"])
		_menu_box.add_child(l)
	# Acciones y movimientos abajo a la derecha; el equipo, en una ventana más grande.
	if mode == Mode.PARTY:
		_menu_panel.position = Vector2(150, 40)
		_menu_panel.custom_minimum_size = Vector2(340, 0)
	else:
		_menu_panel.position = Vector2(412, 262)
		_menu_panel.custom_minimum_size = Vector2(224, 94)
	_menu_panel.reset_size()
	_menu_panel.visible = true


# ---------------------------------------------------------------------------
# Combate
# ---------------------------------------------------------------------------

func _start_battle() -> void:
	await get_tree().process_frame
	var seed := battle_seed
	if seed.is_empty():
		var r := RandomNumberGenerator.new()
		r.randomize()
		seed = "%d,%d,%d,%d" % [r.randi() & 0xFFFF, r.randi() & 0xFFFF, r.randi() & 0xFFFF, r.randi() & 0xFFFF]
	runner = PSBattleRunner.new()
	runner.update.connect(_on_lines)
	runner.request.connect(func(side: String, rq: Variant) -> void:
		if side == "p1" and rq is Dictionary:
			pending_request = rq)
	# Generar los equipos y empezar el combate lleva un momento: en un hilo, con la pantalla viva.
	var task := WorkerThreadPool.add_task(_init_battle.bind(seed))
	var dots := 0
	while not WorkerThreadPool.is_task_completed(task):
		dots = (dots + 1) % 40
		_say("Cargando el combate" + ".".repeat(1 + dots / 10))
		await get_tree().process_frame
	WorkerThreadPool.wait_for_task_completion(task)
	view.camera.intro()
	mode = Mode.MESSAGES
	message_timer = 0


func _init_battle(seed: String) -> void:
	# El equipo de la partida (PlayerData) si tiene Pokémon que puedan luchar; si no, uno aleatorio.
	var party := PlayerData.current.party
	var team := PackedStringArray()
	var indices := PackedInt32Array()
	for i in party.size():
		if not party[i].is_fainted() and team.size() < 6:
			team.append(party[i].to_showdown_set())
			indices.append(i)
	runner.start(FORMAT, seed, {"p1": "\n\n".join(team), "p2": ""}, {"p1": "Tú", "p2": "Rival"})
	runner.run_steps(2)   # >start y >player p1: ya existen los Pokémon del jugador
	bridge = BattleBagBridge.new(runner, party if not team.is_empty() else ([] as Array[PartyPokemon]), indices)
	if not team.is_empty():
		bridge.apply_party_state()
	var parts := seed.split(",")
	runner.set_bot("p2", "%s,%s,%s,%s" % [parts[3], parts[2], parts[1], parts[0]])
	runner.run()


func _on_lines(lines: PackedStringArray) -> void:
	for line in lines:
		_parse_line(line)


func _side_of(ident: String) -> String:
	return ident.substr(0, 2)


func _name_of(ident: String) -> String:
	var i := ident.find(": ")
	return ident.substr(i + 2) if i >= 0 else ident


func _who(ident: String) -> String:
	return _name_of(ident) + (" enemigo" if _side_of(ident) == "p2" else "")


## "123/300 par" -> [123, 300, "par"]; "0 fnt" -> [0, max, "fnt"]. Para el jugador, los
## porcentajes del registro se pasan a sus PS reales si se conocen.
func _parse_hp(text: String, side: String, name: String = "") -> Array:
	var parts := text.split(" ")
	var status := parts[1] if parts.size() > 1 else ""
	if name.is_empty():
		name = String(active[side].get("name", ""))
	var hp := 0
	var mx := int(active[side].get("max", 1))
	if parts[0].contains("/"):
		hp = int(parts[0].split("/")[0])
		mx = int(parts[0].split("/")[1])
	else:
		hp = int(parts[0])
	if side == "p1" and real_max.has(name) and mx != real_max[name]:
		hp = roundi(float(hp) * real_max[name] / maxf(1.0, float(mx)))
		mx = real_max[name]
	return [hp, mx, status]


func _event(text: String, apply: Variant = null) -> void:
	events.append([text, apply])


func _set_hp(ident: String, hp_text: String) -> void:
	var side := _side_of(ident)
	_event("", func() -> void:
		if active[side].is_empty():
			return
		var hp := _parse_hp(hp_text, side)
		active[side]["hp"] = hp[0]
		active[side]["max"] = hp[1]
		if hp[2] != "fnt":
			active[side]["status"] = hp[2]
		_refresh_panel(side))


func _parse_line(line: String) -> void:
	var p := line.split("|")
	if p.size() < 2:
		return
	match p[1]:
		"switch", "drag":
			var side := _side_of(p[2])
			var name := _name_of(p[2])
			var details := p[3].split(", ")
			var species := details[0]
			var slot := _slot_of(p[2])
			var level := 100
			for d in details:
				if d.begins_with("L"):
					level = int(d.substr(1))
			var hp := _parse_hp(p[4], side, name)
			var text := ("¡Adelante, %s!" % name) if side == "p1" else ("¡El rival envió a %s!" % name)
			_event(text, func() -> void:
				active[side] = {"name": name, "level": level, "hp": hp[0], "max": hp[1], "status": hp[2]}
				view.set_battler(slot, species, name)
				_refresh_panel(side))
		"move":
			var user := _slot_of(p[2])
			var target := _slot_of(p[4]) if p.size() > 4 and p[4].length() > 2 else -1
			var spread := false
			for part in p:
				spread = spread or part.begins_with("[spread]")
			_event("¡%s usó %s!" % [_who(p[2]), p[3]], func() -> void:
				view.camera.attack(user, target, spread))
		"-damage":
			var slot := _slot_of(p[2])
			_event("", func() -> void: view.hit(slot))
			_set_hp(p[2], p[3])
		"-heal", "-sethp":
			_set_hp(p[2], p[3])
		"-crit":
			_event("¡Un golpe crítico!")
		"-supereffective":
			_event("¡Es muy eficaz!")
		"-resisted":
			_event("No es muy eficaz…")
		"-immune":
			_event("No afecta a %s…" % _who(p[2]))
		"-miss":
			_event("¡El ataque de %s falló!" % _who(p[2]))
		"-fail":
			_event("¡Pero falló!")
		"cant":
			_event("¡%s no puede moverse!" % _who(p[2]))
		"faint":
			var side := _side_of(p[2])
			var slot := _slot_of(p[2])
			_event("¡%s se debilitó!" % _who(p[2]), func() -> void:
				view.faint(slot)
				active[side] = {}
				_refresh_panel(side))
		"-status":
			var side := _side_of(p[2])
			var st := p[3]
			_event("¡%s %s!" % [_who(p[2]), STATUS_TEXT.get(st, st)], func() -> void:
				if not active[side].is_empty():
					active[side]["status"] = st
					_refresh_panel(side))
		"-curestatus":
			var side := _side_of(p[2])
			_event("", func() -> void:
				if not active[side].is_empty():
					active[side]["status"] = ""
					_refresh_panel(side))
		"-boost", "-unboost":
			var amount := int(p[4]) if p.size() > 4 else 1
			var word := ("subió" if amount < 2 else "subió mucho") if p[1] == "-boost" else ("bajó" if amount < 2 else "bajó mucho")
			_event("¡%s de %s %s!" % [STAT_NAMES.get(p[3], p[3]), _who(p[2]), word])
		"-terastallize":
			_event("¡%s se ha teracristalizado en tipo %s!" % [_who(p[2]), p[3]])
		"win":
			winner = p[2]
			_event("¡%s ha ganado el combate!" % ("Has" if p[2] == "Tú" else "El rival"))
		"tie":
			winner = "-"
			_event("¡El combate ha terminado en empate!")


# ---------------------------------------------------------------------------
# Bucle
# ---------------------------------------------------------------------------

func _physics_process(_delta: float) -> void:
	var held := RpgInput.read_held()
	var keys := held & ~_prev_keys
	_prev_keys = held
	match mode:
		Mode.MESSAGES:
			_update_messages(keys)
		Mode.MAIN, Mode.MOVES, Mode.PARTY:
			_update_menu(keys)
		Mode.END:
			if keys & (RpgInput.A | RpgInput.B):
				_leave()


## Muestra los eventos de uno en uno; los que solo actualizan la barra van sin pausa.
func _update_messages(keys: int) -> void:
	if message_timer > 0:
		message_timer -= 1
		if keys & RpgInput.A:
			message_timer = 0
		return
	while not events.is_empty():
		var e: Array = events.pop_front()
		if e[1] is Callable:
			(e[1] as Callable).call()
		if not String(e[0]).is_empty():
			_say(e[0])
			message_timer = MESSAGE_TICKS
			return
	if not winner.is_empty():
		mode = Mode.END
		_say(_msg_label.text + "\n(Pulsa A para volver)")
		return
	if not pending_request.is_empty() and not pending_request.has("wait"):
		request = pending_request
		pending_request = {}
		_sync_player_hp()
		forced_switch = request.has("forceSwitch")
		cursor = 0
		if forced_switch:
			_open_party()
		else:
			_open_main()


## El registro del combate da los PS en porcentaje; los reales del jugador vienen en su petición.
var real_max: Dictionary = {}   # nombre -> PS máximos reales


func _sync_player_hp() -> void:
	for mon in request.get("side", {}).get("pokemon", []):
		var d: Dictionary = mon
		var name := String(d.get("ident", "")).trim_prefix("p1: ")
		var cond := String(d.get("condition", "")).split(" ")
		if cond[0].contains("/"):
			real_max[name] = int(cond[0].split("/")[1])
			if bool(d.get("active", false)) and active["p1"].get("name", "") == name:
				active["p1"]["hp"] = int(cond[0].split("/")[0])
				active["p1"]["max"] = real_max[name]
				_refresh_panel("p1")


func _open_main() -> void:
	view.camera.reset()
	mode = Mode.MAIN
	_say("¿Qué debería hacer %s?" % active["p1"].get("name", ""))
	_show_menu(_main_entries())


func _main_entries() -> Array:
	return [{"text": "LUCHAR"}, {"text": "MOCHILA"}, {"text": "POKéMON"}, {"text": "HUIR"}]


func _move_entries() -> Array:
	var out: Array = []
	var act: Dictionary = request.get("active", [{}])[0]
	for m in act.get("moves", []):
		var d: Dictionary = m
		var pp := "PP %s/%s" % [d.get("pp", "-"), d.get("maxpp", "-")] if d.has("pp") else ""
		out.append({"text": "%s  %s" % [d.get("move", "?"), pp], "disabled": bool(d.get("disabled", false))})
	return out


func _party_entries() -> Array:
	var out: Array = []
	for mon in request.get("side", {}).get("pokemon", []):
		var d: Dictionary = mon
		var name := String(d.get("details", "?")).split(",")[0]
		var cond := String(d.get("condition", ""))
		var fainted := cond.ends_with("fnt")
		var is_active := bool(d.get("active", false))
		out.append({"text": "%s  %s%s" % [name, "debilitado" if fainted else cond.split(" ")[0], "  (en combate)" if is_active and not forced_switch else ""],
			"disabled": fainted or (is_active and not forced_switch) or (is_active and forced_switch)})
	return out


func _open_party() -> void:
	view.camera.reset()
	mode = Mode.PARTY
	_say("Elige un Pokémon." if not forced_switch else "¿A quién vas a sacar?")
	_show_menu(_party_entries())


func _current_entries() -> Array:
	match mode:
		Mode.MAIN: return _main_entries()
		Mode.MOVES: return _move_entries()
		Mode.PARTY: return _party_entries()
	return []


func _update_menu(keys: int) -> void:
	var entries := _current_entries()
	if entries.is_empty():
		return
	if keys & RpgInput.UP:
		cursor = (cursor - 1 + entries.size()) % entries.size()
		_show_menu(entries)
	elif keys & RpgInput.DOWN:
		cursor = (cursor + 1) % entries.size()
		_show_menu(entries)
	elif keys & RpgInput.B:
		if mode == Mode.MOVES or (mode == Mode.PARTY and not forced_switch):
			cursor = 0
			_open_main()
	elif keys & RpgInput.A:
		if entries[cursor].get("disabled", false):
			return
		match mode:
			Mode.MAIN:
				match cursor:
					0:
						mode = Mode.MOVES
						cursor = 0
						_say("Elige un movimiento.")
						_show_menu(_move_entries())
					1:
						_open_bag()
					2:
						cursor = 0
						_open_party()
					3:
						_flee()
			Mode.MOVES:
				_choose("move %d" % (cursor + 1))
			Mode.PARTY:
				_choose("switch %d" % (cursor + 1))


## La mochila en modo combate. Si se usa un objeto, el jugador gasta el turno.
func _open_bag() -> void:
	mode = Mode.BAG
	_menu_panel.visible = false
	var bag := BagScreen.open_overlay(self, BagScreen.Mode.BATTLE, PlayerData.current, bridge)
	var used := [false]
	bag.battle_item_used.connect(func(_item: GameItem, result: Dictionary) -> void:
		used[0] = true
		if result.get("flee", false):
			_flee()
			return
		_menu_panel.visible = false
		mode = Mode.MESSAGES
		message_timer = 0
		bridge.end_turn())
	bag.closed.connect(func() -> void:
		if not used[0]:
			cursor = 1
			_open_main())


func _choose(choice: String) -> void:
	_menu_panel.visible = false
	mode = Mode.MESSAGES
	message_timer = 0
	runner.choose("p1", choice)


func _flee() -> void:
	_menu_panel.visible = false
	events.clear()
	_say("¡Escapaste sin problemas!")
	winner = "-"
	mode = Mode.END


func _leave() -> void:
	view.stop_music()
	if bridge != null and not bridge.sim_team.is_empty():
		bridge.sync_to_party()   # los PS, estados y PP se quedan como acabó el combate
	GameState.battle_stage_id = ""
	var back := GameState.back_scene()
	get_tree().change_scene_to_file(back if not back.is_empty() else fallback_scene)
