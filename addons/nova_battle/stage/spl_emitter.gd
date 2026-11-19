class_name SplEmitter
extends Node2D
## Emisor de partículas SPL de la DS, el de los efectos de combate de Pokémon Black 2 / White 2:
## traducción de pokebw2 lib/spl/src (spl_emitter.c, spl_emit.c, spl_anim.c, spl_draw.c y el
## generador de spl_internal.h) con los recursos tal cual (graphics/battle/particles/<N>/
## particles.json + texturas, copiados por tools/battle/build_bw2_effects.py).
##
## Va a 60 pasos por segundo, como la DS. Las posiciones van en unidades de la proyección
## ortográfica de B2W2 (EmitterAddOrtho: x de -4 a 4, y de -3 a 3 en la pantalla de 256×192), y
## se dibujan a `px_per_unit` píxeles por unidad (64 = la pantalla de la DS ×2) con la y hacia
## abajo. El nodo se pone donde va la unidad (0, 0).
##
## Lo que no usan los efectos portados (comportamientos como gravedad o imán, polígonos
## direccionales, el recorte de la cámara) no está.
##
##   var e := SplEmitter.create("res://graphics/battle/particles/155", 0)
##   e.origin = Vector3(-2.2, -3.7, 0)        # dónde está el emisor (unidades)
##   add_child(e)
##   await e.finished

signal finished

const STEP := 1.0 / 60.0
const AIR_BASE := 384

## Píxeles por unidad de la DS (32 píxeles de la pantalla por unidad, ×2).
@export var px_per_unit := 64.0

## Posición del emisor (unidades; se le suma emitterBasePos del recurso).
var origin := Vector3.ZERO

static var _random := 0
static var _cache := {}

var _h: Dictionary            # el emisor del particles.json
var _textures := {}           # nombre -> Texture2D
var _pos := Vector3.ZERO
var _axis := Vector3.ZERO
var _cross1 := Vector3.ZERO
var _cross2 := Vector3.ZERO
var _radius := 0.0
var _length := 0.0
var _vel_pos_amp := 0.0
var _vel_axis_amp := 0.0
var _base_scale := 0.0
var _life := 0
var _emission := 0.0          # partículas por emisión (fx32: 4096 = 1)
var _emission_frac := 0.0
var _age := 0
var _started := false
var _done := false
var _acc := 0.0
var _particles: Array = []    # Dictionary; las nuevas al final (SPLList_PushFront: se dibujan primero)
var _children: Array = []


## Emisor `index` del recurso de `dir` (graphics/battle/particles/<N>).
static func create(dir: String, index: int) -> SplEmitter:
	var res := load_resource(dir)
	var list: Array = res.get("emitters", [])
	if index < 0 or index >= list.size():
		return null
	var e := SplEmitter.new()
	e.name = "Spl_%s_%d" % [dir.get_file(), index]
	e._h = list[index]
	e._textures = res["textures"]
	e._init_emitter()
	return e


## particles.json y sus texturas: {"emitters": [...], "textures": {nombre: Texture2D}}.
static func load_resource(dir: String) -> Dictionary:
	if _cache.has(dir):
		return _cache[dir]
	var path := dir.path_join("particles.json")
	var out := {"emitters": [], "textures": {}}
	if FileAccess.file_exists(path):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if d is Dictionary:
			out["emitters"] = d.get("emitters", [])
			for t in d.get("textures", []):
				var tex_path := dir.path_join(String(t["name"]) + ".png")
				if ResourceLoader.exists(tex_path):
					out["textures"][t["name"]] = load(tex_path)
	_cache[dir] = out
	return out


## Escalas de BtlvEffvm_InitEmitter (fx: 4096 = ×1; 0 = sin cambio): radio y largo, vida de las
## partículas, tamaño y «cámara» (velocidades iniciales).
func apply_scales(radius_scale: int, life_scale: int, scale_scale: int, camera_scale: int) -> void:
	if radius_scale != 0:
		_radius *= radius_scale / 4096.0
		_length *= radius_scale / 4096.0
	if life_scale != 0:
		_life = (_life * life_scale) >> 12
	if scale_scale != 0:
		_base_scale *= scale_scale / 4096.0
	if camera_scale != 0:
		_vel_pos_amp *= camera_scale / 4096.0
		_vel_axis_amp *= camera_scale / 4096.0


