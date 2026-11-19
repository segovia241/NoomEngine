class_name Bw2EffectPlayer
extends Node
## Un efecto de combate de Pokémon Black 2 / White 2 (data/battle/bw2_effects.json, sacado de los
## guiones de pokebw2 res/battle/animations/effects/NNN.s con tools/battle/build_bw2_effects.py):
## el clima al empezar (rain, hail, sandstorm, sun) y la subida y bajada de características
## (stat_up, stat_down). Hace sus comandos a 60 pasos por segundo, como btlv_effvm.c:
##   palette_fade   BtlvEffect_StartPaletteFade: el escenario (fondo y bases) se funde hacia un color,
##                  `evy` de 16, un paso cada `wait` + 1 fotogramas (BtlvEffect_UpdateTexPaletteFade)
##   mcss_pal_fade  lo mismo con los Pokémon (BtlvMcss_StartPaletteFade)
##   camera         CameraMovePreset: 15 al que lo hace, 17 al encuadre normal
##   se             PlaySE (audio/sfx/battle/effects/<se>.ogg)
##   emitter        EmitterAddOrtho: partículas SPL (SplEmitter) en la vista ortográfica
##   wait_frames    WaitFrames
##   wait           Wait EFFVM_WAIT_ALL: hasta que acaben las partículas, los fundidos y la cámara
##
##   var p := view.play_bw2_effect("stat_up", slot)
##   if p: await p.finished

signal finished

const DATA_PATH := "res://data/battle/bw2_effects.json"
const PARTICLES_DIR := "res://graphics/battle/particles"
const SOUNDS_DIR := "res://audio/sfx/battle/effects"
const STEP := 1.0 / 60.0
const EMIT_ATTACKER := 9

static var _data := {}
static var _loaded := false

var view: BattleStageView
var effect_id := ""
var user_slot := 0
var mute := false
var volume_db := 0.0

var _commands: Array = []
var _pc := 0
var _wait_frames := 0
var _waiting_all := false
var _acc := 0.0
var _emitters: Array = []
var _fades := {}              # "stage" / "mons" -> estado del fundido
var _done := false


## Los comandos del efecto `id`, o [] si no existe.
static func commands_of(id: String) -> Array:
	if not _loaded:
		_loaded = true
		if FileAccess.file_exists(DATA_PATH):
			var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
			if d is Dictionary:
				_data = d
	return _data.get(id, {}).get("commands", [])


static func has_effect(id: String) -> bool:
	return not commands_of(id).is_empty()


func setup(stage_view: BattleStageView, id: String, user: int) -> void:
	view = stage_view
	effect_id = id
	user_slot = user
	_commands = commands_of(id)


func is_done() -> bool:
	return _done


func _ready() -> void:
	_run_commands()


func _process(delta: float) -> void:
	if _done:
		return
	_acc += delta
	var steps := 0
	while _acc >= STEP and steps < 8 and not _done:
		_acc -= STEP
		steps += 1
		_step()


func _exit_tree() -> void:
	# Si se corta a medias, el escenario y los Pokémon vuelven a su color.
	for key in _fades:
		_apply_fade(key, 0, Color.BLACK)
	_fades.clear()


func _step() -> void:
	for key in _fades.keys():
		var f: Dictionary = _fades[key]
		if not f["active"]:
			continue
		if f["wait"] == 0:
			f["wait"] = f["wait_frames"]
			_apply_fade(key, f["evy"], f["color"])
			if f["evy"] == f["target"]:
				f["active"] = false
			elif f["evy"] > f["target"]:
				f["evy"] -= 1
			else:
				f["evy"] += 1
		else:
			f["wait"] -= 1
	_emitters = _emitters.filter(func(e: Variant) -> bool: return is_instance_valid(e) and not e.is_done())
	if _wait_frames > 0:
		_wait_frames -= 1
		if _wait_frames > 0:
			return
	if _waiting_all:
		if not _all_idle():
			return
		_waiting_all = false
	_run_commands()


