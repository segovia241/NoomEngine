@tool
class_name MegaEvolutionEffect
extends Node2D
## Transición de la megaevolución en el combate, en tres pasos que la escena de combate va llamando
## entre sus mensajes (BattleScene, «-mega»):
##   1. darken()     todo se oscurece (fondo, bases y los demás Pokémon) hacia `dim_color`; el que
##                   megaevoluciona y los cuadros de PS siguen igual.
##   2. transform(f) partículas de colores giran hacia el Pokémon y unas estelas lo rodean y se
##                   cierran, mientras se vuelve blanco y una esfera de luz crece hasta envolverlo
##                   entero; entonces se llama `f` (el cambio de sprite a la forma mega), estalla la luz
##                   y la nueva forma pierde el blanco.
##   3. restore()    vuelve la luz y el efecto se borra.
## Todo se ajusta en el inspector (escena scenes/battle/mega_evolution_effect.tscn): colores,
## tiempos, cantidad de partículas, sonidos. Va dentro de BattleStageView.world, sobre los Pokémon.

signal finished

@export_group("Oscurecer")
## Color hacia el que se funde el escenario y cuánto (0..1).
@export var dim_color := Color(0.03, 0.05, 0.14)
@export_range(0.0, 1.0) var dim_amount := 0.72
## Color de los demás Pokémon mientras dura (modulate).
@export var others_modulate := Color(0.32, 0.35, 0.48)
@export var dim_time := 0.35
@export var undim_time := 0.45

@export_group("Envolver")
## Segundos desde que empiezan las partículas hasta que el Pokémon queda envuelto del todo.
@export var charge_time := 1.7
## Colores de las partículas y de las estelas (de izquierda a derecha se reparten al azar).
@export var colors: Gradient
## Partículas que giran hacia el Pokémon (por segundo, aprox.).
@export var swirl_amount := 120
## Estelas elípticas alrededor del Pokémon.
@export var trail_count := 3
@export var trail_width := 3.0
## Radio de la esfera de luz al final, respecto al tamaño del Pokémon (1 = lo cubre justo).
@export var orb_cover := 1.25
@export var orb_color := Color(1, 1, 1, 1)

@export_group("Estallido")
@export var burst_amount := 70
@export var burst_speed := Vector2(160, 340)
## Segundos que la nueva forma tarda en perder el blanco.
@export var reveal_time := 0.5
@export var burst_time := 0.55

@export_group("Sonidos")
@export var sound_charge: AudioStream
@export var sound_burst: AudioStream

var view: BattleStageView
var slot := 0
## Caja del Pokémon (coordenadas de `view.world`).
var box := Rect2()

var _t := 0.0
var _charging := false
var _progress := 0.0
var _trail_alpha := 0.0
var _orb: Sprite2D
var _swirl: CPUParticles2D
var _burst: CPUParticles2D
var _dimmed: Array = []
var _sfx: AudioStreamPlayer
var _dot: Texture2D


func setup(stage_view: BattleStageView, battler_slot: int) -> void:
	view = stage_view
	slot = battler_slot
	box = battler_box(view, slot)
	position = box.get_center()
	if colors == null:
		colors = default_colors()
	_dot = _make_dot(16)
	_sfx = AudioStreamPlayer.new()
	_sfx.bus = &"SFX"
	add_child(_sfx)


## La caja de lo que se ve del Pokémon del puesto (en coordenadas de view.world).
static func battler_box(stage_view: BattleStageView, battler_slot: int) -> Rect2:
	var b := stage_view.get_battler(battler_slot)
	var spr := b.get_node_or_null("Sprite") as Sprite2D if b != null else null
	if spr == null or spr.texture == null:
		var p := stage_view.slot_position(battler_slot)
		return Rect2(p - Vector2(40, 80), Vector2(80, 80))
	var r := spr.get_rect()
	var used: Variant = spr.get("info").get("used") if spr.get("info") is Dictionary else null
	if used is Rect2i and (used as Rect2i).size.x > 0:
		r = Rect2(r.position + Vector2((used as Rect2i).position), Vector2((used as Rect2i).size))
	var xf := stage_view.world.get_global_transform().affine_inverse() * spr.get_global_transform()
	return xf * r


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
	await tw.finished


# --- 2. Envolver y cambiar ---------------------------------------------------------------------