func is_done() -> bool:
	return _done


func particle_count() -> int:
	return _particles.size() + _children.size()


func _ready() -> void:
	var b: Dictionary = _h.get("emitterBasePos", {})
	_pos = origin + Vector3(b.get("x", 0), b.get("y", 0), b.get("z", 0)) / 4096.0
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _process(delta: float) -> void:
	if _done:
		return
	_acc += delta
	var steps := 0
	while _acc >= STEP and steps < 8:
		_acc -= STEP
		steps += 1
		_step()
		if _done:
			finished.emit()
			queue_free()
			return
	if steps > 0:
		queue_redraw()


# ---------------------------------------------------------------------------
# Generador (spl_internal.h)
# ---------------------------------------------------------------------------

static func _next() -> int:
	_random = (_random * 0x5eedf715 + 0x1b0cb173) & 0xFFFFFFFF
	return _random


## SPLRandom_Fx32(24) en unidades.
static func _fx24() -> float:
	var v := _next()
	if v >= 0x80000000:
		v -= 0x100000000
	return float(v >> 8) / 4096.0


## SPLRandom_Range: de -range a range.
static func _range(r: float) -> float:
	return r * float((_next() >> 23) - 256) / 256.0


## SPLRandom_Vary.
static func _vary(value: float, variance: int) -> float:
	return value * float(255 + variance - ((variance * (_next() >> 24)) >> 7)) / 256.0


static func _random_dir(xy_only := false) -> Vector3:
	var v := Vector3.ZERO
	v.x = _fx24()
	v.y = _fx24()
	if not xy_only:
		v.z = _fx24()
	return v.normalized() if v.length_squared() > 0.0 else Vector3.ZERO


# ---------------------------------------------------------------------------
# Emisor (spl_emitter.c)
# ---------------------------------------------------------------------------

func _init_emitter() -> void:
	_axis = _vec(_h.get("axis", {}))
	_radius = _h.get("radius", 0) / 4096.0
	_length = _h.get("length", 0) / 4096.0
	_vel_pos_amp = _h.get("initVelPositionAmplifier", 0) / 4096.0
	_vel_axis_amp = _h.get("initVelAxisAmplifier", 0) / 4096.0
	_base_scale = _h.get("baseScale", 4096) / 4096.0
	_life = int(_h.get("particleLifeTime", 1))
	_emission = _h.get("emissionCount", 4096) / 4096.0


func _vec(d: Dictionary) -> Vector3:
	return Vector3(d.get("x", 0), d.get("y", 0), d.get("z", 0)) / 4096.0


func _step() -> void:
	# SPLManager_Update
	if not _started and _age >= int(_h.get("startDelay", 0)):
		_started = true
		_age = 0
	_update()
	var life_time := int(_h.get("emitterLifeTime", 0))
	if bool(_h.get("autoTerminate", true)) and life_time != 0 and _started and _age > life_time:
		if _particles.is_empty() and _children.is_empty():
			_done = true


