class_name RpgWeather
extends Node
## Clima del mapa, con los de Black 2 / White 2 (pokebw2 include/system/zone_weather.h y los
## efectos de src/ov075 a ov078). RpgMap lo crea (refresh_weather) con su `weather` o el que se
## fuerce en el menú DEBUG > Clima (flag weather_override; weather_intensity, la intensidad).
##
## Cada clima son partículas en el mundo (píxeles nítidos, ancladas al mapa, alrededor de la
## cámara) y una capa de pantalla (weather_overlay.gdshader: oscuridad, tinte, niebla, vetas de
## viento, relámpagos) por encima del mapa y por debajo de los textos:
##   RAIN          lluvia: gotas inclinadas que salpican en el suelo                (B2W2 2)
##   THUNDERSTORM  tormenta: más lluvia, el cielo se oscurece y caen relámpagos       (B2W2 6)
##   GUSTY_RAIN    lluvia con ráfagas: calma y luego ráfagas de viento que la tumban  (B2W2 7)
##   SNOW          nieve: copos que caen meciéndose                                  (B2W2 1)
##   FLUTTER       copos grandes que revolotean                                      (B2W2 5)
##   BLIZZARD      ventisca: copos que cruzan rápido sobre una bruma que se desplaza  (B2W2 4)
##   DIAMOND_DUST  polvo de diamante: destellos que flotan                           (B2W2 8)
##   SANDSTORM     tormenta de arena: granos desde la izquierda, ciclo de 320 fotogramas (B2W2 3)
##   FOG           niebla blanco rosada que se desplaza (climas de tinte, 0x7f5f)      (B2W2 9-14)
## Sonidos (los de pokebw2 src/ov076/weather_rain.c; tools/rpg/build_weather_sounds.py los
## convierte a res://audio/sfx/weather/): lluvia en bucle (SEQ_SE_FLD_31), lluvia fuerte de la
## tormenta (SEQ_SE_FLD_32), truenos con cada relámpago (SEQ_SE_FLD_33) y la ráfaga de viento
## (SEQ_SE_FLD_99). Nieve, arena y niebla no suenan, como en B2W2 (y en pokeemerald). Se cambian
## en `sounds` (Kind -> AudioStream en bucle), `thunder_sounds` y `gust_sound`.
##
## Modo pantalla: en un mapa sin Camera2D (el 3D, Mapa3DBW2) las partículas van en su propia capa
## (CanvasLayer con la transformación que haría la cámara) y el centro y el zoom los da el mapa con
## `centro_clima()` (el punto del mundo en el centro de la pantalla, en píxeles) y `zoom_clima()`.

signal weather_changed(kind: Kind)
signal lightning

enum Kind { CLEAR, RAIN, THUNDERSTORM, GUSTY_RAIN, SNOW, FLUTTER, BLIZZARD, DIAMOND_DUST, SANDSTORM, FOG, SUNNY }

## Bus de audio de los sonidos del clima (GameSettings "volume_weather").
const WEATHER_BUS := &"Weather"
const NAMES := {
	Kind.CLEAR: "Despejado", Kind.RAIN: "Lluvia", Kind.THUNDERSTORM: "Tormenta eléctrica",
	Kind.GUSTY_RAIN: "Lluvia con ráfagas", Kind.SNOW: "Nieve", Kind.FLUTTER: "Copos revoloteantes",
	Kind.BLIZZARD: "Ventisca", Kind.DIAMOND_DUST: "Polvo de diamante", Kind.SANDSTORM: "Tormenta de arena",
	Kind.FOG: "Niebla", Kind.SUNNY: "Sol intenso",
}
## Clima de B2W2 de cada uno (WEATHER_*; el sol intenso es el de pokeemerald).
const B2W2 := {
	Kind.CLEAR: "SUNNY", Kind.RAIN: "RAIN", Kind.THUNDERSTORM: "THUNDERSTORM", Kind.GUSTY_RAIN: "GUSTY_RAIN",
	Kind.SNOW: "FLAKE", Kind.FLUTTER: "FLUTTER", Kind.BLIZZARD: "BLIZZARD", Kind.DIAMOND_DUST: "DIAMOND_DUST",
	Kind.SANDSTORM: "SANDSTORM", Kind.FOG: "TINT", Kind.SUNNY: "DROUGHT (de pokeemerald; B2W2 no lo tiene)",
}
const OVERLAY_SHADER := "res://addons/nova_rpg/weather/weather_overlay.gdshader"

