class_name GameSettings
extends RefCounted
## Ajustes del jugador (la pantalla de Opciones): valen para todas las partidas y se guardan en
## user://settings.cfg, aparte de la partida, para que funcionen también en el menú de inicio.
## Son los de las opciones de Black 2 / White 2 (pokebw2 src/ov140/config_panel.c: velocidad del
## texto, animaciones de combate, sonido estéreo o mono) más los volúmenes, el idioma y la
## pantalla completa.
##
##   GameSettings.value("text_speed")            # 0 lenta, 1 media, 2 rápida
##   GameSettings.set_value("volume_music", 60)  # se aplica al momento
##   GameSettings.save()
##
## Ajustes propios del juego, con lo que hacen al cambiar:
##   GameSettings.define("vibration", true, func(v): Input.vibrate_handheld(100) if v else null)
## La escena de Opciones (scenes/system/options/) enseña los que tenga en su lista.
##
## Volúmenes: buses de audio Music, SFX, Cries y Weather (res://default_bus_layout.tres; si faltan,
## se crean al aplicar). Weather (lluvia, viento, truenos de RpgWeather) va aparte de los efectos y
## empieza a la mitad, porque el clima suena mucho más fuerte que el resto. Un AudioStreamPlayer suena con el volumen de su bus (`bus = &"Music"`).

const PATH := "user://settings.cfg"
const SECTION := "settings"
## Buses de los volúmenes (ajuste -> bus).
const BUSES := {"volume_master": &"Master", "volume_music": &"Music", "volume_sfx": &"SFX", "volume_cries": &"Cries",
	"volume_weather": &"Weather"}
## Caracteres por fotograma de cada velocidad del texto (lenta, media, rápida).
const TEXT_SPEEDS: Array[int] = [1, 2, 4]

## nombre -> valor por defecto. Los ajustes de `define` se añaden aquí.
static var defaults := {
	"text_speed": 1,
	"battle_animations": true,
	"sound_mode": 0,   # 0 estéreo, 1 mono
	"volume_master": 100,
	"volume_music": 80,
	"volume_sfx": 100,
	"volume_cries": 100,
	"volume_weather": 50,
	"language": "",    # "" = el del proyecto (NovaLanguage)
	"fullscreen": false,
}
## nombre -> Callable(valor) que lo aplica (los de `define`).
static var _handlers := {}
static var _values := {}
static var _loaded := false


## Un ajuste propio: su valor por defecto y lo que hace al cambiar (`apply`, opcional).
static func define(name: String, default_value: Variant, apply: Callable = Callable()) -> void:
	defaults[name] = default_value
	if apply.is_valid():
		_handlers[name] = apply


static func value(name: String) -> Variant:
	_ensure_loaded()
	return _values.get(name, defaults.get(name))


## Cambia un ajuste y lo aplica (no lo guarda: save()).
static func set_value(name: String, v: Variant, apply_now := true) -> void:
	_ensure_loaded()
	_values[name] = v
	if apply_now:
		apply(name)


## Todos los valores actuales (para deshacer cambios: restore()).
static func snapshot() -> Dictionary:
	_ensure_loaded()
	var d := {}
	for name in defaults:
		d[name] = value(name)
	return d


static func restore(d: Dictionary) -> void:
	for name in d:
		set_value(name, d[name])


static func reset_to_defaults() -> void:
	_ensure_loaded()
	_values.clear()
	apply_all()


static func save() -> Error:
	var cfg := ConfigFile.new()
	for name in _values:
		cfg.set_value(SECTION, name, _values[name])
	return cfg.save(PATH)


static func load_settings() -> void:
	_loaded = true
	_values.clear()
	var cfg := ConfigFile.new()
	if cfg.load(PATH) == OK and cfg.has_section(SECTION):
		for name in cfg.get_section_keys(SECTION):
			_values[name] = cfg.get_value(SECTION, name)
	apply_all()


## Carga y aplica los ajustes la primera vez (la pantalla de título lo llama al empezar).
static func ensure() -> void:
	_ensure_loaded()


static func apply_all() -> void:
	for name in defaults:
		apply(name)


static func apply(name: String) -> void:
	if Engine.is_editor_hint():   # en el editor no se toca su audio ni su ventana
		return
	var v: Variant = value(name)
	if _handlers.has(name):
		(_handlers[name] as Callable).call(v)
		return
	if BUSES.has(name):
		var idx := bus_index(BUSES[name])
		AudioServer.set_bus_volume_db(idx, linear_to_db(clampf(float(v) / 100.0, 0.0, 1.0)))
		AudioServer.set_bus_mute(idx, int(v) <= 0)
		return
	match name:
		"sound_mode":
			_set_mono(int(v) == 1)
		"language":
			# "" = el de la partida o el del proyecto (NovaLanguage.current()).
			NovaLanguage.load_translations()
			TranslationServer.set_locale(String(v) if String(v) != "" else NovaLanguage.current())
		"fullscreen":
			# Jugando dentro de Nova (NovaEmbed) la ventana real va escondida: no se toca.
			if DisplayServer.get_name() != "headless" and not Engine.has_meta("nova_embed"):
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if v else DisplayServer.WINDOW_MODE_WINDOWED)


## Caracteres que escribe la caja de mensajes en cada fotograma.
static func text_chars_per_tick() -> int:
	return TEXT_SPEEDS[clampi(int(value("text_speed")), 0, TEXT_SPEEDS.size() - 1)]


static func battle_animations() -> bool:
	return bool(value("battle_animations"))


## Índice del bus (lo crea, mandando a Master, si el proyecto no lo tiene).
static func bus_index(bus: StringName) -> int:
	var idx := AudioServer.get_bus_index(bus)
	if idx < 0:
		AudioServer.add_bus()
		idx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, bus)
		AudioServer.set_bus_send(idx, &"Master")
	return idx


## Crea los buses de los volúmenes que falten.
static func ensure_buses() -> void:
	for name in BUSES:
		bus_index(BUSES[name])


## Mono: un AudioEffectStereoEnhance sin lados (pan_pullout 0) en el bus Master.
static func _set_mono(on: bool) -> void:
	var idx := bus_index(&"Master")
	for i in range(AudioServer.get_bus_effect_count(idx) - 1, -1, -1):
		var fx := AudioServer.get_bus_effect(idx, i)
		if fx is AudioEffectStereoEnhance and fx.resource_name == "GameSettingsMono":
			AudioServer.remove_bus_effect(idx, i)
	if on:
		var mono := AudioEffectStereoEnhance.new()
		mono.resource_name = "GameSettingsMono"
		mono.pan_pullout = 0.0
		AudioServer.add_bus_effect(idx, mono)


static func _ensure_loaded() -> void:
	if not _loaded:
		load_settings()
