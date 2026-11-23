class_name BattleAnimPlayer
extends Node2D
## Reproduce una animación de combate exportada de Essentials (tools/battle/build_battle_anims.py,
## res://data/battle/animations/<id>.json), como PBAnimationPlayerX: a 20 fotogramas por segundo,
## celdas de 192×192 de la hoja, foco en el usuario, el objetivo, los dos o la pantalla, sonidos,
## y fondo/frente de color o imagen. Las celdas 0 y 1 mueven y tiñen los propios sprites del
## usuario y del objetivo; al acabar vuelven a su sitio.
##
##   var p := view.play_animation("stat_up", slot)          # común: usuario = objetivo
##   await p.finished
##
## Va dentro de BattleStageView.world, así que la cámara la mueve con el escenario.

signal finished

const DIR := "res://data/battle/animations"
const GRAPHICS_DIR := "res://graphics/battle_anims"
const SE_DIR := "res://audio/sfx/anim"
const CELL := 192
## Focos de la escena de Essentials (Battle::Scene::FOCUSUSER_X...).
const FOCUS_USER := Vector2(128, 224)
const FOCUS_TARGET := Vector2(384, 96)
const MAX_SPRITES := 60
## Capas (z del mundo): fondo del escenario 0, suelos 3, Pokémon ~10.
const Z_BG := 1
const Z_BEHIND := 4
const Z_FRONT := 60
const Z_FG := 70

enum Cel { X, Y, ZOOM_X, ANGLE, MIRROR, BLEND, VISIBLE, PATTERN, OPACITY, ZOOM_Y,
	CR, CG, CB, CA, TR, TG, TB, TGRAY, PRIORITY, FOCUS }

static var _cache := {}
static var _shaders := {}

var anim: Dictionary
var view: BattleStageView
var user_slot := -1
var target_slot := -1
var volume_db := 0.0
## Sin los sonidos de la animación (cuando la escena pone los suyos, como la subida de nivel de B2W2).
var mute := false

var _frame := -1
var _time := 0.0
var _speed := 20.0
var _sprites: Array[Sprite2D] = []
var _sheet: Texture2D
var _user_center := Vector2.ZERO
var _target_center := Vector2.ZERO
var _battlers := {}     # slot -> {node, position, modulate, scale, rotation, material}
var _bg_sprite: Sprite2D
var _bg_color: Polygon2D
var _fg_sprite: Sprite2D
var _fg_color: Polygon2D
var _plane_from := {}   # "bg"/"fg" -> estado al empezar un cambio
var _audio: Array[AudioStreamPlayer] = []


## La animación <id> (sin "Common:"), o {} si no existe.
static func load_anim(id: String) -> Dictionary:
	if _cache.has(id):
		return _cache[id]
	var path := DIR.path_join(id + ".json")
	var data: Variant = null
	if FileAccess.file_exists(path):
		data = JSON.parse_string(FileAccess.get_file_as_string(path))
	_cache[id] = data if data is Dictionary else {}
	return _cache[id]


static func exists(id: String) -> bool:
	return not load_anim(id).is_empty()


static func material_for(blend: int) -> ShaderMaterial:
	var key: String = ["mix", "add", "sub"][clampi(blend, 0, 2)]
	if not _shaders.has(key):
		_shaders[key] = load("res://addons/nova_battle/stage/battle_anim_%s.gdshader" % key)
	var m := ShaderMaterial.new()
	m.shader = _shaders[key]
	return m


func setup(stage_view: BattleStageView, data: Dictionary, user: int, target: int) -> void:
	view = stage_view
	anim = data
	user_slot = user
	target_slot = target if target >= 0 else user
	_speed = float(anim.get("speed", 20))
	_user_center = view.slot_focus_point(user_slot)
	_target_center = view.slot_focus_point(target_slot)
	var g: String = anim.get("graphic", "")
	if not g.is_empty() and ResourceLoader.exists(GRAPHICS_DIR.path_join(g)):
		_sheet = load(GRAPHICS_DIR.path_join(g))
	for slot in [user_slot, target_slot]:
		var b := view.get_battler(slot)
		if b != null and not _battlers.has(slot):
			var spr := b.get_node_or_null("Sprite") as Sprite2D
			_battlers[slot] = {"node": b, "position": b.position, "modulate": b.modulate, "scale": b.scale,
				"rotation": b.rotation, "visible": b.visible, "sprite": spr,
				"material": spr.material if spr else null}
			if spr != null:
				spr.material = material_for(0)


