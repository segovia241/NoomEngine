@tool
class_name DynamaxEffect
extends Node2D
## Transición del Dinamax y del Gigamax (Espada/Escudo) en el combate. La escena de combate
## (BattleScene, «-start|…|Dynamax») la va llamando entre sus mensajes:
##   1. begin()       el escenario se funde hacia rojo oscuro (`dim_color`) y los demás Pokémon se
##                    apagan; el Pokémon se vuelve rojo y entra en su Poké Ball con un haz de luz roja;
##                    la energía roja (rayos largos y ordenados, como en la mega) cae hacia la Ball, que
##                    crece enorme y se sacude.
##   2. burst(f)      la Ball se lanza hacia atrás y estalla (fogonazo, onda): se llama `f` (la forma
##                    Gigamax, si la hay) y el Pokémon sale gigante (BattleStageView.set_dynamax) envuelto
##                    en brillo rojo, que pierde poco a poco; sobre su cabeza se forman nubes eléctricas
##                    (puffs rojizo-grises, en remolino y magenta en el Gigamax) con rayos quebrados que
##                    parpadean y destellos. La cámara se aleja para verlo entero y tiembla.
##   3. settle()      vuelve la luz y la cámara; el efecto se queda como aura mientras dura el Dinamax:
##                    contorno rojo que late y nubecitas eléctricas leves sobre la cabeza.
##   4. shrink(f)     al acabar (3 turnos o al retirarse): energía roja lo envuelve, se llama `f` (vuelve
##                    a la forma normal), encoge a su tamaño, las nubes se deshacen y el efecto se borra.
## Todo se ajusta en el inspector (escena scenes/battle/dynamax_effect.tscn).
##
## Capas (dentro de BattleStageView.world): `Detras` justo detrás del Pokémon y por encima de las bases
## (z de las bases: 3; de los Pokémon: BATTLER_Z ± 5) y `Delante` por encima de todo (z `front_z`).
## Las nubes de la mitad de atrás del anillo van detrás del Pokémon; las de delante, delante.

signal finished

## Variante Gigamax (nubes en remolino, magenta). La pone setup().
@export var gigantamax := false

@export_group("Oscurecer")
## Color hacia el que se funde el escenario y cuánto (0..1).
@export var dim_color := Color(0.24, 0.02, 0.05)
@export_range(0.0, 1.0) var dim_amount := 0.7
## Color de los demás Pokémon mientras dura la transición (modulate).
@export var others_modulate := Color(0.45, 0.22, 0.25)
@export var dim_time := 0.4
@export var undim_time := 0.6

@export_group("Recoger")
## El Pokémon se vuelve de este color y entra en la Ball siguiendo un haz de luz.
@export var recall_color := Color(1.0, 0.16, 0.2)
@export var recall_time := 0.6
@export var beam_width := 7.0

@export_group("Cargar")
## Segundos de carga: la energía cae hacia la Ball mientras crece y se sacude.
@export var charge_time := 1.8
## Colores de la energía (rojos).
@export var energy_colors: Gradient
## Rayos largos hacia la Ball: cuántos hay a la vez (repartidos por igual), cuánto tarda cada uno en
## llegar, su largo (en tamaños del Pokémon), su grosor y cuánto gira el conjunto por segundo.
@export var ray_count := 26
@export var ray_time := 0.5
@export var ray_length := 1.5
@export var ray_width := 3.0
@export var ray_spin := 0.45
## Escala final de la Ball y cuánto se sacude (px).
@export var ball_grow := 5.0
@export var ball_shake := 4.0
## Brillo rojo alrededor de la Ball (suma luz).
@export var glow_color := Color(1.0, 0.14, 0.2)

@export_group("Aparecer")
## La Ball sale hacia atrás (arriba) y se aleja.
@export var throw_time := 0.45
## Segundos que tarda el Pokémon en crecer hasta gigante.
@export var appear_time := 0.75
@export var flash_time := 0.45
@export var shockwave_time := 0.75
## Segundos que tarda en perder el brillo rojo al salir.
@export var red_glow_time := 1.1
## Cuánto rojo le queda al salir (0..1), antes de perderlo.
@export_range(0.0, 1.0) var red_glow := 0.85
## Segundos con las nubes y los rayos a tope antes de que vuelva la luz.
@export var hold_time := 0.9

