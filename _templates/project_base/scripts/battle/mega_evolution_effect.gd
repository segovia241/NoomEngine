@tool
class_name MegaEvolutionEffect
extends Node2D
## Transición de la megaevolución en el combate, en tres pasos que la escena de combate va llamando
## entre sus mensajes (BattleScene, «-mega»):
##   1. darken()     todo se oscurece (fondo, bases y los demás Pokémon) hacia `dim_color`; el que
##                   megaevoluciona y los cuadros de PS siguen igual. Aparece el símbolo Mega.
##   2. transform(f) estelas de colores orbitan al Pokémon (la mitad de atrás por detrás de él),
##                   cometas cruzan la pantalla hacia él, suben haces de luz, giran partículas y
##                   destellos; el Pokémon se tiñe con un contorno de luz, se vuelve blanco y una esfera
##                   de luz (por delante) crece hasta cubrirlo. Entonces se llama `f` (el cambio de
##                   sprite a la forma mega), fogonazo, onda y estallido, y la nueva forma pierde el blanco.
##   3. restore()    vuelve la luz y el efecto se borra.
## Todo se ajusta en el inspector (escena scenes/battle/mega_evolution_effect.tscn).
##
## Capas (dentro de BattleStageView.world): `_back` va justo detrás del Pokémon y por encima de las bases
## (z de las bases: 3; de los Pokémon: BATTLER_Z ± 5), `_front` por delante de todo (z `front_z`).

signal finished

@export_group("Oscurecer")
## Color hacia el que se funde el escenario y cuánto (0..1).
@export var dim_color := Color(0.03, 0.05, 0.14)
@export_range(0.0, 1.0) var dim_amount := 0.75
## Color de los demás Pokémon mientras dura (modulate).
@export var others_modulate := Color(0.3, 0.33, 0.46)
@export var dim_time := 0.35
@export var undim_time := 0.5

@export_group("Símbolo Mega")
@export var symbol_texture: Texture2D
@export var symbol_scale := 3.0
## Dónde va respecto a la parte de arriba del Pokémon (en tamaños del Pokémon).
@export var symbol_offset := Vector2(0.55, -0.15)

@export_group("Envolver")
## Segundos desde que empiezan las partículas hasta que el Pokémon queda envuelto del todo.
@export var charge_time := 2.4
## Colores de las partículas, estelas y cometas.
@export var colors: Gradient
@export var swirl_amount := 320
@export var sparkle_amount := 70
@export var shaft_amount := 40
@export var comet_count := 6
@export var trail_count := 4
@export var trail_width := 5.0
## Tinte y contorno de luz del Pokémon antes de ponerse blanco (imagen 2 de la referencia).
@export var tint_color := Color(0.75, 0.7, 1.0)
@export var outline_color := Color(1, 1, 1)
@export var outline_width := 2.0
## Radio de la esfera de luz al final, respecto al tamaño del Pokémon (1 = lo cubre justo).
@export var orb_cover := 2.3
@export var orb_color := Color(1, 1, 1, 1)

@export_group("Estallido")
@export var burst_amount := 220
@export var burst_speed := Vector2(220, 520)
@export var flash_time := 0.4
@export var shockwave_time := 0.6
## Segundos que la nueva forma tarda en perder el blanco.
@export var reveal_time := 0.65
@export var burst_time := 0.7

@export_group("Capas")
@export var front_z := 61

@export_group("Sonidos")
@export var sound_charge: AudioStream
@export var sound_burst: AudioStream

var view: BattleStageView
var slot := 0
## Caja del Pokémon (coordenadas de `view.world`).
var box := Rect2()

var _t := 0.0
var _progress := 0.0
var _trail_alpha := 0.0
var _comet_t := -1.0
var _symbol_alpha := 0.0
var _symbol_pop := 0.0
var _flash := 0.0
var _shock := -1.0
var _tint := 0.0
var _outline := 0.0
var _back: Node2D
var _front: Node2D
var _ghost: Sprite2D
var _orb: Sprite2D
var _orb_halo: Sprite2D
var _symbol: Sprite2D
var _emitters: Array[CPUParticles2D] = []
var _comets: Array = []
var _dimmed: Array = []
var _sfx: AudioStreamPlayer
var _dot: Texture2D
var _star: Texture2D
var _streak: Texture2D
var _shaft: Texture2D