func _update() -> void:
	var life_time := int(_h.get("emitterLifeTime", 0))
	var interval := maxi(1, int(_h.get("emissionInterval", 1)))
	if (life_time == 0 or _age < life_time) and _age % interval == 0 and _started:
		_emit()
	var air := float(int(_h.get("airResistance", 128)) + AIR_BASE) / 512.0
	var scale_anim: Dictionary = _h.get("scaleAnim", {})
	var color_anim: Dictionary = _h.get("colorAnim", {})
	var alpha_anim: Dictionary = _h.get("alphaAnim", {})
	var tex_anim: Dictionary = _h.get("textureAnim", {})
	if color_anim.get("randomStart", false):
		color_anim = {}
	if tex_anim.get("randomStart", false):
		tex_anim = {}
	var child: Dictionary = _h.get("childResource", {})
	var follow := bool(_h.get("followEmitter", false))
	var keep: Array = []
	for p in _particles:
		var rates := [((p["life_factor"] * p["age"]) >> 8) & 0xFF,
			(p["loop_offset"] + ((p["loop_factor"] * p["age"]) >> 8)) & 0xFF]
		if not scale_anim.is_empty():
			_anim_scale(p, scale_anim, rates[1 if scale_anim.get("loop", false) else 0])
		if not color_anim.is_empty():
			_anim_color(p, color_anim, rates[1 if color_anim.get("loop", false) else 0])
		if not alpha_anim.is_empty():
			_anim_alpha(p, alpha_anim, rates[1 if alpha_anim.get("loop", false) else 0])
		if not tex_anim.is_empty():
			_anim_texture(p, tex_anim, rates[1 if tex_anim.get("loop", false) else 0])
		if follow:
			p["emitter_pos"] = _pos
		p["rotation"] = (p["rotation"] + p["ang_vel"]) & 0xFFFF
		p["vel"] *= air
		p["pos"] += p["vel"]
		if not child.is_empty():
			var since: float = p["age"] - p["life"] * int(child.get("emissionDelay", 0)) / 256.0
			if since >= 0.0 and int(since) % maxi(1, int(child.get("emissionInterval", 1))) == 0:
				_emit_children(p, child)
		p["age"] += 1
		if p["age"] <= p["life"]:
			keep.append(p)
	_particles = keep
	if not child.is_empty():
		var kept: Array = []
		for p in _children:
			var rate: int = ((p["age"] << 8) / p["life"]) & 0xFF
			if child.get("hasScaleAnim", false):
				var end_scale := int(child.get("endScale", 4096))
				p["anim_scale"] = (end_scale + (end_scale - 4096) * (rate - 255) / 255) / 4096.0
			if child.get("hasAlphaAnim", false):
				p["anim_alpha"] = (255 - rate) * 31 / 255
			if child.get("followEmitter", false):
				p["emitter_pos"] = _pos
			p["rotation"] = (p["rotation"] + p["ang_vel"]) & 0xFFFF
			p["vel"] *= air
			p["pos"] += p["vel"]
			p["age"] += 1
			if p["age"] <= p["life"]:
				kept.append(p)
		_children = kept
	_age += 1


# ---------------------------------------------------------------------------
# Emisión (spl_emit.c)
# ---------------------------------------------------------------------------

func _compute_axes() -> void:
	var axis: Vector3
	match String(_h.get("emissionAxis", "y")):
		"x": axis = Vector3(1, 0, 0)
		"y": axis = Vector3(0, 1, 0)
		"z": axis = Vector3(0, 0, 1)
		_: axis = _axis.normalized()
	var up := Vector3(0, 1, 0)
	if absf(absf(up.dot(axis)) - 1.0) < 0.0001:
		up = Vector3(1, 0, 0)
	_cross1 = axis.cross(up).normalized()
	_cross2 = axis.cross(_cross1).normalized()


func _tilt(v: Vector3) -> Vector3:
	var normal := _cross1.cross(_cross2).normalized()
	return _cross1 * v.x + _cross2 * v.y + normal * v.z