const SOUND_DIR := "res://audio/sfx/weather"

## Sonido de ambiente por clima (Kind -> AudioStream, en bucle). Vacío: los de B2W2.
var sounds: Dictionary = {}
## Truenos (uno al azar con cada relámpago).
var thunder_sounds: Array = []
## Ráfaga de viento (lluvia con ráfagas).
var gust_sound: AudioStream
var _gusting := false

## El mapa: un RpgMap (sigue su Camera2D) o uno que tenga centro_clima() y zoom_clima() (modo pantalla).
var map: Node
var kind: Kind = Kind.CLEAR
## 0..1
var intensity := 1.0

var _layer: CanvasLayer
## Modo pantalla: la capa de las partículas (hace de cámara).
var _world_layer: CanvasLayer
var _overlay: ColorRect
var _mat: ShaderMaterial
var _main: CPUParticles2D
var _extra: CPUParticles2D
var _ambience: AudioStreamPlayer
var _thunder: AudioStreamPlayer
var _gust: AudioStreamPlayer
var _t := 0.0
var _next_lightning := 0.0
var _flash_tween: Tween
var _overlay_tween: Tween
var _ambience_tween: Tween
## Brillo del sol intenso (sin el latido); lo anima el fundido.
var _sun_level := 0.0


func _init(m: Node = null) -> void:
	map = m
	name = "Weather"


func _ready() -> void:
	if sounds.is_empty():
		var rain := _sound("rain")
		var heavy := _sound("rain_heavy")
		sounds = {Kind.RAIN: rain, Kind.GUSTY_RAIN: rain, Kind.THUNDERSTORM: heavy if heavy != null else rain}
	if thunder_sounds.is_empty():
		thunder_sounds = [_sound("thunder"), _sound("thunder_far")].filter(func(x): return x != null)
	if gust_sound == null:
		gust_sound = _sound("gust")
	_layer = CanvasLayer.new()
	_layer.name = "WeatherLayer"
	_layer.layer = 7   # sobre el mapa y sus shaders (5, 6), bajo los textos (10)
	add_child(_layer)
	_overlay = ColorRect.new()
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_mat = ShaderMaterial.new()
	_mat.shader = load(OVERLAY_SHADER)
	_overlay.material = _mat
	_layer.add_child(_overlay)
	if screen_mode():
		_world_layer = CanvasLayer.new()
		_world_layer.name = "WeatherWorld"
		_world_layer.layer = 6   # bajo la capa de pantalla, como las partículas del 2D bajo ella
		add_child(_world_layer)
	# Su propio bus (volumen «CLIMA» de las Opciones, aparte de los efectos); se crea si falta.
	GameSettings.bus_index(WEATHER_BUS)
	_ambience = AudioStreamPlayer.new()
	_ambience.bus = WEATHER_BUS
	add_child(_ambience)
	_thunder = AudioStreamPlayer.new()
	_thunder.bus = WEATHER_BUS
	add_child(_thunder)
	_gust = AudioStreamPlayer.new()
	_gust.bus = WEATHER_BUS
	add_child(_gust)


## ¿Modo pantalla? (el mapa no tiene Camera2D y da centro_clima / zoom_clima: el 3D).
func screen_mode() -> bool:
	return map != null and is_instance_valid(map) and not (map.get("camera") is Camera2D) \
		and map.has_method("centro_clima") and map.has_method("zoom_clima")


## Dónde van las partículas: en el 2D, aquí (en el lienzo del mapa, con su cámara); en modo
## pantalla, en su capa.
func particle_parent() -> Node:
	return _world_layer if _world_layer != null else self


static func _sound(name: String) -> AudioStream:
	var p := SOUND_DIR.path_join(name + ".ogg")
	return load(p) if ResourceLoader.exists(p) else null


