class_name BallBurst
extends RefCounted
## Poké Ball del combate: su gráfico, el color del Pokémon al salir y el destello al abrirse, como
## Pokémon Essentials (BallAnimationMixin de 008_Battle_Scene_BaseAnimation.rb), a 20 fotogramas
## por segundo:
##   - Dos destellos en el centro que crecen (8 fotogramas) y se apagan.
##   - 10 rayos que salen girados alrededor de la Ball, se estiran (13) y se apagan.
##   - 15 parejas de partículas que vuelan hacia fuera (15), encogen y cambian de tono.
## Lo que cambia con cada Ball (archivos y tonos) está en res://data/battle/ball_burst.json, que
## genera tools/battle/build_battle_anims.py desde Essentials. Las imágenes son
## res://graphics/battle/ball_<id>.png (hoja de giro), ball_<id>_open.png y ball_burst_<pieza>.png.
##
##   BallBurst.play(world, Vector2(384, 96), &"greatball")   # destello (no hace falta esperarlo)
##   BallBurst.battler_color(&"greatball")                   # azul claro

const DATA := "res://data/battle/ball_burst.json"
const GFX_DIR := "res://graphics/battle"
const DEFAULT_BALL := &"pokeball"
const FPS := 20.0
## Essentials: duraciones de ballBurst en fotogramas.
const NUM_PARTICLES := 15
const NUM_RAYS := 10
const GLARE_FADE := 8
const PARTICLE_LIFETIME := 15
const PARTICLE_FADE := 8
const RAY_LIFETIME := 13
const RAY_FADE := 5
const RAY_MIN_RADIUS := 24.0   # BALL_BURST_RAY_MIN_RADIUS
const PARTICLE_RADIUS_MIN := 256   # BALL_BURST_PARTICLE_MAX_RADIUS_MIN / MAX
const PARTICLE_RADIUS_MAX := 384
## Tonos de los rayos de la Gloria Ball (van cambiando cada fotograma).
const CHERISH_RAY_TONES := [[-104, -144, -8], [-64, -144, -24], [-8, -144, -64], [-8, -48, -152], [-8, -32, -160]]
## Fotogramas que dura el destello entero (los destellos se ocultan en el 19).
const DURATION_FRAMES := 19

static var _data: Dictionary = {}


static func _table() -> Dictionary:
	if _data.is_empty() and FileAccess.file_exists(DATA):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA))
		if parsed is Dictionary:
			_data = parsed
	return _data


## Id de la Ball con gráfico (las que no lo tienen usan la Poké Ball).
static func resolve(ball: StringName) -> StringName:
	var id := StringName(String(ball).to_lower())
	if id != &"" and ResourceLoader.exists(GFX_DIR.path_join("ball_%s.png" % id)):
		return id
	return DEFAULT_BALL


## La hoja de giro de la Ball (o la abierta con `open`).
static func texture(ball: StringName, open := false) -> Texture2D:
	var path := GFX_DIR.path_join("ball_%s%s.png" % [resolve(ball), "_open" if open else ""])
	return load(path) if ResourceLoader.exists(path) else null


## Fotogramas de la hoja (Essentials: cada uno mide alto/2 de ancho; si es más alta que ancha, uno).
static func frame_count(tex: Texture2D) -> int:
	if tex == null or tex.get_width() < tex.get_height():
		return 1
	return maxi(1, tex.get_width() / maxi(1, tex.get_height() / 2))


## Color sólido del Pokémon al salir de la Ball o entrar en ella (getBattlerColorFromPokeBall).
static func battler_color(ball: StringName) -> Color:
	var colors: Dictionary = _table().get("colors", {})
	var c: Array = colors.get(String(ball).to_lower(), colors.get("default", [255, 181, 247]))
	return Color8(int(c[0]), int(c[1]), int(c[2]))


static func _variances(ball: StringName) -> Dictionary:
	var so: Dictionary = _table().get("send_out", {})
	return so.get(String(ball).to_lower(), so.get(String(DEFAULT_BALL), {}))


