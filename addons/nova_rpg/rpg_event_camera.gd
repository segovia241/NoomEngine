class_name RpgEventCamera
extends RefCounted
## La cámara de evento del mapa: la EvCamera de Black 2 / White 2 (pokebw2 src/ov036/scrcmd_camera.c y
## field_camera_anime.c) para las cinemáticas de los scripts.
##
## Normalmente la Camera2D del mapa cuelga del jugador y le sigue. En un evento:
##   unbind()            se suelta del jugador y se queda donde está (EvCameraInit + EvCameraUnbind)
##   move_to(p, f, e)    va a un punto del mundo en f fotogramas (EvCameraMoveTo). B2W2 interpola en
##                       línea recta y a velocidad constante (FieldCameraCalc_LerpScalar); aquí se
##                       puede pedir suavizado (EASE_*)
##   return_to_player()  vuelve al jugador y, al llegar, se engancha otra vez (EvCameraMoveToDefault /
##                       EvCameraReturn + EvCameraRebind + EvCameraEnd)
##   bind()              se engancha ya al jugador, de golpe (EvCameraRebind)
##   shake(ax, ay, f)    tiembla (EvCameraShake)
##   is_moving()         para esperarla (EvCameraWait)
##   queue_step(d, f)    un paso de casilla (applymovement(OBJ_EVENT_ID_CAMERA, ...) de pokeemerald)
## Corre a 60 fotogramas por segundo, con el mapa (RpgMap.step llama a update). Al acabar el script,
## la cámara vuelve sola al jugador (FieldScriptSubEventFinish_EvCamera).

const EASE_LINEAR := 0
const EASE_SMOOTH := 1
const EASE_IN := 2
const EASE_OUT := 3

var map: RpgMap
## Suelta del jugador (en un evento).
var unbound := false
var _bind_position := Vector2(8, 8)
var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _frames := 0
var _frame := 0
var _ease := EASE_LINEAR
var _moving := false
var _returning := false
## Pasos de casilla pendientes: [desplazamiento, fotogramas].
var _steps: Array = []
var _shake_frames := 0
var _shake_total := 0
var _shake_amp := Vector2.ZERO
var _shake_base := Vector2.ZERO


func _init(m: RpgMap) -> void:
	map = m


func camera() -> Camera2D:
	return map.camera if map != null and is_instance_valid(map.camera) else null


## Punto del mundo al que mira la cámara ahora (su objetivo, sin los límites del mapa).
func point() -> Vector2:
	var cam := camera()
	return cam.global_position if cam != null else Vector2.ZERO


## Donde mira la cámara enganchada al jugador.
func player_point() -> Vector2:
	var cam := camera()
	if cam == null:
		return Vector2.ZERO
	if not unbound:
		return cam.global_position
	var parent := cam.get_parent() as Node2D
	return (parent.global_position if parent != null else Vector2.ZERO) + _bind_position


## Centro de la casilla de un objeto (o del jugador), como lo enfoca la cámara.
static func object_point(o: ObjectEvent) -> Vector2:
	return o.global_position + Vector2(RpgMap.TILE / 2.0, RpgMap.TILE / 2.0)


## EvCameraInit + EvCameraUnbind: deja de seguir al jugador, sin moverse.
func unbind() -> void:
	var cam := camera()
	if cam == null or unbound:
		return
	var at := cam.global_position
	_bind_position = cam.position
	cam.top_level = true
	cam.global_position = at
	unbound = true


## EvCameraRebind (+ EvCameraEnd): vuelve a colgar del jugador, de golpe.
func bind() -> void:
	_moving = false
	_returning = false
	_steps.clear()
	var cam := camera()
	if cam == null or not unbound:
		unbound = false
		return
	cam.top_level = false
	cam.position = _bind_position
	unbound = false


## EvCameraMoveTo: va a `target` (píxeles del mundo) en `frames` fotogramas (0 = de golpe).
func move_to(target: Vector2, frames: int, ease_kind := EASE_LINEAR) -> void:
	unbind()
	_steps.clear()
	_returning = false
	_start(target, frames, ease_kind)


## EvCameraMoveToDefault / EvCameraReturn: vuelve al jugador y se engancha al llegar.
func return_to_player(frames: int, ease_kind := EASE_LINEAR) -> void:
	if not unbound:
		return
	_steps.clear()
	_returning = true
	_start(player_point(), frames, ease_kind)
	if not _moving:
		bind()


## Un paso de `delta` píxeles en `frames` fotogramas, después de los que ya tenga (la cámara de
## pokeemerald es un objeto que anda: applymovement(OBJ_EVENT_ID_CAMERA, moves(walk_up * 3))).
func queue_step(delta: Vector2, frames: int) -> void:
	unbind()
	_steps.append([delta, frames])
	if not _moving:
		_next_step()


## EvCameraShake: tiembla `frames` fotogramas, ±amplitud píxeles, cada vez menos.
func shake(amplitude: Vector2, frames: int) -> void:
	var cam := camera()
	if cam == null or frames <= 0:
		return
	if _shake_frames <= 0:
		_shake_base = cam.offset
	_shake_amp = amplitude
	_shake_frames = frames
	_shake_total = frames


func is_moving() -> bool:
	return _moving or not _steps.is_empty()


func is_shaking() -> bool:
	return _shake_frames > 0


## Un fotograma del mapa.
func update() -> void:
	var cam := camera()
	if cam == null:
		return
	if _shake_frames > 0:
		_shake_frames -= 1
		var k := float(_shake_frames) / float(maxi(1, _shake_total))
		var s := 1.0 if (_shake_frames / 2) % 2 == 0 else -1.0
		cam.offset = _shake_base + Vector2(_shake_amp.x * s, _shake_amp.y * -s) * k
		if _shake_frames == 0:
			cam.offset = _shake_base
	if not _moving:
		return
	_frame += 1
	if _returning:
		_to = player_point()   # el jugador puede moverse mientras vuelve
	var t := clampf(float(_frame) / float(maxi(1, _frames)), 0.0, 1.0)
	cam.global_position = _from.lerp(_to, _eased(t, _ease))
	if _frame >= _frames:
		cam.global_position = _to
		_moving = false
		if _returning:
			bind()
		elif not _steps.is_empty():
			_next_step()


func _start(target: Vector2, frames: int, ease_kind: int) -> void:
	var cam := camera()
	if cam == null:
		return
	_from = cam.global_position
	_to = target
	_frames = frames
	_frame = 0
	_ease = ease_kind
	_moving = frames > 0
	if not _moving:
		cam.global_position = target


func _next_step() -> void:
	var s: Array = _steps.pop_front()
	var cam := camera()
	if cam == null:
		return
	_start(cam.global_position + (s[0] as Vector2), int(s[1]), EASE_LINEAR)


static func _eased(t: float, kind: int) -> float:
	match kind:
		EASE_SMOOTH:
			return 0.5 - 0.5 * cos(PI * t)
		EASE_IN:
			return t * t
		EASE_OUT:
			return 1.0 - (1.0 - t) * (1.0 - t)
	return t