@export_group("Nubes")
## Nubes del anillo de abajo y de arriba.
@export var cloud_count := 12
@export var cloud_count_top := 6
## Radio de cada nube respecto al ancho del anillo.
@export var cloud_size := 0.16
## Semiejes del anillo respecto al ancho del Pokémon (x) y a su alto (y), y altura sobre la
## cabeza (en altos del Pokémon; negativo = más arriba).
@export var cloud_ring := Vector2(0.8, 0.12)
@export var cloud_height := 0.02
## Ancho máximo del anillo (px del escenario), para los muy grandes.
@export var cloud_max_width := 220.0
@export var cloud_dark := Color(0.3, 0.17, 0.19)
@export var cloud_light := Color(0.66, 0.48, 0.5)
## Brillo rojo por debajo de las nubes.
@export var cloud_glow := Color(1.0, 0.18, 0.22, 0.5)
## Giro lento del anillo (rad/s) y cuánto suben y bajan.
@export var cloud_drift := 0.25
@export var cloud_bob := 3.0
@export var bolt_color := Color(1.0, 0.32, 0.36)
## Rayos por segundo con las nubes a tope, cuánto vive cada uno y su grosor.
@export var bolt_rate := 7.0
@export var bolt_life := 0.24
@export var bolt_width := 3.0

@export_group("Gigamax")
@export var gmax_cloud_dark := Color(0.28, 0.07, 0.2)
@export var gmax_cloud_light := Color(0.78, 0.4, 0.66)
@export var gmax_cloud_glow := Color(1.0, 0.2, 0.75, 0.55)
@export var gmax_bolt_color := Color(1.0, 0.32, 0.92)
## Remolino: giro (rad/s) y cuánto se cierra la espiral hacia el centro (0..1).
@export var gmax_swirl := 1.5
@export_range(0.0, 0.9) var gmax_spiral := 0.4

@export_group("Mientras dura")
## Contorno rojo que late alrededor del Pokémon.
@export var aura_color := Color(1.0, 0.14, 0.2)
@export var aura_width := 3.0
@export var aura_pulse := 1.2
## Tamaño de las nubecitas (respecto a las grandes) y rayos por segundo.
@export_range(0.0, 1.0) var aura_clouds := 0.45
@export var aura_bolt_rate := 1.0

@export_group("Encoger")
@export var shrink_time := 0.9

@export_group("Cámara")
## Al salir gigante la cámara se aleja a `camera_zoom_out` × el encuadre normal, centrada en él, y
## tiembla; vuelve al final.
@export var camera_move := true
@export var camera_zoom_out := 0.86
@export var camera_time := 0.7
@export var camera_shake := 5.0

@export_group("Capas")
@export var front_z := 61

@export_group("Sonidos")
@export var sound_recall: AudioStream
@export var sound_charge: AudioStream
@export var sound_burst: AudioStream
@export var sound_thunder: AudioStream
@export var sound_shrink: AudioStream

var view: BattleStageView
var slot := 0
## Poké Ball del Pokémon (GameItem: &"greatball"...).
var ball_id: StringName = &"pokeball"
## Caja del Pokémon (coordenadas de `view.world`).
var box := Rect2()

var _phase := ""
var _t := 0.0
var _beam := 0.0
var _rays := 0.0
var _energy := 0.0
var _flash := 0.0
var _shock := -1.0
var _clouds := 0.0
var _cloud_scale := 1.0
var _bolt_rate_now := 0.0
var _bolt_acc := 0.0
var _aura := 0.0
var _charge := 0.0
var _ball_pos := Vector2.ZERO
var _head := Vector2.ZERO
var _ring := Vector2.ZERO
var _puffs: Array = []
var _bolts: Array = []
var _bolts_seen := 0
var _back: Node2D
var _front: Node2D
var _ball: Sprite2D
var _ball_glow: Sprite2D
var _ghost: Sprite2D
var _aura_layer: Node2D
var _dimmed: Array = []
var _sfx: AudioStreamPlayer
var _sfx_thunder: AudioStreamPlayer
var _dot: Texture2D
var _puff_tex: Texture2D
var _rng := RandomNumberGenerator.new()


func setup(stage_view: BattleStageView, battler_slot: int, gmax := false, ball: StringName = &"pokeball") -> void:
	view = stage_view
	slot = battler_slot
	gigantamax = gmax
	ball_id = ball
	box = MegaEvolutionEffect.battler_box(view, slot)
	if energy_colors == null:
		energy_colors = default_colors()
	_rng.seed = 7 + slot
	_dot = _radial_tex(PackedFloat32Array([0.0, 0.35, 1.0]), [1.0, 0.75, 0.0], 64)
	_puff_tex = _radial_tex(PackedFloat32Array([0.0, 0.55, 0.8, 1.0]), [1.0, 0.92, 0.45, 0.0], 64)
	var bz := BattleStageView.BATTLER_Z
	var b := view.get_battler(slot)
	if b != null:
		bz = b.z_index
	_back = _layer("Detras", bz - 1)
	_front = _layer("Delante", front_z)
	_back.draw.connect(_draw_layer.bind(_back, false))
	_front.draw.connect(_draw_layer.bind(_front, true))
	# Aura: una copia del sprite justo encima de él (z + 1, no delante de todo) con un contorno de luz
	# roja (suma luz). Así, en dobles, el compañero que está por delante tapa el aura como tapa al Pokémon.
	_aura_layer = _layer("CapaAura", bz + 1)
	_ghost = Sprite2D.new()
	_ghost.name = "Aura"
	var sm := ShaderMaterial.new()
	sm.shader = _aura_shader()
	_ghost.material = sm
	_ghost.visible = false
	_aura_layer.add_child(_ghost)
	_make_puffs()
	_sfx = AudioStreamPlayer.new()
	_sfx.bus = &"SFX"
	add_child(_sfx)
	_sfx_thunder = AudioStreamPlayer.new()
	_sfx_thunder.bus = &"SFX"
	_sfx_thunder.volume_db = -6.0
	add_child(_sfx_thunder)