## Pone un clima (`amount`: intensidad 0..1). Con `fade` (segundos), del que había al nuevo con un
## fundido: las partículas viejas dejan de salir y se desvanecen mientras aparecen las nuevas, la
## capa de pantalla pasa poco a poco a la del nuevo clima y el sonido de ambiente se funde.
func set_weather(k: Kind, amount: float = 1.0, fade: float = 0.0) -> void:
	if not is_node_ready():
		await ready
	var changed := k != kind
	kind = k
	intensity = clampf(amount, 0.0, 1.0)
	var old: Array = [_main, _extra].filter(func(p): return p != null)
	_main = null
	_extra = null
	_make_particles(kind, intensity)
	for p in old:
		_retire(p, fade)
	for p in [_main, _extra]:
		if p != null:
			particle_parent().add_child(p)
			if fade > 0.0:
				p.modulate.a = 0.0
				create_tween().tween_property(p, "modulate:a", 1.0, fade)
	_apply_overlay(_overlay_params(kind, intensity), fade)
	_set_ambience(sounds.get(kind), fade if changed else 0.0)
	_process(0.0)
	weather_changed.emit(kind)


## Las partículas de un clima (_main y _extra), sin añadir.
func _make_particles(k: Kind, f: float) -> void:
	match k:
		Kind.RAIN:
			_main = _rain(int(300 * f), 400.0, 0.25)
			_extra = _splashes(int(90 * f))
		Kind.THUNDERSTORM:
			_main = _rain(int(340 * f), 520.0, 0.35)
			_extra = _splashes(int(110 * f))
			_next_lightning = randf_range(2.0, 5.0)
		Kind.GUSTY_RAIN:
			_main = _rain(int(340 * f), 440.0, 0.3)
			_extra = _splashes(int(100 * f))
		Kind.SNOW:
			_main = _flakes(int(130 * f), _dot(3, Color(1, 1, 1, 0.95)), Vector2(0.1, 1), 16.0, 30.0, 18.0, 6.5)
		Kind.FLUTTER:
			_main = _flakes(int(70 * f), _dot(4, Color(1, 1, 1, 0.9)), Vector2(0.05, 1), 8.0, 18.0, 36.0, 9.0)
			_main.angular_velocity_min = -90.0
			_main.angular_velocity_max = 90.0
		Kind.BLIZZARD:
			_main = _flakes(int(420 * f), _dot(2, Color(1, 1, 1, 0.95)), Vector2(1, 0.35), 150.0, 230.0, 10.0, 2.4)
			_from_left(_main)
		Kind.DIAMOND_DUST:
			_main = _flakes(int(60 * f), _sparkle(), Vector2(0.2, 1), 3.0, 9.0, 10.0, 5.0)
			var ramp := Gradient.new()
			ramp.set_color(0, Color(1, 1, 1, 0))
			ramp.set_color(1, Color(0.8, 0.95, 1, 0))
			for i in 7:
				ramp.add_point(0.1 + i * 0.12, Color(1, 1, 1, 1.0) if i % 2 == 0 else Color(0.7, 0.9, 1, 0.2))
			_main.color_ramp = ramp
		Kind.SANDSTORM:
			_main = _flakes(int(260 * f), _grain(), Vector2(1, 0.08), 70.0, 160.0, 4.0, 4.5)
			_from_left(_main)


