@tool
class_name MegaEvolutionEffect
extends Node2D
## Transición de la megaevolución en el combate, en tres pasos que la escena de combate va llamando
## entre sus mensajes (BattleScene, «-mega»):
##   1. darken()     todo se oscurece (fondo, bases y los demás Pokémon) hacia `dim_color`; el que
##                   megaevoluciona y los cuadros de PS siguen igual.
##   2. transform(f) estelas de colores orbitan al Pokémon (la mitad de atrás por detrás de él),
##                   cometas cruzan la pantalla hacia él y rayos largos y ordenados (repartidos por
##                   igual alrededor, en oleadas que giran en espiral) caen hacia él; el Pokémon se tiñe
##                   con un contorno de luz, se vuelve blanco y una esfera
##                   de luz (por delante) crece hasta cubrirlo. Entonces se llama `f` (el cambio de
##                   sprite a la forma mega), fogonazo, onda y rayos largos hacia fuera, y la nueva forma
##                   pierde el blanco.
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

@export_group("Envolver")
## Segundos desde que empiezan las partículas hasta que el Pokémon queda envuelto del todo.
@export var charge_time := 2.4
## Colores de las partículas, estelas y cometas.
@export var colors: Gradient
## Rayos que caen hacia el Pokémon: cuántos hay a la vez (repartidos por igual), cuánto tarda cada
## uno en llegar, su largo (en tamaños del Pokémon) y su grosor, y cuánto gira el conjunto por segundo.
@export var ray_count := 28
@export var ray_time := 0.55
@export var ray_length := 1.6
@export var ray_width := 3.0
@export var ray_spin := 0.6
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
## Rayos del estallido (hacia fuera).
@export var burst_rays := 40
@export var flash_time := 0.4
@export var shockwave_time := 0.6
## Segundos que la nueva forma tarda en perder el blanco.
@export var reveal_time := 0.65
@export var burst_time := 0.7

@export_group("Cámara")
## La cámara se centra en el Pokémon al oscurecerse con el zoom que hace falta para que quepa con
## margen (`frame_margin` × su tamaño, para el efecto de alrededor), entre el encuadre normal y
## `camera_max_zoom` × el normal; mientras lo envuelve la luz se acerca un poco más (`camera_push`),
## tiembla en el estallido y vuelve al final.
@export var camera_move := true
@export var frame_margin := Vector2(2.6, 1.9)
@export var camera_max_zoom := 1.25
@export var camera_push := 1.06
@export var camera_time := 0.6
@export var camera_shake := 4.0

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
var _rays := 0.0
var _burst := -1.0
var _flash := 0.0
var _shock := -1.0
var _tint := 0.0
var _outline := 0.0
var _back: Node2D
var _front: Node2D
var _ghost: Sprite2D
var _orb: Sprite2D
var _orb_halo: Sprite2D
var _comets: Array = []
var _dimmed: Array = []
var _sfx: AudioStreamPlayer
var _dot: Texture2D


func setup(stage_view: BattleStageView, battler_slot: int) -> void:
	view = stage_view
	slot = battler_slot
	box = battler_box(view, slot)
	if colors == null:
		colors = default_colors()
	_dot = _make_dot(16)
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
	_frame_camera(1.0, camera_time)
	var tw := create_tween().set_parallel()
	tw.tween_method(func(a: float) -> void: view.set_stage_fade(a, dim_color), 0.0, dim_amount, maxf(0.01, dim_time))
	for b in _dimmed:
		tw.tween_property(b, "modulate", others_modulate, maxf(0.01, dim_time))
	await tw.finished


# --- 2. Envolver y cambiar ---------------------------------------------------------------------

