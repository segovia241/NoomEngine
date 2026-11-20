class_name GenderSelect
extends Control
## Elección de chico o chica de la presentación de Pokémon Black 2 / White 2 (pokebw2 src/ov294:
## IntroCmd_ChooseGender de intro_cmd.c y el modelo de intro_g3d.c).
##
## En B2W2 es un modelo 3D visto con cámara ortográfica: los dos personajes, cada uno delante de
## una banda de cuadros con borde. Aquí son sprites 2D con los gráficos del juego y su animación
## horneada por fotograma (tools/rpg/build_gender_select.py -> graphics/ui/gender_select/ y
## data/intro/gender_select_b2.json). Los fotogramas de la animación de la elección
## (IntroG3d_SetMode / IntroG3d_Animate) son:
##   60  los dos (al abrir y al volver con «No»)        50  el chico delante (la chica, pequeña)
##   70  la chica delante                               0 / 120  el elegido solo, en el centro
##
## Cómo se usa (lo hace NewGameIntro):
##   var gs: GenderSelect = preload("res://scenes/system/gender_select.tscn").instantiate()
##   add_child(gs)
##   await gs.open()                    # animación de apertura (SEQ_SE_OPEN2)
##   var appearance := await gs.choose()   # 0 chico, 1 chica; ya escrito en PlayerData
##   await gs.go_back()                 # si luego dice «No» (IntroCmd_ModelBack) y otra vez choose()
##   await gs.close()
##
## Mandos (como B2W2): ←/→ cambian el que está delante (SEQ_SE_SELECT1), A elige
## (SEQ_SE_DECIDE2); B no hace nada. Toque o clic (añadido: en B2W2 esta elección solo va con la
## cruceta): sobre el que no está delante, lo pone delante; sobre el que está delante, lo elige
## (o a la primera, con `tap_confirms_at_once`).

signal opened
## Ha cambiado el personaje que está delante.
signal preview_changed(appearance: int)
## Se ha elegido (antes de la animación de confirmación).
signal chosen(appearance: int)
signal closed

const BOY := 0
const GIRL := 1
const NODES := [&"band_boy", &"band_girl", &"boy", &"girl"]

@export_group("Gráficos")
## Fondo (BG 3 de la pantalla de arriba). Vacío = transparente (se ve lo que haya detrás).
@export var background: Texture2D = preload("res://graphics/ui/gender_select/background_b2.png")
## Personajes iluminados (delante o elegidos) y apagados (el otro). Cualquier tamaño: se centran
## en su sitio (los de B2W2 son de 128×256 y se ven de cintura para arriba).
@export var boy_texture: Texture2D = preload("res://graphics/ui/gender_select/boy.png")
@export var boy_dim_texture: Texture2D = preload("res://graphics/ui/gender_select/boy_dim.png")
@export var girl_texture: Texture2D = preload("res://graphics/ui/gender_select/girl.png")
@export var girl_dim_texture: Texture2D = preload("res://graphics/ui/gender_select/girl_dim.png")
## Bandas de detrás de cada personaje (su origen está en `animation_data`). Vacías = sin banda.
@export var band_boy_texture: Texture2D = preload("res://graphics/ui/gender_select/band_boy_b2.png")
@export var band_boy_dim_texture: Texture2D = preload("res://graphics/ui/gender_select/band_boy_dim_b2.png")
@export var band_girl_texture: Texture2D = preload("res://graphics/ui/gender_select/band_girl_b2.png")
@export var band_girl_dim_texture: Texture2D = preload("res://graphics/ui/gender_select/band_girl_dim_b2.png")
## Animaciones por fotograma (gender_select_b2.json o _w2.json, de build_gender_select.py).
@export_file("*.json") var animation_data := "res://data/intro/gender_select_b2.json"
## Escala de los píxeles de la DS (la escena es de 320×180 a ×2).
@export var pixel_scale := 2.0
## Dónde cae el centro de la pantalla de la DS, en píxeles de la escena de 320×180. Con y = 96 el
## borde de arriba coincide con el de la DS y se recortan 12 píxeles por abajo.
@export var screen_center := Vector2(160, 96)

@export_group("Tiempos")
## Fotogramas de la DS por fotograma de física (1 = 60 por segundo, como el juego).
@export var speed := 1.0
## Si es false, open() pone a los dos en su sitio sin la animación de apertura.
@export var play_open_animation := true
## Fotogramas de la animación de la elección (IntroG3d_SetMode).
@export var frame_both := 60
@export var frame_boy := 50
@export var frame_girl := 70
@export var frame_boy_chosen := 0
@export var frame_girl_chosen := 120
## Segundos del fundido de close().
@export var fade_time := 0.25

