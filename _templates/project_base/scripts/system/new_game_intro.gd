class_name NewGameIntro
extends Control
## Nueva partida (new_game.c / intro de B2W2, simplificada): tras NUEVA PARTIDA, el profesor se
## presenta, se elige el aspecto (chico o chica) y el nombre (NameInputScreen), se confirma y se
## entra al mapa de inicio. Escribe `PlayerData.current.player_name` y `.appearance`.
##
## Se cambia en el inspector de la escena (scenes/system/new_game_intro.tscn): el texto del
## profesor (`intro_lines`), la escena a la que va (`next_scene`) y el nombre por defecto.
## `start()` es la secuencia entera (la usan las pruebas, que no pasan por A de verdad).

signal finished

## Lo que dice el profesor, una página por línea.
@export var intro_lines: PackedStringArray = [
	"¡Hola! ¡Bienvenido al mundo de los POKéMON!",
	"Me llaman el profesor del pueblo. Estudio a los POKéMON, esas criaturas que viven con las personas y las ayudan.",
	"Tú también empiezas hoy tu aventura. Antes de nada, cuéntame un poco sobre ti.",
]
@export var gender_question := "¿Eres chico o chica?"
@export var name_question := "¿Cómo te llamas?"
@export var closing_lines: PackedStringArray = [
	"¡Muy bien, %s! Tu aventura empieza ahora.",
]
@export var default_name := "Jugador"
@export_file("*.tscn") var next_scene := "res://scenes/maps/map_test.tscn"
## Texturas del profesor y de cada aspecto (el primer fotograma de la hoja de personaje).
@export var professor_texture: Texture2D = preload("res://graphics/characters/pokedestiny/test_player_ow_b.png")
@export var boy_texture: Texture2D = preload("res://graphics/characters/pokedestiny/test_player_ow.png")
@export var girl_texture: Texture2D = preload("res://graphics/characters/pokedestiny/test_player_ow_b.png")
## Si es false no cambia de escena al acabar (pruebas).
@export var change_scene := true

var _portrait: TextureRect
var _panel: PanelContainer
var _label: Label
var _choice: PksChoiceBox
var _fade: ColorRect
var _prev := 0
var _a_pressed := false


func _ready() -> void:
	RpgInput.ensure_actions()
	GameSettings.ensure()
	_build_ui()
	start()


func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.1, 0.12, 0.2)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	_portrait = TextureRect.new()
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP
	_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_portrait.scale = Vector2(4, 4)
	_portrait.position = Vector2(256, 60)
	add_child(_portrait)
	_panel = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.97, 0.97, 0.97)
	style.border_color = Color(0.29, 0.39, 0.53)
	style.set_border_width_all(2)
	style.set_corner_radius_all(3)
	style.set_content_margin_all(6)
	_panel.add_theme_stylebox_override("panel", style)
	_panel.anchor_top = 1.0
	_panel.anchor_right = 1.0
	_panel.anchor_bottom = 1.0
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_panel.offset_left = 4
	_panel.offset_right = -4
	_panel.offset_bottom = -4
	_panel.custom_minimum_size = Vector2(0, 44)
	add_child(_panel)
	_label = Label.new()
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_color_override("font_color", Color(0.25, 0.25, 0.25))
	_label.add_theme_font_size_override("font_size", 10)
	_panel.add_child(_label)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 1)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade)


## La secuencia entera: presentación, aspecto, nombre, confirmación y entrada al mapa.
func start() -> void:
	PlayerData.current.player_name = default_name
	_show_portrait(professor_texture)
	await _fade_to(0.0)
	for line in intro_lines:
		await say(line)
	var appearance := await ask(gender_question, PackedStringArray(["Chico", "Chica"]))
	PlayerData.current.appearance = appearance
	_show_portrait(girl_texture if appearance == 1 else boy_texture)
	while true:
		var typed := await _ask_name()
		PlayerData.current.player_name = typed
		var ok := await ask("¿Así que te llamas %s?" % typed, PackedStringArray(["Sí", "No"]))
		if ok == 0:
			break
	for line in closing_lines:
		await say(line % PlayerData.current.player_name if "%s" in line else line)
	await _fade_to(1.0)
	finished.emit()
	if change_scene and not next_scene.is_empty():
		get_tree().change_scene_to_file(next_scene)


## Escribe `text` en la caja y espera a A.
func say(text: String) -> void:
	_label.text = text
	_panel.visible = true
	await _wait_a()


## Pregunta con una lista de opciones; devuelve la elegida (B = la primera).
func ask(text: String, options: PackedStringArray) -> int:
	_label.text = text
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


func _ask_name() -> String:
	_panel.visible = false
	var s := NameInputScreen.open_overlay(self, name_question, 10, default_name)
	var typed: String = await s.finished
	_panel.visible = true
	return typed


func _wait_a() -> void:
	_prev = RpgInput.read_held()
	while true:
		await get_tree().physics_frame
		var held := RpgInput.read_held()
		var keys := held & ~_prev
		_prev = held
		if keys & (RpgInput.A | RpgInput.B):
			return


func _show_portrait(tex: Texture2D) -> void:
	if tex == null:
		_portrait.texture = null
		return
	var at := AtlasTexture.new()
	at.atlas = tex
	at.region = Rect2(0, 0, 32, 32)   # primer fotograma (de frente)
	_portrait.texture = at


func _fade_to(alpha: float) -> void:
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", alpha, 0.4)
	await tw.finished
