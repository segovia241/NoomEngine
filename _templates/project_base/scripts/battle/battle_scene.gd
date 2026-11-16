extends Control
## Simulación de batalla del RPG base: un combate individual con equipos aleatorios
## (gen9randombattle) contra la IA, jugado con el motor nativo de Showdown (addons/nova_battle,
## PSBattleRunner). Se abre desde el menú de Start del mapa y, al terminar, vuelve al mapa
## (GameState guarda dónde estaba el jugador).
##
## Controles: arriba/abajo eligen, A confirma, B vuelve atrás. Los mensajes avanzan solos o con A.
##
## Secuencia de un ataque (pokeemerald BattleScript_HitFromAtkAnimation, Essentials
## pbHitAndHPLossAnimation y B2W2 btlv_scu): «¡X usó Y!» -> cámara al atacante y embestida ->
## cámara al objetivo -> golpe (sonido según eficacia + parpadeo) a la vez que baja la barra de PS
## -> la cámara vuelve -> «¡Un golpe crítico!» -> «¡Es supereficaz!». Al debilitarse: grito más
## grave, sonido, se hunde bajo su suelo, el cuadro de PS se va -> «¡X se debilitó!».
## Cada paso espera al anterior: el registro de Showdown se convierte en una cola de pasos
## (mensajes y animaciones) que _run_queue() ejecuta de uno en uno.
##
## El escenario (fondo, suelos, música y cámara) es un BattleStage dibujado por BattleStageView:
## `stage` en el inspector, o GameState.battle_stage_id desde el mapa, o el del nodo Stage, o
## `stage_id`.
##
## Todo lo visual son nodos de la escena (scenes/battle/battle_scene.tscn), editables con el
## editor de Godot: se mueven, se cambian sus estilos y textos sin tocar código.
##   Stage/World/PlayerSpot y FoeSpot   dónde van el suelo y el Pokémon de cada lado
##   %FoeDataBox, %PlayerDataBox        cuadros de PS (scenes/battle/battle_databox.tscn)
##   %BottomBar                         franja de abajo
##   %MessageBox/%MessageLabel          caja de mensajes
##   %CommandPanel/%CommandItems        acciones y movimientos
##   %PartyPanel/%PartyItems            elegir Pokémon del equipo

const FORMAT := "gen9randombattle"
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

@export_group("Secuencia")
## Fotogramas que se queda un mensaje antes de pasar solo (A lo adelanta).
@export var message_frames := 50
## Pausa tras «¡X usó Y!» antes de la animación (segundos).
@export var move_message_time := 0.35
## Tono del grito al debilitarse si la especie no tiene grito propio (Essentials: 75 %).
@export var faint_cry_pitch := 0.75
## Espera máxima al grito antes de caer (segundos).
@export var faint_cry_max_time := 1.2

@export_group("Sonidos")
## Golpe normal, supereficaz y poco eficaz (Essentials: Battle damage normal/super/weak).
@export var sound_hit_normal: AudioStream
@export var sound_hit_super: AudioStream
@export var sound_hit_weak: AudioStream
@export var sound_faint: AudioStream
@export var sound_recall: AudioStream
@export var sound_flee: AudioStream
@export var sound_stat_up: AudioStream
@export var sound_stat_down: AudioStream
@export var sound_heal: AudioStream
## Gritos de los Pokémon al salir y al debilitarse (res://audio/cries/<id>.ogg).
@export var play_cries := true

@export_group("Menús")
@export var menu_font_size := 13
@export var menu_text_color := Color(0.25, 0.25, 0.25)
@export var menu_disabled_color := Color(0.65, 0.65, 0.65)
## Marca de la opción elegida (y el hueco de las demás).
@export var cursor_mark := "▶ "
@export var cursor_blank := "   "

var runner: PSBattleRunner
## La mochila en este combate (PS/estado/PP del equipo de la partida y uso de objetos).
var bridge: BattleBagBridge
var mode: Mode = Mode.LOADING
## Cola de pasos: String (mensaje que se espera) o Callable (animación; puede usar await).
var events: Array = []
var pending_request: Dictionary = {}
var request: Dictionary = {}
var cursor: int = 0
var forced_switch: bool = false
var _queue_busy := false
var _a_pressed := false
var _species := {}          # puesto -> especie (para el grito)
var _fx := {}               # puesto -> {"crit": bool, "eff": "super"/"weak"/""}, hasta su -damage
var _cam_away := false      # la cámara está fuera del encuadre normal por un ataque
var _move_tint := Color.WHITE
var _split := 0
var winner: String = ""
var active := {"p1": {}, "p2": {}}   # nombre, nivel, hp, max, estado