func transform(swap: Callable) -> void:
	var size := maxf(box.size.x, box.size.y)
	var c := box.get_center()
	_play(sound_charge)
	# Cometas que entran desde fuera y acaban orbitando.
	_comets = []
	var nc := maxi(0, comet_count)
	for i in nc:
		var ang := TAU * float(i) / maxi(1, nc) + 0.3
		_comets.append({"start": c + Vector2.from_angle(ang) * size * 5.0, "angle": ang,
			"delay": 0.08 * i, "col": float(i) / maxi(1, nc), "turn": 2.0})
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
	_frame_camera(camera_push, ct)
	var cover := size * orb_cover / 128.0
	var tw := create_tween().set_parallel()
	tw.tween_property(self, "_progress", 1.0, ct).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_property(self, "_comet_t", ct, ct)
	tw.tween_property(self, "_trail_alpha", 1.0, ct * 0.25)
	tw.tween_property(self, "_rays", 1.0, ct * 0.3)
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
	if swap.is_valid():
		swap.call()
	view.set_silhouette(slot, 1.0, Color.WHITE)
	box = battler_box(view, slot)
	_play(sound_burst)
	if camera_move and view.camera != null and camera_shake > 0.0:
		view.camera.shake(true, camera_shake, 2, 0, 6)
	_burst = 0.0
	_rays = 0.0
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
	tw2.tween_property(self, "_burst", 1.0, burst_time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw2.tween_property(self, "_tint", 0.0, reveal_time)
	tw2.tween_property(self, "_outline", 0.0, reveal_time * 1.3)
	tw2.tween_method(func(a: float) -> void: view.set_silhouette(slot, a, Color.WHITE), 1.0, 0.0, maxf(0.05, reveal_time))
	await tw2.finished
	view.set_silhouette(slot, 0.0)
	_ghost.visible = false
	_comet_t = -1.0
	_shock = -1.0
	_burst = -1.0


# --- 3. Volver ---------------------------------------------------------------------------------

func restore() -> void:
	if camera_move and view.camera != null:
		view.camera.reset(undim_time)
	var tw := create_tween().set_parallel()
	tw.tween_method(func(a: float) -> void: view.set_stage_fade(a, dim_color), dim_amount, 0.0, maxf(0.01, undim_time))
	for b in _dimmed:
		if is_instance_valid(b):
			tw.tween_property(b, "modulate", Color.WHITE, maxf(0.01, undim_time))
	await tw.finished
	view.set_stage_fade(0.0)
	finished.emit()
	queue_free()


## Encuadre del Pokémon según su tamaño (ver el grupo «Cámara»).
func _frame_camera(push: float, duration: float) -> void:
	if not camera_move or view.camera == null:
		return
	var base_z := float(view.camera.base_frame()[1])
	var z := base_z
	var need := Vector2(box.size.x * frame_margin.x, box.size.y * frame_margin.y)
	if need.x > 0.0 and need.y > 0.0:
		z = clampf(minf(view.view_size.x / need.x, view.view_size.y / need.y), base_z, base_z * camera_max_zoom)
	view.camera.frame_free(box.get_center(), z * push, duration)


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
	# Rayos largos y ordenados que caen hacia el Pokémon, en oleadas que giran en espiral.
	if _rays > 0.0:
		var n := maxi(4, ray_count)
		for wave in 2:
			for i in n:
				var k := float(i) / n
				var ph := fposmod(_t / maxf(0.05, ray_time) + k * 0.5 + wave * 0.5, 1.0)
				var ang := TAU * (k + wave * 0.5 / n) + _t * ray_spin
				var dir := Vector2.from_angle(ang)
				dir.y *= 0.75
				var far := size * 3.2
				var near := size * 0.25
				var head := lerpf(far, near, ph * ph)
				var tail := minf(far * 1.1, head + size * ray_length * (1.0 - 0.4 * ph))
				var col := colors.sample(k)
				col.a = _rays * sin(ph * PI)
				_ray(layer, c + dir * tail, c + dir * head, col, ray_width)
	# Rayos del estallido, hacia fuera.
	if _burst >= 0.0 and _burst < 1.0:
		var n2 := maxi(4, burst_rays)
		for i in n2:
			var k := float(i) / n2
			var dir := Vector2.from_angle(TAU * k)
			dir.y *= 0.75
			var head := size * (0.3 + 4.0 * _burst)
			var tail := maxf(size * 0.2, head - size * 2.0 * (1.0 - _burst * 0.5))
			var col := colors.sample(k)
			col.a = 1.0 - _burst
			_ray(layer, c + dir * tail, c + dir * head, col, ray_width * 1.5)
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


## Un rayo: de la cola (fina, transparente) a la cabeza (gruesa, con núcleo blanco).
func _ray(layer: Node2D, tail: Vector2, head: Vector2, col: Color, width: float) -> void:
	var steps := 8
	for j in steps:
		var f0 := float(j) / steps
		var f1 := float(j + 1) / steps
		var cc := col
		cc.a = col.a * f1
		layer.draw_line(tail.lerp(head, f0), tail.lerp(head, f1), cc, width * (0.3 + 0.9 * f1), true)
	layer.draw_line(tail.lerp(head, 0.7), head, Color(1, 1, 1, col.a * 0.9), width * 0.45, true)


## ¿Se están dibujando rayos? (para pruebas)
func rays_active() -> bool:
	return _rays > 0.0 or (_burst >= 0.0 and _burst < 1.0)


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
