class_name RpgSeasonBanner
extends CanvasLayer
## El cartel de la estación de Black 2 / White 2 (pokebw2 src/ov035/event_season_banner.c): una
## pantalla negra con el nombre de la estación («Spring», «Summer»...) que aparece desde negro, se
## queda y se va. Si han pasado varias estaciones, enseña cada una por orden (Season_GetNext) hasta
## la nueva; las intermedias duran menos y se van a negro, y la última se funde con el mapa.
##
## Estados (EventSeasonBannerState): INIT, LOAD (carga la estación siguiente), FADE_IN, STAY,
## FADE_OUT y END. Cada estado dura su `duration` + 1 fotogramas (CheckTimerEnd: duration < timer):
##   tipo FIELD (al llegar a un mapa): entrada 10, quieto 60 (30 si es intermedia), salida 20 (10)
##   tipo STANDALONE (al empezar el juego, sin mapa): entrada 30, quieto 120, salida 60
## Velocidad: el de mapa corre con los eventos del mapa, que en B2W2 van a 30 fps (fieldmap.c pone
## GameData_Set30FPSMode y GSYS_Update solo procesa los eventos un fotograma de cada dos); el
## STANDALONE corre sin mapa, a 60 fps. Aquí cada fotograma del cartel son 60 / fps ticks de física.
## Con A (o la acción «ui_accept»), el de mapa se salta: el STAY acaba ya, también el de las
## estaciones que falten (el aviso se queda puesto, como `cancelled` en el original).
##
## Fundidos (UpdateRenderFX*): entrada con brillo de -16 a 0 (desde negro); salida intermedia y
## STANDALONE de 0 a -16 (a negro); salida final del de mapa, mezcla alfa del cartel con el mapa
## (16 - a, a): el mapa aparece debajo.
##
##   var b := RpgSeasonBanner.new(RpgSeason.Season.SUMMER, RpgSeason.Season.AUTUMN)
##   add_child(b); await b.finished

signal finished
## Cambió de estado (state, la estación que se enseña). Para pruebas.
signal state_changed(state: int, season: int)

enum Type { FIELD, STANDALONE }
enum State { INIT, LOAD, FADE_IN, STAY, FADE_OUT, END }

const FPS_FIELD := 30
const FPS_STANDALONE := 60
const PHYSICS_FPS := 60

var type: Type = Type.FIELD
## La estación de la que se parte (se enseña la siguiente) y la última que se enseña.
var start_season := 0
var end_season := 0
## La estación que se enseña ahora.
var season := 0
var state: State = State.INIT
var timer := 0
var duration := 0
var cancelled := false
var done := false
## La lógica avanza sola cada tick de física. En pruebas se puede apagar y llamar a step().
var auto_step := true
## Fotogramas del cartel que lleva (todos los estados) y ticks de física.
var frames := 0
var ticks := 0
## Registro de estados: [estado, estación, fotograma del cartel en que empezó].
var history: Array = []

var _root: Control
var _black: ColorRect
var _picture: TextureRect


## `first`: la primera estación que se enseña (EventSeasonBanner_Create* recibe startSeason y se
## queda con la anterior, porque LOAD pasa a la siguiente). `last`: la última.
func _init(first: int = 0, last: int = 0, banner_type: Type = Type.FIELD) -> void:
	type = banner_type
	start_season = posmod(first, RpgSeason.COUNT)
	end_season = posmod(last, RpgSeason.COUNT)
	season = RpgSeason.previous(start_season)
	name = "SeasonBanner"
	layer = 95
	_build()
	_process_state(State.INIT)


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_black = ColorRect.new()
	_black.color = Color.BLACK
	_black.set_anchors_preset(Control.PRESET_FULL_RECT)
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_black)
	_picture = TextureRect.new()
	_picture.set_anchors_preset(Control.PRESET_FULL_RECT)
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_picture)
	# INIT: la pantalla ya está negra (viene de un fundido a negro o del arranque).
	_set_brightness(-16)


## Fotogramas por segundo del cartel (30 el de mapa, 60 el STANDALONE).
func fps() -> int:
	return FPS_STANDALONE if type == Type.STANDALONE else FPS_FIELD


func _physics_process(_delta: float) -> void:
	if auto_step and not done:
		tick()