func _emit() -> void:
	var total := _emission + _emission_frac
	var n := int(total)
	_emission_frac = total - n
	var type := String(_h.get("emissionType", "point"))
	if type in ["circle_border", "circle_border_uniform", "circle", "cylinder_surface", "cylinder",
			"hemisphere_surface", "hemisphere"]:
		_compute_axes()
	var vel_var := int(_h.get("velocityVariance", 0))
	var circle_count := 0
	for i in n:
		var p := {}
		var pos := Vector3.ZERO
		var out_dir := Vector3.ZERO
		match type:
			"sphere_surface":
				pos = _random_dir() * _radius
			"circle_border":
				var d := _random_dir(true)
				pos = _tilt(Vector3(d.x * _radius, d.y * _radius, 0))
			"circle_border_uniform":
				var a := float((circle_count * 0x10000) / n) / 65536.0 * TAU
				circle_count += 1
				pos = _tilt(Vector3(sin(a) * _radius, cos(a) * _radius, 0))
			"sphere":
				var d := _random_dir()
				pos = Vector3(d.x * _radius * _range(1.0), d.y * _radius * _range(1.0), d.z * _radius * _range(1.0))
			"circle":
				var d := _random_dir(true)
				var x := d.x * _radius * _range(1.0)
				var y := d.y * _radius * _range(1.0)
				pos = _tilt(Vector3(x, y, 0))
			"hemisphere_surface", "hemisphere":
				var d := _random_dir()
				var normal := _cross1.cross(_cross2)
				var dt := normal.dot(d)
				if dt < 0.0 or (dt == 0.0 and type == "hemisphere_surface"):
					d = -d
				if type == "hemisphere":
					d = Vector3(d.x * (_range(1.0) * 0.5 + 0.5), d.y * (_range(1.0) * 0.5 + 0.5), d.z * (_range(1.0) * 0.5 + 0.5))
				pos = d * _radius
			"cylinder_surface", "cylinder":
				var d := _random_dir(true)
				out_dir = d
				var k := 1.0 if type == "cylinder_surface" else 0.0
				var x := d.x * _radius * (k if k > 0.0 else _range(1.0))
				var y := d.y * _radius * (k if k > 0.0 else _range(1.0))
				pos = _tilt(Vector3(x, y, _range(_length)))
		var pos_amp := _vary(_vel_pos_amp, vel_var)
		var axis_amp := _vary(_vel_axis_amp, vel_var)
		var dir: Vector3
		if type == "cylinder_surface":
			dir = (_cross1 * out_dir.x + _cross2 * out_dir.y).normalized()
		elif pos == Vector3.ZERO:
			dir = _random_dir()
		else:
			dir = pos.normalized()
		p["pos"] = pos
		p["vel"] = dir * pos_amp + _axis * axis_amp
		p["emitter_pos"] = _pos
		p["base_scale"] = _vary(_base_scale, int(_h.get("scaleVariance", 0)))
		p["anim_scale"] = 1.0
		var ca: Dictionary = _h.get("colorAnim", {})
		if not ca.is_empty() and ca.get("randomStart", false):
			var colors := [ca["start"], _h["color"], ca["end"]]
			p["color"] = _rgb(colors[(_next() >> 20) % 3])
		else:
			p["color"] = _rgb(_h.get("color", {}))
		p["base_alpha"] = int(_h.get("baseAlpha", 31))
		p["anim_alpha"] = 31
		if _h.get("randomInitAngle", false):
			p["rotation"] = _next() & 0xFFFF
		else:
			p["rotation"] = int(_h.get("initAngle", 0)) & 0xFFFF
		if not _h.get("hasRotation", false):
			p["ang_vel"] = 0
		else:
			var mn := int(_h.get("minRotation", 0))
			var mx := int(_h.get("maxRotation", 0))
			p["ang_vel"] = ((mx - mn) * (_next() >> 20) + (mn << 12)) >> 12
		var ltv := int(_h.get("lifeTimeVariance", 0))
		p["life"] = ((_life * (255 - ((ltv * (_next() >> 24)) >> 8))) >> 8) + 1
		p["age"] = 0
		var ta: Dictionary = _h.get("textureAnim", {})
		if not ta.is_empty() and ta.get("randomStart", false):
			var list: Array = ta["textures"]
			p["texture"] = list[(_next() >> 20) % list.size()]
		elif not ta.is_empty():
			p["texture"] = ta["textures"][0]
		else:
			p["texture"] = _h.get("texture", "")
		p["loop_factor"] = 0xffff / maxi(1, int(_h.get("loopTime", 1)))
		p["life_factor"] = 0xffff / p["life"]
		p["loop_offset"] = (_next() >> 24) if _h.get("randomLoopOffset", false) else 0
		_particles.append(p)


