class_name EncounterTransition
extends CanvasLayer
## Transición de entrada al combate de Black 2 / White 2 (pokebw2 src/ov036/enceff.c y los efectos
## de src/ov148 a ov154). Va por encima de todo:
##   1. destellos blancos sobre la pantalla (`flashes`),
##   2. captura de la pantalla,
##   3. el efecto (EncounterEffect.kind) con la captura,
##   4. fundido a `end_color`: entonces emite `finished` y se queda tapando la pantalla hasta
##      `release()`, que la destapa poco a poco (ya con el combate debajo).
##
##   var t := EncounterTransition.play(self, EncounterEffects.load_default().for_zone("grass"))
##   await t.finished
##   get_tree().change_scene_to_file("res://scenes/battle/battle_scene.tscn")
##   t.release()
## O todo junto: EncounterTransition.play_into_scene(self, efecto, "res://scenes/battle/battle_scene.tscn")
##
## Abierta sola (F6 o la pestaña Escenas de Nova), enseña todos los efectos de la tabla uno tras otro.
## Los nodos (%Background, %View3D, %Canvas, %Flash, %Fade...) se cambian en el editor.

signal started
## La pantalla capturada (antes del efecto).
signal captured(image: Image)
## La pantalla ya está tapada del todo: es el momento de cambiar de escena.
signal finished

const SCENE := "res://scenes/encounter/encounter_transition.tscn"
const DS_SIZE := Vector2(256, 192)

@export var effect: EncounterEffect
## Fotogramas del destape de release() (B2W2: BtlvScu_EncountFadeIn(2), 16 pasos de 3 = 48).
@export var release_frames := 48
## Tabla para la demostración (abierta sola).
@export var demo_table: EncounterEffects
## Fondo de la demostración (una pantalla de ejemplo).
@export var demo_screen: Texture2D

enum State { IDLE, FLASH_IN, FLASH_OUT, CAPTURE, RUN, DONE }

var state := State.IDLE
var capture: ImageTexture
var _tick := 0
var _acc := 0.0
var _flashes_done := 0
var _fade_start := -1
var _fade_len := 16
var _done_tick := -1
# Modelo
var _anim: Dictionary = {}
var _skeleton: Skeleton3D
var _bone_ids := {}
var _model_frame := 0.0
# Agua
const RIPPLE_COLS := 33
const RIPPLE_ROWS := 25
var _z := PackedInt32Array()
var _vel := PackedInt32Array()
var _drops := 0
var _drop_timer := 0
var _ripple_timer := 0
var _ripple_fade_delay := 0
var _ripple_settled := false
# Cuadros
var _cols := 0
var _rows := 0
var _cells: Array = []   # {start, phase, angle (vueltas), dx, speed, done}
var _work0 := 0
var _work1 := 0
var _spread_next: Array = []
var _spread_wave: Array = []

@onready var _background: ColorRect = %Background
@onready var _view3d: SubViewportContainer = %View3D
@onready var _viewport: SubViewport = %Viewport3D
@onready var _camera: Camera3D = %Camera
@onready var _model_root: Node3D = %ModelRoot
@onready var _canvas: Control = %Canvas
@onready var _flash: ColorRect = %Flash
@onready var _fade: ColorRect = %Fade
@onready var _sfx: AudioStreamPlayer = %Sfx


static func play(host: Node, fx: EncounterEffect) -> EncounterTransition:
	var t: EncounterTransition = (load(SCENE) as PackedScene).instantiate()
	t.effect = fx
	host.get_tree().root.add_child(t)
	t.start.call_deferred()
	return t


