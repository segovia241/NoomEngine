class_name NameInputScreen
extends CanvasLayer
## Escribir un nombre: la pantalla de nombres de Pokémon Black 2 / White 2 (pokebw2 overlay 280,
## src/ov280/name_input.c), con sus gráficos (tools/rpg/build_name_input_assets.py). Sirve para
## todo lo que se nombra, con los modos de B2W2 (NAME_ENTRY_*, include/app/name_entry.h) y sus
## valores por defecto (longitud, pregunta, icono), que se cambian en la escena (grupo «Modos»):
##
##   var s := NameInputScreen.open_player(self, "Nova")           # jugador: 7 letras, su icono
##   var m := NameInputScreen.open_pokemon(self, pokemon)          # mote: 10, icono; vacío = sin mote
##   var b := NameInputScreen.open_box(self, storage, 3)           # caja: 8, icono de caja; la renombra
##   var r := NameInputScreen.open_rival(self, "Matís")            # rival: 7
##   var c := NameInputScreen.open_custom(self, {"prompt": "¿Contraseña?", "length": 0, "icon": tex})
##   s.finished.connect(func(name: String): ...)
##   NameInputScreen.open_overlay(self, "¿Cómo te llamas?", 10, "Jugador")   # la de siempre
##
## Longitud: `max_length` letras, o 0 (o negativo) = sin límite. Hasta `max_boxes` letras se ven las
## casillas con rayas de B2W2; con más (o sin límite) el nombre va en un recuadro (`name_field_rect`)
## por el que el texto se desplaza para que siempre se vea el final (ver _draw_field).
##
## Escena: scenes/ui/name_input/name_input_screen.tscn (todo lo de abajo se cambia en el inspector:
## teclados, textos, longitudes, filtro, icono, gráficos y sonidos). Si no está, se crea con
## NameInputScreen.new() y los valores por defecto.
##
## Como en B2W2:
## - Cuatro teclados (pestañas de abajo): MAYÚSCULAS, minúsculas, símbolos (13×5 teclas, más la
##   fila de pestañas, BORRAR y OK) y QWERTY (con Mayús, Borrar, OK y Espacio). Al cambiar, las
##   teclas se van hacia arriba desvaneciéndose y llegan las nuevas (Keyboard_UpdateSlide).
## - Cruceta: mueve el cursor (AlphaLayout_Move / QwertyLayout_Move, que recuerdan de qué columna
##   se bajó a la fila de abajo). A: pulsa la tecla. B: borra la última letra. Select: siguiente
##   teclado. Start: lleva el cursor a OK. R (acción nova_r, si el proyecto la tiene): cambia la
##   última letra de mayúscula a minúscula o al revés (NameInputConvTable).
## - Táctil / ratón: tocar una tecla la pulsa; con el táctil no se ven el cursor ni su parpadeo, solo
##   el destello de la tecla tocada, y el primer botón que se pulsa después solo enseña el cursor
##   (GCTX_HIDIsUsingTouch). Tocar el icono lo hace saltar y escribe el nombre que ofrece (en el
##   mote, el de la especie; en el jugador lo borra: NameEntry_GetPresetName).
## - Al llenar el nombre el cursor salta a OK (KEYBOARD_STATE_CHECK_FULL).
## - OK con el nombre vacío: `default_name` si hay (o "" si `allow_empty`); si no, pita y pide un
##   nombre. Más de `max_digits` números o una palabra del filtro (ProfWord_Check): pita y no acepta.
## - Sonidos: mover (SEQ_SE_SELECT1), escribir (DECIDE1), borrar (CANCEL3), cambiar de teclado
##   (SYS_12), aceptar (DECIDE2) y no se puede (BEEP).
##
## Disposición: en la DS todo está en la pantalla de abajo menos la pregunta (arriba). Aquí la
## pantalla de abajo (256×192) se pone en una de 320×180 (x2 = 640×360) desplazada BOARD_OFFSET y la
## pregunta va en la banda de arriba, encima de las casillas del nombre.
##
## `press(botones)` y `touch(punto)` hacen un fotograma de entrada (las pruebas los usan).

signal finished(name: String)

const DEFAULT_SCENE := "res://scenes/ui/name_input/name_input_screen.tscn"
const GFX_DIR := "res://graphics/ui/name_input/"
## La pantalla se dibuja a 320×180 y se amplía ×2.
const SCALE := 2.0
const SCREEN_SIZE := Vector2(320, 180)
## Dónde cae la esquina de la pantalla de abajo de la DS (256×192) en la de 320×180.
const BOARD_OFFSET := Vector2(32, -4)

## max_length = UNLIMITED (o cualquier número <= 0): sin límite de letras.
const UNLIMITED := 0
## En los parámetros `length` de open_*: usar la longitud del modo (player_length, box_length...).
const MODE_LENGTH := -1000

## Para qué es la pantalla (NAME_ENTRY_*): decide los valores de apply_mode, qué escribe tocar el
## icono y en qué hueco se recuerda el teclado. CUSTOM: lo que se configure.
enum Mode { CUSTOM, PLAYER, POKEMON, BOX, RIVAL }
## Icono de la izquierda (ICON_TYPE_*): BOX es el de la caja (icon_box.png) y RIVAL el gráfico de
## mapa de rival_graphics.
enum IconMode { PLAYER, POKEMON, CUSTOM, NONE, BOX, RIVAL }
## Cómo se ve el nombre: AUTO (casillas hasta max_boxes letras; si no, recuadro con desplazamiento),
## BOXES (siempre casillas, salvo sin límite) o SCROLL (siempre el recuadro).
enum NameDisplay { AUTO, BOXES, SCROLL }
## Teclados (KEYBOARD_TYPE_*): son también las pestañas, de izquierda a derecha.
enum Page { UPPER, LOWER, SYMBOLS, QWERTY }
## Qué hay en una posición del teclado (KEY_KIND_*).
enum Kind { NONE, CHAR, TYPE_UPPER, TYPE_LOWER, TYPE_SYMBOLS, TYPE_QWERTY, BACKSPACE, OK, SWITCH_PAGE, SPACE }
enum Highlight { OFF, BLINK, PRESSED }

## Dónde empieza cada fila del QWERTY y su altura, en tiles (sQwertyRowLeft / sQwertyRowTop).
const QWERTY_ROW_LEFT := [5, 6, 7]
const QWERTY_ROW_TOP := [8, 12, 16]
## Columna a la que se vuelve de cada parte de la fila de abajo (sDefaultKeyMemory).
const DEFAULT_KEY_MEMORY := [0, 2, 3, 5, 6, 10, 0, 1, 9, 8, 0, 4, 4]
## Velocidad del parpadeo del cursor y del destello de la tecla pulsada (sKeyBlinkStep, 0x1999).
const BLINK_STEP := 0x51e
const PRESSED_STEP := 0x1999
## Animación de la casilla actual del nombre (name_bar: celdas y fotogramas) y de las esquinas del
## cursor (cur_l / cur_r: fotograma de la tira y duración).
const BAR_ANIM := [[3, 32], [2, 6], [1, 6], [0, 6], [1, 6], [2, 6]]
const CURSOR_ANIM := [[0, 6], [1, 6], [2, 32], [1, 6]]

@export_group("Textos")
## La pregunta (open_* la cambian). Cambiarla con la pantalla abierta se ve al momento.
@export var title := "¿Cómo te llamas?":
	set(v):
		title = v
		if not _message_pending:
			message = v
## Pregunta del mote (%s = la especie).
@export var nickname_prompt := "¿Qué mote le pones a %s?"
@export var player_prompt := "¿Cómo te llamas?"
@export var box_prompt := "¿Qué nombre le pones a la caja?"
@export var rival_prompt := "¿Cómo se llama tu rival?"
## Al aceptar sin nombre (NameInput_Text_PleaseEnterName).
@export var message_empty := "Escribe un nombre."
## Con demasiados números (%d = max_digits; NameInput_Text_NumbersMayContainOnly).
@export var message_digits := "Como mucho, %d números."
## Usar los textos de los botones de B2W2, en inglés y en el propio gráfico (UPPER, lower, Others,
## qwerty, DELETE, OK...). Si no, los botones van en blanco y se escriben los de abajo.
@export var use_original_labels := false
@export var tab_labels: PackedStringArray = ["ABC", "abc", "!?♪", "qwe"]
@export var delete_label := "BORRAR"
@export var ok_label := "OK"
@export var qwerty_delete_label := "Borrar"
@export var qwerty_ok_label := "OK"
@export var qwerty_shift_label := "Mayús"
@export var qwerty_space_label := "Espacio"

@export_group("Teclados")
## Las 5 filas de 13 teclas de cada teclado (B2W2: res/name_input/name_input.json). Una tecla en
## blanco escribe un espacio (como en B2W2) si blank_keys_type_space.
@export var upper_rows: PackedStringArray = [
	"ABCDEFGHIJ ,.", "KLMNÑOPQRS '-", "TUVWXYZ    ♂♀", "ÁÉÍÓÚÜ     !?", "0123456789   "]
