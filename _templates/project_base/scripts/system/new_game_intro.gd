class_name NewGameIntro
extends Control
## Nueva partida: la presentación del profesor, hecha como en Black 2 / White 2 (pokebw2
## src/ov294: los guiones de intro_script.c que ejecuta intro_cmd.c) pero con contenido propio de
## la plantilla. Es una **secuencia de pasos** (`steps`) que se edita en el inspector de
## scenes/system/new_game_intro.tscn: cada paso es un recurso (IntroStepFade, IntroStepMusic,
## IntroStepWait, IntroStepMessage, IntroStepProfessor, IntroStepPokemon, IntroStepSound,
## IntroStepGender, IntroStepName, IntroStepScene, IntroStepFinish, o uno tuyo que herede de
## NewGameIntroStep) con sus parámetros; se pueden quitar, desactivar (`enabled`), reordenar o
## sustituir por una escena propia (IntroStepScene). Uso: docs/NEW_GAME_INTRO.md; cómo es en B2W2:
## docs/guia_claude/12_presentacion_profesor.md.
##
## La secuencia por defecto sigue la de B2W2: fundido desde negro, la música sube, el profesor
## saluda, se aparta, saca a su Pokémon de la Poké Ball (vuelo, golpe, destello, caída y grito),
## habla, el Pokémon se va, el profesor vuelve y se va, chico o chica (GenderSelect), nombre
## (NameInputScreen) entre fundidos a negro, despedida y fundido final con la música bajando.
##
## Escribe `PlayerData.current.player_name` y `.appearance` (0 chico, 1 chica). `start()` es la
## secuencia entera (la lanza _ready; la usan las pruebas). Todo lo que suena y los efectos se
## apuntan en `events` (y salen por las señales) para poder comprobar el orden.

signal finished
signal step_started(index: int, step: NewGameIntroStep)
signal step_finished(index: int, step: NewGameIntroStep)
## Ha sonado un efecto o un grito.
signal sound_played(stream: AudioStream)
## Ha cambiado la música (`action`: "poner" o "bajar").
signal music_changed(track: RpgMusicTrack, action: String)
## Cualquier cosa apuntada en `events`.
signal event_logged(text: String)

## La secuencia. Vacía = solo escribe el nombre por defecto y sigue a `next_scene`.
@export var steps: Array[NewGameIntroStep] = []
## Escena a la que va al acabar (el mapa de inicio): Ciudad Hiún en 3D (Mapa3DBW2), delante de la
## casa del jugador (la casilla de llegada de data/mapas3d/aspertia_city.json). Para empezar en un
## mapa 2D, p. ej. res://scenes/maps/map_test.tscn.
@export_file("*.tscn") var next_scene := "res://scenes/maps3d/aspertia_city.tscn"
@export var default_name := "Jugador"
## Si es false no cambia de escena al acabar (pruebas).
@export var change_scene := true
## Fotogramas de la DS por fotograma de física (1 = 60 por segundo, como el juego; 2 = el doble de
## rápido).
@export var speed := 1.0

@export_group("Profesor")
## El sprite del profesor. Ponle el tuyo: una imagen suelta o una hoja de `professor_hframes` ×
## `professor_vframes` fotogramas. El de la plantilla es un hueco (el personaje de prueba).
@export var professor_texture: Texture2D = preload("res://graphics/characters/pokedestiny/test_player_ow_b.png")
@export var professor_hframes := 3
@export var professor_vframes := 4
## Fotograma quieto y el que alterna con él mientras habla, cada 6 fotogramas (IntroCmd_Talk de
## B2W2). -1 = no mueve la boca.
@export var professor_frame := 0
@export var professor_talk_frame := -1
@export var professor_scale := 4.0
## Dónde están sus pies, en la pantalla de 640×360.
@export var professor_position := Vector2(320, 282)