## Los valores de la capa de pantalla de un clima (los que no dice, a 0).
func _overlay_params(k: Kind, f: float) -> Dictionary:
	var d := {"darken": 0.0, "tint": Color(1, 1, 1, 0), "fog_amount": 0.0, "streaks": 0.0, "sun_glow": 0.0}
	match k:
		Kind.RAIN:
			d["darken"] = 0.26 * f
			d["darken_color"] = Color(0.08, 0.1, 0.2)
		Kind.THUNDERSTORM:
			d["darken"] = 0.38 * f
			d["darken_color"] = Color(0.04, 0.05, 0.13)
		Kind.GUSTY_RAIN:
			d["darken"] = 0.3 * f
			d["darken_color"] = Color(0.08, 0.1, 0.18)
			d["streaks"] = 0.12 * f
			d["streak_color"] = Color(0.8, 0.85, 0.95)
		Kind.SNOW:
			d["tint"] = Color(0.85, 0.92, 1.0, 0.1 * f)
		Kind.FLUTTER:
			d["tint"] = Color(0.9, 0.94, 1.0, 0.08 * f)
		Kind.BLIZZARD:
			d["fog_amount"] = 0.32 * f
			d["fog_color"] = Color(0.92, 0.95, 1.0)
			d["fog_speed"] = Vector2(140, 30)
			d["streaks"] = 0.25 * f
			d["streak_color"] = Color(1, 1, 1)
			d["streak_speed"] = 320.0
		Kind.DIAMOND_DUST:
			d["tint"] = Color(0.8, 0.9, 1.0, 0.1 * f)
		Kind.SANDSTORM:
			d["tint"] = Color(0.85, 0.68, 0.42, 0.22 * f)
			d["fog_amount"] = 0.25 * f
			d["fog_color"] = Color(0.86, 0.7, 0.45)
			d["fog_speed"] = Vector2(35, 4)
			d["streaks"] = 0.22 * f
			d["streak_color"] = Color(0.9, 0.75, 0.5)
			d["streak_speed"] = 90.0
		Kind.FOG:
			# B2W2 (climas de tinte): blanco rosado (0x7f5f) a nivel 8 de 16.
			d["tint"] = Color(1.0, 0.86, 1.0, 0.18 * f)
			d["fog_amount"] = 0.42 * f
			d["fog_color"] = Color(1.0, 0.92, 0.98)
			d["fog_speed"] = Vector2(8, 3)
		Kind.SUNNY:
			# WEATHER_DROUGHT de pokeemerald: la pantalla se aclara hacia un blanco cálido
			# (BLDCNT_EFFECT_LIGHTEN), en 6 escalones, y luego late (DroughtStateRun).
			d["sun_glow"] = 0.16 * f
			d["sun_color"] = Color(1.0, 0.93, 0.72)
			d["tint"] = Color(1.0, 0.82, 0.45, 0.06 * f)
	return d


## Pone los valores de la capa de pantalla, de golpe o con un fundido de `fade` segundos. Los
## colores de un efecto que se apaga se quedan como estaban (para que no cambien de tono al irse).
func _apply_overlay(d: Dictionary, fade: float) -> void:
	if _overlay_tween != null and _overlay_tween.is_valid():
		_overlay_tween.kill()
	_overlay_tween = create_tween().set_parallel(true) if fade > 0.0 else null
	var tweened := 0
	for key in d:
		var v: Variant = d[key]
		if key == "sun_glow":
			if _overlay_tween != null:
				_overlay_tween.tween_property(self, "_sun_level", float(v), fade)
				tweened += 1
			else:
				_sun_level = float(v)
			continue
		if v is Vector2 or (v is float and key.ends_with("speed")):
			_mat.set_shader_parameter(key, v)
			continue
		if _overlay_tween != null:
			tween_shader_parameter(_overlay_tween, _mat, key, v, fade)
			tweened += 1
		else:
			_mat.set_shader_parameter(key, v)
	# Un Tween sin nada que animar da error al arrancar.
	if _overlay_tween != null and tweened == 0:
		_overlay_tween.kill()
		_overlay_tween = null


## Anima un parámetro de shader con un Tween. No vale tween_property(mat, "shader_parameter/x"):
## en el juego (sin el inspector) el ShaderMaterial no conoce esas propiedades hasta que se ponen,
## y el Tween falla («The tweened property ... does not exist»). Empieza en su valor actual o, si
## nunca se puso, en el del shader.
static func tween_shader_parameter(tw: Tween, mat: ShaderMaterial, key: String, to: Variant, duration: float) -> void:
	var from: Variant = mat.get_shader_parameter(key)
	if from == null and mat.shader != null:
		from = RenderingServer.shader_get_parameter_default(mat.shader.get_rid(), key)
	if from == null or typeof(from) != typeof(to):
		from = to if from == null else type_convert(from, typeof(to))
	tw.tween_method(func(x: Variant) -> void: mat.set_shader_parameter(key, x), from, to, duration)


## Partículas del clima que se va: dejan de salir y se desvanecen (o se quitan de golpe).
func _retire(p: CPUParticles2D, fade: float) -> void:
	if fade <= 0.0 or not is_instance_valid(p):
		p.queue_free()
		return
	p.emitting = false
	var tw := create_tween()
	tw.tween_property(p, "modulate:a", 0.0, fade)
	tw.tween_callback(p.queue_free)