@export var lower_rows: PackedStringArray = [
	"abcdefghij ,.", "klmnñopqrs '-", "tuvwxyz    ♂♀", "áéíóúü     !?", "0123456789   "]
@export var symbol_rows: PackedStringArray = [
	",.:;!?¡¿ ♂♀  ", "“”‘'()«»     ", "…·~#%+-*/=&@ ", "♠♣♥♦★◎○□△◇♪$ ", "☀☁☂☃_<>[]    "]
## QWERTY: 10, 9 y 8 teclas por fila, sin y con Mayús.
@export var qwerty_rows: PackedStringArray = ["qwertyuiop", "asdfghjkl", "zxcvbnmñ"]
@export var qwerty_shift_rows: PackedStringArray = ["QWERTYUIOP", "ASDFGHJKL", "ZXCVBNMÑ"]
@export var qwerty_enabled := true
@export var blank_keys_type_space := true
## Teclado con el que se abre; con remember_page, el último usado para ese tipo de icono (B2W2 lo
## guarda en la partida: TrainerGameInfo_SetKeyboardType).
@export var start_page: Page = Page.UPPER
@export var remember_page := true

@export_group("Modos")
## Para qué es (lo ponen open_*; apply_mode pone sus valores por defecto, los de abajo).
@export var mode: Mode = Mode.CUSTOM
## Letras de cada modo, como B2W2: jugador y rival 7 (game_start.c, event_name_entry.c), mote 10,
## caja 8 (box2_main.c). 0 = sin límite.
@export_range(0, 99, 1, "or_greater") var player_length := 7
@export_range(0, 99, 1, "or_greater") var pokemon_length := 10
@export_range(0, 99, 1, "or_greater") var box_length := 8
@export_range(0, 99, 1, "or_greater") var rival_length := 7
## Icono de la caja (celda «boxicon» de B2W2).
@export var box_icon_texture: Texture2D:
	set(v):
		box_icon_texture = v
		_changed()
## Gráfico de mapa del rival (se ve mirando abajo, como el del jugador). Sin él, no hay icono.
@export var rival_graphics: RpgObjectGraphics:
	set(v):
		rival_graphics = v
		_changed()

@export_group("Nombre")
## Letras como mucho; 0 (o negativo) = sin límite. Cambiarla con la pantalla abierta recorta lo
## escrito.
@export_range(0, 99, 1, "or_greater") var max_length := 10:
	set(v):
		max_length = v
		if not is_unlimited() and text.length() > max_length:
			text = text.left(max_length)
		_changed()
## Lo que se devuelve si se acepta sin escribir nada (vacío = hay que escribir algo, salvo allow_empty).
@export var default_name := ""
## Texto con el que empieza la casilla.
@export var initial_text := ""
## Aceptar el nombre vacío (devuelve default_name, normalmente ""). Lo usa el mote: vacío = sin mote.
@export var allow_empty := false
## Números que puede tener como mucho (0 = sin límite; ProfWord_HasManyDigits: 4).
@export var max_digits := 4
@export var profanity_filter := true
## Una palabra por línea; # empieza un comentario. Se compara con el nombre entero en mayúsculas.
@export_file("*.txt") var profane_words_file := "res://data/name_input/profane_words.txt"
@export var extra_banned_words: PackedStringArray = []

@export_group("Icono")
@export var icon_mode: IconMode = IconMode.PLAYER:
	set(v):
		icon_mode = v
		_changed()
## POKEMON: especie (id de Showdown), sexo ("M", "F", "N": su ♂ o ♀ al lado) y variocolor.
@export var species := "":
	set(v):
		species = v
		_changed()
@export_enum("M", "F", "N") var pokemon_gender := "N"
@export var shiny := false:
	set(v):
		shiny = v
		_changed()
## CUSTOM: la imagen (se centra en icon_position).
@export var icon_texture: Texture2D:
	set(v):
		icon_texture = v
		_changed()
## PLAYER: gráfico de mapa por aspecto (PlayerData.appearance 0, 1...): se ve mirando abajo.
@export var player_graphics: Array[RpgObjectGraphics] = []
## Centro del icono (en píxeles de la pantalla de 320×180).
@export var icon_position := Vector2(46, 16)
## Escala del gráfico de mapa (jugador y rival).
@export var player_icon_scale := 1.0
## Lo que escribe tocar el icono. Vacío: en el mote, el nombre de la especie (o el mote que tenía);
## en la caja y el rival, el nombre con el que se abrió; en el resto, borra (NameEntry_GetPresetName).
@export var icon_fill_text := ""

@export_group("Recuadro del nombre")
@export var name_display: NameDisplay = NameDisplay.AUTO:
	set(v):
		name_display = v
		_changed()
## Casillas que caben (B2W2: 10). Con más letras (o sin límite) se usa el recuadro.
@export_range(1, 16) var max_boxes := 10:
	set(v):
		max_boxes = v
		_changed()
## Ancho de cada casilla (las rayas de name_bar, 14 en B2W2).
@export var box_spacing := 14
## El recuadro del nombre largo, en píxeles de la pantalla de 320×180: el texto no sale de él; si no
## cabe, se desplaza a la izquierda para que se vea el final, con `overflow_marker` delante.
@export var name_field_rect := Rect2(98, 9, 204, 24):
	set(v):
		name_field_rect = v
		_changed()
## Lo que se ve al principio del recuadro cuando el texto no cabe ("" = nada).
@export var overflow_marker := "…"
## Hueco que se deja a la derecha del cursor del recuadro.
@export var field_margin := 2.0
## Enseñar las letras escritas («12/20», o «12» sin límite) a la derecha de la pregunta cuando se
## usa el recuadro.
@export var show_length_counter := true

@export_group("Gráficos")
@export var font: Font:
	set(v):
		font = v
		_font_dirty = true
		_changed()
@export var font_size := 16
@export var text_color := Color8(246, 246, 246)
@export var text_shadow := Color8(123, 123, 123)
@export var label_color := Color8(205, 238, 230)
@export var male_color := Color8(74, 148, 255)
@export var female_color := Color8(255, 98, 98)
@export var background_color := Color8(8, 24, 41):
	set(v):
		background_color = v
		if _bg != null:
			_bg.color = v
@export var background_texture: Texture2D
@export var keys_alpha_texture: Texture2D
@export var keys_alpha_lit_texture: Texture2D
@export var frame_alpha_texture: Texture2D
@export var frame_alpha_lit_texture: Texture2D
@export var frame_alpha_blank_texture: Texture2D
@export var frame_alpha_blank_lit_texture: Texture2D
@export var keys_qwerty_texture: Texture2D
@export var keys_qwerty_lit_texture: Texture2D
@export var keys_qwerty_blank_texture: Texture2D
@export var keys_qwerty_blank_lit_texture: Texture2D
@export var name_bar_texture: Texture2D
@export var cursor_left_texture: Texture2D
@export var cursor_right_texture: Texture2D

@export_group("Sonidos")
@export var sound_cursor: AudioStream
@export var sound_type: AudioStream
@export var sound_delete: AudioStream
@export var sound_switch: AudioStream
@export var sound_accept: AudioStream
@export var sound_error: AudioStream

@export_group("Tiempos")
## Segundos del fundido al abrir y al cerrar.
@export var fade_time := 0.25
## Fotogramas hasta que se repite una dirección mantenida y cada cuántos se repite.
@export var repeat_delay := 14
@export var repeat_rate := 4

## El último teclado usado por modo (o por tipo de icono en CUSTOM) (remember_page).
static var _last_pages := {}
static var _banned_cache := {}

var text := ""
var page: int = Page.UPPER
## Posición del cursor en el teclado (columna, fila), como KeyPos.
var cursor := Vector2i.ZERO
## Se está usando el táctil o el ratón (GCTX_HIDIsUsingTouch).
var using_touch := false
var qwerty_shift := false
## Lo que se ve en la pregunta (la pregunta o un aviso).
var message := ""