## Transición, cambio de escena al terminar y destape con la escena nueva debajo. `scene` puede
## ser una ruta, un PackedScene o un nodo ya creado (p. ej. el combate, que se prepara durante la
## transición con begin_loading()).
static func play_into_scene(host: Node, fx: EncounterEffect, scene: Variant) -> EncounterTransition:
	var t := play(host, fx)
	var tree := host.get_tree()
	t.finished.connect(func() -> void:
		if scene is Node:
			tree.change_scene_to_node(scene)
		elif scene is PackedScene:
			tree.change_scene_to_packed(scene)
		else:
			tree.change_scene_to_file(String(scene))
		await tree.process_frame
		await tree.process_frame
		t.release(), CONNECT_ONE_SHOT)
	return t


func _ready() -> void:
	layer = 120
	_canvas.draw.connect(_draw_canvas)
	_reset_layers()
	if get_tree().current_scene == self and effect == null:
		_demo.call_deferred()


func _reset_layers() -> void:
	_background.visible = false
	_view3d.visible = false
	_canvas.visible = false
	_flash.color.a = 0.0
	_fade.color.a = 0.0


## Empieza (play() lo llama solo).
func start() -> void:
	if effect == null:
		effect = EncounterEffect.new()
	_reset_layers()
	_tick = 0
	_acc = 0.0
	_flashes_done = 0
	_fade_start = -1
	_done_tick = -1
	_flash.color = Color(effect.flash_color, 0.0)
	_fade.color = Color(effect.end_color, 0.0)
	state = State.FLASH_IN if effect.flashes > 0 else State.CAPTURE
	started.emit()


## Destapa la pantalla (con la escena nueva ya debajo) y se borra.
func release(frames: int = -1) -> void:
	var f := release_frames if frames < 0 else frames
	_background.visible = false
	_view3d.visible = false
	_canvas.visible = false
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 0.0, f / 60.0)
	tw.tween_callback(queue_free)


func _process(delta: float) -> void:
	if state == State.IDLE or state == State.DONE or _capturing:
		return
	if state == State.CAPTURE:
		_do_capture()
		return
	_acc += delta * 60.0 * (effect.speed if effect else 1.0)
	while _acc >= 1.0 and state in [State.FLASH_IN, State.FLASH_OUT, State.RUN]:
		_acc -= 1.0
		_step()


var _capturing := false


## Un fotograma de la DS.
func _step() -> void:
	_tick += 1
	var half := effect.flash_frames
	match state:
		State.FLASH_IN:
			_flash.color.a = clampf(_flash.color.a + 1.0 / half, 0.0, 1.0)
			if _flash.color.a >= 1.0:
				state = State.FLASH_OUT
		State.FLASH_OUT:
			_flash.color.a = clampf(_flash.color.a - 1.0 / half, 0.0, 1.0)
			if _flash.color.a <= 0.0:
				_flashes_done += 1
				state = State.FLASH_IN if _flashes_done < effect.flashes else State.CAPTURE
		State.RUN:
			_run_step()
			if _fade_start >= 0:
				_fade.color.a = clampf(float(_tick - _fade_start) / maxf(1.0, _fade_len), 0.0, 1.0)


func _start_fade(frames: int) -> void:
	if _fade_start < 0:
		_fade_start = _tick
		_fade_len = frames


func _fade_done() -> bool:
	return _fade_start >= 0 and _tick - _fade_start >= _fade_len


func _finish() -> void:
	_fade.color.a = 1.0
	state = State.DONE
	finished.emit()


# ---------------------------------------------------------------------------
# Captura y arranque del efecto
# ---------------------------------------------------------------------------

func _do_capture() -> void:
	if _capturing:
		return
	_capturing = true
	_flash.color.a = 0.0
	if DisplayServer.get_name() == "headless":
		await get_tree().process_frame   # sin dibujo no llega frame_post_draw
	else:
		await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img == null or img.is_empty():
		# Sin renderizador (pruebas en --headless): una captura vacía del tamaño de la pantalla.
		var vs := get_viewport().get_visible_rect().size
		img = Image.create(maxi(1, int(vs.x)), maxi(1, int(vs.y)), false, Image.FORMAT_RGBA8)
	capture = ImageTexture.create_from_image(img)
	_capturing = false
	captured.emit(img)
	if effect.sound != null:
		_sfx.stream = effect.sound
		_sfx.play()
	_background.color = effect.background_color
	_background.visible = true
	match effect.kind:
		EncounterEffect.Kind.MODEL:
			_setup_model()
		EncounterEffect.Kind.RIPPLE:
			_setup_ripple()
		EncounterEffect.Kind.CELLS, EncounterEffect.Kind.COLUMNS, EncounterEffect.Kind.SPREAD:
			_setup_grid()
		_:
			_canvas.visible = true
	state = State.RUN


