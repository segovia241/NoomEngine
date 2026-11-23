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


# ---------------------------------------------------------------------------
# Captura (BallAnimationMixin de Essentials: ballBurstCapture y ballCaptureSuccess)
# ---------------------------------------------------------------------------

## Essentials: BALL_BURST_CAPTURE_BASE_ANGLE / _BASE_RADIUS / _MASTER_BASE_RADIUS.
const CAPTURE_BASE_ANGLE := 270.0
const CAPTURE_BASE_RADIUS := 144.0
const CAPTURE_MASTER_RADIUS := 192.0
const CAPTURE_PARTICLES := 9
const CAPTURE_PARTICLE_FRAMES := 10
const CAPTURE_RING_FRAMES := 5
## Estrellas al atraparlo: BALL_CAPTURE_STAR_OFFSETS, _ZOOMS, _START_ANGLES, _MOVE_ANGLES.
const STAR_OFFSETS := [[0, 74, 52], [0, 62, 28], [0, 74, 48]]
const STAR_ZOOMS := [0.5, 0.5, 0.33]
const STAR_START_ANGLES := [0.0, 345.0, 15.0]
const STAR_MOVE_ANGLES := [144.0, 0.0, 45.0]
const STAR_FRAMES := 12


static func _capture_variances(ball: StringName) -> Dictionary:
	var c: Dictionary = _table().get("capture", {})
	return c.get(String(ball).to_lower(), c.get(String(DEFAULT_BALL), {}))


## Lo que el Pokémon tarda en meterse en la Ball al capturarlo (ballBurstCapture), en fotogramas.
static func capture_frames() -> int:
	return CAPTURE_PARTICLE_FRAMES + CAPTURE_RING_FRAMES