var _memory: Array = DEFAULT_KEY_MEMORY.duplicate()
var _done := false
var _message_pending := false
var _prev := 0
var _hold := 0
var _root: Control
var _bg: ColorRect
var _board: Control
## El recuadro del nombre largo (recorta lo que se sale) y el fundido, encima de todo.
var _field: Control
var _fade_rect: ColorRect
## Cuánto se ha desplazado el texto del recuadro a la izquierda (píxeles).
var _field_scroll := 0.0
var _dirty := false
var _font_dirty := false
var _sfx: AudioStreamPlayer
var _font: Font
var _fade := 1.0
var _fade_dir := -1.0
var _result := ""
# Cambio de teclado (Keyboard_StartSwitch / Keyboard_UpdateSlide).
var _next_page := -1
var _slide_stage := -1
var _slide_frame := 0
var _slide_upper := false
var _slide_offset := 0.0
var _slide_alpha := 1.0
# Parpadeo de la tecla del cursor (KeyHighlight).
var _hl_mode: int = Highlight.OFF
var _hl_rect := Rect2i()
var _hl_phase := 0
var _hl_timer := 0
var _hl_page := 0
var _cursor_time := 0
var _bar_time := 0
var _frame_count := 0
# Icono: salto al tocarlo (NameEntryIcon_Bounce).
var _bounce := -1
var _icon_tex: Texture2D
var _icon_region := Rect2()
var _player_graphics: RpgObjectGraphics


## Abre la pantalla encima de `host` (la de la escena si existe). `length`: letras como mucho (0 =
## sin límite); `default_text`: lo que se devuelve si se acepta sin escribir nada. Es la de siempre
## (la usa NewGameIntro): icono del jugador y los valores de la escena.
static func open_overlay(host: Node, prompt: String = "¿Cómo te llamas?", length: int = 10,
		default_text: String = "") -> NameInputScreen:
	var s := create()
	s.mode = Mode.PLAYER
	s.title = prompt
	s.max_length = length
	s.default_name = default_text
	host.add_child(s)
	return s


## El nombre del jugador (NAME_ENTRY_PLAYER): su icono, player_prompt y player_length letras (7).
## No se acepta vacío: devuelve `default_text` si hay; si no, pide un nombre.
static func open_player(host: Node, default_text: String = "", options: Dictionary = {}) -> NameInputScreen:
	var s := create()
	s.apply_mode(Mode.PLAYER)
	s.default_name = default_text
	s.configure(options)
	host.add_child(s)
	return s


## El nombre del rival (NAME_ENTRY_RIVAL): rival_graphics de icono, rival_prompt y rival_length (7).
static func open_rival(host: Node, default_text: String = "", options: Dictionary = {}) -> NameInputScreen:
	var s := create()
	s.apply_mode(Mode.RIVAL)
	s.default_name = default_text
	s.configure(options)
	host.add_child(s)
	return s


## El mote de un Pokémon (NAME_ENTRY_POKEMON): su icono (y su ♂ o ♀), «¿Qué mote le pones a X?»,
## empieza con el mote que tenga y tocar el icono escribe el nombre de la especie. Vacío = sin mote
## (devuelve ""). `length`: MODE_LENGTH = pokemon_length (10).
static func open_pokemon(host: Node, pokemon: PartyPokemon, length: int = MODE_LENGTH, prompt: String = "",
		options: Dictionary = {}) -> NameInputScreen:
	return open_species(host, pokemon.species, pokemon.gender, length, prompt, pokemon.shiny, pokemon.nickname, options)


static func open_species(host: Node, species_id: String, gender: String = "N", length: int = MODE_LENGTH,
		prompt: String = "", is_shiny: bool = false, current_name: String = "",
		options: Dictionary = {}) -> NameInputScreen:
	var s := create()
	s.species = species_id
	s.pokemon_gender = gender
	s.shiny = is_shiny
	s.apply_mode(Mode.POKEMON)
	if length != MODE_LENGTH:
		s.max_length = length
	s.initial_text = current_name
	if not prompt.is_empty():
		s.title = prompt
	s.configure(options)
	host.add_child(s)
	return s


## El nombre de una caja del PC (NAME_ENTRY_BOX, box2_main.c): icono de caja, box_prompt,
## box_length (8) y empieza con su nombre («Caja 4» si no tiene). Vacío = se queda como estaba. Con
## `storage`, al aceptar la renombra (set_box_name; el nombre por defecto se guarda como "" para que
## siga traduciéndose). `box` < 0: la caja actual de `storage`.
static func open_box(host: Node, storage: PCStorage = null, box: int = -1, options: Dictionary = {}) -> NameInputScreen:
	if box < 0:
		box = storage.current_box if storage != null else 0
	var fallback := default_box_name(box)
	var current := storage.box_name(box) if storage != null else ""
	var s := create()
	s.apply_mode(Mode.BOX)
	s.initial_text = current if not current.is_empty() else fallback
	s.default_name = s.initial_text
	s.configure(options)
	if storage != null:
		s.finished.connect(func(n: String) -> void:
			storage.set_box_name(box, "" if n == fallback else n))
	host.add_child(s)
	return s


## Cualquier otra cosa (NAME_ENTRY_CUSTOM): sin icono salvo que se dé, y lo que digan `options`
## (ver configure: "prompt", "length", "icon", "text", "default"... o cualquier propiedad).
static func open_custom(host: Node, options: Dictionary = {}) -> NameInputScreen:
	var s := create()
	s.apply_mode(Mode.CUSTOM)
	s.icon_mode = IconMode.NONE
	s.configure(options)
	host.add_child(s)
	return s


## «Caja N» (la clave STORAGE_BOX del CSV, como el PC).
static func default_box_name(box: int) -> String:
	var t := TranslationServer.translate("STORAGE_BOX")
	if t == "STORAGE_BOX" or not t.contains("%d"):
		t = "Caja %d"
	return t % (box + 1)


## Pone los valores por defecto de un modo (los del grupo «Modos» de la escena): pregunta, longitud,
## icono y si se acepta vacío. open_* la llaman antes de sus parámetros y de `options`.
func apply_mode(m: Mode) -> void:
	mode = m
	match m:
		Mode.PLAYER:
			icon_mode = IconMode.PLAYER
			title = player_prompt
			max_length = player_length
			allow_empty = false
		Mode.RIVAL:
			icon_mode = IconMode.RIVAL
			title = rival_prompt
			max_length = rival_length
			allow_empty = false
		Mode.POKEMON:
			icon_mode = IconMode.POKEMON
			title = nickname_prompt % species_name(species) if "%s" in nickname_prompt else nickname_prompt
			max_length = pokemon_length
			allow_empty = true
			default_name = ""
		Mode.BOX:
			icon_mode = IconMode.BOX
			title = box_prompt
			max_length = box_length
			allow_empty = true


## Cambia propiedades de golpe: cualquier propiedad por su nombre, y estos atajos: "prompt" (title),
## "length" (max_length; 0 = sin límite), "text" (initial_text), "default" (default_name), "icon"
## (una Texture2D: icon_texture con icon_mode CUSTOM; null: sin icono) y "mode" (apply_mode).
func configure(options: Dictionary) -> NameInputScreen:
	if options.has("mode"):
		apply_mode(options["mode"])
	for k in options:
		var v: Variant = options[k]
		match String(k):
			"mode":
				pass
			"prompt":
				title = v
			"length":
				max_length = v
			"text":
				initial_text = v
				if is_node_ready():
					text = _clip(v)
			"default":
				default_name = v
			"icon":
				icon_texture = v
				icon_mode = IconMode.CUSTOM if v != null else IconMode.NONE
			_:
				if String(k) in self:
					set(k, v)
				else:
					push_warning("NameInputScreen: no hay propiedad «%s»" % k)
	return self


## Sin límite de letras (max_length <= 0).
func is_unlimited() -> bool:
	return max_length <= 0


## Si el nombre va en el recuadro con desplazamiento (no en casillas).
func uses_field() -> bool:
	if is_unlimited() or name_display == NameDisplay.SCROLL:
		return true
	return name_display == NameDisplay.AUTO and max_length > max_boxes


func _has_room() -> bool:
	return is_unlimited() or text.length() < max_length


func _clip(s: String) -> String:
	return s if is_unlimited() else s.left(max_length)


## Una propiedad que se ve ha cambiado: se aplica en el siguiente fotograma (o con refresh()).
func _changed() -> void:
	_dirty = true


## Vuelve a aplicar lo que depende de las propiedades (fuente, icono, recuadro, colores): lo hace
## sola al cambiarlas, pero se puede llamar para verlo en el mismo fotograma.
func refresh() -> void:
	_dirty = false
	if not is_node_ready() or _board == null:
		return
	if _font_dirty:
		_font_dirty = false
		_make_font()
	text = _clip(text)
	_setup_icon()
	_place_field()
	_board.queue_redraw()
	_field.queue_redraw()


## Una pantalla nueva: la escena (con lo que diga su inspector) o, si no hay, el script solo.
static func create() -> NameInputScreen:
	if ResourceLoader.exists(DEFAULT_SCENE):
		var scene := load(DEFAULT_SCENE) as PackedScene
		if scene != null:
			var s := scene.instantiate() as NameInputScreen
			if s != null:
				return s
	return NameInputScreen.new()


## Olvida el último teclado usado (remember_page): la siguiente pantalla abre con start_page.
static func forget_pages() -> void:
	_last_pages.clear()