func _layer(n: String, z: int) -> Node2D:
	var l := Node2D.new()
	l.name = n
	l.z_index = z
	l.z_as_relative = false
	add_child(l)
	return l


## Rojos de la energía Dinamax.
static func default_colors() -> Gradient:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	g.colors = PackedColorArray([Color(1.0, 0.2, 0.25), Color(1.0, 0.45, 0.4), Color(0.85, 0.1, 0.3)])
	return g


## Las nubes: un anillo alrededor de la cabeza y otro más pequeño encima. Cada nube son varios
## puffs suaves (`parts`), para que tenga bultos.
func _make_puffs() -> void:
	_puffs = []
	for ring in 2:
		var n := maxi(0, cloud_count if ring == 0 else cloud_count_top)
		for i in n:
			var parts: Array = []
			for j in _rng.randi_range(3, 4):
				parts.append(Vector3(_rng.randf_range(-0.9, 0.9), _rng.randf_range(-0.35, 0.2), _rng.randf_range(0.55, 1.0)))
			_puffs.append({"ring": ring, "angle": TAU * float(i) / maxi(1, n) + _rng.randf_range(-0.2, 0.2),
				"radius": _rng.randf_range(0.85, 1.12), "size": _rng.randf_range(0.75, 1.25),
				"phase": _rng.randf() * TAU, "parts": parts, "k": float(i) / maxi(1, n)})


# --- 1. Oscurecer, recoger y cargar ------------------------------------------------------------

func begin() -> void:
	await darken()
	await recall()
	await charge()


func darken() -> void:
	_phase = "darken"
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