func _emit_children(parent: Dictionary, child: Dictionary) -> void:
	var ratio := float(child.get("velocityRatio", 0)) / 256.0
	var rand_mag := float(child.get("randomInitVelMag", 0)) / 4096.0
	for i in int(child.get("emissionCount", 1)):
		var p := {}
		p["pos"] = parent["pos"]
		var v: Vector3 = parent["vel"] * ratio
		v.x += _range(rand_mag)
		v.y += _range(rand_mag)
		v.z += _range(rand_mag)
		p["vel"] = v
		p["emitter_pos"] = parent["emitter_pos"]
		p["base_scale"] = parent["base_scale"] * parent["anim_scale"] * (int(child.get("scaleRatio", 0)) + 1) / 64.0
		p["anim_scale"] = 1.0
		p["color"] = _rgb(child.get("color", {})) if child.get("useChildColor", false) else parent["color"]
		p["base_alpha"] = (int(parent["base_alpha"]) * (int(parent["anim_alpha"]) + 1)) >> 5
		p["anim_alpha"] = 31
		match String(child.get("rotationType", "none")):
			"angle":
				p["rotation"] = parent["rotation"]
				p["ang_vel"] = 0
			"angle_and_velocity":
				p["rotation"] = parent["rotation"]
				p["ang_vel"] = parent["ang_vel"]
			_:
				p["rotation"] = 0
				p["ang_vel"] = 0
		p["life"] = maxi(1, int(child.get("lifeTime", 1)))
		p["age"] = 0
		p["texture"] = child.get("texture", "")
		_children.append(p)


func _rgb(c: Dictionary) -> Vector3i:
	return Vector3i(int(c.get("red", 31)), int(c.get("green", 31)), int(c.get("blue", 31)))


# ---------------------------------------------------------------------------
# Animaciones (spl_anim.c), con la vida de 0 a 255
# ---------------------------------------------------------------------------

func _anim_scale(p: Dictionary, a: Dictionary, rate: int) -> void:
	var s := int(a["start"])
	var m := int(a["mid"])
	var e := int(a["end"])
	var i := int(a["in"])
	var o := int(a["out"])
	var v: int
	if rate < i:
		v = s + (m - s) * rate / i
	elif rate < o:
		v = m
	else:
		v = e + (e - m) * (rate - 255) / (255 - o)
	p["anim_scale"] = v / 4096.0


func _anim_color(p: Dictionary, a: Dictionary, rate: int) -> void:
	var i := int(a["in"])
	var pk := int(a["peak"])
	var o := int(a["out"])
	var start := _rgb(a["start"])
	var mid := _rgb(_h.get("color", {}))
	var end := _rgb(a["end"])
	var lerp_on := bool(a.get("interpolate", false))
	if rate < i:
		p["color"] = start
	elif rate < pk:
		p["color"] = _mix(start, mid, rate - i, pk - i) if lerp_on else mid
	elif rate < o:
		p["color"] = _mix(mid, end, rate - pk, o - pk) if lerp_on else end
	else:
		p["color"] = end


func _mix(a: Vector3i, b: Vector3i, t: int, n: int) -> Vector3i:
	return Vector3i(a.x + t * (b.x - a.x) / n, a.y + t * (b.y - a.y) / n, a.z + t * (b.z - a.z) / n)


func _anim_alpha(p: Dictionary, a: Dictionary, rate: int) -> void:
	var s := int(a["start"])
	var m := int(a["mid"])
	var e := int(a["end"])
	var i := int(a["in"])
	var o := int(a["out"])
	var v: int
	if rate < i:
		v = s + (m - s) * rate / i
	elif rate < o:
		v = m
	else:
		v = e + (e - m) * (rate - 255) / (255 - o)
	p["anim_alpha"] = (v * (255 - ((int(a.get("randomRange", 0)) * (_next() >> 24)) >> 8))) >> 8


func _anim_texture(p: Dictionary, a: Dictionary, rate: int) -> void:
	var list: Array = a["textures"]
	var step := int(a.get("step", 255))
	for i in list.size():
		if rate < step * (i + 1):
			p["texture"] = list[i]
			return


# ---------------------------------------------------------------------------
# Dibujo (spl_draw.c)
# ---------------------------------------------------------------------------