@onready var view: BattleStageView = $Stage
@onready var _msg_label: Label = %MessageLabel
@onready var _panels := {"p1": %PlayerDataBox, "p2": %FoeDataBox}
var _menu_panel: Control
var _menu_box: Container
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
	if stage != null or not GameState.battle_stage_id.is_empty() or view.stage == null:
		view.stage = _pick_stage()
	for side in _panels:
		_panels[side].setup({})
	%CommandPanel.visible = false
	%PartyPanel.visible = false
	_menu_panel = %CommandPanel
	_menu_box = %CommandItems


func _pick_stage() -> BattleStage:
	if stage != null:
		return stage
	var s: BattleStage = null
	if not GameState.battle_stage_id.is_empty():
		s = BattleStage.load_id(GameState.battle_stage_id)
	if s == null:
		s = view.stage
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


func _refresh_panel(side: String) -> void:
	var a: Dictionary = active[side]
	if a.is_empty():
		_panels[side].setup({})
		return
	_panels[side].setup({"name": a["name"], "level": a["level"], "hp": a["hp"], "max": a["max"],
		"status": STATUS_NAMES.get(a.get("status", ""), "")})


func _say(text: String) -> void:
	_msg_label.text = text


func _show_menu(entries: Array) -> void:
	# Acciones y movimientos en %CommandPanel; el equipo, en %PartyPanel.
	var panel: Control = %PartyPanel if mode == Mode.PARTY else %CommandPanel
	if panel != _menu_panel:
		_menu_panel.visible = false
	_menu_panel = panel
	_menu_box = %PartyItems if mode == Mode.PARTY else %CommandItems
	for c in _menu_box.get_children():
		_menu_box.remove_child(c)
		c.queue_free()
	for i in entries.size():
		var e: Dictionary = entries[i]
		var l := Label.new()
		l.add_theme_font_size_override("font_size", menu_font_size)
		l.add_theme_color_override("font_color", menu_disabled_color if e.get("disabled", false) else menu_text_color)
		l.text = (cursor_mark if i == cursor else cursor_blank) + String(e["text"])
		_menu_box.add_child(l)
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


## Paso con animación y mensaje (la animación primero, luego el mensaje).
func _event(text: String, apply: Variant = null) -> void:
	if apply is Callable:
		events.append(apply)
	if not text.is_empty():
		events.append(text)


func _msg(text: String) -> void:
	events.append(text)


func _anim(step: Callable) -> void:
	events.append(step)


func _play(stream: AudioStream, pitch := 1.0) -> void:
	if stream == null:
		return
	var sfx: AudioStreamPlayer = %Sfx
	sfx.stream = stream
	sfx.pitch_scale = pitch
	sfx.play()


## Grito de la especie del puesto. Devuelve cuánto dura (0 si no hay).
func _cry(slot: int, fainting := false) -> float:
	if not play_cries:
		return 0.0
	var species: String = _species.get(slot, "")
	var stream := BattleStageView.species_cry(species, fainting)
	if stream == null:
		return 0.0
	var own_faint := fainting and BattleStageView.species_cry(species, false) != stream
	var pitch := faint_cry_pitch if fainting and not own_faint else 1.0
	var cry: AudioStreamPlayer = %Cry
	cry.stream = stream
	cry.pitch_scale = pitch
	cry.play()
	return stream.get_length() / pitch


## Espera a un Tween (o nada si es null o ya acabó).
func _wait_tween(tw: Tween) -> void:
	if tw != null and tw.is_valid() and tw.is_running():
		await tw.finished


func _wait_time(seconds: float) -> void:
	if seconds > 0.0 and is_inside_tree():
		await get_tree().create_timer(seconds).timeout


## Tras el golpe (o al empezar otra cosa), la cámara vuelve al encuadre normal.
func _cam_back() -> void:
	if _cam_away:
		_cam_away = false
		_anim(func() -> void: view.camera.reset())


## Mensajes de crítico/eficacia que no llegaron a tener su -damage (sustituto, etc.).
func _flush_fx() -> void:
	for slot in _fx.keys():
		_fx_messages(_fx[slot])
	_fx.clear()