func setup(stage_view: BattleStageView, battler_slot: int) -> void:
	view = stage_view
	slot = battler_slot
	box = battler_box(view, slot)
	if colors == null:
		colors = default_colors()
	_dot = _make_dot(16)
	_star = _make_star(32)
	_streak = _make_streak(6, 28)
	_shaft = _make_streak(10, 96)
	var bz := BattleStageView.BATTLER_Z
	var b := view.get_battler(slot)
	if b != null:
		bz = b.z_index
	_back = _layer("Detras", bz - 1)
	_front = _layer("Delante", front_z)
	_back.draw.connect(_draw_layer.bind(_back, false))
	_front.draw.connect(_draw_layer.bind(_front, true))
	# El contorno de luz y el tinte: una copia del sprite por delante, sumando luz.
	_ghost = Sprite2D.new()
	_ghost.name = "Contorno"
	var sm := ShaderMaterial.new()
	sm.shader = _outline_shader()
	_ghost.material = sm
	_ghost.visible = false
	_front.add_child(_ghost)
	_symbol = Sprite2D.new()
	_symbol.name = "Simbolo"
	_symbol.texture = symbol_texture
	_symbol.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_symbol.visible = false
	_front.add_child(_symbol)
	_sfx = AudioStreamPlayer.new()
	_sfx.bus = &"SFX"
	add_child(_sfx)


func _layer(n: String, z: int) -> Node2D:
	var l := Node2D.new()
	l.name = n
	l.z_index = z
	l.z_as_relative = false
	add_child(l)
	return l


## La caja de lo que se ve del Pokémon del puesto (en coordenadas de view.world).
static func battler_box(stage_view: BattleStageView, battler_slot: int) -> Rect2:
	var spr := _sprite_of(stage_view, battler_slot)
	if spr == null or spr.texture == null:
		var p := stage_view.slot_position(battler_slot)
		return Rect2(p - Vector2(40, 80), Vector2(80, 80))
	var r := spr.get_rect()
	var used: Variant = spr.get("info").get("used") if spr.get("info") is Dictionary else null
	if used is Rect2i and (used as Rect2i).size.x > 0:
		r = Rect2(r.position + Vector2((used as Rect2i).position), Vector2((used as Rect2i).size))
	var xf := stage_view.world.get_global_transform().affine_inverse() * spr.get_global_transform()
	return xf * r


static func _sprite_of(stage_view: BattleStageView, battler_slot: int) -> Sprite2D:
	var b := stage_view.get_battler(battler_slot)
	return b.get_node_or_null("Sprite") as Sprite2D if b != null else null


## Arcoíris como el de la imagen de referencia (cian, azul, violeta, rosa, amarillo).
static func default_colors() -> Gradient:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.25, 0.5, 0.75, 1.0])
	g.colors = PackedColorArray([Color(0.35, 1, 0.95), Color(0.3, 0.55, 1), Color(0.75, 0.35, 1),
		Color(1, 0.4, 0.8), Color(1, 0.95, 0.45)])
	return g


# --- 1. Oscurecer ------------------------------------------------------------------------------