func transform(swap: Callable) -> void:
	var size := maxf(box.size.x, box.size.y)
	_play(sound_charge)
	# Partículas: salen de un anillo alrededor y giran cayendo hacia el centro.
	_swirl = CPUParticles2D.new()
	_swirl.texture = _dot
	_swirl.amount = maxi(8, int(swirl_amount * 0.9))
	_swirl.lifetime = 0.9
	_swirl.emission_shape = CPUParticles2D.EMISSION_SHAPE_RING
	_swirl.emission_ring_radius = size * 0.95
	_swirl.emission_ring_inner_radius = size * 0.75
	_swirl.gravity = Vector2.ZERO
	_swirl.spread = 180.0
	_swirl.initial_velocity_min = 0.0
	_swirl.initial_velocity_max = 10.0
	_swirl.orbit_velocity_min = 0.35
	_swirl.orbit_velocity_max = 0.7
	_swirl.radial_accel_min = -size * 2.4
	_swirl.radial_accel_max = -size * 1.6
	_swirl.scale_amount_min = 0.35
	_swirl.scale_amount_max = 0.9
	_swirl.color_initial_ramp = colors
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.2, 0.8, 1.0])
	fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	_swirl.color_ramp = fade
	_swirl.material = _additive()
	add_child(_swirl)
	_swirl.emitting = true
	# La esfera de luz (encima de las partículas).
	_orb = Sprite2D.new()
	_orb.texture = _make_dot(128)
	_orb.modulate = orb_color
	_orb.material = _additive()
	_orb.scale = Vector2.ZERO
	add_child(_orb)
	_charging = true
	var tw := create_tween().set_parallel()
	tw.tween_property(self, "_progress", 1.0, maxf(0.05, charge_time)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_property(self, "_trail_alpha", 1.0, maxf(0.05, charge_time * 0.3))
	tw.tween_method(func(a: float) -> void: view.set_silhouette(slot, a, Color.WHITE), 0.0, 1.0, maxf(0.05, charge_time * 0.8)) \
		.set_delay(charge_time * 0.15)
	var cover := size * orb_cover / 128.0 * 1.0
	tw.tween_property(_orb, "scale", Vector2(cover, cover), maxf(0.05, charge_time * 0.6)) \
		.set_delay(charge_time * 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	# Envuelto: cambia el sprite debajo de la luz.
	_swirl.emitting = false
	_charging = false
	if swap.is_valid():
		swap.call()
	view.set_silhouette(slot, 1.0, Color.WHITE)
	box = battler_box(view, slot)
	_play(sound_burst)
	_burst = CPUParticles2D.new()
	_burst.texture = _dot
	_burst.one_shot = true
	_burst.explosiveness = 1.0
	_burst.amount = maxi(8, burst_amount)
	_burst.lifetime = burst_time + 0.2
	_burst.gravity = Vector2.ZERO
	_burst.spread = 180.0
	_burst.initial_velocity_min = burst_speed.x
	_burst.initial_velocity_max = burst_speed.y
	_burst.damping_min = 120.0
	_burst.damping_max = 220.0
	_burst.scale_amount_min = 0.4
	_burst.scale_amount_max = 1.1
	_burst.color_initial_ramp = colors
	var out := Gradient.new()
	out.offsets = PackedFloat32Array([0.0, 0.6, 1.0])
	out.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.8), Color(1, 1, 1, 0)])
	_burst.color_ramp = out
	_burst.material = _additive()
	add_child(_burst)
	_burst.emitting = true
	var tw2 := create_tween().set_parallel()
	tw2.tween_property(_orb, "scale", _orb.scale * 1.8, burst_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw2.tween_property(_orb, "modulate:a", 0.0, burst_time)
	tw2.tween_property(self, "_trail_alpha", 0.0, burst_time * 0.6)
	tw2.tween_method(func(a: float) -> void: view.set_silhouette(slot, a, Color.WHITE), 1.0, 0.0, maxf(0.05, reveal_time))
	await tw2.finished
	view.set_silhouette(slot, 0.0)


# --- 3. Volver ---------------------------------------------------------------------------------

func restore() -> void:
	var tw := create_tween().set_parallel()
	tw.tween_method(func(a: float) -> void: view.set_stage_fade(a, dim_color), dim_amount, 0.0, maxf(0.01, undim_time))
	for b in _dimmed:
		if is_instance_valid(b):
			tw.tween_property(b, "modulate", Color.WHITE, maxf(0.01, undim_time))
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
	if Engine.is_editor_hint():
		return
	_t += delta
	if _trail_alpha > 0.0:
		queue_redraw()


## Las estelas: elipses inclinadas de colores que giran y se cierran sobre el Pokémon.
func _draw() -> void:
	if _trail_alpha <= 0.0 or box.size == Vector2.ZERO:
		return
	var size := maxf(box.size.x, box.size.y)
	var n := maxi(1, trail_count)
	for i in n:
		var k := float(i) / n
		var rx := size * (0.95 - 0.45 * _progress) * (1.0 - 0.12 * k)
		var ry := rx * (0.32 + 0.1 * k)
		var tilt := -0.35 + 0.35 * k
		var spin := _t * (4.0 + 2.0 * k) + k * TAU
		var arc := PI * (0.9 + 0.5 * _progress)
		var pts := PackedVector2Array()
		var cols := PackedColorArray()
		var steps := 32
		for j in steps + 1:
			var f := float(j) / steps
			var a := spin + arc * f
			var p := Vector2(cos(a) * rx, sin(a) * ry).rotated(tilt)
			pts.append(p)
			var c := colors.sample(fposmod(k + f * 0.6, 1.0))
			c.a = _trail_alpha * f
			cols.append(c)
		draw_polyline_colors(pts, cols, trail_width * (0.6 + 0.4 * f_width(k)), true)


func f_width(k: float) -> float:
	return 1.0 - 0.5 * k


func _play(stream: AudioStream) -> void:
	if stream == null or _sfx == null:
		return
	_sfx.stream = stream
	_sfx.play()


func _additive() -> CanvasItemMaterial:
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return m


## Punto de luz suave (blanco en el centro, transparente en el borde).
func _make_dot(px: int) -> Texture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.75), Color(1, 1, 1, 0)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = px
	t.height = px
	return t