## Sonido de ambiente: si cambia, el viejo baja y el nuevo sube (`fade` segundos).
func _set_ambience(stream: AudioStream, fade: float) -> void:
	if _ambience_tween != null and _ambience_tween.is_valid():
		_ambience_tween.kill()
	var target := linear_to_db(maxf(0.05, intensity))
	if stream == _ambience.stream and _ambience.playing:
		_ambience.volume_db = target
		return
	if stream != null and "loop" in stream:
		stream.loop = true
	if fade <= 0.0:
		_ambience.stream = stream
		if stream != null:
			_ambience.volume_db = target
			_ambience.play()
		else:
			_ambience.stop()
		return
	_ambience_tween = create_tween()
	if _ambience.playing:
		_ambience_tween.tween_property(_ambience, "volume_db", -50.0, fade * 0.5)
	_ambience_tween.tween_callback(func() -> void:
		_ambience.stream = stream
		if stream == null:
			_ambience.stop()
			return
		_ambience.volume_db = -50.0
		_ambience.play())
	if stream != null:
		_ambience_tween.tween_property(_ambience, "volume_db", target, fade * 0.5)


## ¿Tapa el sol? (para apagar los rayos de sol del acabado del mapa)
func blocks_sun() -> bool:
	return kind != Kind.CLEAR and kind != Kind.DIAMOND_DUST and kind != Kind.SUNNY


func _process(delta: float) -> void:
	if map == null or not is_instance_valid(map):
		return
	var vs := get_viewport().get_visible_rect().size
	var center: Vector2
	var zoom: float
	var cam := map.get("camera") as Camera2D
	if cam != null:
		center = cam.get_screen_center_position()
		zoom = cam.zoom.x
	elif _world_layer != null:
		center = map.call("centro_clima")
		zoom = maxf(0.01, float(map.call("zoom_clima")))
		_world_layer.transform = Transform2D(0.0, Vector2(zoom, zoom), 0.0, vs / 2.0 - center * zoom)
	else:
		return
	_t += delta
	_mat.set_shader_parameter("world_center", center)
	_mat.set_shader_parameter("world_zoom", zoom)
	_mat.set_shader_parameter("screen_size", vs)
	var half := vs / zoom / 2.0
	if _main != null:
		if _main.has_meta("from_left"):
			_main.global_position = center + Vector2(-half.x - 30, -20)
		else:
			_main.global_position = center + Vector2(-half.x * 0.3, -half.y - 20)
	if _extra != null:
		_extra.global_position = center
	# Sol intenso: late como DroughtStateRun (seno, ~43 fotogramas por vuelta).
	_mat.set_shader_parameter("sun_glow", _sun_level * (1.0 + 0.22 * sin(_t * TAU / (128.0 / 3.0 / 60.0))))
	match kind:
		Kind.THUNDERSTORM:
			_next_lightning -= delta
			if _next_lightning <= 0.0:
				strike()
				_next_lightning = randf_range(3.0, 9.0)
		Kind.GUSTY_RAIN:
			# Calma y ráfaga (B2W2 7): la lluvia se tumba y se acelera.
			var gust := clampf(sin(_t * 0.9) * 1.4, 0.0, 1.0)
			# Al empezar cada ráfaga, el viento (SEQ_SE_FLD_99).
			if gust > 0.05 and not _gusting and gust_sound != null:
				_gust.stream = gust_sound
				_gust.play()
			_gusting = gust > 0.05
			_main.direction = Vector2(0.25 + gust * 1.1, 1.0)
			_main.initial_velocity_min = 420.0 + gust * 220.0
			_main.initial_velocity_max = 480.0 + gust * 260.0
			_mat.set_shader_parameter("streaks", (0.05 + gust * 0.25) * intensity)
		Kind.SANDSTORM:
			# B2W2 3: la velocidad cambia con un ciclo de 320 fotogramas.
			var cyc := 0.5 + 0.5 * sin(_t * TAU / (320.0 / 60.0))
			_main.initial_velocity_min = 70.0 + cyc * 50.0
			_main.initial_velocity_max = 120.0 + cyc * 80.0
			_mat.set_shader_parameter("streak_speed", 70.0 + cyc * 50.0)


## Un relámpago: dos destellos y, poco después, el trueno.
func strike() -> void:
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	_flash_tween = create_tween()
	var set_flash := func(v: float) -> void: _mat.set_shader_parameter("flash", v)
	_flash_tween.tween_method(set_flash, 0.0, 0.75, 0.04)
	_flash_tween.tween_method(set_flash, 0.75, 0.1, 0.08)
	_flash_tween.tween_method(set_flash, 0.1, 0.85, 0.04)
	_flash_tween.tween_method(set_flash, 0.85, 0.0, 0.35)
	if not thunder_sounds.is_empty():
		# El trueno llega un poco después del destello (más tarde si es lejano).
		_thunder.stream = thunder_sounds.pick_random()
		_flash_tween.tween_interval(randf_range(0.05, 0.6))
		_flash_tween.tween_callback(_thunder.play)
	lightning.emit()