@export_group("Fondo")
## Fondo de la presentación (el de B2W2 es el BG 3 de IntroCmd_LoadGraphics, el mismo que el de la
## elección de chico o chica). Vacío = color liso.
@export var background: Texture2D = preload("res://graphics/ui/gender_select/background_b2.png")
@export var background_color := Color(0.1, 0.12, 0.2)
## Capa que se desplaza por encima del fondo (en B2W2 el BG 2 va 1 píxel a la derecha cada
## fotograma: IntroBG_Update). Vacía = sin capa. Se repite en horizontal.
@export var scroll_texture: Texture2D
## Píxeles de la DS por fotograma (×2 en pantalla).
@export var scroll_speed := 1.0

@export_group("Caja de texto")
@export var text_font_size := 16
@export var text_color := Color(0.25, 0.25, 0.25)
@export var box_color := Color(0.97, 0.97, 0.97)
@export var box_border_color := Color(0.29, 0.39, 0.53)

@export_group("Elección de chico o chica")
## Los cambia IntroStepGender con los suyos antes de llamar a choose_appearance().
@export var gender_question := "¿Eres chico o chica?"
## Pregunta de confirmación tras elegir (IntroCmd_YesNo de B2W2): [chico, chica]. «No» vuelve a
## la elección.
@export var gender_confirm_questions: PackedStringArray = [
	"Entonces, eres un chico, ¿verdad?",
	"Entonces, eres una chica, ¿verdad?",
]
@export var confirm_gender := true
## La pantalla de la elección (GenderSelect). Vacía = pregunta con una lista «Chico / Chica».
@export var gender_select_scene: PackedScene = preload("res://scenes/system/gender_select.tscn")

## Lo que ha pasado, en orden: "paso 3: mensaje", "sonido intro_throw", "música nuvema_town"...
var events: PackedStringArray = []
## El escenario (640×360): el profesor, el Pokémon, la Ball y los destellos.
var world: Node2D
var professor: Sprite2D
## El Pokémon del profesor (null hasta IntroStepPokemon).
var pokemon: AnimatedSpeciesSprite
## Repetir la animación del Pokémon de vez en cuando (IntroMcss_Update).
var pokemon_idle := false
## La elección de chico o chica (null hasta que se usa).
var gender_select: GenderSelect
## El paso que se está haciendo (-1 = ninguno).
var current_step := -1
## Valores libres para que los pasos propios se pasen cosas.
var vars := {}

var _background: TextureRect
var _scroll: TextureRect
var _scroll_x := 0.0
var _layer: Control
var _panel: PanelContainer
var _label: Label
var _choice: PksChoiceBox
var _fade: ColorRect
var _prev := 0
var _touched := false
var _touch_held := false
var _talking := false
var _talk_counter := 0
var _idle_timer := 0
var _done := false
var _speed_acc := 0.0
var _rng := RandomNumberGenerator.new()
## Escena que se carga en otro hilo mientras dura la presentación (la de `next_scene`): al acabar,
## el mapa ya está listo y no se queda la pantalla parada (el mapa 3D tarda unos 2 s en cargar).
var _precargando := ""


func _ready() -> void:
	RpgInput.ensure_actions()
	GameSettings.ensure()
	_rng.randomize()
	BattleWarmup.start()
	_precargar(next_scene)
	_build_ui()
	start()


func _precargar(path: String) -> void:
	if not change_scene or path.is_empty() or not ResourceLoader.exists(path):
		return
	if ResourceLoader.load_threaded_request(path, "PackedScene", true) == OK:
		_precargando = path


