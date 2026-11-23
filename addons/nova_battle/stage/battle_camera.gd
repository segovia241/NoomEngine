class_name BattleCamera
extends Node
## Cámara dinámica de combate al estilo de Pokémon Black 2 / White 2. No es una cámara libre
## que sigue a alguien: es un sistema de encuadres con transiciones, que se lanzan desde los
## eventos del combate:
##   - intro():   presentación; empieza cerca del rival y se abre al encuadre normal.
##   - reset():   vuelve al encuadre normal (el de elegir acción).
##   - attack():  se acerca al que ataca, mantiene, pasa al que recibe, mantiene y vuelve.
##   - wide():    se aleja para ver todo el campo (ataques a varios, dobles y triples).
##   - focus():   se acerca a un Pokémon (al salir al campo, al debilitarse...).
##   - move_shots(): los encuadres de un movimiento como en B2W2 (data/battle/move_camera.json,
##                sacado de los guiones de pokebw2 con tools/battle/build_b2w2_camera.py): al
##                objetivo, al atacante o al campo, con el «frenado» de BtlvCamera_Update (a los
##                `brake` pasos el paso se reduce a la mitad) y sin volver; luego reset_b2w2().
##   - shake():   temblor (BtlvCamera_Shake), p. ej. Terremoto.
## Mueve solo el escenario (BattleStageView.world), nunca los menús.
##
## Desactivada (enabled = false), todos los encuadres se quedan en el normal sin moverse.

signal shot_finished

var view: BattleStageView
var settings: BattleCameraSettings
var enabled := true

## Encuadre actual: punto del escenario en el centro de la pantalla y escala.
var center := Vector2.ZERO:
	set(v):
		center = v
		_apply()
var zoom := 1.0:
	set(v):
		zoom = v
		_apply()

var _tween: Tween
var _idle_time := 0.0
## Desplazamiento del temblor en píxeles de pantalla.
var shake_offset := Vector2.ZERO:
	set(v):
		shake_offset = v
		_apply()
var _shake_tween: Tween

const MOVE_CAMERA_PATH := "res://data/battle/move_camera.json"
static var _move_camera: Dictionary = {}
static var _move_camera_loaded := false


func _init(stage_view: BattleStageView = null) -> void:
	view = stage_view
	name = "BattleCamera"


func _process(delta: float) -> void:
	if settings == null or settings.idle_sway <= 0.0 or not enabled or is_busy():
		return
	_idle_time += delta
	var base := base_frame()
	var t := _idle_time * TAU / maxf(0.1, settings.idle_period)
	center = base[0] + Vector2(sin(t), sin(t * 0.5) * 0.5) * settings.idle_sway / zoom


## ¿Hay una transición en marcha?
func is_busy() -> bool:
	return _tween != null and _tween.is_valid() and _tween.is_running()


## Encuadre normal: [centro, zoom].
func base_frame() -> Array:
	var s := settings if settings != null else BattleCameraSettings.new()
	var z := maxf(0.1, s.base_zoom)
	if not s.auto_frame:
		return [s.base_center, z]
	var bg := view.get_backdrop_size()
	# El borde de abajo del fondo, justo encima de la caja de mensajes.
	var cy := bg.y - (view.visible_height - view.view_size.y * 0.5) / z
	return [Vector2(bg.x * 0.5, cy), z]


## Coloca la cámara en el encuadre normal sin transición.
func snap_to_base() -> void:
	_kill()
	var b := base_frame()
	_set_frame(b[0], b[1])


func reset(duration: float = -1.0) -> void:
	if duration < 0.0:
		duration = settings.return_duration
	var b := base_frame()
	_go([[b[0], b[1], duration]])


## Pose inicial de la presentación (sobre el rival, acercada), quieta: para el primer fotograma
## del combate, así intro() arranca desde donde ya está la cámara, sin saltos.
func intro_pose() -> void:
	if not enabled:
		snap_to_base()
		return
	_kill()
	_set_frame(view.side_center(1), base_frame()[1] * settings.intro_zoom)


## Presentación: empieza sobre el lado rival y se abre al encuadre normal.
func intro() -> void:
	if not enabled:
		snap_to_base()
		return
	var b := base_frame()
	_kill()
	var foe := view.side_center(1)
	_set_frame(foe, b[1] * settings.intro_zoom)
	_go([[b[0], b[1], settings.intro_duration]])


## Se acerca al Pokémon de `slot` (índice de Essentials: pares = jugador, impares = rival).
func focus(slot: int, zoom_mult: float = -1.0, duration: float = -1.0) -> void:
	if zoom_mult < 0.0:
		zoom_mult = settings.target_zoom
	if duration < 0.0:
		duration = settings.move_duration
	var b := base_frame()
	_go([[view.slot_focus_point(slot), b[1] * zoom_mult, duration]])