# ---------------------------------------------------------------------------
# Partículas (en el mundo, píxeles nítidos)
# ---------------------------------------------------------------------------

func _base(amount: int, tex: Texture2D, life: float) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = "WeatherParticles"
	p.set_meta("weather", true)
	p.amount = maxi(1, amount)
	p.lifetime = life
	p.preprocess = life
	p.local_coords = false
	p.texture = tex
	p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	p.z_as_relative = false
	p.z_index = 3950
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.gravity = Vector2.ZERO
	return p


func _rain(amount: int, speed: float, slant: float) -> CPUParticles2D:
	var p := _base(amount, _drop(), 0.7)
	p.emission_rect_extents = Vector2(260, 6)
	p.direction = Vector2(slant, 1)
	p.spread = 2.0
	p.initial_velocity_min = speed * 0.9
	p.initial_velocity_max = speed * 1.1
	p.particle_flag_align_y = true
	return p


func _splashes(amount: int) -> CPUParticles2D:
	var p := _base(amount, _ring(), 0.3)
	p.preprocess = 0.0
	p.emission_rect_extents = Vector2(190, 110)
	p.initial_velocity_min = 0.0
	p.initial_velocity_max = 0.0
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.2
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.85, 0.92, 1, 0.8))
	ramp.set_color(1, Color(0.85, 0.92, 1, 0))
	p.color_ramp = ramp
	return p


func _flakes(amount: int, tex: Texture2D, dir: Vector2, vmin: float, vmax: float, sway: float, life: float) -> CPUParticles2D:
	var p := _base(amount, tex, life)
	p.emission_rect_extents = Vector2(260, 10)
	p.direction = dir
	p.spread = 12.0
	p.initial_velocity_min = vmin
	p.initial_velocity_max = vmax
	p.tangential_accel_min = -sway
	p.tangential_accel_max = sway
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.2
	return p


## Partículas que entran por la izquierda (ventisca, arena).
func _from_left(p: CPUParticles2D) -> void:
	p.set_meta("from_left", true)
	p.emission_rect_extents = Vector2(6, 150)


static func _img_tex(w: int, h: int, paint: Callable) -> Texture2D:
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	paint.call(img)
	return ImageTexture.create_from_image(img)


static func _drop() -> Texture2D:
	# Veta de 1 × 9 px, más opaca abajo (la cabeza de la gota).
	return _img_tex(1, 9, func(img: Image) -> void:
		for y in 9:
			img.set_pixel(0, y, Color(0.92, 0.96, 1.0, 0.35 + 0.075 * y)))


static func _ring() -> Texture2D:
	return _img_tex(5, 3, func(img: Image) -> void:
		for x in [1, 2, 3]:
			img.set_pixel(x, 0, Color(1, 1, 1, 0.8))
			img.set_pixel(x, 2, Color(1, 1, 1, 0.8))
		img.set_pixel(0, 1, Color(1, 1, 1, 0.8))
		img.set_pixel(4, 1, Color(1, 1, 1, 0.8)))


static func _dot(size: int, c: Color) -> Texture2D:
	return _img_tex(size, size, func(img: Image) -> void:
		for y in size:
			for x in size:
				var corner := (x == 0 or x == size - 1) and (y == 0 or y == size - 1)
				if not corner or size <= 2:
					img.set_pixel(x, y, c))


static func _sparkle() -> Texture2D:
	return _img_tex(5, 5, func(img: Image) -> void:
		for i in 5:
			img.set_pixel(2, i, Color(1, 1, 1, 0.9 if i == 2 else 0.6))
			img.set_pixel(i, 2, Color(1, 1, 1, 0.9 if i == 2 else 0.6)))


static func _grain() -> Texture2D:
	return _img_tex(2, 1, func(img: Image) -> void:
		img.set_pixel(0, 0, Color(0.95, 0.82, 0.55, 0.9))
		img.set_pixel(1, 0, Color(0.85, 0.7, 0.45, 0.7)))