## El Pokémon se vuelve rojo y entra en su Ball siguiendo un haz de luz roja.
func recall() -> void:
	_phase = "recall"
	box = MegaEvolutionEffect.battler_box(view, slot)
	_ball_pos = Vector2(box.get_center().x, box.end.y - minf(box.size.y * 0.22, 26.0))
	_ball_glow = Sprite2D.new()
	_ball_glow.name = "BrilloBall"
	_ball_glow.texture = _dot
	_ball_glow.material = _additive()
	_ball_glow.modulate = glow_color
	_ball_glow.position = _ball_pos
	_ball_glow.scale = Vector2.ZERO
	_front.add_child(_ball_glow)
	_ball = Sprite2D.new()
	_ball.name = "Ball"
	_ball.texture = BallBurst.texture(ball_id)
	_ball.hframes = BallBurst.frame_count(_ball.texture)
	_ball.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_ball.position = _ball_pos
	_ball.modulate.a = 0.0
	_front.add_child(_ball)
	_play(sound_recall)
	var b := view.get_battler(slot)
	var rt := maxf(0.1, recall_time)
	var tw := create_tween().set_parallel()
	tw.tween_property(_ball, "modulate:a", 1.0, rt * 0.25)
	tw.tween_property(self, "_beam", 1.0, rt * 0.3)
	tw.tween_method(func(a: float) -> void: view.set_silhouette(slot, a, recall_color), 0.0, 1.0, rt * 0.35)
	tw.tween_property(_ball_glow, "scale", Vector2.ONE * 0.8, rt * 0.6)
	if b != null:
		var full := b.scale
		tw.tween_property(b, "scale", full * 0.05, rt * 0.55).set_delay(rt * 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_property(b, "modulate:a", 0.0, rt * 0.3).set_delay(rt * 0.6)
		tw.tween_property(self, "_beam", 0.0, rt * 0.25).set_delay(rt * 0.75)
		await tw.finished
		if is_instance_valid(b):
			b.visible = false
			b.scale = full
			b.modulate.a = 1.0
			view.set_silhouette(slot, 0.0)
	else:
		tw.tween_property(self, "_beam", 0.0, rt * 0.25).set_delay(rt * 0.75)
		await tw.finished


## La energía roja cae hacia la Ball, que crece enorme y se sacude.
func charge() -> void:
	_phase = "charge"
	_play(sound_charge)
	var ct := maxf(0.1, charge_time)
	var tw := create_tween().set_parallel()
	tw.tween_property(self, "_rays", 1.0, ct * 0.25)
	tw.tween_property(self, "_charge", 1.0, ct).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_property(_ball_glow, "scale", Vector2.ONE * ball_grow * 0.9, ct).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_property(_ball, "modulate", Color(1.0, 0.62, 0.66), ct)
	await tw.finished


# --- 2. Lanzar, estallar y salir gigante -------------------------------------------------------

func burst(swap: Callable = Callable()) -> void:
	_phase = "throw"
	_rays = 0.0
	# La Ball sale hacia atrás (hacia el fondo: arriba y más pequeña) girando.
	var up := maxf(box.size.y, 60.0) * 1.3
	var tw := create_tween().set_parallel()
	tw.tween_property(_ball, "position", _ball_pos + Vector2(0, -up), throw_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_ball, "scale", _ball.scale * 0.45, throw_time)
	tw.tween_property(_ball, "rotation", -TAU * 1.5, throw_time)
	tw.tween_property(_ball_glow, "position", _ball_pos + Vector2(0, -up), throw_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_ball_glow, "scale", _ball_glow.scale * 0.5, throw_time)
	await tw.finished
	# Estalla: la forma nueva (Gigamax) y el Pokémon sale gigante.
	_phase = "giant"
	if swap.is_valid():
		swap.call()
	view.set_dynamax(slot, true, false)
	var b := view.get_battler(slot)
	var target := b.scale if b != null else Vector2.ONE
	if b != null:
		b.visible = true
		b.modulate.a = 1.0
	box = MegaEvolutionEffect.battler_box(view, slot)
	_update_head()
	_play(sound_burst)
	_ball.visible = false
	_flash = 1.0
	_shock = 0.0
	_frame_camera()
	if camera_move and view.camera != null and camera_shake > 0.0:
		view.camera.shake(false, camera_shake, 2, 0, 10)
	view.set_silhouette(slot, 1.0, recall_color)
	var at := maxf(0.1, appear_time)
	var tw2 := create_tween().set_parallel()
	if b != null:
		b.scale = target * 0.12
		tw2.tween_property(b, "scale", target, at).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw2.tween_method(func(a: float) -> void: view.set_silhouette(slot, a, recall_color), 1.0, red_glow, at * 0.5)
	tw2.tween_method(func(a: float) -> void: view.set_silhouette(slot, a, recall_color), red_glow, 0.0, maxf(0.05, red_glow_time)) \
		.set_delay(at * 0.5)
	tw2.tween_property(_ball_glow, "modulate:a", 0.0, at * 0.5)
	tw2.tween_property(self, "_flash", 0.0, maxf(0.05, flash_time))
	tw2.tween_property(self, "_shock", 1.0, maxf(0.05, shockwave_time)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw2.tween_property(self, "_clouds", 1.0, at * 1.2).set_delay(at * 0.3)
	tw2.tween_property(self, "_bolt_rate_now", bolt_rate, at).set_delay(at * 0.5)
	tw2.tween_property(self, "_aura", 1.0, at).set_delay(at * 0.6)
	await tw2.finished
	view.set_silhouette(slot, 0.0)
	_shock = -1.0
	_ghost.visible = true
	if hold_time > 0.0:
		await get_tree().create_timer(hold_time).timeout


# --- 3. Volver la luz; queda el aura -----------------------------------------------------------

func settle() -> void:
	_phase = "settle"
	if camera_move and view.camera != null:
		view.camera.reset(undim_time)
	var tw := create_tween().set_parallel()
	tw.tween_method(func(a: float) -> void: view.set_stage_fade(a, dim_color), dim_amount, 0.0, maxf(0.01, undim_time))
	for b in _dimmed:
		if is_instance_valid(b):
			tw.tween_property(b, "modulate", Color.WHITE, maxf(0.01, undim_time))
	tw.tween_property(self, "_cloud_scale", aura_clouds, maxf(0.01, undim_time))
	tw.tween_property(self, "_bolt_rate_now", aura_bolt_rate, maxf(0.01, undim_time))
	await tw.finished
	view.set_stage_fade(0.0)
	if is_instance_valid(_ball):
		_ball.queue_free()
		_ball_glow.queue_free()
	_phase = "aura"


# --- 4. Encoger --------------------------------------------------------------------------------

func shrink(unswap: Callable = Callable()) -> void:
	_phase = "shrink"
	_play(sound_shrink)
	var st := maxf(0.1, shrink_time)
	var tw := create_tween().set_parallel()
	tw.tween_property(self, "_energy", 1.0, st * 0.3)
	tw.tween_method(func(a: float) -> void: view.set_silhouette(slot, a, recall_color), 0.0, 0.9, st * 0.35)
	tw.tween_property(self, "_clouds", 0.0, st * 0.6)
	tw.tween_property(self, "_cloud_scale", aura_clouds * 1.8, st * 0.6)
	tw.tween_property(self, "_bolt_rate_now", 0.0, st * 0.2)
	tw.tween_property(self, "_aura", 0.0, st * 0.35)
	await tw.finished
	_ghost.visible = false
	var big := Vector2.ONE * view.base_scale(slot) * view.dynamax_scale
	if unswap.is_valid():
		unswap.call()
		var nb := view.get_battler(slot)
		if nb != null:
			nb.scale = big
		view.set_silhouette(slot, 0.9, recall_color)
	var b := view.get_battler(slot)
	var tw2 := create_tween().set_parallel()
	if b != null:
		tw2.tween_property(b, "scale", Vector2.ONE * view.base_scale(slot), st * 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tw2.tween_property(b, "self_modulate", Color.WHITE, st * 0.6)
	tw2.tween_property(self, "_energy", 0.0, st * 0.6).set_delay(st * 0.3)
	tw2.tween_method(func(a: float) -> void: view.set_silhouette(slot, a, recall_color), 0.9, 0.0, st * 0.4).set_delay(st * 0.5)
	await tw2.finished
	view.set_silhouette(slot, 0.0)
	view.set_dynamax(slot, false, false)
	_phase = "done"
	finished.emit()
	queue_free()


## Todo de una vez (sin mensajes entre medias).
func play(swap: Callable = Callable()) -> void:
	await begin()
	await burst(swap)
	await settle()


## Encuadre del gigante: la cámara se aleja, centrada en él.
func _frame_camera() -> void:
	if not camera_move or view.camera == null:
		return
	var base_z := float(view.camera.base_frame()[1])
	view.camera.frame_free(box.get_center(), base_z * camera_zoom_out, camera_time)


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or view == null:
		return
	_t += delta
	var b := view.get_battler(slot)
	if _phase == "aura":
		# Debilitado o retirado sin su «-end»: el aura se va con él.
		if b == null or not is_instance_valid(b) or not bool(view.get_meta("dynamax_%d" % slot, false)) or b.modulate.a < 0.02:
			queue_free()
			return
	if _phase in ["giant", "settle", "aura", "shrink"] and b != null and b.visible:
		box = MegaEvolutionEffect.battler_box(view, slot)
		_update_head()
	if _phase == "charge" and _ball != null:
		# Crece y se sacude cada vez más; sube para no hundirse en el suelo.
		var s := lerpf(1.0, ball_grow, _charge)
		_ball.scale = Vector2(s, s)
		var h := float(_ball.texture.get_height()) * 0.5 if _ball.texture != null else 8.0
		var jit := Vector2(sin(_t * 47.0), cos(_t * 39.0)) * ball_shake * _charge
		_ball.position = _ball_pos + Vector2(0, -h * (s - 1.0)) + jit
		_ball.rotation = sin(_t * 28.0) * 0.18 * _charge
		_ball_glow.position = _ball.position
	_update_bolts(delta)
	_sync_ghost(b)
	if _back != null:
		_back.queue_redraw()
		_front.queue_redraw()


## Punto de la cabeza y semiejes del anillo de nubes según la caja del Pokémon.
func _update_head() -> void:
	var w := minf(box.size.x * cloud_ring.x * 2.0, cloud_max_width)
	_ring = Vector2(w * 0.5, maxf(8.0, box.size.y * cloud_ring.y))
	_head = Vector2(box.get_center().x, box.position.y + box.size.y * cloud_height)


## Alfa de lo que va con el Pokémon (se va si se debilita).
func _fade() -> float:
	var b := view.get_battler(slot)
	return b.modulate.a if b != null and is_instance_valid(b) and b.visible else (1.0 if _phase in ["giant", "settle"] else 0.0)


## Posición de una nube (y si va delante): giro lento, o remolino que se cierra en el Gigamax.
func _puff_pos(p: Dictionary) -> Array:
	var ring := int(p["ring"])
	var ang := float(p["angle"])
	var rad := float(p["radius"])
	var size := float(p["size"])
	if gigantamax:
		ang += _t * gmax_swirl * (1.0 if ring == 0 else 1.3)
		# Cada nube va cerrándose hacia el centro y vuelve fuera: espiral.
		var f := fposmod(float(p["k"]) + _t * 0.18, 1.0)
		rad *= 1.0 - gmax_spiral * f
		size *= 1.0 - 0.35 * f
	else:
		ang += _t * cloud_drift * (1.0 if ring == 0 else -1.0)
	var rr := _ring * _cloud_scale * (1.0 if ring == 0 else 0.62)
	var lift := (-_ring.y * 1.6 if ring == 1 else 0.0) * _cloud_scale
	# En el aura, las nubecitas suben un poco: quedan sobre la cabeza.
	lift -= (1.0 - _cloud_scale) * _ring.y * 1.5
	var bob := sin(_t * 1.7 + float(p["phase"])) * cloud_bob * _cloud_scale
	var pos := _head + Vector2(cos(ang) * rr.x * rad, sin(ang) * rr.y * rad + lift + bob)
	return [pos, sin(ang) > 0.0 or ring == 1 and sin(ang) > -0.3, size]


func _cloud_cols() -> Array:
	if gigantamax:
		return [gmax_cloud_dark, gmax_cloud_light, gmax_cloud_glow]
	return [cloud_dark, cloud_light, cloud_glow]


# --- Rayos de las nubes -------------------------------------------------------------------------

func _update_bolts(delta: float) -> void:
	for bl in _bolts:
		bl["life"] = float(bl["life"]) - delta
	_bolts = _bolts.filter(func(bl) -> bool: return float(bl["life"]) > 0.0)
	if _clouds <= 0.05 or _puffs.is_empty() or _bolt_rate_now <= 0.0:
		return
	_bolt_acc += delta * _bolt_rate_now
	while _bolt_acc >= 1.0:
		_bolt_acc -= 1.0
		_spawn_bolt()


## Un rayo quebrado: entre dos nubes cercanas o de una nube hacia abajo; a veces con una rama.
func _spawn_bolt() -> void:
	var i := _rng.randi_range(0, _puffs.size() - 1)
	var a: Vector2 = _puff_pos(_puffs[i])[0] - _head
	var bpos: Vector2
	if _rng.randf() < 0.6:
		var j := (i + _rng.randi_range(1, 3)) % _puffs.size()
		bpos = _puff_pos(_puffs[j])[0] - _head
	else:
		bpos = a + Vector2(_rng.randf_range(-0.4, 0.4), _rng.randf_range(0.6, 1.2)) * _ring.x * 0.5 * _cloud_scale
	var pts := _jagged(a, bpos)
	var branch := PackedVector2Array()
	if _rng.randf() < 0.45 and pts.size() > 3:
		var from := pts[pts.size() / 2]
		branch = _jagged(from, from + (bpos - a).rotated(_rng.randf_range(-0.9, 0.9)) * 0.45)
	var life := bolt_life * _rng.randf_range(0.7, 1.3)
	_bolts.append({"pts": pts, "branch": branch, "life": life, "max": life, "seed": _rng.randf() * 100.0})
	_bolts_seen += 1
	if sound_thunder != null and _sfx_thunder != null and not _sfx_thunder.playing and _phase in ["giant", "settle"]:
		_sfx_thunder.stream = sound_thunder
		_sfx_thunder.play()


func _jagged(a: Vector2, b: Vector2) -> PackedVector2Array:
	var pts := PackedVector2Array([a])
	var n := _rng.randi_range(5, 8)
	var d := b - a
	var nrm := d.orthogonal().normalized()
	for k in range(1, n):
		var f := float(k) / n
		pts.append(a + d * f + nrm * _rng.randf_range(-0.2, 0.2) * d.length())
	pts.append(b)
	return pts


# --- Dibujo ------------------------------------------------------------------------------------

func _draw_layer(layer: Node2D, front: bool) -> void:
	if box.size == Vector2.ZERO:
		return
	var size := maxf(box.size.x, box.size.y)
	var fade := _fade()
	# Nubes (la mitad de atrás del anillo detrás del Pokémon).
	if _clouds > 0.0 and fade > 0.0:
		var cols := _cloud_cols()
		var w := _ring.x * 2.0 * cloud_size * _cloud_scale
		for p in _puffs:
			var pp := _puff_pos(p)
			if bool(pp[1]) != front:
				continue
			var c: Vector2 = pp[0]
			var r := w * float(pp[2]) * (0.6 + 0.4 * _clouds)
			var a := _clouds * fade
			# Brillo rojo por debajo, cuerpo oscuro y luz por arriba.
			var g: Color = cols[2]
			layer.draw_texture_rect(_dot, Rect2(c + Vector2(0, r * 0.35) - Vector2(r, r) * 1.5, Vector2(r, r) * 3.0), false, Color(g.r, g.g, g.b, g.a * a))
			for part in p["parts"]:
				var v: Vector3 = part
				var pc := c + Vector2(v.x * r, v.y * r)
				var pr := r * v.z
				var dk: Color = cols[0]
				layer.draw_texture_rect(_puff_tex, Rect2(pc - Vector2(pr, pr), Vector2(pr, pr) * 2.0), false, Color(dk.r, dk.g, dk.b, a))
				var lt: Color = cols[1]
				var lr := pr * 0.6
				var lc := pc + Vector2(-pr * 0.15, -pr * 0.3)
				layer.draw_texture_rect(_puff_tex, Rect2(lc - Vector2(lr, lr), Vector2(lr, lr) * 2.0), false, Color(lt.r, lt.g, lt.b, a * 0.8))
	if not front:
		return
	# Rayos de las nubes: parpadean; con destello en la punta.
	if fade > 0.0:
		var bc := gmax_bolt_color if gigantamax else bolt_color
		for bl in _bolts:
			var lf := float(bl["life"]) / maxf(0.01, float(bl["max"]))
			var flick := 1.0 if sin(_t * 70.0 + float(bl["seed"])) > -0.3 else 0.35
			var al := clampf(lf * 1.6, 0.0, 1.0) * flick * fade * clampf(_clouds * 1.5, 0.0, 1.0)
			for path in [bl["pts"], bl["branch"]]:
				var pts: PackedVector2Array = path
				if pts.size() < 2:
					continue
				var abs_pts := PackedVector2Array()
				for q in pts:
					abs_pts.append(_head + q)
				var wd := bolt_width * (1.0 if path == bl["pts"] else 0.6) * maxf(0.5, _cloud_scale)
				layer.draw_polyline(abs_pts, Color(bc.r, bc.g, bc.b, al * 0.3), wd * 3.0, true)
				layer.draw_polyline(abs_pts, Color(bc.r, bc.g, bc.b, al), wd, true)
				layer.draw_polyline(abs_pts, Color(1, 1, 1, al), maxf(1.0, wd * 0.4), true)
			var tip: Vector2 = _head + (bl["pts"] as PackedVector2Array)[-1]
			var sr := 7.0 * maxf(0.5, _cloud_scale) * al
			layer.draw_line(tip - Vector2(sr, 0), tip + Vector2(sr, 0), Color(1, 1, 1, al), 2.0, true)
			layer.draw_line(tip - Vector2(0, sr), tip + Vector2(0, sr), Color(1, 1, 1, al), 2.0, true)
			layer.draw_texture_rect(_dot, Rect2(tip - Vector2(sr, sr) * 1.5, Vector2(sr, sr) * 3.0), false, Color(bc.r, bc.g, bc.b, al * 0.6))
	# Haz de luz roja de la Ball al Pokémon al recogerlo.
	if _beam > 0.0:
		var c := box.get_center()
		var col := recall_color
		col.a = _beam
		layer.draw_line(_ball_pos, c, Color(col.r, col.g, col.b, _beam * 0.35), beam_width * 3.0 * _beam, true)
		layer.draw_line(_ball_pos, c, col, beam_width * _beam, true)
		layer.draw_line(_ball_pos, c, Color(1, 1, 1, _beam), beam_width * 0.35 * _beam, true)
	# Energía que cae hacia la Ball (cargar) o hacia el Pokémon (encoger).
	var ray_amt := maxf(_rays, _energy)
	if ray_amt > 0.0:
		var target := _ball.position if _rays > 0.0 and is_instance_valid(_ball) else box.get_center()
		var sz := maxf(size, 60.0) * (1.0 if _rays > 0.0 else 0.7)
		var n := maxi(4, ray_count)
		for wave in 2:
			for i in n:
				var k := float(i) / n
				var ph := fposmod(_t / maxf(0.05, ray_time) + k * 0.5 + wave * 0.5, 1.0)
				var dir := Vector2.from_angle(TAU * (k + wave * 0.5 / n) + _t * ray_spin)
				dir.y *= 0.75
				var far := sz * 3.0
				var near := sz * 0.2
				var head := lerpf(far, near, ph * ph)
				var tail := minf(far * 1.1, head + sz * ray_length * (1.0 - 0.4 * ph))
				var col := energy_colors.sample(k)
				col.a = ray_amt * sin(ph * PI)
				_ray(layer, target + dir * tail, target + dir * head, col, ray_width)
	# Onda expansiva y fogonazo del estallido.
	if _shock >= 0.0 and _shock < 1.0:
		var c := Vector2(box.get_center().x, box.end.y - box.size.y * 0.3)
		var rr := size * (0.3 + 2.4 * _shock)
		var col := energy_colors.sample(_shock)
		col.a = 1.0 - _shock
		layer.draw_arc(c, rr, 0.0, TAU, 72, col, 16.0 * (1.0 - _shock) + 2.0, true)
		layer.draw_arc(c, rr * 0.82, 0.0, TAU, 72, Color(1, 1, 1, (1.0 - _shock) * 0.7), 6.0 * (1.0 - _shock) + 1.0, true)
	if _flash > 0.0:
		var c := box.get_center()
		layer.draw_rect(Rect2(c - Vector2(2000, 2000), Vector2(4000, 4000)), Color(1, 0.86, 0.86, _flash * 0.85))


func _ray(layer: Node2D, tail: Vector2, head: Vector2, col: Color, width: float) -> void:
	var steps := 8
	for j in steps:
		var f0 := float(j) / steps
		var f1 := float(j + 1) / steps
		var cc := col
		cc.a = col.a * f1
		layer.draw_line(tail.lerp(head, f0), tail.lerp(head, f1), cc, width * (0.3 + 0.9 * f1), true)
	layer.draw_line(tail.lerp(head, 0.7), head, Color(1, 1, 1, col.a * 0.9), width * 0.45, true)


## La copia del sprite con el contorno rojo sigue al Pokémon: fotograma, posición y lado.
func _sync_ghost(b: Node2D) -> void:
	if _ghost == null or not _ghost.visible:
		return
	var spr := b.get_node_or_null("Sprite") as Sprite2D if b != null else null
	if spr == null or not b.visible:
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
	_aura_layer.z_index = b.z_index + 1
	var m := _ghost.material as ShaderMaterial
	# El cuadro de la hoja que se ve (en UV) y el rectángulo del cuadro en local: el shader solo lee
	# dentro del cuadro (si no, el contorno coge píxeles del cuadro vecino o del borde contrario) y
	# agranda el rectángulo para que la luz pueda salir del sprite.
	var tex_size := spr.texture.get_size() if spr.texture != null else Vector2.ONE
	var cell: Rect2
	if spr.region_enabled:
		cell = spr.region_rect
	else:
		var fs := tex_size / Vector2(maxi(1, spr.hframes), maxi(1, spr.vframes))
		cell = Rect2(Vector2(spr.frame % maxi(1, spr.hframes), spr.frame / maxi(1, spr.hframes)) * fs, fs)
	m.set_shader_parameter("frame_uv", Vector4(cell.position.x / tex_size.x, cell.position.y / tex_size.y,
			cell.end.x / tex_size.x, cell.end.y / tex_size.y))
	var quad_pos := spr.offset - (cell.size * 0.5 if spr.centered else Vector2.ZERO)
	m.set_shader_parameter("quad_center", quad_pos + cell.size * 0.5)
	m.set_shader_parameter("flip_x", -1.0 if spr.flip_h else 1.0)
	var pulse := 0.65 + 0.35 * sin(_t * TAU * aura_pulse)
	m.set_shader_parameter("glow", gmax_bolt_color.lerp(aura_color, 0.5) if gigantamax else aura_color)
	m.set_shader_parameter("amount", _aura * pulse * b.modulate.a)
	m.set_shader_parameter("width", aura_width)


# --- Para las pruebas --------------------------------------------------------------------------

## "darken", "recall", "charge", "throw", "giant", "settle", "aura", "shrink", "done".
func phase() -> String:
	return _phase


func rays_active() -> bool:
	return _rays > 0.0 or _energy > 0.0


## Nubes que se ven (con alfa) y su escala (1 = las grandes de la transición).
func clouds_visible() -> int:
	return _puffs.size() if _clouds > 0.05 and _fade() > 0.0 else 0


func cloud_scale() -> float:
	return _cloud_scale


func bolts_active() -> int:
	return _bolts.size()


func bolts_seen() -> int:
	return _bolts_seen


func ball_scale() -> float:
	return _ball.scale.x if is_instance_valid(_ball) and _ball.visible else 0.0


func aura_on() -> bool:
	return _ghost != null and _ghost.visible and _aura > 0.0


func _play(stream: AudioStream) -> void:
	if stream == null or _sfx == null:
		return
	_sfx.stream = stream
	_sfx.play()


func _additive() -> CanvasItemMaterial:
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return m


## Contorno de luz alrededor de lo opaco (suma luz).
func _aura_shader() -> Shader:
	var s := Shader.new()
	s.code = """shader_type canvas_item;
render_mode blend_add;
uniform vec4 glow : source_color = vec4(1.0, 0.15, 0.2, 1.0);
uniform float amount = 0.0;
uniform float width = 3.0;
uniform vec4 frame_uv = vec4(0.0, 0.0, 1.0, 1.0);
uniform vec2 quad_center = vec2(0.0);
uniform float flip_x = 1.0;
float alpha_in_frame(sampler2D tex, vec2 uv) {
	if (uv.x < frame_uv.x || uv.y < frame_uv.y || uv.x > frame_uv.z || uv.y > frame_uv.w) {
		return 0.0;
	}
	return texture(tex, uv).a;
}
void vertex() {
	vec2 dir = sign(VERTEX - quad_center);
	float margin = ceil(width) + 1.0;
	VERTEX += dir * margin;
	UV += vec2(dir.x * flip_x, dir.y) * margin * TEXTURE_PIXEL_SIZE;
}
void fragment() {
	vec4 c = vec4(texture(TEXTURE, UV).rgb, alpha_in_frame(TEXTURE, UV));
	vec2 px = TEXTURE_PIXEL_SIZE * width;
	float a = 0.0;
	for (int i = 0; i < 12; i++) {
		float ang = float(i) * 0.5236;
		a = max(a, alpha_in_frame(TEXTURE, UV + vec2(cos(ang), sin(ang)) * px));
	}
	float edge = clamp(a - c.a, 0.0, 1.0);
	COLOR = vec4(glow.rgb * edge * amount + glow.rgb * c.a * amount * 0.12, 1.0);
}
"""
	return s


## Degradado radial blanco (alfa según `alphas`) de `px` píxeles.
func _radial_tex(offsets: PackedFloat32Array, alphas: Array, px: int) -> Texture2D:
	var g := Gradient.new()
	g.offsets = offsets
	var cols := PackedColorArray()
	for a in alphas:
		cols.append(Color(1, 1, 1, float(a)))
	g.colors = cols
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = px
	t.height = px
	return t