func _all_idle() -> bool:
	if not _emitters.is_empty():
		return false
	for f in _fades.values():
		if f["active"]:
			return false
	if view != null and view.camera != null and view.camera.is_busy():
		return false
	return true


func _run_commands() -> void:
	while _pc < _commands.size():
		var c: Array = _commands[_pc]
		_pc += 1
		match String(c[0]):
			"palette_fade":
				_start_fade("stage", c)
			"mcss_pal_fade":
				_start_fade("mons", c)
			"camera":
				if view != null and view.camera != null:
					view.camera.preset_b2w2(int(c[1]), user_slot, int(c[2]), int(c[4]))
			"se":
				_play_se(String(c[1]), int(c[3]))
			"emitter":
				_add_emitter(c)
			"wait_frames":
				_wait_frames = int(c[1])
				return
			"wait":
				_waiting_all = true
				return
	_done = true
	finished.emit()
	queue_free()


# ---------------------------------------------------------------------------

func _start_fade(key: String, c: Array) -> void:
	var bgr := int(c[5])
	var color := Color((bgr & 0x1f) / 31.0, ((bgr >> 5) & 0x1f) / 31.0, ((bgr >> 10) & 0x1f) / 31.0)
	_fades[key] = {"active": true, "evy": int(c[2]), "target": int(c[3]), "wait": 0,
		"wait_frames": int(c[4]), "color": color}


func _apply_fade(key: String, evy: int, color: Color) -> void:
	if view == null:
		return
	var amount := clampf(evy / 16.0, 0.0, 1.0)
	if key == "stage":
		view.set_stage_fade(amount, color)
	else:
		for slot in view.battler_slots():
			view.set_silhouette(slot, amount, color)


func _play_se(se: String, volume: int) -> void:
	if mute:
		return
	var path := SOUNDS_DIR.path_join(se + ".ogg")
	if not ResourceLoader.exists(path):
		return
	var p := AudioStreamPlayer.new()
	p.bus = &"SFX"
	p.stream = load(path)
	p.volume_db = volume_db + linear_to_db(clampf(volume / 127.0, 0.01, 1.0))
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)


## Puesto de B2W2 (btlv_mcss.c: 0/1 individual, 2-5 dobles) del puesto `slot` de Nova.
func _bw2_position(slot: int) -> int:
	if view != null and view.side_size_of(slot) == 2 and slot < 4:
		return 2 + slot
	return slot % 2


func _add_emitter(c: Array) -> void:
	if view == null or view.world == null:
		return
	var e := SplEmitter.create(PARTICLES_DIR.path_join(str(int(c[1]))), int(c[2]))
	if e == null:
		return
	var from := int(c[3])
	var positions: Array = c[11]
	# Las partículas de EmitterAddOrtho van en la pantalla: no crecen con el acercamiento de la
	# cámara (el Pokémon sí). Su tamaño es el del encuadre normal.
	if view.camera != null and view.camera.zoom > 0.0:
		e.px_per_unit *= float(view.camera.base_frame()[1]) / view.camera.zoom
	var k := e.px_per_unit
	var at: Array
	var anchor: Vector2
	if from == EMIT_ATTACKER:
		var bw := _bw2_position(user_slot)
		var pos: Dictionary = positions[mini(bw, positions.size() - 1)]
		at = pos["at"]
		var feet: Array = pos["feet"]
		# La unidad (0, 0) donde queda respecto a los pies del Pokémon en Nova.
		anchor = view.slot_position(user_slot) - Vector2(feet[0], -float(feet[1])) * k
		# BtlvEffvm_InitEmitter: las escalas solo valen para el lado rival.
		if bw % 2 == 1:
			e.apply_scales(int(c[7]), int(c[8]), int(c[9]), int(c[10]))
	else:
		# Un puesto fijo (el del jugador): la vista entera, centrada en el encuadre normal.
		at = positions[0]["at"]
		anchor = view.camera.base_frame()[0] if view.camera != null else view.get_backdrop_size() / 2.0
	e.origin = Vector3(at[0], at[1], 0)
	e.position = anchor
	e.z_index = 50
	view.world.add_child(e)
	_emitters.append(e)