func _build_ui() -> void:
	# A toda la pantalla (bajo la ventana, las anclas son las del viewport). Sin poner `size` a mano:
	# con anclas distintas, Godot avisa y lo pisa después de _ready.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	clip_contents = true
	var bg := ColorRect.new()
	bg.name = "BackgroundColor"
	bg.color = background_color
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Los fondos muy abajo y el escenario entre ellos y lo demás: los destellos de la Ball (con
	# z_index propio) no deben pasar por encima de la caja, el fundido ni las pantallas.
	bg.z_index = -100
	add_child(bg)
	_background = TextureRect.new()
	_background.name = "Background"
	_background.texture = background
	_background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_background.stretch_mode = TextureRect.STRETCH_SCALE
	_background.set_anchors_preset(Control.PRESET_FULL_RECT)
	_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_background.z_index = -100
	add_child(_background)
	_scroll = TextureRect.new()
	_scroll.name = "Scroll"
	_scroll.texture = scroll_texture
	_scroll.visible = scroll_texture != null
	_scroll.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_scroll.stretch_mode = TextureRect.STRETCH_TILE
	_scroll.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_scroll.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scroll.z_index = -100
	if scroll_texture != null:
		_scroll.scale = Vector2(2, 2)
		_scroll.size = Vector2(320 + scroll_texture.get_width(), 180)
		_scroll.position = Vector2(-scroll_texture.get_width() * 2, 0)
	add_child(_scroll)
	world = Node2D.new()
	world.name = "World"
	world.z_index = -50
	add_child(world)
	professor = Sprite2D.new()
	professor.name = "Professor"
	professor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	world.add_child(professor)
	_setup_professor()
	# Capa de los pasos de escena (IntroStepScene) y de la elección: encima del escenario.
	_layer = Control.new()
	_layer.name = "StepLayer"
	_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_layer)
	_panel = PanelContainer.new()
	_panel.name = "TextBox"
	var style := StyleBoxFlat.new()
	style.bg_color = box_color
	style.border_color = box_border_color
	style.set_border_width_all(3)
	style.set_corner_radius_all(4)
	style.set_content_margin_all(10)
	_panel.add_theme_stylebox_override("panel", style)
	_panel.anchor_top = 1.0
	_panel.anchor_right = 1.0
	_panel.anchor_bottom = 1.0
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_panel.offset_left = 8
	_panel.offset_right = -8
	_panel.offset_bottom = -8
	_panel.custom_minimum_size = Vector2(0, 72)
	_panel.visible = false
	add_child(_panel)
	_label = Label.new()
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_color_override("font_color", text_color)
	_label.add_theme_font_size_override("font_size", text_font_size)
	_panel.add_child(_label)
	_fade = ColorRect.new()
	_fade.name = "Fade"
	_fade.color = Color(0, 0, 0, 1)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade)


func _setup_professor() -> void:
	professor.texture = professor_texture
	professor.hframes = maxi(1, professor_hframes)
	professor.vframes = maxi(1, professor_vframes)
	professor.frame = clampi(professor_frame, 0, professor.hframes * professor.vframes - 1)
	professor.centered = false
	professor.scale = Vector2.ONE * professor_scale
	if professor_texture != null:
		var fs := Vector2(professor_texture.get_size()) / Vector2(professor.hframes, professor.vframes)
		professor.offset = Vector2(-fs.x / 2.0, -fs.y)   # los pies en su sitio
	reset_professor()
	professor.visible = false


## La secuencia entera: cada paso activo de `steps`, en orden. Si ningún paso termina la
## presentación (IntroStepFinish), al acabar se da por terminada igual.
func start() -> void:
	PlayerData.current.player_name = default_name
	for i in steps.size():
		var step := steps[i]
		if step == null or not step.enabled:
			continue
		if _done or not is_inside_tree():
			return
		current_step = i
		log_event("paso %d: %s" % [i, step.describe()])
		step_started.emit(i, step)
		await step.run(self)
		step_finished.emit(i, step)
	current_step = -1
	if not _done:
		finish()