## El nombre de una especie para enseñarlo ("pikachu" -> "Pikachu").
static func species_name(species_id: String) -> String:
	var sp := BattleDex.get_species(species_id)
	if sp != null and not String(sp.name).is_empty():
		return sp.name
	return species_id.capitalize()


func _init() -> void:
	layer = 40


func _ready() -> void:
	RpgInput.ensure_actions()
	_load_defaults()
	text = _clip(initial_text)
	message = title
	page = start_page
	if remember_page and _last_pages.has(_page_slot()):
		page = _last_pages[_page_slot()]
	if page == Page.QWERTY and not qwerty_enabled:
		page = Page.UPPER
	_next_page = page
	_hl_page = page
	_build()
	_setup_icon()
	_dirty = false
	_hl_set(Highlight.BLINK, _rect(cursor))
	_prev = RpgInput.read_held()
	_fade = 1.0 if fade_time > 0.0 else 0.0
	_fade_dir = -1.0


## Hueco en el que se recuerda el teclado: el modo (el de B2W2) o, en CUSTOM, el tipo de icono.
func _page_slot() -> String:
	return "m%d" % mode if mode != Mode.CUSTOM else "i%d" % icon_mode


func _load_defaults() -> void:
	var tex := func(t: Texture2D, file: String) -> Texture2D:
		if t != null:
			return t
		var p := GFX_DIR + file
		return load(p) as Texture2D if ResourceLoader.exists(p) else null
	background_texture = tex.call(background_texture, "background.png")
	keys_alpha_texture = tex.call(keys_alpha_texture, "keys_alpha.png")
	keys_alpha_lit_texture = tex.call(keys_alpha_lit_texture, "keys_alpha_lit.png")
	frame_alpha_texture = tex.call(frame_alpha_texture, "frame_alpha.png")
	frame_alpha_lit_texture = tex.call(frame_alpha_lit_texture, "frame_alpha_lit.png")
	frame_alpha_blank_texture = tex.call(frame_alpha_blank_texture, "frame_alpha_blank.png")
	frame_alpha_blank_lit_texture = tex.call(frame_alpha_blank_lit_texture, "frame_alpha_blank_lit.png")
	keys_qwerty_texture = tex.call(keys_qwerty_texture, "keys_qwerty.png")
	keys_qwerty_lit_texture = tex.call(keys_qwerty_lit_texture, "keys_qwerty_lit.png")
	keys_qwerty_blank_texture = tex.call(keys_qwerty_blank_texture, "keys_qwerty_blank.png")
	keys_qwerty_blank_lit_texture = tex.call(keys_qwerty_blank_lit_texture, "keys_qwerty_blank_lit.png")
	name_bar_texture = tex.call(name_bar_texture, "name_bar.png")
	cursor_left_texture = tex.call(cursor_left_texture, "cursor_left.png")
	cursor_right_texture = tex.call(cursor_right_texture, "cursor_right.png")
	box_icon_texture = tex.call(box_icon_texture, "icon_box.png")
	var snd := func(s: AudioStream, file: String) -> AudioStream:
		if s != null:
			return s
		var p := "res://audio/sfx/ui/" + file
		return load(p) as AudioStream if ResourceLoader.exists(p) else null
	sound_cursor = snd.call(sound_cursor, "select.ogg")
	sound_type = snd.call(sound_type, "decide.ogg")
	sound_delete = snd.call(sound_delete, "name_input_delete.ogg")
	sound_switch = snd.call(sound_switch, "name_input_switch.ogg")
	sound_accept = snd.call(sound_accept, "name_input_accept.ogg")
	sound_error = snd.call(sound_error, "beep.ogg")
	if font == null and ResourceLoader.exists("res://fonts/power_clear.ttf"):
		font = load("res://fonts/power_clear.ttf")
	_make_font()


func _make_font() -> void:
	_font_dirty = false
	_font = font
	if font is FontFile:
		# Letra de píxeles: sin suavizado, como la de la DS.
		var f := (font as FontFile).duplicate() as FontFile
		f.antialiasing = TextServer.FONT_ANTIALIASING_NONE
		f.hinting = TextServer.HINTING_NONE
		f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
		_font = f
	if _font == null:
		_font = ThemeDB.fallback_font


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_bg = ColorRect.new()
	_bg.color = background_color
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_bg)
	_board = Control.new()
	_board.name = "Board"
	_board.size = SCREEN_SIZE
	_board.scale = Vector2(SCALE, SCALE)
	_board.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_board.draw.connect(_draw_board)
	_root.add_child(_board)
	# El recuadro del nombre largo: un Control que recorta (clip_contents) lo que se sale.
	_field = Control.new()
	_field.name = "NameField"
	_field.clip_contents = true
	_field.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_field.draw.connect(_draw_field)
	_board.add_child(_field)
	_place_field()
	# El fundido va encima de todo (también del recuadro).
	_fade_rect = ColorRect.new()
	_fade_rect.name = "Fade"
	_fade_rect.size = SCREEN_SIZE
	_fade_rect.color = Color(0, 0, 0, _fade)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_board.add_child(_fade_rect)
	_root.resized.connect(_center_board)
	_center_board()
	_sfx = AudioStreamPlayer.new()
	_sfx.bus = &"SFX"
	add_child(_sfx)


func _center_board() -> void:
	if _board != null and _root != null:
		_board.position = ((_root.size - SCREEN_SIZE * SCALE) / 2.0).floor()


func _place_field() -> void:
	if _field == null:
		return
	_field.position = name_field_rect.position
	_field.size = name_field_rect.size
	_field.visible = uses_field()


func _setup_icon() -> void:
	_icon_tex = null
	_player_graphics = null
	match icon_mode:
		IconMode.BOX:
			_icon_tex = box_icon_texture
		IconMode.RIVAL:
			_player_graphics = rival_graphics
			if rival_graphics != null:
				_icon_tex = rival_graphics.texture
		IconMode.PLAYER:
			var gs := player_graphics
			if gs.is_empty():
				for p in ["res://data/characters/player_normal.tres", "res://data/characters/player_girl.tres"]:
					if ResourceLoader.exists(p):
						gs.append(load(p))
			var appearance := 0
			if PlayerData.current != null:
				appearance = PlayerData.current.appearance
			if not gs.is_empty():
				_player_graphics = gs[clampi(appearance, 0, gs.size() - 1)]
				if _player_graphics != null:
					_icon_tex = _player_graphics.texture
		IconMode.POKEMON:
			_icon_tex = SpeciesSprites.icon(species, shiny, pokemon_gender == "F")
		IconMode.CUSTOM:
			_icon_tex = icon_texture
	_update_icon_region()


func _update_icon_region() -> void:
	if _icon_tex == null:
		return
	match icon_mode:
		IconMode.PLAYER, IconMode.RIVAL:
			# Mirando abajo: quieto, paso, quieto, paso (imágenes 0, 3, 0, 4 de pokeemerald).
			var image: int = [0, 3, 0, 4][(_frame_count / 16) % 4]
			_icon_region = _player_graphics.frame_region(image, false)[0]
		IconMode.POKEMON:
			# Iconos de Essentials: dos fotogramas cuadrados en fila.
			var s := float(_icon_tex.get_height())
			var frames := maxi(1, int(_icon_tex.get_width() / s))
			_icon_region = Rect2(((_frame_count / 10) % frames) * s, 0, s, s)
		_:
			_icon_region = Rect2(Vector2.ZERO, _icon_tex.get_size())


# --- Teclados ------------------------------------------------------------------------------------


func _is_qwerty(p: int = -1) -> bool:
	return (page if p < 0 else p) == Page.QWERTY


## Ancho y alto del teclado en posiciones (KeyLayout: 13×6 o 11×4).
func layout_size(p: int = -1) -> Vector2i:
	return Vector2i(11, 4) if _is_qwerty(p) else Vector2i(13, 6)


## Qué hay en una posición (AlphaLayout_GetKind / QwertyLayout_GetKind).
func kind_at(pos: Vector2i, p: int = -1) -> int:
	if _is_qwerty(p):
		match pos.y:
			0:
				return Kind.BACKSPACE if pos.x == 10 else Kind.CHAR
			1:
				return Kind.OK if pos.x == 9 else Kind.CHAR
			2:
				return Kind.SWITCH_PAGE if pos.x == 0 or pos.x == 9 else Kind.CHAR
			3:
				return Kind.SPACE if pos.x == 4 else pos.x + Kind.TYPE_UPPER
		return Kind.NONE
	if pos.y < 5:
		return Kind.CHAR
	if pos.x <= 5:
		return pos.x + Kind.TYPE_UPPER
	return Kind.NONE


## Fila y columna del carácter de una tecla CHAR en las filas del teclado.
func _cell(pos: Vector2i, p: int = -1) -> Vector2i:
	if _is_qwerty(p) and pos.y == 2:
		return Vector2i(pos.x - 1, 2)
	return pos