func _draw() -> void:
	var draw_type := String(_h.get("drawType", "billboard"))
	var child: Dictionary = _h.get("childResource", {})
	var children_first := bool(_h.get("drawChildrenFirst", false))
	var hide_parent := bool(_h.get("hideParent", false))
	if children_first:
		_draw_list(_children, String(child.get("drawType", "billboard")), true)
	if not hide_parent:
		_draw_list(_particles, draw_type, false)
	if not children_first:
		_draw_list(_children, String(child.get("drawType", "billboard")), true)
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_list(list: Array, draw_type: String, is_child: bool) -> void:
	var aspect := float(_h.get("aspectRatio", 4096)) / 4096.0
	var dir_mode := String(_h.get("scaleAnimDir", "xy"))
	var poly := Vector2(_h.get("polygonX", 0), _h.get("polygonY", 0)) / 4096.0 if not is_child else Vector2.ZERO
	var k := px_per_unit
	# La primera de la lista de la DS es la más nueva: se dibuja antes que las viejas.
	for idx in range(list.size() - 1, -1, -1):
		var p: Dictionary = list[idx]
		var alpha: int = (int(p["base_alpha"]) * (int(p["anim_alpha"]) + 1)) >> 5
		if alpha <= 0:
			continue
		var tex: Texture2D = _textures.get(p["texture"])
		if tex == null:
			continue
		var sx: float = p["base_scale"] * aspect
		var sy: float = p["base_scale"]
		if dir_mode == "xy" or dir_mode == "x":
			sx *= p["anim_scale"]
		if dir_mode == "xy" or dir_mode == "y":
			sy *= p["anim_scale"]
		var at: Vector3 = p["pos"] + p["emitter_pos"]
		var bx: Vector2
		var by: Vector2
		match draw_type:
			"directional_billboard":
				var v: Vector3 = p["vel"]
				var d := Vector3(v.y, -v.x, 0)
				if d.length_squared() == 0.0:
					continue
				d = d.normalized()
				var dt := absf(v.normalized().z)
				sy *= (1.0 - dt) * float(_h.get("dirStretch", 0)) / 4096.0 + 1.0
				bx = Vector2(d.x, d.y) * sx
				by = Vector2(-d.y, d.x) * sy
			"polygon", "directional_polygon", "directional_polygon_center":
				var a := float(p["rotation"]) / 65536.0 * TAU
				var rows := _rotation_rows(sin(a), cos(a))
				var second: Vector3 = rows[2] if String(_h.get("polygonReferencePlane", "xy")) == "xz" else rows[1]
				bx = Vector2(rows[0].x, rows[0].y) * sx
				by = Vector2(second.x, second.y) * sy
			_:
				var a := float(p["rotation"]) / 65536.0 * TAU
				bx = Vector2(cos(a), sin(a)) * sx
				by = Vector2(-sin(a), cos(a)) * sy
		# De unidades con la y hacia arriba a píxeles con la y hacia abajo; el eje y local de Godot
		# va al revés que el de la DS (la textura empieza arriba).
		var xf := Transform2D(Vector2(bx.x, -bx.y) * k, Vector2(-by.x, by.y) * k, Vector2(at.x, -at.y) * k)
		draw_set_transform_matrix(xf)
		var c: Vector3i = p["color"]
		var mod := Color(c.x / 31.0, c.y / 31.0, c.z / 31.0, alpha / 31.0)
		draw_texture_rect(tex, Rect2(poly.x - 1.0, -poly.y - 1.0, 2.0, 2.0), false, mod)


## Filas de la rotación de un polígono (SPLDraw_RotateY o SPLDraw_RotateXYZ, sobre (1, 1, 1)).
func _rotation_rows(s: float, c: float) -> Array:
	if String(_h.get("polygonRotAxis", "y")) == "xyz":
		var a := (1.0 - c) / 3.0
		var b := s * float(0x93d) / 4096.0
		var sum := a + b
		var diff := a - b
		a += c
		return [Vector3(a, diff, sum), Vector3(sum, a, diff), Vector3(diff, sum, a)]
	return [Vector3(c, 0, -s), Vector3(0, 1, 0), Vector3(s, 0, c)]