func _fx_messages(fx: Dictionary) -> void:
	if fx.get("crit", false):
		_msg("¡Un golpe crítico!")
	match fx.get("eff", ""):
		"super": _msg("¡Es supereficaz!")
		"weak": _msg("Es poco eficaz...")


func _fx_of(slot: int) -> Dictionary:
	if not _fx.has(slot):
		_fx[slot] = {"crit": false, "eff": ""}
	return _fx[slot]


## PS de un lado a partir del registro, con la barra animada. Devuelve el Tween de la barra.
func _animate_hp(side: String, hp_text: String) -> Tween:
	if active[side].is_empty():
		return null
	var hp := _parse_hp(hp_text, side)
	active[side]["hp"] = hp[0]
	active[side]["max"] = hp[1]
	if hp[2] != "fnt" and hp[2] != active[side].get("status", ""):
		active[side]["status"] = hp[2]
		_panels[side].set_status(STATUS_NAMES.get(hp[2], ""))
	return _panels[side].animate_hp(float(hp[0]), float(hp[1]))


func _parse_line(line: String) -> void:
	var p := line.split("|")
	if p.size() < 2:
		return
	# |split|<lado>: la línea siguiente es la privada (PS exactos) y la de después la pública
	# (en %). Se usa la privada y se salta la pública, para no procesar dos veces lo mismo.
	if p[1] == "split":
		_split = 2
		return
	if _split > 0:
		_split -= 1
		if _split == 0:
			return
	match p[1]:
		"switch", "drag":
			_flush_fx()
			_cam_back()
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
			_anim(func() -> void:
				# Si había otro Pokémon en el puesto, se retira primero.
				if view.has_battler(slot):
					_play(sound_recall)
					var old := view.get_battler(slot)
					var tw := create_tween()
					tw.tween_property(old, "modulate:a", 0.0, 0.25)
					_panels[side].hide_box()
					await _wait_tween(tw)
				_species[slot] = species
				active[side] = {"name": name, "level": level, "hp": hp[0], "max": hp[1], "status": hp[2]}
				view.set_battler(slot, species, name)
				_refresh_panel(side)
				_cry(slot))
			_msg(text)
		"move":
			_flush_fx()
			_cam_back()
			var user := _slot_of(p[2])
			var target := _slot_of(p[4]) if p.size() > 4 and p[4].length() > 2 else -1
			var spread := false
			var still := false
			for part in p:
				spread = spread or part.begins_with("[spread]")
				still = still or part == "[still]"
			var mv := BattleDex.get_move(BattleStageView.sprite_id(p[3]))
			var cat: String = mv.category if mv != null else ""
			var tint := BattleStageView.HIT_TINT_PHYSICAL if cat == "Physical" else (BattleStageView.HIT_TINT_SPECIAL if cat == "Special" else Color.WHITE)
			var text := "¡%s usó %s!" % [_who(p[2]), ItemEffects.move_name(BattleStageView.sprite_id(p[3]))]
			_anim(func() -> void:
				_move_tint = tint
				_say(text)
				await _wait_time(move_message_time)
				if still:
					return
				view.camera.attack_in(user, target, spread)
				await view.camera.wait()
				await _wait_tween(view.lunge(user, target)))
			_cam_away = not still
		"-crit":
			_fx_of(_slot_of(p[2]))["crit"] = true
		"-supereffective":
			_fx_of(_slot_of(p[2]))["eff"] = "super"
		"-resisted":
			_fx_of(_slot_of(p[2]))["eff"] = "weak"
		"-damage":
			var side := _side_of(p[2])
			var slot := _slot_of(p[2])
			var hp_text := p[3]
			var residual := line.contains("[from]")
			var fx: Dictionary = {} if residual else _fx.get(slot, {})
			if not residual:
				_fx.erase(slot)
			_anim(func() -> void:
				var hit_tw: Tween = null
				if not residual:
					var eff: String = fx.get("eff", "")
					_play(sound_hit_super if eff == "super" else (sound_hit_weak if eff == "weak" else sound_hit_normal))
					hit_tw = view.hit(slot, _move_tint)
				else:
					hit_tw = view.hit(slot, Color.WHITE, 2, 0.16)
				var bar_tw := _animate_hp(side, hp_text)
				await _wait_tween(hit_tw)
				await _wait_tween(bar_tw))
			if not residual:
				_cam_back()
				_fx_messages(fx)
		"-heal", "-sethp":
			var side := _side_of(p[2])
			var hp_text := p[3]
			_anim(func() -> void:
				if p[1] == "-heal":
					_play(sound_heal)
				await _wait_tween(_animate_hp(side, hp_text)))
		"-immune":
			_flush_fx()
			_msg("No afecta a %s…" % _who(p[2]))
		"-miss":
			_msg("¡El ataque de %s falló!" % _who(p[2]))
		"-fail":
			_msg("¡Pero falló!")
		"cant":
			_msg("¡%s no puede moverse!" % _who(p[2]))
		"faint":
			_flush_fx()
			_cam_back()
			var side := _side_of(p[2])
			var slot := _slot_of(p[2])
			_anim(func() -> void:
				# pokeemerald BattleScript_FaintTarget: grito, pausa, cae; B2W2: además se va el cuadro.
				var cry_time := _cry(slot, true)
				await _wait_time(minf(cry_time, faint_cry_max_time))
				_play(sound_faint)
				_panels[side].hide_box()
				await _wait_tween(view.faint(slot))
				active[side] = {})
			_msg("¡%s se debilitó!" % _who(p[2]))
		"-status":
			var side := _side_of(p[2])
			var st := p[3]
			_event("¡%s %s!" % [_who(p[2]), STATUS_TEXT.get(st, st)], func() -> void:
				if not active[side].is_empty():
					active[side]["status"] = st
					_panels[side].set_status(STATUS_NAMES.get(st, "")))
		"-curestatus":
			var side := _side_of(p[2])
			_anim(func() -> void:
				if not active[side].is_empty():
					active[side]["status"] = ""
					_panels[side].set_status(""))
		"-boost", "-unboost":
			var amount := int(p[4]) if p.size() > 4 else 1
			var up := p[1] == "-boost"
			var word := ("subió" if amount < 2 else "subió mucho") if up else ("bajó" if amount < 2 else "bajó mucho")
			_event("¡%s de %s %s!" % [STAT_NAMES.get(p[3], p[3]), _who(p[2]), word], func() -> void:
				_play(sound_stat_up if up else sound_stat_down))
		"-terastallize":
			_msg("¡%s se ha teracristalizado en tipo %s!" % [_who(p[2]), p[3]])
		"turn", "upkeep":
			_flush_fx()
			_cam_back()
		"win":
			_flush_fx()
			_cam_back()
			winner = p[2]
			_msg("¡%s ha ganado el combate!" % ("Has" if p[2] == "Tú" else "El rival"))
		"tie":
			_flush_fx()
			_cam_back()
			winner = "-"
			_msg("¡El combate ha terminado en empate!")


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