## Encuadre libre en vertical (p. ej. la megaevolución): centra `c` con `z`; en horizontal se queda
## dentro del fondo, en vertical puede bajar hasta las copias del fondo de debajo
## (BattleStageView._bg_below), así se ven enteros los Pokémon del jugador.
func frame_free(c: Vector2, z: float, duration: float = -1.0) -> void:
	if duration < 0.0:
		duration = settings.move_duration
	var t := view.clamp_center(c, z)
	var half := view.view_size.y * 0.5 / z
	t.y = clampf(c.y, half, view.get_backdrop_size().y * 2.0 - half)
	_go([[t, z, duration, "libre"]])


## Aleja la cámara para ver todo el campo.
func wide(duration: float = -1.0) -> void:
	if duration < 0.0:
		duration = settings.move_duration
	var b := base_frame()
	_go([[_wide_center(), b[1] * settings.wide_zoom, duration]])


## Secuencia de un ataque: al que lo usa, al que lo recibe (o plano general si son varios o
## no hay objetivo) y vuelta al encuadre normal.
func attack(user_slot: int, target_slot: int = -1, spread: bool = false) -> void:
	var s := settings
	var b := base_frame()
	var shots: Array = [[view.slot_focus_point(user_slot), b[1] * s.user_zoom, s.move_duration],
		["hold", s.hold_duration]]
	if spread or target_slot < 0 or target_slot == user_slot:
		shots.append([_wide_center(), b[1] * s.wide_zoom, s.move_duration])
	else:
		shots.append([view.slot_focus_point(target_slot), b[1] * s.target_zoom, s.move_duration])
	shots.append(["hold", s.hold_duration])
	shots.append([b[0], b[1], s.return_duration])
	_go(shots)


## Primera mitad de un ataque: al que lo usa y al que lo recibe (o plano general), sin volver.
## Quien la usa espera a la cámara (wait()), hace el golpe y luego llama a reset().
func attack_in(user_slot: int, target_slot: int = -1, spread: bool = false) -> void:
	var s := settings
	var b := base_frame()
	var shots: Array = [[view.slot_focus_point(user_slot), b[1] * s.user_zoom, s.move_duration],
		["hold", s.hold_duration]]
	if spread or target_slot < 0 or target_slot == user_slot:
		shots.append([_wide_center(), b[1] * s.wide_zoom, s.move_duration])
	else:
		shots.append([view.slot_focus_point(target_slot), b[1] * s.target_zoom, s.move_duration])
	_go(shots)


## Espera a que acabe la transición en marcha (vuelve en seguida si no hay ninguna).
func wait() -> void:
	while is_busy() and is_inside_tree():
		await get_tree().process_frame


## Datos de cámara de B2W2 de un movimiento (id de Showdown) o {}.
static func move_camera(move_id: String) -> Dictionary:
	if not _move_camera_loaded:
		_move_camera_loaded = true
		if FileAccess.file_exists(MOVE_CAMERA_PATH):
			var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(MOVE_CAMERA_PATH))
			if d is Dictionary:
				_move_camera = d
	return _move_camera.get(move_id, {})


## Encuadre de B2W2 sobre un puesto: el rival se ve más cerca, el lado del jugador algo más lejos.
func slot_frame(slot: int) -> Array:
	var b := base_frame()
	var z: float = b[1] * (settings.player_zoom if slot % 2 == 0 else settings.foe_zoom)
	return [view.slot_focus_point(slot), z]


## Encuadres de un movimiento como en B2W2, sin volver al normal (quien llama hace el golpe y
## luego reset_b2w2()). `shots`: [[focus, frames, brake], ...] de move_camera(); vacío = según
## el objetivo. En individuales el plano general no mueve la cámara (como en B2W2).
func move_shots(user_slot: int, target_slot: int, shots: Array = [], doubles := false) -> void:
	if shots.is_empty():
		shots = [["defender" if target_slot >= 0 and target_slot != user_slot else "attacker", 16, 8]]
	var out: Array = []
	for i in shots.size():
		var sh: Array = shots[i]
		var frame: Array
		match String(sh[0]):
			"attacker": frame = slot_frame(user_slot)
			"defender": frame = slot_frame(target_slot if target_slot >= 0 else (user_slot ^ 1))
			"wide":
				if not doubles:
					continue
				frame = [_wide_center(), base_frame()[1] * settings.wide_zoom]
			_: continue
		if not out.is_empty():
			out.append(["hold", settings.shot_hold])
		out.append([frame[0], frame[1], 0.0, {"frames": int(sh[1]), "brake": int(sh[2])}])
	if out.is_empty():
		shot_finished.emit()
		return
	out.append(["hold", settings.shot_hold])
	_go(out)