func darken() -> void:
	_dimmed = []
	for s in view.battler_slots():
		if int(s) == slot:
			continue
		var b := view.get_battler(int(s))
		if b != null:
			_dimmed.append(b)
	var tw := create_tween().set_parallel()
	tw.tween_method(func(a: float) -> void: view.set_stage_fade(a, dim_color), 0.0, dim_amount, maxf(0.01, dim_time))
	for b in _dimmed:
		tw.tween_property(b, "modulate", others_modulate, maxf(0.01, dim_time))
	# El símbolo Mega aparece con un salto.
	if symbol_texture != null:
		_symbol.visible = true
		tw.tween_property(self, "_symbol_alpha", 1.0, maxf(0.01, dim_time))
		tw.tween_property(self, "_symbol_pop", 1.0, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await tw.finished


# --- 2. Envolver y cambiar ---------------------------------------------------------------------

func transform(swap: Callable) -> void:
	var size := maxf(box.size.x, box.size.y)
	var c := box.get_center()
	_play(sound_charge)
	# Partículas en estela que giran cayendo hacia el centro (por delante).
	var swirl := _emitter(_front, _streak, swirl_amount, 1.0)
	swirl.position = c
	swirl.emission_shape = CPUParticles2D.EMISSION_SHAPE_RING
	swirl.emission_ring_radius = size * 1.4
	swirl.emission_ring_inner_radius = size * 0.9
	swirl.orbit_velocity_min = 0.45
	swirl.orbit_velocity_max = 0.9
	swirl.radial_accel_min = -size * 3.2
	swirl.radial_accel_max = -size * 2.0
	swirl.particle_flag_align_y = true
	swirl.scale_amount_min = 0.7
	swirl.scale_amount_max = 1.6
	# Destellos en estrella que parpadean alrededor.
	var sparkle := _emitter(_front, _star, sparkle_amount, 0.8)
	sparkle.position = c
	sparkle.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	sparkle.emission_sphere_radius = size * 1.3
	sparkle.scale_amount_min = 0.4
	sparkle.scale_amount_max = 1.3
	var tw_curve := Curve.new()
	tw_curve.add_point(Vector2(0, 0))
	tw_curve.add_point(Vector2(0.5, 1))
	tw_curve.add_point(Vector2(1, 0))
	sparkle.scale_amount_curve = tw_curve
	sparkle.angle_min = 0.0
	sparkle.angle_max = 45.0
	# Haces de luz que suben desde el suelo (por detrás del Pokémon, por encima de su base).
	var shafts := _emitter(_back, _shaft, shaft_amount, 0.9)
	shafts.position = Vector2(c.x, box.end.y)
	shafts.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	shafts.emission_rect_extents = Vector2(size * 0.75, 4)
	shafts.direction = Vector2.UP
	shafts.spread = 4.0
	shafts.initial_velocity_min = 90.0
	shafts.initial_velocity_max = 200.0
	shafts.scale_amount_min = 0.6
	shafts.scale_amount_max = 1.4
	for e in [swirl, sparkle, shafts]:
		e.emitting = true
	# Cometas que entran desde fuera y acaban orbitando.
	_comets = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 7 + slot
	for i in maxi(0, comet_count):
		var ang := TAU * float(i) / maxi(1, comet_count) + rng.randf_range(-0.4, 0.4)
		_comets.append({"start": c + Vector2.from_angle(ang) * size * rng.randf_range(4.0, 6.0),
			"angle": ang, "delay": rng.randf_range(0.0, 0.45), "col": rng.randf(), "turn": rng.randf_range(1.6, 2.6) * (1 if i % 2 == 0 else -1)})
	_comet_t = 0.0
	# La esfera de luz, por delante: un núcleo que tapa y un halo que suma luz.
	_orb = Sprite2D.new()
	_orb.texture = _make_core(128)
	_orb.modulate = orb_color
	_orb.position = c
	_orb.scale = Vector2.ZERO
	_front.add_child(_orb)
	_orb_halo = Sprite2D.new()
	_orb_halo.texture = _make_dot(128)
	_orb_halo.material = _additive()
	_orb_halo.position = c
	_orb_halo.scale = Vector2.ZERO
	_front.add_child(_orb_halo)
	_ghost.visible = true
	var ct := maxf(0.1, charge_time)
	var cover := size * orb_cover / 128.0
	var tw := create_tween().set_parallel()
	tw.tween_property(self, "_progress", 1.0, ct).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_property(self, "_comet_t", ct, ct)
	tw.tween_property(self, "_trail_alpha", 1.0, ct * 0.25)
	# Imagen 2: tinte lila y contorno de luz; imagen 1: blanco del todo.
	tw.tween_property(self, "_tint", 0.55, ct * 0.4).set_delay(ct * 0.1)
	tw.tween_property(self, "_outline", 1.0, ct * 0.3).set_delay(ct * 0.1)
	tw.tween_method(func(a: float) -> void: view.set_silhouette(slot, a, Color.WHITE), 0.0, 1.0, ct * 0.4) \
		.set_delay(ct * 0.45)
	tw.tween_property(_orb_halo, "scale", Vector2(cover, cover) * 1.6, ct * 0.6).set_delay(ct * 0.35) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(_orb, "scale", Vector2(cover, cover), ct * 0.45).set_delay(ct * 0.55) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	# Envuelto: cambia el sprite debajo de la luz.
	for e in _emitters:
		e.emitting = false
	if swap.is_valid():
		swap.call()
	view.set_silhouette(slot, 1.0, Color.WHITE)
	box = battler_box(view, slot)
	_play(sound_burst)
	var burst := _emitter(_front, _star, burst_amount, burst_time + 0.3)
	burst.position = box.get_center()
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.initial_velocity_min = burst_speed.x
	burst.initial_velocity_max = burst_speed.y
	burst.damping_min = 160.0
	burst.damping_max = 320.0
	burst.scale_amount_min = 0.5
	burst.scale_amount_max = 1.6
	burst.angle_min = 0.0
	burst.angle_max = 90.0
	var burst2 := _emitter(_front, _streak, burst_amount / 2, burst_time)
	burst2.position = box.get_center()
	burst2.one_shot = true
	burst2.explosiveness = 1.0
	burst2.initial_velocity_min = burst_speed.x * 1.2
	burst2.initial_velocity_max = burst_speed.y * 1.4
	burst2.damping_min = 200.0
	burst2.damping_max = 400.0
	burst2.particle_flag_align_y = true
	burst2.scale_amount_min = 1.0
	burst2.scale_amount_max = 2.2
	burst.emitting = true
	burst2.emitting = true
	_flash = 1.0
	_shock = 0.0
	var tw2 := create_tween().set_parallel()
	tw2.tween_property(_orb, "scale", _orb.scale * 2.2, burst_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw2.tween_property(_orb, "modulate:a", 0.0, burst_time)
	tw2.tween_property(_orb_halo, "scale", _orb_halo.scale * 2.5, burst_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw2.tween_property(_orb_halo, "modulate:a", 0.0, burst_time)
	tw2.tween_property(self, "_flash", 0.0, maxf(0.05, flash_time))
	tw2.tween_property(self, "_shock", 1.0, maxf(0.05, shockwave_time)).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw2.tween_property(self, "_trail_alpha", 0.0, burst_time * 0.6)
	tw2.tween_property(self, "_symbol_alpha", 0.0, burst_time * 0.6)
	tw2.tween_property(self, "_tint", 0.0, reveal_time)
	tw2.tween_property(self, "_outline", 0.0, reveal_time * 1.3)
	tw2.tween_method(func(a: float) -> void: view.set_silhouette(slot, a, Color.WHITE), 1.0, 0.0, maxf(0.05, reveal_time))
	await tw2.finished
	view.set_silhouette(slot, 0.0)
	_ghost.visible = false
	_comet_t = -1.0
	_shock = -1.0


# --- 3. Volver ---------------------------------------------------------------------------------

func restore() -> void:
	var tw := create_tween().set_parallel()
	tw.tween_method(func(a: float) -> void: view.set_stage_fade(a, dim_color), dim_amount, 0.0, maxf(0.01, undim_time))
	for b in _dimmed:
		if is_instance_valid(b):
			tw.tween_property(b, "modulate", Color.WHITE, maxf(0.01, undim_time))
	tw.tween_property(self, "_symbol_alpha", 0.0, maxf(0.01, undim_time))
	await tw.finished
	view.set_stage_fade(0.0)
	finished.emit()
	queue_free()


## Todo de una vez (sin mensajes entre medias).
func play(swap: Callable) -> void:
	await darken()
	await transform(swap)
	await restore()


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or view == null:
		return
	_t += delta
	_sync_ghost()
	if _symbol != null and _symbol.visible:
		var top := Vector2(box.get_center().x, box.position.y)
		var sz := maxf(box.size.x, box.size.y)
		_symbol.position = top + symbol_offset * sz + Vector2(0, sin(_t * 3.0) * 3.0)
		var s := symbol_scale * _symbol_pop * (1.0 + 0.06 * sin(_t * 8.0))
		_symbol.scale = Vector2(s, s)
		_symbol.modulate.a = _symbol_alpha
	if _back != null:
		_back.queue_redraw()
		_front.queue_redraw()


## La copia del sprite (contorno y tinte) sigue al Pokémon: fotograma, posición y lado.
func _sync_ghost() -> void:
	if _ghost == null or not _ghost.visible:
		return
	var spr := _sprite_of(view, slot)
	if spr == null:
		_ghost.texture = null
		return
	_ghost.texture = spr.texture
	_ghost.hframes = spr.hframes
	_ghost.vframes = spr.vframes
	_ghost.frame = spr.frame
	_ghost.centered = spr.centered
	_ghost.offset = spr.offset
	_ghost.flip_h = spr.flip_h
	_ghost.region_enabled = spr.region_enabled
	_ghost.region_rect = spr.region_rect
	_ghost.global_transform = spr.global_transform
	var m := _ghost.material as ShaderMaterial
	m.set_shader_parameter("tint", tint_color)
	m.set_shader_parameter("tint_amount", _tint)
	m.set_shader_parameter("glow", outline_color)
	m.set_shader_parameter("amount", _outline)
	m.set_shader_parameter("width", outline_width)


## Dibujo de una capa: estelas (la mitad de abajo de cada elipse, delante; la de arriba, detrás),
## cometas, símbolo con su anillo, onda y fogonazo (delante).
func _draw_layer(layer: Node2D, front: bool) -> void:
	if box.size == Vector2.ZERO:
		return
	var size := maxf(box.size.x, box.size.y)
	var c := box.get_center()
	if _trail_alpha > 0.0:
		var n := maxi(1, trail_count)
		for i in n:
			var k := float(i) / n
			var rx := size * (1.25 - 0.55 * _progress) * (1.0 - 0.1 * k)
			var ry := rx * (0.28 + 0.12 * k)
			var tilt := -0.45 + 0.3 * k
			var spin := _t * (3.5 + 2.5 * k) + k * TAU
			var arc := PI * (1.1 + 0.7 * _progress)
			var steps := 40
			for j in steps:
				var f0 := float(j) / steps
				var f1 := float(j + 1) / steps
				var a0 := spin + arc * f0
				var a1 := spin + arc * f1
				# Delante: la parte de abajo de la elipse (sin > 0).
				if (sin((a0 + a1) * 0.5) > 0.0) != front:
					continue
				var p0 := c + Vector2(cos(a0) * rx, sin(a0) * ry).rotated(tilt)
				var p1 := c + Vector2(cos(a1) * rx, sin(a1) * ry).rotated(tilt)
				var col := colors.sample(fposmod(k + f0 * 0.7 + _t * 0.2, 1.0))
				col.a = _trail_alpha * f0
				var w := trail_width * (0.3 + 1.2 * f0) * (1.0 - 0.3 * k)
				layer.draw_line(p0, p1, col, w, true)
				# Núcleo blanco en la cabeza de la estela.
				if f0 > 0.75:
					layer.draw_line(p0, p1, Color(1, 1, 1, _trail_alpha * (f0 - 0.75) * 4.0), w * 0.4, true)
	if not front:
		return
	# Cometas: desde fuera de la pantalla, curvándose hacia el Pokémon.
	if _comet_t >= 0.0:
		for cm in _comets:
			var life := (_comet_t - float(cm["delay"])) / maxf(0.1, charge_time * 0.55)
			if life <= 0.0 or life >= 1.6:
				continue
			var head := clampf(life, 0.0, 1.0)
			var tail := clampf(life - 0.45, 0.0, 1.0)
			var steps := 24
			for j in steps:
				var u0 := lerpf(tail, head, float(j) / steps)
				var u1 := lerpf(tail, head, float(j + 1) / steps)
				var p0 := _comet_point(cm, u0, c, size)
				var p1 := _comet_point(cm, u1, c, size)
				var f := float(j + 1) / steps
				var col := colors.sample(fposmod(float(cm["col"]) + f * 0.3, 1.0))
				col.a = f * (1.0 - clampf(life - 1.0, 0.0, 0.6) / 0.6)
				layer.draw_line(p0, p1, col, 2.0 + 9.0 * f, true)
				if f > 0.7:
					layer.draw_line(p0, p1, Color(1, 1, 1, col.a), 2.0 + 3.0 * f, true)
	# Anillo arcoíris y rayos del símbolo.
	if _symbol != null and _symbol.visible and _symbol_alpha > 0.0:
		var sp := _symbol.position
		var r := 14.0 * _symbol.scale.x * 1.05
		for j in 48:
			var a0 := TAU * j / 48.0 + _t * 1.5
			var a1 := TAU * (j + 1) / 48.0 + _t * 1.5
			var col := colors.sample(float(j) / 48.0)
			col.a = _symbol_alpha
			layer.draw_line(sp + Vector2.from_angle(a0) * r, sp + Vector2.from_angle(a1) * r, col, 4.0, true)
		layer.draw_circle(sp, r * 0.95, Color(1, 1, 1, 0.18 * _symbol_alpha))
		for j in 8:
			var a := TAU * j / 8.0 + _t * 0.6
			var l := r * (1.5 + 0.35 * sin(_t * 6.0 + j))
			layer.draw_line(sp + Vector2.from_angle(a) * r * 1.1, sp + Vector2.from_angle(a) * l, Color(1, 1, 1, 0.7 * _symbol_alpha), 2.0, true)
	# Onda expansiva y fogonazo del estallido.
	if _shock >= 0.0 and _shock < 1.0:
		var rr := size * (0.4 + 3.2 * _shock)
		var col := colors.sample(fposmod(_shock * 1.5, 1.0))
		col.a = 1.0 - _shock
		layer.draw_arc(c, rr, 0.0, TAU, 72, col, 14.0 * (1.0 - _shock) + 2.0, true)
		layer.draw_arc(c, rr * 0.8, 0.0, TAU, 72, Color(1, 1, 1, (1.0 - _shock) * 0.8), 6.0 * (1.0 - _shock) + 1.0, true)
	if _flash > 0.0:
		var vr := Rect2(c - Vector2(2000, 2000), Vector2(4000, 4000))
		layer.draw_rect(vr, Color(1, 1, 1, _flash * 0.85))


func _comet_point(cm: Dictionary, u: float, c: Vector2, size: float) -> Vector2:
	# Del inicio (lejos) a una órbita de radio ~1,1 tamaños, girando `turn` radianes.
	var start: Vector2 = cm["start"]
	var a0 := (start - c).angle()
	var d0 := (start - c).length()
	var e := 1.0 - pow(1.0 - u, 2.0)
	var a := a0 + float(cm["turn"]) * e
	var d := lerpf(d0, size * 1.1, e)
	return c + Vector2(cos(a) * d, sin(a) * d * 0.55)


func _emitter(parent: Node2D, tex: Texture2D, amount: int, lifetime: float) -> CPUParticles2D:
	var e := CPUParticles2D.new()
	e.texture = tex
	e.amount = maxi(8, amount)
	e.lifetime = lifetime
	e.gravity = Vector2.ZERO
	e.spread = 180.0
	e.initial_velocity_min = 0.0
	e.initial_velocity_max = 10.0
	e.color_initial_ramp = colors
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.15, 0.75, 1.0])
	fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	e.color_ramp = fade
	e.material = _additive()
	e.emitting = false
	parent.add_child(e)
	_emitters.append(e)
	return e


func _play(stream: AudioStream) -> void:
	if stream == null or _sfx == null:
		return
	_sfx.stream = stream
	_sfx.play()


func _additive() -> CanvasItemMaterial:
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return m


## Contorno de luz alrededor de lo opaco y tinte encima (suma luz).
func _outline_shader() -> Shader:
	var s := Shader.new()
	s.code = """shader_type canvas_item;
render_mode blend_add;
uniform vec4 glow : source_color = vec4(1.0);
uniform float amount = 0.0;
uniform float width = 2.0;
uniform vec4 tint : source_color = vec4(0.75, 0.7, 1.0, 1.0);
uniform float tint_amount = 0.0;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 px = TEXTURE_PIXEL_SIZE * width;
	float a = 0.0;
	for (int i = 0; i < 8; i++) {
		float ang = float(i) * 0.785398;
		a = max(a, texture(TEXTURE, UV + vec2(cos(ang), sin(ang)) * px).a);
	}
	float edge = clamp(a - c.a, 0.0, 1.0);
	COLOR = vec4(glow.rgb * edge * amount + tint.rgb * c.a * tint_amount, 1.0);
}
"""
	return s


## Punto de luz suave (blanco en el centro, transparente en el borde).
func _make_dot(px: int) -> Texture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.75), Color(1, 1, 1, 0)])
	return _radial(g, px)