## Destello de la Ball al absorber al Pokémon en un intento de captura (ballBurstCapture), en `at`:
## tres destellos que crecen y se apagan, 9 partículas que salen y 9 parejas que giran y vuelven, la
## telaraña de la Malla Ball y un anillo al final. `delay` en fotogramas. Devuelve los segundos.
static func play_capture(parent: Node2D, at: Vector2, ball: StringName = DEFAULT_BALL, z := 51, delay := 0) -> float:
	if parent == null or not parent.is_inside_tree():
		return 0.0
	var v := _capture_variances(ball)
	if v.is_empty():
		return 0.0
	var id := String(ball).to_lower()
	var d := float(delay)
	var f := 1.0 / FPS
	var pd := float(CAPTURE_PARTICLE_FRAMES)
	var pieces: Array[Sprite2D] = []
	# Destellos: glare1 = bottom_glare, glare2 = middle_glare, glare3 = top_glare.
	var glares := [v["bottom_glare"], v["middle_glare"], v["top_glare"]]
	for num in 3:
		var g: Array = glares[num]
		var s := _piece(parent, String(g[0]), at, z + num, _tone(g[1]))
		s.scale = Vector2.ZERO
		if num > 0 and not (num == 2 and id == "duskball"):
			s.modulate.a = 160.0 / 255.0
		pieces.append(s)
		var zoom := 6.0
		if num == 0:
			zoom = 12.0 if id == "masterball" else (3.5 if id == "duskball" else 6.0)
		elif id == "duskball":
			zoom = 3.5 if num == 1 else 5.0
		elif num == 1:
			zoom = 4.0 if id == "masterball" else 2.5
		else:
			zoom = 8.0 if id == "masterball" else 5.0
		var tw := s.create_tween().set_parallel()
		tw.tween_callback(s.show).set_delay(d * f)
		tw.tween_property(s, "scale", Vector2.ONE * zoom, pd * f).set_delay(d * f)
		_tone_track(tw, s, _tone(g[1]), _tone(g[2]), d, pd)
		var fade := pd / 2.0 if num == 0 or id == "duskball" else floorf(pd / 3.0)
		tw.tween_property(s, "modulate:a", 0.0, fade * f).set_delay((d + pd / 2.0) * f)
		tw.tween_callback(s.hide).set_delay((d + pd) * f)
	# Partículas: una que sale en línea recta y una pareja que da media vuelta y regresa.
	var radius0 := CAPTURE_MASTER_RADIUS if id == "masterball" else CAPTURE_BASE_RADIUS
	var kinds := [v["bottom_particle"], v["top_particle"]]
	for i in CAPTURE_PARTICLES:
		var start_angle := CAPTURE_BASE_ANGLE + i * 360.0 / CAPTURE_PARTICLES
		var off := Vector2(radius0 * cos(deg_to_rad(start_angle)), radius0 * sin(deg_to_rad(start_angle)))
		var p1 := _piece(parent, "particle", at, z + 5, Vector4.ZERO)
		p1.scale = Vector2.ONE * 1.5
		p1.modulate.a = 160.0 / 255.0
		pieces.append(p1)
		var tw1 := p1.create_tween().set_parallel()
		tw1.tween_callback(p1.show).set_delay(d * f)
		tw1.tween_method(func(t: float) -> void:
			p1.position = at + Vector2(off.x, -off.y) * 2.0 * t, 0.0, 1.0, pd * f).set_delay(d * f)
		tw1.tween_property(p1, "scale", Vector2.ZERO, pd * f).set_delay(d * f)
		tw1.tween_property(p1, "modulate:a", 0.0, pd * f).set_delay(d * f)
		tw1.tween_callback(p1.hide).set_delay((d + pd) * f)
		for num in 2:
			var k: Array = kinds[num]
			var file := String(k[0])
			var s := _piece(parent, file, at, z + 10 + num, _tone(k[1]))
			s.scale = Vector2.ONE * (0.5 if id == "nestball" else 0.0)
			if num == 1 and id == "diveball":
				s.modulate.a = 0.5
			pieces.append(s)
			var tw := s.create_tween().set_parallel()
			if not (num == 0 and id == "nestball"):
				tw.tween_callback(s.show).set_delay(d * f)
			# Gira 360/9 grados mientras el radio sube hasta el máximo a mitad y vuelve a 0.
			tw.tween_method(func(t: float) -> void:
				var a := deg_to_rad(start_angle + t * 360.0 / CAPTURE_PARTICLES)
				var prop := t * 2.0 if t <= 0.5 else 2.0 - t * 2.0
				s.position = at + Vector2(radius0 * prop * cos(a), -radius0 * prop * sin(a)), 0.0, 1.0, pd * f).set_delay(d * f)
			var zin := 1.0
			if num == 0 and id == "masterball":
				zin = 2.25
			elif num == 0 and id == "diveball":
				zin = 1.25
			elif file == "particle":
				zin = 0.5 if id == "premierball" else 0.8
			elif file == "ring3":
				zin = 0.5
			elif file in ["dazzle", "ring4", "diamond"]:
				zin = 0.6
			tw.tween_property(s, "scale", Vector2.ONE * zin, pd / 2.0 * f).set_delay(d * f)
			var zout := 0.1 if file in ["particle", "dazzle", "ring3", "ring4", "diamond"] else 0.25
			tw.tween_property(s, "scale", Vector2.ONE * zout, pd / 3.0 * f).set_delay((d + pd * 2.0 / 3.0) * f)
			if id == "premierball":
				tw.tween_property(s, "rotation", deg_to_rad(180.0), pd * f).set_delay(d * f)
			_tone_track(tw, s, _tone(k[1]), _tone(k[2]), d + floorf(pd / 3.0), ceilf(pd / 3.0))
			tw.tween_property(s, "modulate:a", 0.5, 3 * f).set_delay((d + pd - 3) * f)
			tw.tween_callback(s.hide).set_delay((d + pd) * f)
	# Telaraña de la Malla Ball.
	var rd := float(CAPTURE_RING_FRAMES)
	if id == "netball":
		var web := _piece(parent, "web", at, z + 23, _tone([-32, -32, -128]))
		web.scale = Vector2.ONE * 1.2
		web.modulate.a = 0.0
		pieces.append(web)
		var tw := web.create_tween().set_parallel()
		var st := d + pd / 2.0
		tw.tween_callback(web.show).set_delay(st * f)
		tw.tween_property(web, "modulate:a", 160.0 / 255.0, 2 * f).set_delay(st * f)
		var dur := pd + rd - pd / 2.0
		for i in int(dur / 4):
			tw.tween_property(web, "scale", Vector2.ONE * 1.5, 2 * f).set_delay((st + i * 4) * f)
			tw.tween_property(web, "scale", Vector2.ONE * 1.2, 2 * f).set_delay((st + i * 4 + 2) * f)
		tw.tween_property(web, "modulate:a", 0.0, rd * f).set_delay((d + pd) * f)
		tw.tween_callback(web.hide).set_delay((d + pd + rd) * f)
	# Anillo final (empieza a crecer un poco antes).
	var ring_t: Array = v["ring"]
	var ring := _piece(parent, "ring1", at, z + 10, _tone(ring_t[0]))
	ring.scale = Vector2.ZERO
	pieces.append(ring)
	var rtw := ring.create_tween().set_parallel()
	rtw.tween_callback(ring.show).set_delay((d + pd) * f)
	rtw.tween_property(ring, "scale", Vector2.ONE * 1.25, (rd + 2) * f).set_delay((d + pd - 2) * f)
	_tone_track(rtw, ring, _tone(ring_t[0]), _tone(ring_t[1]), d + pd, rd)
	rtw.tween_property(ring, "modulate:a", 0.0, rd * f).set_delay((d + pd) * f)
	rtw.tween_callback(ring.hide).set_delay((d + pd + rd) * f)
	var total := (d + pd + rd + 1) * f
	parent.get_tree().create_timer(total).timeout.connect(func() -> void:
		for s in pieces:
			if is_instance_valid(s):
				s.queue_free())
	return total


