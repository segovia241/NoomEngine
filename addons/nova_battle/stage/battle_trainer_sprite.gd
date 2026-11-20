class_name BattleTrainerSprite
extends Sprite2D
## Sprite de combate de un entrenador de Black 2 / White 2: el rival de frente o el jugador de
## espalda. En B2W2 es una marioneta de MCSS (src/system/mcss.c, BtlvMcss_AddTrainer de
## btlv_mcss.c); tools/extract/bw2_trainers.py la hornea en fotogramas:
##   res://graphics/battle/trainers/<front|back>/<sprite>/frames.png   los fotogramas recortados
##   res://graphics/battle/trainers/<front|back>/<sprite>/anim.json    dónde está cada uno y las
##       secuencias: [{"loop", "loop_start", "frames": [[fotograma, ticks a 60 por segundo], ...]}]
## La secuencia 0 es la de aparecer (McssPlayAnim 9, 0 del efecto BTLV_EFFECT_FIRST + 6) y, en las
## espaldas del jugador, la 1 es la de lanzar la Poké Ball (McssPlayAnim 8, 1 del efecto + 3).
## El origen del nodo son los pies (el origen de MCSS).
##   var s := BattleTrainerSprite.create("youngster")
##   add_child(s); s.play(0); await s.finished

## Cuando acaba una secuencia que no se repite.
signal finished

const DIR := "res://graphics/battle/trainers"
const SEQ_APPEAR := 0
const SEQ_THROW := 1

## Lo que dice anim.json.
var data: Dictionary = {}
var sprite_id := ""
var _seq := -1
var _frame := 0
var _tick := 0.0
var _loop := false
var _playing := false


## Carpeta de un sprite (`back`: el de espalda).
static func folder(sprite: String, back := false) -> String:
	return "%s/%s/%s" % [DIR, "back" if back else "front", sprite]


static func exists(sprite: String, back := false) -> bool:
	if sprite.is_empty():
		return false
	var dir := folder(sprite, back)
	return ResourceLoader.exists(dir + "/frames.png") and FileAccess.file_exists(dir + "/anim.json")


## El sprite listo para añadir, quieto en el primer fotograma de la secuencia 0; null si no existe.
static func create(sprite: String, back := false) -> BattleTrainerSprite:
	if not exists(sprite, back):
		return null
	var dir := folder(sprite, back)
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(dir + "/anim.json"))
	if not parsed is Dictionary or (parsed as Dictionary).get("frames", []).is_empty():
		push_warning("BattleTrainerSprite: %s/anim.json no es válido" % dir)
		return null
	var s := BattleTrainerSprite.new()
	s.name = "Trainer_" + sprite
	s.sprite_id = sprite
	s.data = parsed
	s.texture = load(dir + "/frames.png")
	s.centered = false
	s.region_enabled = true
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.set_sequence(SEQ_APPEAR)
	return s


func sequence_count() -> int:
	return (data.get("sequences", []) as Array).size()


## Pone el primer fotograma de una secuencia sin reproducirla.
func set_sequence(seq: int) -> void:
	_seq = clampi(seq, 0, maxi(0, sequence_count() - 1))
	_frame = 0
	_tick = 0.0
	_playing = false
	_show()


## Reproduce una secuencia. `loop`: null = lo que diga el archivo; true/false lo fuerza.
func play(seq: int, loop: Variant = null) -> void:
	set_sequence(seq)
	var s: Dictionary = _sequence()
	_loop = bool(s.get("loop", false)) if loop == null else bool(loop)
	_playing = true


func stop() -> void:
	_playing = false


func is_playing() -> bool:
	return _playing


## Espera a que acabe la secuencia (si no se está reproduciendo, vuelve enseguida).
func wait_finished() -> void:
	if _playing and not _loop:
		await finished


## Duración de una secuencia en segundos (una vuelta).
func sequence_seconds(seq: int) -> float:
	var total := 0
	var seqs: Array = data.get("sequences", [])
	if seq < 0 or seq >= seqs.size():
		return 0.0
	for f in (seqs[seq] as Dictionary).get("frames", []):
		total += int(f[1])
	return total / float(data.get("fps", 60))


## Rectángulo de lo que se ve, relativo al origen (los pies), sin escala.
func frame_rect() -> Rect2:
	var f := _frame_info()
	if f.is_empty():
		return Rect2()
	var r: Array = f["rect"]
	return Rect2(Vector2(f["offset"][0], f["offset"][1]), Vector2(r[2], r[3]))


func _process(delta: float) -> void:
	if not _playing:
		return
	_tick += delta * float(data.get("fps", 60))
	var frames: Array = _sequence().get("frames", [])
	while _playing and _tick >= float(frames[_frame][1]):
		_tick -= float(frames[_frame][1])
		if _frame + 1 < frames.size():
			_frame += 1
		elif _loop:
			_frame = int(_sequence().get("loop_start", 0))
		else:
			_playing = false
			_tick = 0.0
			_show()
			finished.emit()
			return
	_show()


func _sequence() -> Dictionary:
	var seqs: Array = data.get("sequences", [])
	return seqs[_seq] if _seq >= 0 and _seq < seqs.size() else {}


func _frame_info() -> Dictionary:
	var frames: Array = _sequence().get("frames", [])
	if frames.is_empty():
		return {}
	var all: Array = data.get("frames", [])
	var i := int(frames[clampi(_frame, 0, frames.size() - 1)][0])
	return all[i] if i >= 0 and i < all.size() else {}


func _show() -> void:
	var f := _frame_info()
	if f.is_empty():
		return
	var r: Array = f["rect"]
	region_rect = Rect2(r[0], r[1], r[2], r[3])
	offset = Vector2(f["offset"][0], f["offset"][1])