func _run_step() -> void:
	match effect.kind:
		EncounterEffect.Kind.MODEL:
			_model_step()
		EncounterEffect.Kind.RIPPLE:
			_ripple_step()
		EncounterEffect.Kind.CELLS, EncounterEffect.Kind.COLUMNS, EncounterEffect.Kind.SPREAD:
			_grid_step()
		_:
			_start_fade(effect.end_fade_frames)
			if _fade_done():
				_finish()
	_canvas.queue_redraw()


func _draw_canvas() -> void:
	if capture == null:
		return
	match effect.kind:
		EncounterEffect.Kind.RIPPLE:
			_draw_ripple()
		EncounterEffect.Kind.CELLS, EncounterEffect.Kind.COLUMNS, EncounterEffect.Kind.SPREAD:
			_draw_grid()
		EncounterEffect.Kind.FADE:
			_canvas.draw_texture_rect(capture, Rect2(Vector2.ZERO, _canvas.size), false)


# ---------------------------------------------------------------------------
# MODEL: plano con huesos y la captura (encounter_effect_model.c)
# ---------------------------------------------------------------------------

const MODEL_SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D screen_tex : filter_nearest, repeat_disable;
void fragment() {
	// El plano usa la textura de 256×256 de la DS con la pantalla (256×192) arriba.
	ALBEDO = texture(screen_tex, vec2(UV.x, UV.y / 0.75)).rgb;
}
"""


func _setup_model() -> void:
	for c in _model_root.get_children():
		c.queue_free()
	_anim = {}
	_skeleton = null
	_bone_ids.clear()
	_model_frame = 0.0
	var scene: PackedScene = load(effect.model_path()) if ResourceLoader.exists(effect.model_path()) else null
	var f := FileAccess.open(effect.animation_path(), FileAccess.READ)
	if scene == null or f == null:
		push_warning("EncounterTransition: falta el modelo o la animación de '%s'" % effect.model_name)
		_start_fade(effect.end_fade_frames)
		return
	_anim = JSON.parse_string(f.get_as_text())
	var inst := scene.instantiate()
	_model_root.add_child(inst)
	var mat := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = MODEL_SHADER
	mat.shader = sh
	mat.set_shader_parameter("screen_tex", capture)
	for m in inst.find_children("*", "MeshInstance3D", true, false):
		(m as MeshInstance3D).material_override = mat
	var sks := inst.find_children("*", "Skeleton3D", true, false)
	if not sks.is_empty():
		_skeleton = sks[0]
		for bname in (_anim.get("bones", {}) as Dictionary):
			var id := _skeleton.find_bone(bname)
			if id >= 0:
				_bone_ids[bname] = id
	# La DS es 4:3 y la pantalla no: el plano se estira a lo ancho para llenarla.
	var vp := _viewport.size
	_model_root.scale = Vector3((float(vp.x) / vp.y) / (4.0 / 3.0), 1, 1)
	# Cámara de B2W2: perspectiva, mirando el plano desde arriba, que lo llena justo (384 de alto).
	_camera.fov = effect.camera_fov
	_camera.keep_aspect = Camera3D.KEEP_HEIGHT
	var dist := 192.0 / tan(deg_to_rad(effect.camera_fov) / 2.0)
	_camera.transform = Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)), Vector3(0, dist, 0))
	_camera.near = 1.0
	_camera.far = 8192.0
	_viewport.transparent_bg = false
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = effect.background_color
	_camera.environment = env
	_view3d.visible = true
	_apply_pose(0)


func _apply_pose(frame: int) -> void:
	if _skeleton == null:
		return
	var bones: Dictionary = _anim.get("bones", {})
	for bname in _bone_ids:
		var tr: Dictionary = bones[bname]
		var n: int = (tr["t"] as Array).size()
		var i := clampi(frame, 0, n - 1)
		var t: Array = tr["t"][i]
		var b: Array = tr["b"][i]
		var s: Array = tr["s"][i]
		var id: int = _bone_ids[bname]
		var basis := Basis(Vector3(b[0], b[1], b[2]), Vector3(b[3], b[4], b[5]), Vector3(b[6], b[7], b[8]))
		_skeleton.set_bone_pose_position(id, Vector3(t[0], t[1], t[2]))
		_skeleton.set_bone_pose_rotation(id, basis.orthonormalized().get_rotation_quaternion())
		_skeleton.set_bone_pose_scale(id, Vector3(s[0], s[1], s[2]))


func _model_step() -> void:
	var frames := int(_anim.get("frames", 0))
	if frames <= 0:
		if _fade_done():
			_finish()
		return
	_model_frame += 1.0
	var f := mini(int(_model_frame), frames - 1)
	_apply_pose(f)
	if f >= frames - effect.fade_before_end:
		_start_fade(effect.end_fade_frames)
	if int(_model_frame) >= frames - 1 and _fade_done():
		_finish()


# ---------------------------------------------------------------------------
# RIPPLE: agua (encounter_effect_ripple.c)
# ---------------------------------------------------------------------------

func _setup_ripple() -> void:
	var n := RIPPLE_COLS * RIPPLE_ROWS
	_z.resize(n)
	_z.fill(0)
	_vel.resize(n)
	_vel.fill(0)
	_drops = effect.drops
	_drop_timer = 0
	_ripple_timer = 0
	_ripple_fade_delay = effect.fade_delay
	_ripple_settled = false
	_canvas.visible = true


func _ripple_step() -> void:
	if _ripple_fade_delay > 0:
		_ripple_fade_delay -= 1
	else:
		_start_fade(effect.end_fade_frames)
	if not _ripple_settled:
		_ripple_settled = _ripple_update()
		if _ripple_settled:
			_ripple_timer = 6
	elif _ripple_timer > 0:
		_ripple_timer -= 1
	elif _fade_done():
		_finish()


## EncEffRipple_Update: gotas en el centro y cada vértice hacia la media de sus vecinos.
func _ripple_update() -> bool:
	var heights := _z.duplicate()
	var center := RIPPLE_ROWS / 2 * RIPPLE_COLS + RIPPLE_COLS / 2
	if _drops > 0:
		if _drop_timer == 0:
			_z[center] = int(effect.drop_height * 4096)
			_drop_timer = effect.drop_interval
			_drops -= 1
		else:
			_drop_timer -= 1
		if _drops <= 0:
			if effect.settle_frames == 0:
				return true
			_drop_timer = effect.settle_frames
	else:
		_drop_timer -= 1
		if _drop_timer <= 0:
			return true
	for i in RIPPLE_COLS * RIPPLE_ROWS:
		var x := i % RIPPLE_COLS
		var y := i / RIPPLE_COLS
		var l := heights[i - 1] if x > 0 else 0
		var r := heights[i + 1] if x < RIPPLE_COLS - 1 else 0
		var u := heights[i - RIPPLE_COLS] if y > 0 else 0
		var d := heights[i + RIPPLE_COLS] if y < RIPPLE_ROWS - 1 else 0
		_vel[i] += (l + r + u + d) / 4 - _z[i]
		_z[i] = clampi(_z[i] + _vel[i], -4096, 4096)
		if x == 0 or x == RIPPLE_COLS - 1 or y == 0 or y == RIPPLE_ROWS - 1:
			_z[i] = 0
	return false


## Proyección de la DS para el agua: cámara a 33 unidades, 40°, malla de 32×24 con z ×64.
func _ripple_point(i: int) -> Vector2:
	var x := i % RIPPLE_COLS
	var y := i / RIPPLE_COLS
	var wx := -16.0 + x
	var wy := 12.0 - y
	var wz := 64.0 * _z[i] / 4096.0
	var k := 33.0 / maxf(1.0, 33.0 - wz)
	var t := tan(deg_to_rad(20.0))
	var nx := wx * k / (33.0 * t * 4.0 / 3.0)
	var ny := wy * k / (33.0 * t)
	return Vector2((nx + 1.0) * 0.5 * _canvas.size.x, (1.0 - ny) * 0.5 * _canvas.size.y)


func _draw_ripple() -> void:
	var white := PackedColorArray([Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE])
	for y in RIPPLE_ROWS - 1:
		for x in RIPPLE_COLS - 1:
			var i := y * RIPPLE_COLS + x
			var pts := PackedVector2Array([_ripple_point(i), _ripple_point(i + 1),
				_ripple_point(i + 1 + RIPPLE_COLS), _ripple_point(i + RIPPLE_COLS)])
			var uv := PackedVector2Array([Vector2(x / 32.0, y / 24.0), Vector2((x + 1) / 32.0, y / 24.0),
				Vector2((x + 1) / 32.0, (y + 1) / 24.0), Vector2(x / 32.0, (y + 1) / 24.0)])
			_canvas.draw_primitive(pts, white, uv, capture)


# ---------------------------------------------------------------------------
# CELLS / COLUMNS / SPREAD: cuadros que giran (encounter_effect_grid.c y 152-154)
# ---------------------------------------------------------------------------

func _setup_grid() -> void:
	var ct := maxi(1, effect.cell_tiles)
	_cols = 32 / ct
	_rows = 24 / ct
	_cells.clear()
	for i in _cols * _rows:
		_cells.append({"i": i, "start": false, "phase": 0, "angle": 0.0, "dx": 0.0, "speed": 0.0, "frame": 0,
			"done": false})
	_work0 = 0
	_work1 = 0
	_spread_next = []
	_spread_wave = []
	if effect.kind == EncounterEffect.Kind.SPREAD:
		for c in [51, 149, 91]:
			if c < _cells.size():
				_spread_next.append(c)
	_canvas.visible = true


func _grid_step() -> void:
	if _fade_start >= 0:
		if _fade_done():
			_finish()
		return
	match effect.kind:
		EncounterEffect.Kind.CELLS:
			# Un cuadro nuevo cada fotograma.
			if _work0 < _cells.size():
				_cells[_work0]["start"] = true
				_work0 += 1
		EncounterEffect.Kind.COLUMNS:
			# Una columna cada dos fotogramas.
			if _work0 < _cols:
				if _work1 == 0:
					for r in _rows:
						_cells[_work0 + r * _cols]["start"] = true
					_work0 += 1
					_work1 = 1
				else:
					_work1 -= 1
		EncounterEffect.Kind.SPREAD:
			if _work0 < _cells.size():
				if _work1 == 0:
					for c in _spread_wave:
						_spread_neighbors(c)
					_spread_wave = []
					for c in _spread_next:
						if not _cells[c]["start"]:
							_cells[c]["start"] = true
							_cells[c]["speed"] = 1.0
							_work0 += 1
							_spread_wave.append(c)
					_spread_next = []
					_work1 = 1
				else:
					_work1 -= 1
	var done := 0
	for c in _cells:
		if c["done"]:
			done += 1
		elif c["start"]:
			if _cell_update(c):
				done += 1
	if done >= _cells.size():
		_start_fade(effect.end_fade_frames)


func _spread_neighbors(cell: int) -> void:
	var col := cell % _cols
	var row := cell / _cols
	for d: Vector2i in [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]:
		var c: int = col + d.x
		var r: int = row + d.y
		if c < 0 or r < 0 or c >= _cols or r >= _rows:
			continue
		var i: int = c + r * _cols
		if not _cells[i]["start"] and not _spread_next.has(i):
			_spread_next.append(i)


## Un fotograma de un cuadro. El ángulo va en vueltas (1 = 360°, el índice 65536 de la DS).
func _cell_update(c: Dictionary) -> bool:
	match effect.kind:
		EncounterEffect.Kind.CELLS:
			# Una vuelta entera y luego media (de espaldas ya no se ve).
			if c["phase"] == 0:
				c["angle"] += 1.0 / 16.0
				if c["angle"] >= 1.0:
					c["angle"] -= 1.0
					c["phase"] = 1
			elif c["phase"] == 1:
				c["angle"] += 1.0 / 16.0
				if c["angle"] >= 0.5:
					c["angle"] = 0.5
					c["phase"] = 2
			else:
				c["done"] = true
		EncounterEffect.Kind.COLUMNS:
			if c["frame"] < 64:
				c["angle"] += 1.0 / 128.0
				c["frame"] += 1
			else:
				c["done"] = true
		EncounterEffect.Kind.SPREAD:
			var base_x := _cell_center_ds(int(c["i"])).x
			if base_x + c["dx"] < 256.0:
				c["dx"] += c["speed"]
				c["speed"] += 1.0
				c["angle"] = minf(c["angle"] + 1.0 / 128.0, 0.5)
			else:
				c["done"] = true
	return c["done"]


## Centro del cuadro en coordenadas de la DS (0 en el centro de la pantalla).
func _cell_center_ds(i: int) -> Vector2:
	var w := DS_SIZE.x / _cols
	var h := DS_SIZE.y / _rows
	var col := i % _cols
	var row := i / _cols
	return Vector2((col + 0.5) * w - DS_SIZE.x / 2.0, (row + 0.5) * h - DS_SIZE.y / 2.0)


func _draw_grid() -> void:
	var sx := _canvas.size.x / DS_SIZE.x
	var sy := _canvas.size.y / DS_SIZE.y
	var tex_size := capture.get_size()
	var cw := _canvas.size.x / _cols
	var ch := _canvas.size.y / _rows
	for i in _cells.size():
		var c: Dictionary = _cells[i]
		var cosv := cos(TAU * float(c["angle"]))
		if cosv <= 0.0:
			continue   # de espaldas (GX_CULL_BACK)
		var col := i % _cols
		var row := i / _cols
		var center := Vector2((col + 0.5) * cw + float(c["dx"]) * sx, (row + 0.5) * ch)
		var w := cw * cosv
		var src := Rect2(col * tex_size.x / _cols, row * tex_size.y / _rows, tex_size.x / _cols, tex_size.y / _rows)
		_canvas.draw_texture_rect_region(capture, Rect2(center.x - w / 2.0, center.y - ch / 2.0, w, ch), src)


# ---------------------------------------------------------------------------
# Demostración (abierta sola)
# ---------------------------------------------------------------------------

func _demo() -> void:
	var table := demo_table if demo_table != null else EncounterEffects.load_default()
	var label: Label = get_node_or_null("%DemoLabel")
	var screen: TextureRect = get_node_or_null("%DemoScreen")
	while is_inside_tree():
		for zone in EncounterEffects.ZONES:
			var fx := table.for_zone(zone)
			if fx == null:
				continue
			if screen != null:
				screen.visible = true
			if label != null:
				label.text = "%s: %s" % [zone, fx.title if not fx.title.is_empty() else fx.resource_path.get_file()]
				label.visible = true
			await get_tree().create_timer(0.8).timeout
			if label != null:
				label.visible = false
			effect = fx
			start()
			await finished
			await get_tree().create_timer(0.3).timeout
			_reset_layers()
			state = State.IDLE