## Ejecuta la cola de pasos y, al vaciarse, abre el menú que pida el combate.
func _update_messages(keys: int) -> void:
	if keys & RpgInput.A:
		_a_pressed = true
	if _queue_busy:
		return
	if not events.is_empty():
		_run_queue()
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


## Los pasos de uno en uno: cada animación se espera entera y cada mensaje se queda
## message_frames fotogramas (o hasta pulsar A).
func _run_queue() -> void:
	_queue_busy = true
	while not events.is_empty() and is_inside_tree():
		var e: Variant = events.pop_front()
		if e is Callable:
			await (e as Callable).call()
		elif e is String and not (e as String).is_empty():
			_say(e)
			await _wait_message()
	_queue_busy = false


func _wait_message() -> void:
	_a_pressed = false
	var t := message_frames
	while t > 0 and not _a_pressed and is_inside_tree():
		await get_tree().physics_frame
		t -= 1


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
		var mname := ItemEffects.move_name(String(d.get("id", BattleStageView.sprite_id(String(d.get("move", "?"))))))
		out.append({"text": "%s  %s" % [mname, pp], "disabled": bool(d.get("disabled", false))})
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
		bridge.end_turn())
	bag.closed.connect(func() -> void:
		if not used[0]:
			cursor = 1
			_open_main())


func _choose(choice: String) -> void:
	_menu_panel.visible = false
	mode = Mode.MESSAGES
	runner.choose("p1", choice)


func _flee() -> void:
	_menu_panel.visible = false
	events.clear()
	_play(sound_flee)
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