## Termina: señal `finished` y, si `change_scene`, a `scene` o a `next_scene`.
func finish(scene: String = "") -> void:
	if _done:
		return
	_done = true
	if gender_select != null and gender_select.visible:
		gender_select.visible = false
	log_event("fin")
	finished.emit()
	var target := scene if not scene.is_empty() else next_scene
	# Hasta curar en un Centro Pokémon, perder lleva a «casa»: donde empieza la partida (su llegada).
	var pd := PlayerData.current
	if pd != null and pd.respawn_scene.is_empty() and not target.is_empty():
		pd.respawn_scene = target
		pd.respawn_coords = Vector2i(-1, -1)
		pd.respawn_nurse = 0
	if change_scene and not target.is_empty() and is_inside_tree():
		if target == _precargando:
			# Ya cargada en otro hilo (o termina de cargarse aquí).
			var ps := ResourceLoader.load_threaded_get(target) as PackedScene
			_precargando = ""
			if ps != null:
				get_tree().change_scene_to_packed(ps)
				return
		get_tree().change_scene_to_file(target)


# --- Herramientas para los pasos -------------------------------------------------------------

## Apunta algo en `events`.
func log_event(text: String) -> void:
	events.append(text)
	event_logged.emit(text)


## {nombre} (y %s) = el nombre del jugador.
func format_text(text: String) -> String:
	var n := PlayerData.current.player_name
	text = text.replace("{nombre}", n)
	if "%s" in text:
		text = text.replace("%s", n)
	return text


## Espera `frames` fotogramas de la DS (a `speed`).
func wait_frames(frames: int) -> void:
	var n := ceili(maxf(0.0, frames) / maxf(speed, 0.01))
	for i in n:
		await get_tree().physics_frame


## Llama a `fn(t)` con t de 0 a 1 durante `frames` fotogramas (el último con t = 1).
func animate_frames(frames: int, fn: Callable) -> void:
	var n := ceili(maxf(1.0, frames) / maxf(speed, 0.01))
	for i in n:
		await get_tree().physics_frame
		fn.call(float(i + 1) / n)


## Fundido de toda la pantalla hasta `alpha` (0 = se ve, 1 = todo del color) en `frames`.
func fade_screen(alpha: float, color: Color, frames: int) -> void:
	log_event("fundido %s %s" % ["a" if alpha >= 0.5 else "desde", "blanco" if color.v > 0.5 else "negro"])
	var from := _fade.color.a
	if not _fade.color.is_equal_approx(Color(color, from)):
		# Cambia de color: si estaba transparente, empieza del nuevo; si no, desde el nuevo opaco.
		from = from if from > 0.001 else (0.0 if alpha >= 0.5 else 1.0)
	_fade.color = Color(color, from)
	if frames <= 0:
		_fade.color.a = alpha
		return
	await animate_frames(frames, func(t: float) -> void: _fade.color.a = lerpf(from, alpha, t))


## Destello: la pantalla de golpe al color (con `strength`) y vuelve en `frames`.
func flash(color: Color, strength: float, frames: int) -> void:
	log_event("destello blanco")
	_fade.color = Color(color, strength)
	await animate_frames(frames, func(t: float) -> void: _fade.color.a = strength * (1.0 - t))


## Aparece o desaparece un nodo (fundido de su transparencia) en `frames`.
func fade_node(node: CanvasItem, show: bool, frames: int) -> void:
	if node == null:
		return
	node.visible = true
	var from := 0.0 if show else node.modulate.a
	var to := 1.0 if show else 0.0
	node.modulate.a = from
	await animate_frames(frames, func(t: float) -> void: node.modulate.a = lerpf(from, to, t))
	node.visible = show


## Mueve un nodo en x hasta `target` en `frames` (a velocidad constante, como IntroMcss_MoveX).
func move_node_x(node: Node2D, target: float, frames: int) -> void:
	var from := node.position.x
	await animate_frames(frames, func(t: float) -> void: node.position.x = lerpf(from, target, t))


## El profesor en su sitio, quieto, opaco y visible.
func reset_professor() -> void:
	professor.position = professor_position
	professor.modulate.a = 1.0
	professor.frame = clampi(professor_frame, 0, professor.hframes * professor.vframes - 1)
	professor.visible = true