func _ready() -> void:
	_bg_color = _plane_color(Z_BG)
	_fg_color = _plane_color(Z_FG)
	_bg_sprite = _plane_sprite(Z_BG)
	_fg_sprite = _plane_sprite(Z_FG)
	_frame = 0
	_time = 0.0
	_show_frame(0)


func _plane_color(z: int) -> Polygon2D:
	var p := Polygon2D.new()
	p.polygon = PackedVector2Array([Vector2(-600, -400), Vector2(1200, -400), Vector2(1200, 800), Vector2(-600, 800)])
	p.color = Color(0, 0, 0, 0)
	p.z_index = z
	p.z_as_relative = false
	add_child(p)
	return p


func _plane_sprite(z: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	s.region_enabled = true
	s.region_rect = Rect2(0, 0, 1800, 1200)
	s.position = Vector2(-600, -400)
	s.z_index = z
	s.z_as_relative = false
	s.visible = false
	s.material = material_for(0)
	add_child(s)
	return s


func _process(delta: float) -> void:
	if _frame < 0:
		return
	_time += delta
	var f := int(_time * _speed)
	var frames: Array = anim.get("frames", [])
	if f >= frames.size():
		_finish()
		return
	_update_planes(f)
	if f != _frame:
		for i in range(_frame + 1, f + 1):
			_play_timings(i)
		_frame = f
		_show_frame(f)


func _show_frame(f: int) -> void:
	var frames: Array = anim.get("frames", [])
	if f >= frames.size():
		return
	var frame: Array = frames[f]
	for s in _sprites:
		s.visible = false
	if f == 0:
		_play_timings(0)
	for i in frame.size():
		var cel: Variant = frame[i]
		if cel == null:
			continue
		if i < 2:
			_apply_battler(user_slot if i == 0 else target_slot, cel)
		else:
			_apply_particle(i - 2, cel)


## Posición de una celda en el mundo según su foco (PBAnimationPlayerX#update).
func _cel_position(cel: Array) -> Vector2:
	var p := Vector2(cel[Cel.X], cel[Cel.Y])
	match int(cel[Cel.FOCUS]):
		1: return p + _target_center - FOCUS_TARGET
		2: return p + _user_center - FOCUS_USER
		3: return _transform_point(p)
	return p


## Foco 3: la línea usuario->objetivo de Essentials se lleva a la de esta escena.
func _transform_point(p: Vector2) -> Vector2:
	var src_d := FOCUS_TARGET - FOCUS_USER
	var t := Vector2((p.x - FOCUS_USER.x) / src_d.x if src_d.x != 0.0 else 0.0,
		(p.y - FOCUS_USER.y) / src_d.y if src_d.y != 0.0 else 0.0)
	var dst_d := _target_center - _user_center
	return _user_center + Vector2(t.x * dst_d.x, t.y * dst_d.y)


func _reversed() -> bool:
	return (_target_center.x < _user_center.x)   # FOCUS_USER.x < FOCUS_TARGET.x en Essentials


func _apply_effects(item: CanvasItem, mat: ShaderMaterial, cel: Array, hue: float) -> void:
	item.modulate.a = float(cel[Cel.OPACITY]) / 255.0
	item.visible = int(cel[Cel.VISIBLE]) == 1
	if mat != null:
		mat.set_shader_parameter("hue", hue)
		mat.set_shader_parameter("tone", Vector4(cel[Cel.TR] / 255.0, cel[Cel.TG] / 255.0, cel[Cel.TB] / 255.0, cel[Cel.TGRAY] / 255.0))
		mat.set_shader_parameter("flash_color", Vector4(cel[Cel.CR] / 255.0, cel[Cel.CG] / 255.0, cel[Cel.CB] / 255.0, cel[Cel.CA] / 255.0))


func _apply_battler(slot: int, cel: Array) -> void:
	if not _battlers.has(slot):
		return
	var d: Dictionary = _battlers[slot]
	var b: Node2D = d["node"]
	if not view.is_current_battler(b):
		return
	# La celda dice dónde va el centro del sprite; el nodo del Pokémon va por su base.
	b.position = d["position"] + (_cel_position(cel) - view.slot_focus_point(slot))
	# El zoom de la celda sobre la escala que ya tenía (dobles del jugador ×1,5, Dinamax...).
	b.scale = (d["scale"] as Vector2) * Vector2(cel[Cel.ZOOM_X], cel[Cel.ZOOM_Y]) / 100.0
	b.rotation = -deg_to_rad(float(cel[Cel.ANGLE]))
	var spr: Sprite2D = d["sprite"]
	var mat: ShaderMaterial = spr.material as ShaderMaterial if spr != null else null
	_apply_effects(b, mat, cel, 0.0)


func _apply_particle(i: int, cel: Array) -> void:
	if i >= MAX_SPRITES or _sheet == null:
		return
	while _sprites.size() <= i:
		var s := Sprite2D.new()
		s.texture = _sheet
		s.region_enabled = true
		s.centered = true
		s.z_as_relative = false
		add_child(s)
		_sprites.append(s)
	var s := _sprites[i]
	var pattern := int(cel[Cel.PATTERN])
	if pattern < 0:
		# Copia del sprite del usuario/objetivo (raro en las comunes): no se dibuja aparte.
		s.visible = false
		return
	var cols := maxi(1, int(_sheet.get_width() / CELL))
	s.region_rect = Rect2((pattern % cols) * CELL, (pattern / cols) * CELL, CELL, CELL)
	s.position = _cel_position(cel)
	s.scale = Vector2(cel[Cel.ZOOM_X], cel[Cel.ZOOM_Y]) / 100.0
	s.rotation = -deg_to_rad(float(cel[Cel.ANGLE]))
	var mirror := int(cel[Cel.MIRROR]) > 0
	if int(cel[Cel.FOCUS]) == 3 and _reversed():
		mirror = not mirror
	s.flip_h = mirror
	var blend := int(cel[Cel.BLEND])
	if s.get_meta("blend", -1) != blend:
		s.material = material_for(blend)
		s.set_meta("blend", blend)
	_apply_effects(s, s.material as ShaderMaterial, cel, float(anim.get("hue", 0)))
	match int(cel[Cel.PRIORITY]):
		0: s.z_index = Z_BEHIND
		2: s.z_index = _focus_z(cel) - 1
		3: s.z_index = _focus_z(cel) + 1
		_: s.z_index = Z_FRONT


func _focus_z(cel: Array) -> int:
	var slot := target_slot if int(cel[Cel.FOCUS]) == 1 else user_slot
	var b := view.get_battler(slot)
	return b.z_index if b != null else 20


# ---------------------------------------------------------------------------
# Tiempos: sonidos y fondo/frente (playTiming)
# ---------------------------------------------------------------------------

func _play_timings(f: int) -> void:
	for t in anim.get("timings", []):
		if int(t.get("frame", 0)) != f:
			continue
		match int(t.get("type", 0)):
			0: _play_se(t)
			1: _set_plane(t, _bg_sprite, _bg_color, "bg")
			3: _set_plane(t, _fg_sprite, _fg_color, "fg")
			2: _plane_from["bg"] = _plane_state(_bg_sprite, _bg_color)
			4: _plane_from["fg"] = _plane_state(_fg_sprite, _fg_color)


func _play_se(t: Dictionary) -> void:
	if mute:
		return
	var name: String = t.get("name", "")
	var stream: AudioStream = null
	if name.is_empty():
		var species: String = view.get_battler(user_slot).get_meta("species", "") if view.get_battler(user_slot) else ""
		stream = BattleStageView.species_cry(species)
	elif ResourceLoader.exists(SE_DIR.path_join(name)):
		stream = load(SE_DIR.path_join(name))
	if stream == null:
		return
	var p := AudioStreamPlayer.new()
	p.bus = &"SFX"
	p.stream = stream
	p.volume_db = volume_db + linear_to_db(clampf(float(t.get("volume", 80)) / 100.0, 0.01, 1.0))
	p.pitch_scale = maxf(0.1, float(t.get("pitch", 100)) / 100.0)
	add_child(p)
	_audio.append(p)
	p.play()


func _plane_state(spr: Sprite2D, col: Polygon2D) -> Dictionary:
	var mat := spr.material as ShaderMaterial
	return {"pos": spr.position, "opacity": (spr.modulate.a if spr.visible else col.color.a) * 255.0,
		"color": mat.get_shader_parameter("flash_color") if spr.visible else Vector4(col.color.r, col.color.g, col.color.b, col.color.a),
		"image": spr.visible}


func _set_plane(t: Dictionary, spr: Sprite2D, col: Polygon2D, _key: String) -> void:
	var name: String = t.get("name", "")
	var c: Array = t.get("color", [0, 0, 0, 0])
	var rgba := Vector4(_n(c, 0) / 255.0, _n(c, 1) / 255.0, _n(c, 2) / 255.0, _n(c, 3) / 255.0)
	var opacity := float(t.get("opacity", 0)) / 255.0
	if not name.is_empty() and ResourceLoader.exists(GRAPHICS_DIR.path_join(name)):
		spr.texture = load(GRAPHICS_DIR.path_join(name))
		spr.visible = true
		spr.position = Vector2(-600, -400) + Vector2(float(t.get("bg_x", 0)), float(t.get("bg_y", 0)))
		spr.modulate.a = opacity
		(spr.material as ShaderMaterial).set_shader_parameter("flash_color", rgba)
		col.color.a = 0.0
	else:
		spr.visible = false
		col.color = Color(rgba.x, rgba.y, rgba.z, opacity * (rgba.w if rgba.w > 0.0 else 1.0))


static func _n(a: Array, i: int) -> float:
	return float(a[i]) if i < a.size() and a[i] != null else 0.0


## Cambios graduales de fondo/frente (tipos 2 y 4) mientras duran.
func _update_planes(f: int) -> void:
	for t in anim.get("timings", []):
		var type := int(t.get("type", 0))
		if type != 2 and type != 4:
			continue
		var start := int(t.get("frame", 0))
		var dur := maxi(1, int(t.get("duration", 5)))
		if f < start or f > start + dur:
			continue
		var key := "bg" if type == 2 else "fg"
		if not _plane_from.has(key):
			continue
		var from: Dictionary = _plane_from[key]
		var k := clampf(float(f - start) / dur, 0.0, 1.0)
		var spr := _bg_sprite if type == 2 else _fg_sprite
		var col := _bg_color if type == 2 else _fg_color
		if t.has("opacity"):
			var o: float = lerpf(from["opacity"], float(t["opacity"]), k) / 255.0
			if spr.visible:
				spr.modulate.a = o
			else:
				col.color.a = o
		if t.has("color"):
			var c: Array = t["color"]
			var fc: Vector4 = from["color"]
			var to := Vector4(_n(c, 0) / 255.0 if c[0] != null else fc.x, _n(c, 1) / 255.0 if c[1] != null else fc.y,
				_n(c, 2) / 255.0 if c[2] != null else fc.z, _n(c, 3) / 255.0 if c[3] != null else fc.w)
			var now := fc.lerp(to, k)
			if spr.visible:
				(spr.material as ShaderMaterial).set_shader_parameter("flash_color", now)
			else:
				col.color = Color(now.x, now.y, now.z, col.color.a)
		if spr.visible and (t.has("bg_x") or t.has("bg_y")):
			var target_pos := Vector2(-600, -400) + Vector2(float(t.get("bg_x", 0)), float(t.get("bg_y", 0)))
			spr.position = (from["pos"] as Vector2).lerp(target_pos, k)


# ---------------------------------------------------------------------------

func _finish() -> void:
	_frame = -1
	for slot in _battlers:
		var d: Dictionary = _battlers[slot]
		var b: Node2D = d["node"]
		# Uno que se ha debilitado o retirado mientras tanto no se vuelve a enseñar.
		if not view.is_current_battler(b):
			continue
		b.position = d["position"]
		b.modulate = d["modulate"]
		b.scale = d["scale"]
		b.rotation = d["rotation"]
		b.visible = d["visible"]
		if d["sprite"] != null and is_instance_valid(d["sprite"]):
			(d["sprite"] as Sprite2D).material = d["material"]
	finished.emit()
	# Deja sonar lo que quede y se borra.
	for s in _sprites:
		s.visible = false
	_bg_sprite.visible = false
	_fg_sprite.visible = false
	_bg_color.visible = false
	_fg_color.visible = false
	var longest := 0.0
	for p in _audio:
		if p.playing and p.stream != null:
			longest = maxf(longest, p.stream.get_length() - p.get_playback_position())
	if longest > 0.0 and is_inside_tree():
		await get_tree().create_timer(minf(longest, 3.0)).timeout
	queue_free()