static func _tone(t: Variant) -> Vector4:
	if not (t is Array) or (t as Array).size() < 3:
		return Vector4.ZERO
	return Vector4(float(t[0]) / 255.0, float(t[1]) / 255.0, float(t[2]) / 255.0, 0.0)


## Una pieza del destello: Sprite2D con el shader de RGSS (para su Tone), oculta hasta que empiece.
static func _piece(parent: Node2D, file: String, at: Vector2, z: int, tone: Vector4) -> Sprite2D:
	var path := GFX_DIR.path_join("ball_burst_%s.png" % file)
	if not ResourceLoader.exists(path):
		path = GFX_DIR.path_join("ball_burst_particle.png")
	var s := Sprite2D.new()
	s.name = "BallBurst"
	s.texture = load(path) if ResourceLoader.exists(path) else null
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.position = at
	s.z_index = z
	s.visible = false
	var m := BattleAnimPlayer.material_for(0)
	m.set_shader_parameter("tone", tone)
	s.material = m
	parent.add_child(s, true)   # nombre legible: BallBurst, BallBurst2...
	return s


## Cambia el tono de `s` de `from` a `to` en `frames` fotogramas, empezando en `start`.
static func _tone_track(tw: Tween, s: Sprite2D, from: Vector4, to: Vector4, start: float, frames: float) -> void:
	var m := s.material as ShaderMaterial
	tw.tween_method(func(v: Vector4) -> void: m.set_shader_parameter("tone", v), from, to,
		maxf(frames, 1.0) / FPS).set_delay(start / FPS)