## El núcleo de la esfera: blanco opaco hasta casi el borde (tapa al Pokémon).
func _make_core(px: int) -> Texture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.62, 0.8, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 1), Color(1, 1, 1, 0.6), Color(1, 1, 1, 0)])
	return _radial(g, px)


func _radial(g: Gradient, px: int) -> Texture2D:
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = px
	t.height = px
	return t


## Estrella de cuatro puntas (destellos).
func _make_star(px: int) -> Texture2D:
	var img := Image.create(px, px, false, Image.FORMAT_RGBA8)
	var h := (px - 1) * 0.5
	for y in px:
		for x in px:
			var dx := absf(x - h) / h
			var dy := absf(y - h) / h
			var v := maxf(exp(-dy * 18.0) * (1.0 - dx), exp(-dx * 18.0) * (1.0 - dy))
			v = maxf(v, exp(-(dx * dx + dy * dy) * 12.0))
			img.set_pixel(x, y, Color(1, 1, 1, clampf(v, 0.0, 1.0)))
	return ImageTexture.create_from_image(img)


## Trazo vertical suave (estelas de partículas y haces de luz).
func _make_streak(w: int, h: int) -> Texture2D:
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			var dx := absf(x - (w - 1) * 0.5) / ((w - 1) * 0.5)
			var fy := float(y) / (h - 1)
			var v := (1.0 - dx * dx) * sin(fy * PI)
			img.set_pixel(x, y, Color(1, 1, 1, clampf(v, 0.0, 1.0)))
	return ImageTexture.create_from_image(img)