@export_group("Control")
## El que está delante al empezar (B2W2: el chico).
@export_enum("Chico", "Chica") var initial_preview := BOY
## Elegir tocando o haciendo clic sobre un personaje.
@export var allow_touch := true
## Con true, tocar al que no está delante también lo elige (si no, solo lo pone delante).
@export var tap_confirms_at_once := false
## Escribir lo elegido en PlayerData.current.appearance (setTrainerGender de B2W2).
@export var apply_to_player_data := true

@export_group("Sonidos")
@export var sound_open: AudioStream = preload("res://audio/sfx/ui/intro_open.ogg")
@export var sound_move: AudioStream = preload("res://audio/sfx/ui/select.ogg")
@export var sound_decide: AudioStream = preload("res://audio/sfx/ui/intro_decide.ogg")

## El que está delante (0 chico, 1 chica).
var preview := BOY
## Fotograma actual de la animación de la elección.
var frame := 60
## Está esperando a que se elija (cruceta, A o toque).
var waiting := false
var is_open := false

signal _ticked

var _data := {}
var _stage: Node2D
var _sprites := {}
var _sfx: AudioStreamPlayer
var _prev := 0
var _pending := 0
var _tap := -1
var _speed_acc := 0.0


func _ready() -> void:
	RpgInput.ensure_actions()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	_load_data()
	_build()
	_apply("choose", frame_both)
	_set_all_visible(false)


func _load_data() -> void:
	var text := FileAccess.get_file_as_string(animation_data)
	var parsed: Variant = JSON.parse_string(text) if not text.is_empty() else null
	if parsed is Dictionary:
		_data = parsed
	else:
		push_error("GenderSelect: no se pudo leer %s" % animation_data)


func _build() -> void:
	_stage = Node2D.new()
	_stage.name = "Stage"
	_stage.scale = Vector2(pixel_scale, pixel_scale)
	add_child(_stage)
	if background != null:
		var bg := Sprite2D.new()
		bg.name = "Background"
		bg.centered = false
		bg.texture = background
		bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_stage.add_child(bg)
	for n in NODES:
		var s := Sprite2D.new()
		s.name = String(n).to_pascal_case()
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if String(n).begins_with("band"):
			s.centered = false
			var origin: Array = _data.get("bands", {}).get(String(n), {}).get("origin", [0, 0])
			s.offset = -Vector2(origin[0], origin[1])
		_stage.add_child(s)
		_sprites[n] = s
	_sfx = AudioStreamPlayer.new()
	_sfx.bus = &"SFX"
	add_child(_sfx)


func _physics_process(_delta: float) -> void:
	var held := RpgInput.read_held()
	var keys := held & ~_prev
	_prev = held
	if waiting:
		_pending |= keys
	_ticked.emit()


func _input(event: InputEvent) -> void:
	if not waiting or not allow_touch or not is_visible_in_tree():
		return
	var pos := Vector2.INF
	var mb := event as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		pos = mb.position
	var st := event as InputEventScreenTouch
	if st != null and st.pressed and not ProjectSettings.get_setting("input_devices/pointing/emulate_mouse_from_touch", true):
		pos = st.position
	if pos == Vector2.INF:
		return
	var hit := character_at(pos)
	if hit >= 0:
		_tap = hit
		get_viewport().set_input_as_handled()


## Qué personaje hay en `pos` (coordenadas del viewport): primero el que está delante. -1 si ninguno.
func character_at(pos: Vector2) -> int:
	for who in [preview, 1 - preview]:
		if character_rect(who).has_point(pos):
			return who
	return -1


## Rectángulo de un personaje en coordenadas del viewport (para tocarlo).
func character_rect(appearance: int) -> Rect2:
	var s: Sprite2D = _sprites[&"girl" if appearance == GIRL else &"boy"]
	if s.texture == null or not s.visible:
		return Rect2()
	return s.get_global_transform_with_canvas() * s.get_rect()


## Como si se pulsaran estos botones (máscara de RpgInput) mientras espera.
func press(keys: int) -> void:
	_pending |= keys


## Como si se tocara a este personaje mientras espera.
func tap(appearance: int) -> void:
	_tap = appearance


## Animación de apertura (IntroG3d_Open): las bandas entran de los lados y los personajes aparecen.
func open() -> void:
	visible = true
	modulate.a = 1.0
	_set_all_visible(true)
	_play(sound_open)
	var anim: Dictionary = _data.get("open", {})
	if play_open_animation and not anim.is_empty():
		var f := 0.0
		var n := int(anim.get("frames", 1))
		while int(f) < n:
			_apply("open", int(f))
			await _ticked
			f += _step_size()
	_set_frame(frame_both)
	is_open = true
	opened.emit()


