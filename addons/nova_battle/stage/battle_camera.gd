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
		var target: Vector2 = view.clamp_center(shot[0], shot[1])
		var d: float = maxf(0.0, shot[2])
		_tween.tween_property(self, "center", target, d)
		_tween.parallel().tween_property(self, "zoom", float(shot[1]), d)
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
		view.apply_camera(center, zoom)