## Crea (o cambia) el Pokémon del escenario.
func setup_pokemon(species: String, shiny := false) -> AnimatedSpeciesSprite:
	if pokemon == null:
		pokemon = AnimatedSpeciesSprite.new()
		pokemon.name = "Pokemon"
		pokemon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		world.add_child(pokemon)
		world.move_child(pokemon, 0)   # detrás del profesor
	pokemon.setup(SpeciesSprites.texture(species, false, shiny))
	pokemon.set_meta("species", species)
	return pokemon


## Toca un sonido (null = nada) y lo apunta. Devuelve su reproductor (se borra al acabar).
func play_sound(stream: AudioStream, bus: StringName = &"SFX") -> AudioStreamPlayer:
	if stream == null:
		return null
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.bus = bus
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
	log_event("sonido %s" % stream.resource_path.get_file().get_basename())
	sound_played.emit(stream)
	return p


## El grito de la especie (res://audio/cries/<id>.ogg) o `stream`.
func play_cry(species: String, stream: AudioStream = null) -> AudioStreamPlayer:
	if stream == null:
		var path := "res://audio/cries/%s.ogg" % BattleStageView.sprite_id(species)
		if ResourceLoader.exists(path):
			stream = load(path)
	if stream == null:
		return null
	log_event("grito %s" % species)
	return play_sound(stream, &"Cries")


## Espera a que acabe un sonido (como mucho lo que dura, por si el audio está apagado).
func wait_sound(p: AudioStreamPlayer) -> void:
	if p == null or not is_instance_valid(p) or p.stream == null:
		return
	var limit := int(p.stream.get_length() * 60.0) + 6
	for i in limit:
		if not is_instance_valid(p) or not p.playing:
			return
		await get_tree().physics_frame


## Pone la música (RpgMusic) subiendo en `fade_frames`.
func play_music(track: RpgMusicTrack, fade_frames: int) -> void:
	if track == null:
		return
	RpgMusic.play(track, get_tree(), fade_frames / 60.0)
	var label := track.resource_path.get_file().get_basename()
	if label.is_empty() and track.stream != null:
		label = track.stream.resource_path.get_file().get_basename()
	log_event("música %s" % label)
	music_changed.emit(track, "poner")


## Baja la música hasta pararla en `fade_frames` (0 = de golpe).
func fade_out_music(fade_frames: int) -> void:
	if fade_frames <= 0:
		RpgMusic.stop()
	else:
		RpgMusic.fade_out(fade_frames / 60.0)
	log_event("bajar música")
	music_changed.emit(null, "bajar")


## Añade el nodo de un paso propio encima del escenario (o encima de la caja de texto).
func add_step_node(node: Node, above_text := false) -> void:
	if above_text:
		add_child(node)
		move_child(node, _fade.get_index())
	else:
		_layer.add_child(node)


## Escribe `text` en la caja letra a letra y espera a A, B o un toque.
func say(text: String, talk := true) -> void:
	await show_text(text, talk)
	await _wait_a()


## Escribe `text` letra a letra (la velocidad de texto de las opciones; A, B o el dedo mantenidos
## lo escriben de golpe) sin esperar al final.
func show_text(text: String, talk := true) -> void:
	_label.text = text
	_panel.visible = true
	var total := _label.get_total_character_count()
	var shown := 0.0
	_label.visible_characters = 0
	_talking = talk and professor_talk_frame >= 0 and professor.visible
	_talk_counter = 0
	_touched = false
	while shown < total:
		await get_tree().physics_frame
		if not is_inside_tree():
			return
		var held := RpgInput.read_held()
		if held & (RpgInput.A | RpgInput.B) or _touch_held or _touched:
			shown = total
		else:
			shown += GameSettings.text_chars_per_tick() * speed
		_label.visible_characters = int(shown)
	_label.visible_characters = -1
	_talking = false
	professor.frame = clampi(professor_frame, 0, professor.hframes * professor.vframes - 1)
	_touched = false


func clear_text() -> void:
	_label.text = ""
	_panel.visible = false