## Tres estrellas que salen de la Ball al atraparlo (ballCaptureSuccess, sin el oscurecer de la Ball
## ni el sonido, que hace quien la mueve). `delay` en fotogramas. Devuelve los segundos.
static func play_capture_stars(parent: Node2D, at: Vector2, z := 60, delay := 0) -> float:
	if parent == null or not parent.is_inside_tree():
		return 0.0
	var d := float(delay)
	var f := 1.0 / FPS
	var pieces: Array[Sprite2D] = []
	for i in 3:
		var s := _piece(parent, "star", at, z, Vector4.ZERO)
		s.scale = Vector2.ONE * float(STAR_ZOOMS[i])
		var a0: float = STAR_START_ANGLES[i]
		s.rotation = -deg_to_rad(a0)
		s.modulate.a = 0.0
		pieces.append(s)
		var y: Array = STAR_OFFSETS[i]
		var qa := 2.0 * float(y[2]) - 4.0 * float(y[1])
		var qb := float(y[2]) - qa
		var side := float([-1, 0, 1][i])
		var tw := s.create_tween().set_parallel()
		tw.tween_callback(s.show).set_delay(d * f)
		tw.tween_method(func(t: float) -> void:
			s.position = at + Vector2(side * 72.0 * t, -((qa * t) + qb) * t), 0.0, 1.0, STAR_FRAMES * f).set_delay(d * f)
		if i % 2 == 0:
			tw.tween_property(s, "rotation", -deg_to_rad(a0 + float(STAR_MOVE_ANGLES[i])), STAR_FRAMES * f).set_delay(d * f)
		tw.tween_property(s, "modulate:a", 1.0, 4 * f).set_delay(d * f)
		_tone_track(tw, s, Vector4.ZERO, _tone([0, 0, -96]), d + 3, 3)
		_tone_track(tw, s, _tone([0, 0, -96]), Vector4.ZERO, d + 6, 3)
		tw.tween_property(s, "modulate:a", 0.0, 4 * f).set_delay((d + 8) * f)
	var total := (d + STAR_FRAMES + 1) * f
	parent.get_tree().create_timer(total).timeout.connect(func() -> void:
		for s in pieces:
			if is_instance_valid(s):
				s.queue_free())
	return total