## Destello de la Ball al abrirse en `at` (coordenadas de `parent`), desde ya. Las piezas se borran
## solas al acabar. `delay` en fotogramas. Devuelve los segundos que dura.
static func play(parent: Node2D, at: Vector2, ball: StringName = DEFAULT_BALL, z := 51, delay := 0,
		rng: RandomNumberGenerator = null) -> float:
	if parent == null or not parent.is_inside_tree():
		return 0.0
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	var id := String(ball).to_lower()
	var v := _variances(ball)
	if v.is_empty():
		return 0.0
	var d := float(delay)
	var f := 1.0 / FPS
	var pieces: Array[Sprite2D] = []
	# Destellos: glare1 es el de abajo (bottom_glare) y glare2 el de arriba (top_glare).
	var glares := [v["bottom_glare"], v["top_glare"]]
	for num in 2:
		var g: Array = glares[num]
		var file := String(g[0])
		var s := _piece(parent, file, at, z + 5 + num, _tone(g[1]))
		s.scale = Vector2.ZERO
		pieces.append(s)
		var tw := s.create_tween().set_parallel()
		tw.tween_callback(s.show).set_delay(d * f)
		var zoom := 2.5 if num == 0 else 2.0
		if file in ["dazzle", "ring3", "web"]:
			zoom = 1.0 if num == 0 else 1.25
		elif num == 0 and file == "whirl":
			zoom = 2.0
		if id == "masterball":
			zoom = 2.5 if num == 0 else 2.0
			tw.tween_property(s, "rotation", deg_to_rad(135.0), 19 * f).set_delay(d * f)
		elif id == "duskball" and num == 0:
			tw.tween_property(s, "rotation", deg_to_rad(270.0), 19 * f).set_delay(d * f)
		tw.tween_property(s, "scale", Vector2.ONE * zoom, GLARE_FADE * f).set_delay(d * f)
		_tone_track(tw, s, _tone(g[1]), _tone(g[2]), d + GLARE_FADE + 3, GLARE_FADE / 2.0)
		tw.tween_property(s, "modulate:a", 0.0, (GLARE_FADE - 2 * num) * f).set_delay((d + GLARE_FADE + 3) * f)
		tw.tween_callback(s.hide).set_delay((d + 19) * f)
	# Rayos: salen a RAY_MIN_RADIUS del centro, girados (el ángulo de RGSS va al revés que el de
	# Godot), con el origen abajo, y se estiran a lo largo.
	var ray_tone: Array = v["ray"]
	for i in NUM_RAYS:
		var angle := rng.randi_range(0, 359)
		var rad := deg_to_rad(angle + 90.0)
		var start_zoom := rng.randi_range(50, 99) / 100.0
		var pos := at + Vector2(RAY_MIN_RADIUS * cos(rad), -RAY_MIN_RADIUS * sin(rad))
		var cherish := id == "cherishball"
		var s := _piece(parent, "ray", pos, z, Vector4.ZERO if cherish else _tone(ray_tone[0]))
		if s.texture != null:
			s.offset = Vector2(0, -s.texture.get_height() / 2.0)   # PictureOrigin::BOTTOM
		s.rotation = -deg_to_rad(angle)
		s.scale = Vector2(2.0, start_zoom)
		s.modulate.a = 0.0
		pieces.append(s)
		var st := d + i / 2
		var tw := s.create_tween().set_parallel()
		tw.tween_callback(s.show).set_delay(st * f)
		tw.tween_property(s, "scale", Vector2(2.0, start_zoom * 6.0), RAY_LIFETIME * f).set_delay(st * f)
		tw.tween_property(s, "modulate:a", 1.0, 2 * f).set_delay(st * f)
		tw.tween_property(s, "modulate:a", 0.0, RAY_FADE * f).set_delay((st + RAY_LIFETIME - RAY_FADE) * f)
		if cherish:
			var m := s.material as ShaderMaterial
			for k in RAY_LIFETIME:
				var t: Vector4 = _tone(CHERISH_RAY_TONES[k % CHERISH_RAY_TONES.size()])
				tw.tween_callback(func() -> void: m.set_shader_parameter("tone", t)).set_delay((st + k) * f)
		else:
			_tone_track(tw, s, _tone(ray_tone[0]), _tone(ray_tone[1]), st + RAY_LIFETIME - RAY_FADE, RAY_FADE)
		tw.tween_callback(s.hide).set_delay((st + RAY_LIFETIME) * f)
	# Partículas: por parejas (la de abajo al 80 % y la de arriba al 60 %), hacia fuera.
	var kinds := [v["bottom_particle"], v["top_particle"]]
	for i in NUM_PARTICLES:
		var st := d + i / 4
		var radius := float(rng.randi_range(PARTICLE_RADIUS_MIN, PARTICLE_RADIUS_MAX - 1))
		var a := deg_to_rad(rng.randi_range(0, 359))
		var to := at + Vector2(radius * cos(a), radius * sin(a))
		for num in 2:
			var k: Array = kinds[num]
			var zoom := (80.0 - num * 20.0) / 100.0
			if String(k[0]) == "ring2":
				zoom /= 2.0
			var s := _piece(parent, String(k[0]), at, z + 10 + num, _tone(k[1]))
			s.scale = Vector2.ONE * zoom
			pieces.append(s)
			var tw := s.create_tween().set_parallel()
			tw.tween_callback(s.show).set_delay(st * f)
			tw.tween_property(s, "position", to, PARTICLE_LIFETIME * f).set_delay(st * f)
			tw.tween_property(s, "scale", Vector2.ONE * 0.1, PARTICLE_LIFETIME * f).set_delay(st * f)
			_tone_track(tw, s, _tone(k[1]), _tone(k[2]), st + PARTICLE_LIFETIME - PARTICLE_FADE, PARTICLE_FADE / 2.0)
			tw.tween_property(s, "modulate:a", 0.0, PARTICLE_FADE * f).set_delay((st + PARTICLE_LIFETIME - PARTICLE_FADE) * f)
			tw.tween_callback(s.hide).set_delay((st + PARTICLE_LIFETIME) * f)
	var total := (d + maxf(DURATION_FRAMES, NUM_PARTICLES / 4 + PARTICLE_LIFETIME) + 1) * f
	var timer := parent.get_tree().create_timer(total)
	timer.timeout.connect(func() -> void:
		for s in pieces:
			if is_instance_valid(s):
				s.queue_free())
	return total