## Vuelta al encuadre normal con el frenado de B2W2 (CameraMovePreset 1, 8, 16, 0, 8).
func reset_b2w2() -> void:
	var b := base_frame()
	_go([[b[0], b[1], 0.0, {"frames": settings.return_frames, "brake": settings.return_brake}]])


## CameraMovePreset de los efectos de B2W2 (btlv_effvm.c): 15 al Pokémon de `slot`, 16 al de
## enfrente, 17 (y el resto) al encuadre normal; en `frames` fotogramas con `brake`.
func preset_b2w2(preset: int, slot: int, frames: int, brake: int = 0) -> void:
	var f: Array
	match preset:
		15: f = slot_frame(slot)
		16: f = slot_frame(slot ^ 1)
		_: f = base_frame()
	_go([[f[0], f[1], 0.0, {"frames": frames, "brake": brake}]])


## Temblor (BtlvCamera_Shake): `horizontal` o vertical, amplitud en unidades 3D de B2W2, cada paso
## dura `step_frames` (+ `wait`) fotogramas, y cada vuelta son 4 pasos (0 -> +A -> 0 -> -A -> 0).
func shake(horizontal: bool, amplitude: float, step_frames: int = 2, wait: int = 0, count: int = 4) -> void:
	if _shake_tween != null and _shake_tween.is_valid():
		_shake_tween.kill()
	if not enabled or not is_inside_tree():
		return
	var a := amplitude * settings.shake_px_per_unit
	var dir := Vector2(a, 0) if horizontal else Vector2(0, a)
	var step := float(step_frames + wait) / 60.0
	_shake_tween = create_tween()
	for i in count:
		for off in [dir, Vector2.ZERO, -dir, Vector2.ZERO]:
			_shake_tween.tween_property(self, "shake_offset", off, step)
	_shake_tween.tween_callback(func() -> void: shake_offset = Vector2.ZERO)


## Fotogramas totales y avance con frenado: `brake` pasos de 1/frames y el resto a la mitad.
static func brake_total(frames: int, brake: int) -> float:
	if brake <= 0 or brake >= frames:
		return float(frames)
	return float(brake + 2 * (frames - brake))


static func brake_progress(t: float, frames: int, brake: int) -> float:
	if brake <= 0 or brake >= frames:
		return clampf(t / frames, 0.0, 1.0)
	if t <= brake:
		return t / frames
	return clampf(float(brake) / frames + (t - brake) / (2.0 * frames), 0.0, 1.0)


## Duración total de attack() (para quien quiera esperar a la cámara).
func attack_duration() -> float:
	var s := settings
	return s.move_duration * 2.0 + s.hold_duration * 2.0 + s.return_duration


# ---------------------------------------------------------------------------

## Plano general: centrado entre los dos lados y apoyado en el borde de abajo del fondo (el
## ajuste de clamp_center lo sube lo justo), para que el lado del jugador no quede bajo la caja.
func _wide_center() -> Vector2:
	var mid := (view.side_center(0) + view.side_center(1)) * 0.5
	return Vector2(mid.x, view.get_backdrop_size().y * 2.0)


func _go(shots: Array) -> void:
	_kill()
	if not enabled or not is_inside_tree():
		snap_to_base()
		shot_finished.emit()
		return
	_tween = create_tween()
	_tween.set_trans(settings.transition).set_ease(settings.easing)
	for shot in shots:
		if shot[0] is String:
			_tween.tween_interval(shot[1])
			continue
		var target: Vector2 = shot[0] if shot.size() > 3 and shot[3] is String and shot[3] == "libre" else view.clamp_center(shot[0], shot[1])
		var z: float = float(shot[1])
		if shot.size() > 3 and shot[3] is Dictionary:
			# Transición de B2W2: lineal, con el paso a la mitad tras `brake` fotogramas (60 fps).
			var n: int = shot[3]["frames"]
			var br: int = shot[3]["brake"]
			var total := brake_total(n, br)
			var st := {}
			_tween.tween_callback(func() -> void:
				st["c"] = center
				st["z"] = zoom)
			_tween.tween_method(func(t: float) -> void:
				var k := brake_progress(t, n, br)
				zoom = lerpf(st["z"], z, k)
				center = (st["c"] as Vector2).lerp(target, k), 0.0, total, total / 60.0).set_trans(Tween.TRANS_LINEAR)
			continue
		var d: float = maxf(0.0, shot[2])
		_tween.tween_property(self, "center", target, d)
		_tween.parallel().tween_property(self, "zoom", z, d)
	_tween.finished.connect(func() -> void: shot_finished.emit())


func _kill() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null
	_idle_time = 0.0


func _set_frame(c: Vector2, z: float) -> void:
	zoom = z
	center = view.clamp_center(c, z)


func _apply() -> void:
	if view != null:
		view.apply_camera(center - shake_offset / maxf(zoom, 0.01), zoom)