## El rectángulo de una tecla en tiles de la pantalla de la DS (AlphaLayout_GetRect /
## QwertyLayout_GetRect); vacío si no hay tecla.
func _rect(pos: Vector2i, p: int = -1) -> Rect2i:
	var k := kind_at(pos, p)
	var r := Rect2i()
	if _is_qwerty(p):
		match k:
			Kind.CHAR:
				var c := _cell(pos, p)
				if c.y < 0 or c.y > 2:
					return Rect2i()
				r = Rect2i(QWERTY_ROW_LEFT[c.y] + c.x * 2, QWERTY_ROW_TOP[c.y], 2, 3)
			Kind.TYPE_UPPER, Kind.TYPE_LOWER, Kind.TYPE_SYMBOLS, Kind.TYPE_QWERTY:
				r = Rect2i((pos.x + 1) * 3, 20, 3, 3)
			Kind.BACKSPACE:
				r = Rect2i(25, 8, 4, 3)
			Kind.OK:
				r = Rect2i(24, 12, 5, 3)
			Kind.SWITCH_PAGE:
				r = Rect2i(3 if pos.x == 0 else 23, 16, 4, 3)
			Kind.SPACE:
				r = Rect2i(15, 20, 12, 3)
			_:
				return Rect2i()
		if pos.x < 0 or pos.y < 0 or pos.y > 3 or (pos.y == 0 and pos.x > 10) or ((pos.y == 1 or pos.y == 2) and pos.x > 9) \
				or (pos.y == 3 and pos.x > 4):
			return Rect2i()
		return r
	if pos.x < 0 or pos.y < 0 or pos.x > 12 or pos.y > 5:
		return Rect2i()
	match k:
		Kind.CHAR:
			r = Rect2i(pos.x * 2 + 3, pos.y * 3 + 5, 2, 3)
		Kind.TYPE_UPPER, Kind.TYPE_LOWER, Kind.TYPE_SYMBOLS, Kind.TYPE_QWERTY:
			r = Rect2i((pos.x + 1) * 3, pos.y * 3 + 5, 3, 3)
		Kind.BACKSPACE:
			r = Rect2i(15, pos.y * 3 + 5, 7, 3)
		Kind.OK:
			r = Rect2i(22, pos.y * 3 + 5, 7, 3)
		_:
			return Rect2i()
	return r


func _rows(p: int = -1) -> PackedStringArray:
	match page if p < 0 else p:
		Page.LOWER:
			return lower_rows
		Page.SYMBOLS:
			return symbol_rows
		Page.QWERTY:
			return qwerty_shift_rows if qwerty_shift else qwerty_rows
	return upper_rows


## La letra de una tecla ("" si no es de letra; " " la barra y las teclas en blanco).
func char_at(pos: Vector2i, p: int = -1) -> String:
	var k := kind_at(pos, p)
	if k == Kind.SPACE:
		return " "
	if k != Kind.CHAR:
		return ""
	var c := _cell(pos, p)
	var rows := _rows(p)
	if c.y < 0 or c.y >= rows.size() or c.x < 0:
		return " "
	var row := rows[c.y]
	return row[c.x] if c.x < row.length() else " "


## La primera posición con una clase de tecla (KeyLayout_FindKind).
func find_kind(kind: int, p: int = -1) -> Vector2i:
	var size := layout_size(p)
	for y in size.y + 1:
		for x in size.x + 1:
			if kind_at(Vector2i(x, y), p) == kind:
				return Vector2i(x, y)
	return Vector2i.ZERO


## Dónde está la tecla de un carácter en el teclado que se ve (o (-1, -1)).
func find_char(ch: String) -> Vector2i:
	var size := layout_size()
	for y in size.y:
		for x in size.x:
			var pos := Vector2i(x, y)
			if kind_at(pos) == Kind.CHAR and _rect(pos).has_area() and char_at(pos) == ch:
				return pos
	return Vector2i(-1, -1)


## Centro de una tecla en píxeles de la pantalla de 320×180 (para tocarla).
func key_center(pos: Vector2i) -> Vector2:
	var r := _rect(pos)
	return BOARD_OFFSET + Vector2(r.position * 8) + Vector2(r.size * 8) / 2.0


## Un punto de la pantalla de 320×180 en coordenadas del viewport (donde llegan los toques).
func to_viewport(point: Vector2) -> Vector2:
	return _board.get_global_transform_with_canvas() * point


func _wrap(v: int, max_v: int) -> int:
	if v < 0:
		return max_v
	if v > max_v:
		return 0
	return v


## AlphaLayout_Move: la fila de abajo tiene 6 teclas; al bajar a ella se recuerda de qué columna
## se venía, y al subir se vuelve a esa columna.
func _move_alpha(d: Vector2i) -> void:
	var from_y := cursor.y
	var x := _wrap(cursor.x + d.x, 5 if from_y == 5 else 12)
	var y := _wrap(cursor.y + d.y, 5)
	cursor = Vector2i(x, y)
	if (from_y == 0 or from_y == 4) and y == 5:
		if x >= 6 and x <= 9:
			_memory[4] = x
			cursor.x = 4
		elif x >= 10:
			_memory[5] = x
			cursor.x = 5
		else:
			var slot := x * 2 / 3
			_memory[slot] = x
			cursor.x = slot
	elif from_y == 5 and y != 5:
		if x == 4:
			cursor.x = _memory[4]
		elif x == 5:
			cursor.x = _memory[5]
		elif x <= 3:
			cursor.x = _memory[x]


## QwertyLayout_Move, tal cual (las filas están desplazadas y recuerdan columnas en _memory[6..12]).
func _move_qwerty(d: Vector2i) -> void:
	var m := _memory
	var x: int
	var y: int
	match cursor.y:
		0:
			x = _wrap(cursor.x + d.x, 10)
			y = _wrap(cursor.y + d.y, 3)
			cursor = Vector2i(x, y)
			if y == 3:
				if x == 8 or x == 9:
					m[8] = x
					m[12] = x
					m[11] = 8
				elif x >= 4 and x <= 7:
					m[12] = x
					m[11] = x
				elif x == 10:
					m[12] = 10
					m[11] = 9
				if x == 0:
					cursor.x = m[6]
				elif x == 1 or x == 2:
					cursor.x = x + 1
				else:
					cursor.x = 4
			elif y == 1:
				if x == 8 or x == 9:
					m[8] = x
					m[12] = x
					m[11] = clampi(x, 4, 9)
				elif (x >= 4 and x <= 7) or x == 10:
					m[12] = x
					m[11] = clampi(x, 4, 9)
				if x == 8 or x == 9:
					cursor.x = 8
				elif x == 10:
					cursor.x = 9
		1:
			x = _wrap(cursor.x + d.x, 9)
			y = _wrap(cursor.y + d.y, 3)
			cursor = Vector2i(x, y)
			if y == 0:
				if x == 7 or x == 8:
					m[9] = x
				if x == 8:
					cursor.x = m[8]
				elif x == 9:
					cursor.x = 10
			elif y == 2:
				if x == 7 or x == 8:
					m[9] = x
				if x == 0:
					cursor.x = m[7]
				elif x == 7 or x == 8:
					cursor.x = 8
				elif x == 9:
					cursor.x = 9
				else:
					cursor.x = x + 1
		2:
			x = _wrap(cursor.x + d.x, 9)
			y = _wrap(cursor.y + d.y, 3)
			cursor = Vector2i(x, y)
			if y == 1:
				if x <= 1:
					m[7] = x
				elif x >= 4:
					m[11] = x
					m[12] = x
				if x <= 1:
					cursor.x = 0
				elif x == 8:
					cursor.x = m[9]
				elif x == 9:
					cursor.x = 9
				else:
					cursor.x = x - 1
			elif y == 3:
				if x <= 1:
					m[7] = x
				elif x >= 4 and x <= 8:
					m[11] = x
					m[12] = x
				elif x == 9:
					m[11] = 9
					m[12] = 10
				if x == 0:
					cursor.x = m[10]
				elif x >= 4:
					cursor.x = 4
		3:
			x = _wrap(cursor.x + d.x, 4)
			y = _wrap(cursor.y + d.y, 3)
			cursor = Vector2i(x, y)
			if y == 2:
				if x <= 1:
					m[10] = x
					m[6] = x
				if x == 4:
					cursor.x = m[11]
			elif y == 0:
				if x <= 1:
					m[10] = x
					m[6] = x
				if x <= 1:
					cursor.x = 0
				elif x <= 3:
					cursor.x = x - 1
				else:
					cursor.x = m[12]


func _move(d: Vector2i) -> void:
	if _is_qwerty():
		_move_qwerty(d)
	else:
		_move_alpha(d)


# --- Entrada -------------------------------------------------------------------------------------