## Un tick de física (60 por segundo): el cartel avanza un fotograma cada 60 / fps ticks.
func tick() -> void:
	ticks += 1
	if ticks % maxi(1, PHYSICS_FPS / fps()) == 0:
		step()


## Un fotograma del cartel (EventSeasonBanner_Callback).
func step() -> void:
	if done:
		return
	frames += 1
	match state:
		State.FADE_IN, State.FADE_OUT:
			_update_fx()
		State.END:
			_end()
			return
	if type == Type.FIELD and _accept_pressed():
		cancelled = true
	timer += 1
	var next_state := _next_state()
	if next_state != state:
		_process_state(next_state)


## Salta el cartel (como pulsar A).
func skip() -> void:
	if type == Type.FIELD:
		cancelled = true


func _accept_pressed() -> bool:
	return Input.is_action_just_pressed(&"ui_accept") if InputMap.has_action(&"ui_accept") else false


## EventSeasonBanner_GetUpdatedState
func _next_state() -> State:
	match state:
		State.INIT:
			return State.LOAD
		State.LOAD:
			return State.FADE_IN
		State.FADE_IN:
			if _timer_end():
				return State.STAY
		State.STAY:
			if _timer_end() or cancelled:
				return State.FADE_OUT
		State.FADE_OUT:
			if _timer_end():
				return State.END if season == end_season else State.LOAD
	return state


## EventSeasonBanner_ProcessState
func _process_state(new_state: State) -> void:
	match new_state:
		State.LOAD:
			season = RpgSeason.next(season)
			_picture.texture = RpgSeason.banner_texture(season)
		State.FADE_IN:
			_set_brightness(-16)
			duration = fade_in_time()
		State.STAY:
			duration = stay_time()
		State.FADE_OUT:
			duration = fade_out_time()
	state = new_state
	timer = 0
	history.append([int(new_state), season, frames])
	state_changed.emit(int(new_state), season)


func _timer_end() -> bool:
	return duration < timer


## EventSeasonBanner_GetFadeInTime
func fade_in_time() -> int:
	return 30 if type == Type.STANDALONE else 10


## EventSeasonBanner_GetFadeOutTime
func fade_out_time() -> int:
	if type == Type.STANDALONE:
		return 60
	return 20 if season == end_season else 10


## EventSeasonBanner_GetStayTime
func stay_time() -> int:
	if type == Type.STANDALONE:
		return 120
	return 60 if season == end_season else 30


## EventSeasonBanner_UpdateRenderFX*: los valores del original (enteros de -16 a 16).
func _update_fx() -> void:
	var t := float(timer) / float(maxi(1, duration))
	if state == State.FADE_IN:
		_set_brightness(int(t * 16.0 - 16.0))
	elif type == Type.FIELD and season == end_season:
		# G2x_SetBlendAlpha_(..., 16 - alpha, alpha): el cartel se funde con el mapa de debajo.
		var alpha := int(t * 16.0)
		_set_brightness(0)
		_root.modulate.a = float(16 - alpha) / 16.0
	else:
		_set_brightness(int(0.0 - t * 16.0))


## Brillo del cartel de -16 (negro) a 0 (normal), como G2x_SetBlendBrightness.
func _set_brightness(b: int) -> void:
	var v := float(16 + clampi(b, -16, 0)) / 16.0
	_root.modulate = Color(v, v, v, _root.modulate.a if _root != null else 1.0)


## Opacidad actual del cartel (1 = tapa el mapa) y brillo (0 negro .. 1 normal). Para pruebas.
func opacity() -> float:
	return _root.modulate.a


func brightness() -> float:
	return _root.modulate.r


## EventSeasonBanner_End
func _end() -> void:
	done = true
	_root.visible = false
	finished.emit()
	if is_inside_tree():
		queue_free()


## Fotogramas que dura un cartel entero de `first` a `last` (sin saltarlo): para pruebas y esperas.
static func total_frames(first: int, last: int, banner_type: Type = Type.FIELD) -> int:
	var b := RpgSeasonBanner.new(first, last, banner_type)
	b.auto_step = false
	var n := 0
	while not b.done and n < 100000:
		b.step()
		n += 1
	b.free()
	return n