## La elección entera (IntroCmd_ChooseGender): pone delante a `initial_preview`, espera a la
## cruceta, A o un toque y hace la animación del elegido. Devuelve 0 (chico) o 1 (chica).
func choose() -> int:
	if not is_open:
		await open()
	# STEP_GENDER_SETUP: desde los dos (60) hasta el que empieza delante.
	preview = initial_preview
	_set_frame(frame_both)
	await _animate_to(_preview_frame(preview))
	preview_changed.emit(preview)
	while true:
		_pending = 0
		_tap = -1
		waiting = true
		await _ticked
		var keys := _pending
		var tapped := _tap
		_pending = 0
		_tap = -1
		var target := -1
		var confirm := false
		if tapped >= 0:
			if tapped == preview:
				confirm = true
			else:
				target = tapped
				confirm = tap_confirms_at_once
		elif keys & RpgInput.RIGHT and preview != GIRL:
			target = GIRL
		elif keys & RpgInput.LEFT and preview != BOY:
			target = BOY
		elif keys & RpgInput.A:
			confirm = true
		if target >= 0:
			# IntroG3d_SetMode(PREVIEW_*): salta al fotograma del otro y anima hasta el suyo.
			waiting = false
			_play(sound_move)
			_set_frame(_preview_frame(preview))
			preview = target
			preview_changed.emit(preview)
			await _animate_to(_preview_frame(preview))
		if confirm:
			break
	waiting = false
	_play(sound_decide)
	if apply_to_player_data and PlayerData.current != null:
		PlayerData.current.appearance = preview
	chosen.emit(preview)
	# STEP_GENDER_SET: CONFIRM_MALE va de 50 a 0; CONFIRM_FEMALE de 70 a 120.
	_set_frame(_preview_frame(preview))
	await _animate_to(frame_girl_chosen if preview == GIRL else frame_boy_chosen)
	return preview


## Vuelve a los dos (IntroCmd_ModelBack, tras decir «No»). Luego se llama otra vez a choose().
func go_back() -> void:
	waiting = false
	await _animate_to(frame_both)


## Fundido de salida.
func close() -> void:
	waiting = false
	if fade_time > 0.0:
		var tw := create_tween()
		tw.tween_property(self, "modulate:a", 0.0, fade_time)
		await tw.finished
	visible = false
	is_open = false
	closed.emit()


func _preview_frame(who: int) -> int:
	return frame_girl if who == GIRL else frame_boy


func _step_size() -> float:
	_speed_acc += maxf(speed, 0.01)
	var n := floori(_speed_acc)
	_speed_acc -= n
	return float(n)


## Avanza de fotograma en fotograma (uno por fotograma de física con speed = 1) hasta `target`.
func _animate_to(target: int) -> void:
	while frame != target:
		await _ticked
		var n := int(_step_size())
		for i in n:
			if frame == target:
				break
			frame += 1 if target > frame else -1
		_apply("choose", frame)


func _set_frame(f: int) -> void:
	frame = f
	_apply("choose", f)


## Pone cada pieza como en el fotograma `f` de la animación `anim` ("open" o "choose").
func _apply(anim: String, f: int) -> void:
	var a: Dictionary = _data.get(anim, {})
	var nodes: Dictionary = a.get("nodes", {})
	for n in NODES:
		var s: Sprite2D = _sprites.get(n)
		var tr: Dictionary = nodes.get(String(n), {})
		if s == null or tr.is_empty():
			continue
		var x: Array = tr["x"]
		var i := clampi(f, 0, x.size() - 1)
		s.position = screen_center + Vector2(float(x[i]), float(tr["y"][i]))
		s.scale = Vector2(float(tr["sx"][i]), float(tr["sy"][i]))
		s.modulate.a = float(tr["alpha"][i])
		s.texture = _texture_for(n, bool(tr["lit"][i]))


func _texture_for(n: StringName, lit: bool) -> Texture2D:
	match n:
		&"boy":
			return boy_texture if lit or boy_dim_texture == null else boy_dim_texture
		&"girl":
			return girl_texture if lit or girl_dim_texture == null else girl_dim_texture
		&"band_boy":
			return band_boy_texture if lit or band_boy_dim_texture == null else band_boy_dim_texture
		&"band_girl":
			return band_girl_texture if lit or band_girl_dim_texture == null else band_girl_dim_texture
	return null


func _set_all_visible(v: bool) -> void:
	for n in _sprites:
		(_sprites[n] as Sprite2D).visible = v


func _play(stream: AudioStream) -> void:
	if stream != null and _sfx != null:
		_sfx.stream = stream
		_sfx.play()