func _physics_process(_d: float) -> void:
	_frame_count += 1
	if _dirty:
		refresh()
	_update_fade()
	if not _done and _slide_stage < 0:
		var held := RpgInput.read_held()
		if InputMap.has_action(&"nova_r") and Input.is_action_pressed(&"nova_r"):
			held |= RpgInput.R
		var keys := held & ~_prev
		if held & RpgInput.DPAD and held == _prev:
			_hold += 1
			if _hold > repeat_delay and (_hold - repeat_delay) % repeat_rate == 0:
				keys |= held & RpgInput.DPAD
		else:
			_hold = 0
		_prev = held
		if keys != 0:
			press(keys)
	_update_slide()
	_update_highlight()
	_update_icon()
	_cursor_time += 1
	_bar_time += 1
	_update_icon_region()
	if _board != null:
		_board.queue_redraw()
		_field.queue_redraw()
		_fade_rect.color = Color(0, 0, 0, _fade)


func _input(event: InputEvent) -> void:
	if _done or _board == null:
		return
	var p := Vector2.INF
	if event is InputEventScreenTouch and event.pressed:
		p = event.position
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT \
			and event.device != InputEvent.DEVICE_ID_EMULATION:
		p = event.position
	if p == Vector2.INF:
		return
	if touch(_board.get_global_transform_with_canvas().affine_inverse() * p):
		get_viewport().set_input_as_handled()


## Un fotograma con estos botones recién pulsados (máscaras de RpgInput): Keyboard_HandleKeys y
## Keyboard_HandleButtons. No hace nada mientras cambia de teclado o se cierra.
func press(keys: int) -> void:
	if _done or _slide_stage >= 0:
		return
	if _message_pending and keys & ~RpgInput.A:
		_restore_message()
	# Cruceta y Start (Start lleva el cursor a OK).
	var moved := true
	var d := Vector2i.ZERO
	if keys & RpgInput.UP:
		d = Vector2i(0, -1)
	elif keys & RpgInput.DOWN:
		d = Vector2i(0, 1)
	elif keys & RpgInput.LEFT:
		d = Vector2i(-1, 0)
	elif keys & RpgInput.RIGHT:
		d = Vector2i(1, 0)
	elif keys & RpgInput.START:
		cursor = find_kind(Kind.OK)
	else:
		moved = false
	if moved:
		if using_touch:
			if _rect(cursor).has_area():
				using_touch = false
				_hl_set(Highlight.BLINK, _rect(cursor))
				_play(sound_cursor)
		else:
			if d != Vector2i.ZERO:
				_move(d)
			if _rect(cursor).has_area():
				_play(sound_cursor)
				_hl_set(Highlight.BLINK, _rect(cursor))
	# Botones (solo uno a la vez, como B2W2).
	var acted := false
	var at := cursor
	var by_position := false
	var button: int = Kind.NONE
	if keys == RpgInput.A:
		acted = true
		by_position = true
	elif keys == RpgInput.B:
		at = find_kind(Kind.BACKSPACE)
		button = Kind.BACKSPACE
		acted = true
	elif keys == RpgInput.SELECT:
		button = _next_tab_kind()
		cursor = find_kind(button)
		at = cursor
		acted = true
	elif keys == RpgInput.R:
		_cycle_last()
	if acted and using_touch and _rect(cursor).has_area():
		_play(sound_cursor)
		using_touch = false
		_hl_set(Highlight.BLINK, _rect(cursor))
		return
	if acted:
		_select(at, by_position, button)


func _next_tab_kind() -> int:
	var t := page + 1
	if t > Page.QWERTY or (t == Page.QWERTY and not qwerty_enabled):
		t = Page.UPPER
	return t + Kind.TYPE_UPPER


## Un toque en un punto de la pantalla de 320×180: pulsa la tecla que hay ahí (Keyboard_HandleTouch)
## o hace saltar el icono. Devuelve si tocó algo.
func touch(point: Vector2) -> bool:
	if _done or _slide_stage >= 0:
		return false
	var ds := point - BOARD_OFFSET
	var size := layout_size()
	for y in size.y:
		for x in size.x:
			var pos := Vector2i(x, y)
			var r := _rect(pos)
			if not r.has_area():
				continue
			var px := Rect2(Vector2(r.position * 8), Vector2(r.size * 8))
			if ds.x >= px.position.x and ds.x <= px.end.x and ds.y >= px.position.y and ds.y <= px.end.y:
				cursor = pos
				using_touch = true
				_select(pos, true, Kind.NONE)
				return true
	if icon_mode != IconMode.NONE and _bounce < 0 and Rect2(icon_position - Vector2(16, 16), Vector2(32, 32)).has_point(point):
		_bounce = 0
		return true
	return false


## Keyboard_Select + lo que hace NameEntryTask_Input con el resultado.
func _select(at: Vector2i, by_position: bool, button: int) -> void:
	if _message_pending:
		_restore_message()
	var kind := kind_at(cursor) if by_position else button
	match kind:
		Kind.CHAR, Kind.SPACE:
			var ch := char_at(cursor)
			if ch == " " and kind == Kind.CHAR and not blank_keys_type_space:
				_play(sound_error)
			elif _has_room():
				text += ch
				_bar_time = 0
				_play(sound_type)
			else:
				_play(sound_error)
			# KEYBOARD_STATE_CHECK_FULL: con el nombre lleno, el cursor va a OK (sin límite, nunca).
			if not _has_room():
				cursor = find_kind(Kind.OK)
		Kind.TYPE_UPPER, Kind.TYPE_LOWER, Kind.TYPE_SYMBOLS, Kind.TYPE_QWERTY:
			var t: int = kind - Kind.TYPE_UPPER
			if t == Page.QWERTY and not qwerty_enabled:
				_play(sound_error)
			elif _start_switch(t):
				_play(sound_switch)
		Kind.BACKSPACE:
			if text.is_empty():
				_play(sound_error)
			else:
				text = text.left(text.length() - 1)
				_bar_time = 0
				_play(sound_delete)
		Kind.OK:
			_accept()
		Kind.SWITCH_PAGE:
			_play(sound_type)
			qwerty_shift = not qwerty_shift
	if _rect(at).has_area():
		_hl_set(Highlight.PRESSED, _rect(at))


## R: la última letra pasa de mayúscula a minúscula o al revés (KEY_RESULT_CYCLE).
func _cycle_last() -> void:
	if text.is_empty():
		_play(sound_error)
		return
	var last := text.right(1)
	var other := last.to_lower() if last != last.to_lower() else last.to_upper()
	if other == last:
		_play(sound_error)
		return
	text = text.left(text.length() - 1) + other
	_play(sound_type)


func _accept() -> void:
	var result := text
	if not has_visible_char(text):
		if default_name.is_empty() and not allow_empty:
			_play(sound_error)
			_show_message(message_empty)
			return
		result = default_name
	else:
		if is_banned(text):
			_play(sound_error)
			return
		if max_digits > 0 and count_digits(text) > max_digits:
			_play(sound_error)
			_show_message(message_digits % max_digits if "%d" in message_digits else message_digits)
			return
	_play(sound_accept)
	if remember_page:
		_last_pages[_page_slot()] = page
	_done = true
	_result = result
	_fade_dir = 1.0
	if fade_time <= 0.0:
		_finish()


func _finish() -> void:
	finished.emit(_result)
	queue_free()


func _show_message(m: String) -> void:
	message = m
	_message_pending = true


func _restore_message() -> void:
	message = title
	_message_pending = false


## Si el nombre tiene algo que no sea espacios (NameBox_HasVisibleChar).
static func has_visible_char(s: String) -> bool:
	return not s.replace(" ", "").is_empty()


## Cifras del nombre (ProfWord_HasManyDigits: 0-9 y las de ancho completo).
static func count_digits(s: String) -> int:
	var n := 0
	for i in s.length():
		var c := s.unicode_at(i)
		if (c >= 0x30 and c <= 0x39) or (c >= 0xff10 and c <= 0xff19):
			n += 1
	return n


## El nombre como lo compara ProfWord_Check: letras latinas en mayúsculas (también las de ancho
## completo) y katakana como hiragana.
static func fold(s: String) -> String:
	var out := ""
	for i in s.length():
		var c := s.unicode_at(i)
		if c >= 0x30a1 and c <= 0x30f4:
			c -= 0x60
		elif c >= 0xff41 and c <= 0xff5a:
			c = c - 0xff41 + 0x41
		elif c >= 0xff21 and c <= 0xff3a:
			c = c - 0xff21 + 0x41
		out += String.chr(c)
	return out.to_upper()


## Si el nombre entero es una palabra prohibida: de extra_banned_words y, con profanity_filter, de
## profane_words_file.
func is_banned(s: String) -> bool:
	var f := fold(s)
	for w in extra_banned_words:
		if fold(w) == f:
			return true
	return profanity_filter and _banned_words(profane_words_file).has(f)