## Pregunta con una lista de opciones; devuelve la elegida (B no hace nada: hay que elegir).
func ask(text: String, options: PackedStringArray) -> int:
	await show_text(text, true)
	_choice = PksChoiceBox.new(options, 0, false, 0)
	add_child(_choice)
	_prev = RpgInput.read_held()
	while true:
		await get_tree().physics_frame
		var held := RpgInput.read_held()
		var keys := held & ~_prev
		_prev = held
		if _choice.update(keys):
			break
	var r := _choice.result
	_choice.queue_free()
	_choice = null
	return r


## Chico o chica (sScriptGender de intro_script.c): se abre la elección, se pregunta, se elige y
## se confirma; con «No» se vuelve a los dos y se elige otra vez. Devuelve 0 o 1.
func choose_appearance() -> int:
	if gender_select_scene == null:
		return await ask(gender_question, PackedStringArray(["Chico", "Chica"]))
	professor.visible = false
	if pokemon != null:
		pokemon.visible = false
	if gender_select == null:
		gender_select = gender_select_scene.instantiate() as GenderSelect
		# Hija directa de la presentación (las pruebas la buscan así), debajo de la caja de texto.
		add_child(gender_select)
		move_child(gender_select, _panel.get_index())
	gender_select.visible = true
	_panel.visible = false
	await gender_select.open()
	log_event("elección de aspecto abierta")
	while true:
		await show_text(gender_question, false)
		var appearance := await gender_select.choose()
		if not confirm_gender:
			return appearance
		var q := gender_confirm_questions[appearance] if appearance < gender_confirm_questions.size() else ""
		var ok := await ask(q, PackedStringArray(["Sí", "No"]))
		if ok == 0:
			return appearance
		log_event("aspecto: otra vez")
		await gender_select.go_back()
	return 0


## La pantalla de escribir nombres encima de todo; devuelve lo escrito.
func ask_name(question: String, length: int, fallback: String) -> String:
	_panel.visible = false
	var s := NameInputScreen.open_overlay(self, question, length, fallback)
	log_event("pantalla de nombre")
	var typed: String = await s.finished
	return typed


## Espera a A, B o un toque (IntroMsg_UpdatePrint de B2W2 también pasa el texto tocando).
func _wait_a() -> void:
	_prev = RpgInput.read_held()
	_touched = false
	while true:
		await get_tree().physics_frame
		if not is_inside_tree():
			return
		var held := RpgInput.read_held()
		var keys := held & ~_prev
		_prev = held
		if keys & (RpgInput.A | RpgInput.B) or _touched:
			_touched = false
			return


func _input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb != null and mb.button_index == MOUSE_BUTTON_LEFT:
		_touch_held = mb.pressed
		if mb.pressed and _choice == null:
			_touched = true


func _physics_process(_delta: float) -> void:
	# La boca del profesor mientras se escribe (cada 6 fotogramas, IntroCmd_Talk).
	if _talking:
		_talk_counter += 1
		var last := professor.hframes * professor.vframes - 1
		professor.frame = clampi(professor_talk_frame if _talk_counter % 12 < 6 else professor_frame, 0, last)
	if _scroll != null and _scroll.visible and scroll_texture != null:
		_scroll_x = fmod(_scroll_x + scroll_speed * speed, scroll_texture.get_width())
		_scroll.position.x = (-scroll_texture.get_width() + _scroll_x) * 2.0
	_update_pokemon_idle()


## IntroMcss_Update: al acabar su animación se queda quieto y la repite cada 200 a 280 fotogramas.
func _update_pokemon_idle() -> void:
	if pokemon == null or not pokemon_idle or not pokemon.is_animated():
		return
	if pokemon.playing:
		if pokemon.loops > 0:
			pokemon.playing = false
			pokemon.restart()
			_idle_timer = _rng.randi_range(0, 4) * 20 + 200
	else:
		_idle_timer -= 1
		if _idle_timer <= 0:
			pokemon.restart()
			pokemon.playing = true