static func _banned_words(path: String) -> Dictionary:
	if _banned_cache.has(path):
		return _banned_cache[path]
	var words := {}
	if not path.is_empty() and FileAccess.file_exists(path):
		for line in FileAccess.get_file_as_string(path).split("\n"):
			var w := line.strip_edges()
			if not w.is_empty() and not w.begins_with("#"):
				words[fold(w)] = true
	_banned_cache[path] = words
	return words


func _play(s: AudioStream) -> void:
	if s == null or _sfx == null:
		return
	_sfx.stream = s
	_sfx.play()


# --- Animaciones ---------------------------------------------------------------------------------


## Keyboard_StartSwitch: las teclas (y el marco si se va o se viene del QWERTY) suben y se
## desvanecen 7 fotogramas, cambia el teclado y bajan otros 7.
func _start_switch(t: int) -> bool:
	if _next_page == t:
		return false
	_next_page = t
	_slide_stage = 0
	_slide_frame = 0
	_slide_upper = t == Page.QWERTY or page == Page.QWERTY
	return true


## Si está cambiando de teclado o cerrándose (no admite entrada).
func is_busy() -> bool:
	return _done or _slide_stage >= 0


func _update_slide() -> void:
	const FRAMES := 7
	match _slide_stage:
		0:   # SLIDE_STAGE_OUT
			_slide_alpha = clampf(16.0 - _slide_frame * 16.0 / FRAMES, 0.0, 16.0) / 16.0
			_slide_offset = -48.0 * _slide_frame / FRAMES
			_slide_frame += 1
			if _slide_frame - 1 > FRAMES:
				_slide_frame = 0
				_slide_alpha = 0.0
				_slide_stage = 1
		1:   # SLIDE_STAGE_SWITCH (Keyboard_ApplyType)
			_slide_offset = -48.0
			_apply_page(_next_page)
			_slide_stage = 2
		2:   # SLIDE_STAGE_SHOW
			_slide_frame = FRAMES
			_slide_alpha = 0.0
			_slide_stage = 3
		3:   # SLIDE_STAGE_IN
			_slide_alpha = clampf(16.0 - _slide_frame * 16.0 / FRAMES, 0.0, 16.0) / 16.0
			_slide_offset = -48.0 * _slide_frame / FRAMES
			_slide_frame -= 1
			if _slide_frame + 1 == 0:
				_slide_stage = 4
		4:   # SLIDE_STAGE_END
			_slide_offset = 0.0
			_slide_alpha = 1.0
			_slide_upper = false
			_slide_stage = -1


func _apply_page(t: int) -> void:
	if t == page:
		return
	# KeyLayout_ConvertPos: entre las letras y el QWERTY el cursor va a la tecla de la misma clase.
	if t == Page.QWERTY or page == Page.QWERTY:
		var k := kind_at(cursor)
		var size := layout_size(t)
		var found := false
		for y in size.y + 1:
			for x in size.x + 1:
				if not found and kind_at(Vector2i(x, y), t) == k:
					cursor = Vector2i(x, y)
					found = true
	page = t
	_memory = DEFAULT_KEY_MEMORY.duplicate()


## KeyHighlight_Set: la tecla del cursor parpadea (BLINK) o destella al pulsarla (PRESSED); con el
## táctil no se ven las esquinas.
func _hl_set(mode: int, rect: Rect2i) -> void:
	_hl_mode = mode
	_hl_rect = rect
	_hl_phase = 0
	_hl_timer = 0
	_hl_page = page
	_cursor_time = 0


func _update_highlight() -> void:
	match _hl_mode:
		Highlight.BLINK:
			_hl_phase = (_hl_phase + BLINK_STEP) % 0x10000
		Highlight.PRESSED:
			_hl_phase = (_hl_phase + PRESSED_STEP) % 0x10000
			_hl_timer += 1
			if _hl_timer > 11:
				_hl_set(Highlight.OFF if using_touch else Highlight.BLINK, _rect(cursor))
	if _hl_page != page:
		_hl_set(Highlight.OFF if using_touch else Highlight.BLINK, _rect(cursor))


## Cuánto se ve el color encendido (KeyHighlight_BlendColor: (cos + 1) / 2).
func _hl_amount() -> float:
	return (cos(_hl_phase / 65536.0 * TAU) + 1.0) / 2.0


func _update_icon() -> void:
	if _bounce >= 0:
		_bounce += 1
		if _bounce > 9:
			_bounce = -1
			# NameEntry_GetPresetName: el nombre que ofrece el icono.
			var preset := icon_fill_text
			if preset.is_empty():
				if mode == Mode.POKEMON or icon_mode == IconMode.POKEMON:
					preset = initial_text if not initial_text.is_empty() else species_name(species)
				elif mode == Mode.BOX or mode == Mode.RIVAL:
					preset = initial_text
			text = _clip(preset)
			_bar_time = 0
			if _message_pending:
				_restore_message()
			_play(sound_type)


func _update_fade() -> void:
	if fade_time <= 0.0:
		_fade = 0.0
		return
	var step := 1.0 / (fade_time * Engine.physics_ticks_per_second)
	if _fade_dir < 0.0:
		_fade = maxf(0.0, _fade - step)
	elif _done:
		_fade = minf(1.0, _fade + step)
		if _fade >= 1.0:
			_finish()


# --- Dibujo --------------------------------------------------------------------------------------


func _draw_board() -> void:
	var b := _board
	if background_texture != null:
		b.draw_texture(background_texture, Vector2.ZERO)
	var qw := _is_qwerty()
	var keys_pos := BOARD_OFFSET + Vector2(0, _slide_offset)
	var frame_pos := keys_pos if _slide_upper else BOARD_OFFSET
	var keys_mod := Color(1, 1, 1, _slide_alpha)
	var frame_mod := keys_mod if _slide_upper else Color.WHITE
	var keys_tex: Texture2D
	var keys_lit: Texture2D
	if qw:
		keys_tex = keys_qwerty_texture if use_original_labels else keys_qwerty_blank_texture
		keys_lit = keys_qwerty_lit_texture if use_original_labels else keys_qwerty_blank_lit_texture
	else:
		keys_tex = keys_alpha_texture
		keys_lit = keys_alpha_lit_texture
	var lit := _lit_rects()
	# BG1: teclas, y las encendidas encima.
	if keys_tex != null:
		b.draw_texture(keys_tex, keys_pos, keys_mod)
	for l in lit:
		_draw_lit(keys_lit, keys_pos, l[0], Color(1, 1, 1, l[1] * keys_mod.a))
	# BG3: las letras de las teclas (y, en el QWERTY, los textos de sus botones).
	var size := layout_size()
	for y in size.y:
		for x in size.x:
			var pos := Vector2i(x, y)
			var k := kind_at(pos)
			var r := _rect(pos)
			if not r.has_area():
				continue
			if k == Kind.CHAR:
				var ch := char_at(pos)
				if ch != " ":
					_text_centered(keys_pos + _rect_center(r) + Vector2(-1, 0), ch, text_color, text_shadow, keys_mod.a)
			elif qw and not use_original_labels:
				_text_centered(keys_pos + _rect_center(r), _button_label(k, pos), label_color, Color(0, 0, 0, 0), keys_mod.a)
	# BG2: marco y fila de abajo de los teclados de letras.
	if not qw:
		var frame_tex := frame_alpha_texture if use_original_labels else frame_alpha_blank_texture
		var frame_lit := frame_alpha_lit_texture if use_original_labels else frame_alpha_blank_lit_texture
		if frame_tex != null:
			b.draw_texture(frame_tex, frame_pos, frame_mod)
		for l in lit:
			_draw_lit(frame_lit, frame_pos, l[0], Color(1, 1, 1, l[1] * frame_mod.a))
		if not use_original_labels:
			for x in 6:
				var pos := Vector2i(x, 5)
				_text_centered(frame_pos + _rect_center(_rect(pos)), _button_label(kind_at(pos), pos), label_color,
						Color(0, 0, 0, 0), frame_mod.a)
	_draw_name()
	_draw_icon()
	# Esquinas del cursor (cur_l / cur_r).
	if _hl_mode != Highlight.OFF and not using_touch and _hl_rect.has_area():
		var cy := _hl_rect.position.y * 8 + _hl_rect.size.y * 4 - 3
		var f := _anim_frame(CURSOR_ANIM, _cursor_time)
		_draw_frame(cursor_left_texture, f, 32, BOARD_OFFSET + Vector2(_hl_rect.position.x * 8 + 7, cy) - Vector2(16, 16))
		_draw_frame(cursor_right_texture, f, 32, BOARD_OFFSET + Vector2(_hl_rect.end.x * 8 - 7, cy) - Vector2(16, 16))
	# La pregunta, en la banda de arriba (y, con el recuadro, cuántas letras van).
	_text(Vector2(100, -1), tr(message), text_color, text_shadow)
	if uses_field() and show_length_counter:
		var c := length_counter()
		var w := _font.get_string_size(c, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		_text(Vector2(name_field_rect.end.x - w, -1), c, label_color, text_shadow)
	# El fundido lo dibuja _fade_rect, encima del recuadro del nombre.


## Rectángulos encendidos: [rect en tiles, cuánto]. La tecla del cursor, la pestaña del teclado que
## se ve y, con Mayús, las dos teclas Mayús (bancos 2, 3 y 4 de la paleta).
func _lit_rects() -> Array:
	var out: Array = []
	var hl := _hl_mode != Highlight.OFF and _hl_rect.has_area()
	var fixed: Array = [Rect2i((page + 1) * 3, 20, 3, 3)]
	if _is_qwerty() and qwerty_shift:
		fixed.append(Rect2i(3, 16, 4, 3))
		fixed.append(Rect2i(23, 16, 4, 3))
	for r in fixed:
		# La tecla del cursor manda sobre la pestaña: también parpadea (KeyHighlight_Set la pone después).
		if not (hl and r == _hl_rect):
			out.append([r, 1.0])
	if hl:
		out.append([_hl_rect, _hl_amount()])
	return out


func _draw_lit(tex: Texture2D, origin: Vector2, rect: Rect2i, mod: Color) -> void:
	if tex == null or mod.a <= 0.0:
		return
	var src := Rect2(Vector2(rect.position * 8), Vector2(rect.size * 8))
	_board.draw_texture_rect_region(tex, Rect2(origin + src.position, src.size), src, mod)


func _rect_center(r: Rect2i) -> Vector2:
	return Vector2(r.position * 8) + Vector2(r.size * 8) / 2.0


func _button_label(k: int, pos: Vector2i) -> String:
	match k:
		Kind.TYPE_UPPER, Kind.TYPE_LOWER, Kind.TYPE_SYMBOLS, Kind.TYPE_QWERTY:
			var i: int = k - Kind.TYPE_UPPER
			return tab_labels[i] if i < tab_labels.size() else ""
		Kind.BACKSPACE:
			return qwerty_delete_label if _is_qwerty() else delete_label
		Kind.OK:
			return qwerty_ok_label if _is_qwerty() else ok_label
		Kind.SWITCH_PAGE:
			return qwerty_shift_label
		Kind.SPACE:
			return qwerty_space_label
	return ""


## Las casillas del nombre (name_bar: la actual late) y sus letras (NameBox_Update). Con el recuadro
## (nombre largo o sin límite) lo dibuja _draw_field.
func _draw_name() -> void:
	if uses_field():
		return
	var start := _name_left()
	for i in max_length:
		var x := start + i * box_spacing
		var cell := 0
		if i == text.length():
			cell = _anim_frame(BAR_ANIM, _bar_time)
		_draw_frame(name_bar_texture, cell, 16, BOARD_OFFSET + Vector2(x, 29))
		if i < text.length():
			var ch := text[i]
			var w := _font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
			_text(BOARD_OFFSET + Vector2(x + box_spacing / 2 - floorf(w / 2.0), 16), ch, text_color, text_shadow)


## x de la primera casilla en la pantalla de la DS: centradas si caben 8 o menos (NameBox_Init).
func _name_left() -> int:
	var off := 0
	if max_length <= 8:
		off = maxi(0, 64 - max_length * box_spacing / 2)
	return 64 + off


## «12/20», o «12» sin límite.
func length_counter() -> String:
	return str(text.length()) if is_unlimited() else "%d/%d" % [text.length(), max_length]


## Ancho del texto con la fuente de la pantalla.
func text_width(s: String) -> float:
	if s.is_empty() or _font == null:
		return 0.0
	return _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x


## Cuánto hay que desplazar el texto del recuadro para que se vea el final y el cursor de escritura
## (la raya que late) quepa detrás.
func field_scroll() -> float:
	var caret := float(box_spacing)
	return maxf(0.0, text_width(text) + caret + field_margin - name_field_rect.size.x)


## Dónde queda el texto del recuadro (en la pantalla de 320×180), antes de recortar: empieza a la
## izquierda del recuadro si está desplazado; su final siempre cae dentro.
func field_text_rect() -> Rect2:
	var top := BOARD_OFFSET.y + 16.0
	return Rect2(name_field_rect.position.x - field_scroll(), top, text_width(text), _font.get_height(font_size))


## Lo que se ve del nombre en el recuadro: las letras enteras que caen dentro (con la marca de
## desbordamiento delante, si la hay, tapando el principio).
func visible_text() -> String:
	if not uses_field():
		return text
	var scroll := field_scroll()
	var left := scroll + (text_width(overflow_marker) + 2.0 if scroll > 0.0 and not overflow_marker.is_empty() else 0.0)
	for i in text.length() + 1:
		if text_width(text.left(i)) >= left - 0.01:
			return text.substr(i)
	return ""


## El recuadro del nombre largo: rayas a lo ancho, el texto desplazado para que se vea el final, la
## raya que late detrás de la última letra y, si no cabe, `overflow_marker` al principio. Se recorta
## en el recuadro (clip_contents).
func _draw_field() -> void:
	if not uses_field():
		return
	var f := _field
	var r := name_field_rect
	var scroll := field_scroll()
	_field_scroll = scroll
	var bar_y := BOARD_OFFSET.y + 29.0 - r.position.y
	var text_y := BOARD_OFFSET.y + 16.0 - r.position.y
	var end_x := text_width(text) - scroll
	# Rayas fijas por todo el ancho (se mueven con el texto) y la que late donde va la siguiente letra.
	var step := float(box_spacing)
	var x := -fmod(scroll, step)
	while x < r.size.x:
		if x + step <= end_x or x >= end_x + step:
			_draw_frame_on(f, name_bar_texture, 0, 16, Vector2(x, bar_y))
		x += step
	var caret := _anim_frame(BAR_ANIM, _bar_time) if _has_room() else 0
	_draw_frame_on(f, name_bar_texture, caret, 16, Vector2(end_x, bar_y))
	_text(Vector2(-scroll, text_y), text, text_color, text_shadow, 1.0, f)
	if scroll > 0.0 and not overflow_marker.is_empty():
		var mw := text_width(overflow_marker)
		f.draw_rect(Rect2(0, 0, mw + 2.0, r.size.y), background_color)
		_text(Vector2(0, text_y), overflow_marker, label_color, text_shadow, 1.0, f)


func _draw_icon() -> void:
	if _icon_tex == null or icon_mode == IconMode.NONE:
		return
	var center := icon_position
	if _bounce >= 0:
		center.y -= 12.0 * sin(_bounce * PI / 8.0)
	var size := Vector2(32, 32)
	if icon_mode == IconMode.PLAYER or icon_mode == IconMode.RIVAL:
		size = _icon_region.size * player_icon_scale
	elif icon_mode == IconMode.CUSTOM or icon_mode == IconMode.BOX:
		size = _icon_region.size
	_board.draw_texture_rect_region(_icon_tex, Rect2((center - size / 2.0).round(), size), _icon_region)
	if icon_mode == IconMode.POKEMON and pokemon_gender != "N":
		var male := pokemon_gender == "M"
		_text(icon_position + Vector2(16, -2), "♂" if male else "♀", male_color if male else female_color, text_shadow)


func _anim_frame(anim: Array, t: int) -> int:
	var total := 0
	for f in anim:
		total += f[1]
	var at := t % total
	for f in anim:
		if at < f[1]:
			return f[0]
		at -= f[1]
	return anim[0][0]


func _draw_frame(tex: Texture2D, index: int, w: int, pos: Vector2) -> void:
	_draw_frame_on(_board, tex, index, w, pos)


func _draw_frame_on(ci: CanvasItem, tex: Texture2D, index: int, w: int, pos: Vector2) -> void:
	if tex == null:
		return
	var h := tex.get_height()
	ci.draw_texture_rect_region(tex, Rect2(pos, Vector2(w, h)), Rect2(index * w, 0, w, h))


func _text(top_left: Vector2, s: String, color: Color, shadow: Color, alpha: float = 1.0, ci: CanvasItem = null) -> void:
	if s.is_empty():
		return
	if ci == null:
		ci = _board
	var base := top_left + Vector2(0, _font.get_ascent(font_size))
	if shadow.a > 0.0:
		var sh := Color(shadow, shadow.a * alpha)
		for o in [Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
			ci.draw_string(_font, base + o, s, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, sh)
	ci.draw_string(_font, base, s, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(color, color.a * alpha))


func _text_centered(center: Vector2, s: String, color: Color, shadow: Color, alpha: float = 1.0) -> void:
	if s.is_empty():
		return
	var sz := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var h := _font.get_height(font_size)
	_text((center - Vector2(sz.x, h) / 2.0).floor(), s, color, shadow, alpha)
