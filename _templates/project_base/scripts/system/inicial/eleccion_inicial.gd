class_name EleccionInicial
extends Control
## La elección del Pokémon inicial de Black 2 / White 2 (overlay 316, src/ov316/psel.c): la caja de regalo
## se abre (SEQ_SE_SW_BELLBOX_01..03 y un destello blanco), «Elige un Pokémon.», tres Poké Balls; al
## elegir una (izquierda / derecha o un clic) su Pokémon salta al frente del escenario con el foco
## (PselPoke_Update: atrás, en medio, delante) mientras los otros vuelven atrás y se oscurecen, el fondo
## toma el color de esa Ball, y al llegar sale «Pokémon de tipo X / Nombre» y su grito. A (o un clic en
## la misma Ball) pregunta «¿Es este el Pokémon que quieres?»: Sí, la Ball sale volando
## (SEQ_SE_SDEMO_03) y la pantalla se funde; No, se vuelve a elegir.
## Escena: scenes/system/eleccion_inicial.tscn. Los Pokémon, el nivel y los textos son de ConfigInicial
## (data/inicial/inicial.tres).
##
## En B2W2 la caja con las Balls es la pantalla táctil y el escenario la de arriba; aquí van juntas en
## 640 × 360: el escenario (graphics/ui/inicial/fondo_*.png, ×2) detrás, las Balls arriba con la mano
## que señala la elegida y la banda negra con el texto abajo (PselBand_LoadScreens, filas 17-22).
##
## Uso:
##   var e := EleccionInicial.open_overlay(self)
##   var indice: int = await e.elegido        # 0, 1 o 2; luego ConfigInicial.dar(indice)

signal elegido(indice: int)
signal closed

const ESCENA := "res://scenes/system/eleccion_inicial.tscn"
const NINGUNO := -1

@export var config: ConfigInicial
@export_group("Tiempos (fotogramas a 60 por segundo)")
## La caja que se abre (PSEL_INTRO_*: 278 en B2W2, el destello en el 160, las Balls en el 162 y el
## último sonido en el 202).
@export var intro_frames := 278
@export var intro_destello := 160
@export var intro_balls := 162
@export var intro_sonido := 202
## Fundidos de entrada y salida.
@export var fundido_frames := 16
## El aparecer de los Pokémon (PselPoke_StartFadeIn).
@export var aparecer_frames := 16
## Los dos saltos (sPselPokeMoves: duración y altura en píxeles de la DS) y la espera en medio.
@export var salto_frames := 8
@export var salto_altura := 32.0
@export var espera_medio := 8
## Letras por fotograma del texto.
@export var letras_por_frame := 1.0
@export_group("Disposición")
## Dónde se pinta el píxel (0, 0) del escenario de la DS y a qué escala.
@export var origen_escenario := Vector2(64, -40)
@export var escala_escenario := 2.0
## Las Balls (en la pantalla de Nova) y la mano que señala la elegida (sPselCursorPositions).
@export var balls_y := 64.0
@export var balls_separacion := 144.0
@export var cursor_alto := 40.0
## Escala del sprite del Pokémon delante (los de atrás, a 8/16 y en medio 12/16, como B2W2).
@export var escala_pokemon := 1.5
## Oscurecido de los que no se han elegido (palDark).
@export var color_oscuro := Color(0.42, 0.42, 0.5)
## La banda negra del texto.
@export var banda_y := 262.0
@export var banda_alto := 86.0
@export_group("Sonidos")
@export var sonido_caja_1: AudioStream = preload("res://audio/sfx/ui/inicial_caja_1.ogg")
@export var sonido_caja_2: AudioStream = preload("res://audio/sfx/ui/inicial_caja_2.ogg")
@export var sonido_caja_3: AudioStream = preload("res://audio/sfx/ui/inicial_caja_3.ogg")
@export var sonido_cursor: AudioStream = preload("res://audio/sfx/ui/select.ogg")
@export var sonido_decidir: AudioStream = preload("res://audio/sfx/ui/decide.ogg")
@export var sonido_elegido: AudioStream = preload("res://audio/sfx/ui/inicial_elegido.ogg")

# sPselPokeMoves: atrás, en medio y delante (píxeles de la pantalla de la DS) y escala en 16avos.
const POSICIONES := [
	[Vector2(53, 73), Vector2(90, 83), Vector2(128, 94)],
	[Vector2(128, 68), Vector2(128, 81), Vector2(128, 94)],
	[Vector2(202, 73), Vector2(165, 83), Vector2(128, 94)],
]
const ESCALAS := [8.0, 12.0, 16.0]

## La Ball elegida (NINGUNO al empezar, como el modo táctil de B2W2) y el estado.
var eleccion := NINGUNO
var estado := "intro"
var _fondos: Array[TextureRect] = []
var _balls: Array[Sprite2D] = []
var _pokes: Array[AnimatedSpeciesSprite] = []
## Dónde está cada Pokémon: 0 atrás, 2 delante.
var _sitio: Array[int] = [0, 0, 0]
var _saltando: Array[bool] = [false, false, false]
var _cursor: Sprite2D
var _cursor_cuadros: Array[Texture2D] = []
var _texto: Label
var _tipo: Label
var _velo: ColorRect
var _escribiendo := false
var _previas := 0
var _t := 0.0
var _clic := NINGUNO


static func open_overlay(host: Node, cfg: ConfigInicial = null, capa := 40) -> EleccionInicial:
	var c := CanvasLayer.new()
	c.layer = capa
	host.add_child(c)
	var e: EleccionInicial = (load(ESCENA) as PackedScene).instantiate()
	if cfg != null:
		e.config = cfg
	c.add_child(e)
	e.closed.connect(c.queue_free)
	e.ejecutar()
	return e


func _ready() -> void:
	RpgInput.ensure_actions()
	if config == null:
		config = ConfigInicial.cargar()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var negro := ColorRect.new()
	negro.color = Color.BLACK
	negro.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(negro)
	for n in 4:
		var f := TextureRect.new()
		var ruta := "res://graphics/ui/inicial/fondo_%d.png" % n
		f.texture = load(ruta) if ResourceLoader.exists(ruta) else null
		f.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		f.position = origen_escenario
		f.scale = Vector2.ONE * escala_escenario
		f.modulate.a = 1.0 if n == 3 else 0.0
		add_child(f)
		_fondos.append(f)
	for i in 3:
		var p := AnimatedSpeciesSprite.new()
		p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		p.setup(SpeciesSprites.texture(config.especie(i), false))
		p.modulate.a = 0.0
		add_child(p)
		_pokes.append(p)
		_poner(i, 0)
	var bt := BallBurst.texture(config.ball if config.ball != &"" else &"pokeball")
	for i in 3:
		var b := Sprite2D.new()
		b.texture = bt
		b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		b.scale = Vector2(2, 2)
		b.position = _pos_ball(i)
		b.visible = false
		add_child(b)
		_balls.append(b)
	for n in 64:
		var ruta := "res://graphics/ui/inicial/cursor_%d.png" % n
		if not ResourceLoader.exists(ruta):
			break
		_cursor_cuadros.append(load(ruta))
	_cursor = Sprite2D.new()
	_cursor.texture = _cursor_cuadros[0] if not _cursor_cuadros.is_empty() else null
	_cursor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_cursor.scale = Vector2(2, 2)
	_cursor.visible = false
	add_child(_cursor)
	var banda := ColorRect.new()
	banda.color = Color.BLACK
	banda.position = Vector2(0, banda_y)
	banda.size = Vector2(640, banda_alto)
	add_child(banda)
	_texto = _etiqueta(Vector2(40, banda_y + 14))
	_tipo = _etiqueta(Vector2(40, 12))
	_tipo.visible = false
	_velo = ColorRect.new()
	_velo.color = Color.BLACK
	_velo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_velo)
	# Los clics los lee la pantalla (_gui_input), no sus partes.
	for c in get_children():
		if c is Control:
			(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE


func _etiqueta(pos: Vector2) -> Label:
	var l := SummaryStyle.etiqueta("", Color.WHITE, Color(0.35, 0.35, 0.35))
	l.position = pos
	l.size = Vector2(560, 64)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD
	add_child(l)
	return l


func _pos_ball(i: int) -> Vector2:
	return Vector2(320 + (i - 1) * balls_separacion, balls_y)


func _pos_ds(v: Vector2) -> Vector2:
	return origen_escenario + v * escala_escenario


func _poner(i: int, sitio: int) -> void:
	_sitio[i] = sitio
	_pokes[i].position = _pos_ds(POSICIONES[i][sitio])
	_pokes[i].scale = Vector2.ONE * escala_pokemon * float(ESCALAS[sitio]) / 16.0
	# El de delante encima de los otros.
	_pokes[i].z_index = sitio


## Toda la pantalla, de la caja que se abre al fundido final. Devuelve la elección (y emite `elegido`).
func ejecutar() -> int:
	if not is_node_ready():
		await ready
	await _fundido(0.0, Color.BLACK, fundido_frames)
	# PSEL_MAIN_STEP_INTRO: la caja se abre.
	for f in intro_frames:
		if f == intro_destello:
			_sonar(sonido_caja_1)
			_sonar(sonido_caja_2)
			_velo.color = Color.WHITE
			_velo.color.a = 1.0
			create_tween().tween_property(_velo, "color:a", 0.0, 32.0 / 60.0)
		if f == intro_balls:
			for b in _balls:
				b.visible = true
		if f == intro_sonido:
			_sonar(sonido_caja_3)
		await _frame()
	estado = "elegir"
	# Los Pokémon aparecen mientras se escribe «Elige un Pokémon.».
	for p in _pokes:
		create_tween().tween_property(p, "modulate:a", 1.0, aparecer_frames / 60.0)
	await _escribir(config.texto_elige)
	while true:
		var i := await _elegir()
		estado = "preguntar"
		# PSEL_MAIN_STEP_ASK: la cámara se acerca a la Ball (aquí crece) y la pregunta.
		var tw := create_tween()
		tw.tween_property(_balls[i], "scale", Vector2(3, 3), 18.0 / 60.0)
		_tipo.visible = false
		await _escribir(config.texto_quieres)
		if await _si_no():
			eleccion = i
			break
		create_tween().tween_property(_balls[i], "scale", Vector2(2, 2), 18.0 / 60.0)
		estado = "elegir"
		await _escribir(config.texto_elige)
	# PSEL_MAIN_STEP_DECIDE: la Ball sale volando y la pantalla se funde.
	estado = "fin"
	_texto.text = ""
	_cursor.visible = false
	_sonar(sonido_elegido)
	var vuelo := create_tween().set_parallel()
	vuelo.tween_property(_balls[eleccion], "position:y", -40.0, 40.0 / 60.0).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	vuelo.tween_property(_balls[eleccion], "scale", Vector2(4, 4), 40.0 / 60.0)
	await vuelo.finished
	await _fundido(1.0, Color.BLACK, fundido_frames)
	elegido.emit(eleccion)
	closed.emit()
	queue_free()
	return eleccion


## PSEL_MAIN_STEP_START_CHOICE / CHOOSE: hasta que se pulse A con una elegida (o clic en la elegida).
func _elegir() -> int:
	_previas = RpgInput.read_held()
	_clic = NINGUNO
	if eleccion != NINGUNO:
		_mostrar_cursor()
	while true:
		await _frame()
		var held := RpgInput.read_held()
		var nuevas := held & ~_previas
		_previas = held
		var clic := _clic
		_clic = NINGUNO
		if clic != NINGUNO:
			if clic == eleccion:
				_sonar(sonido_decidir)
				return eleccion
			_seleccionar(clic)
			continue
		if nuevas == 0:
			continue
		if eleccion == NINGUNO:
			# Del modo táctil a las teclas: la del medio (wk->choice = 1).
			_seleccionar(1)
			continue
		if nuevas & RpgInput.A:
			_sonar(sonido_decidir)
			_cursor.visible = false
			return eleccion
		if nuevas & RpgInput.LEFT and eleccion > 0:
			_seleccionar(eleccion - 1)
		elif nuevas & RpgInput.RIGHT and eleccion < 2:
			_seleccionar(eleccion + 1)
	return eleccion


## Elige la Ball `i`: el cursor, el fondo con su color, su Pokémon al frente y los otros atrás.
func _seleccionar(i: int) -> void:
	if i == eleccion:
		return
	eleccion = i
	_sonar(sonido_cursor)
	_mostrar_cursor()
	_tipo.visible = false
	for n in 4:
		var objetivo := 1.0 if n == i else 0.0
		create_tween().tween_property(_fondos[n], "modulate:a", objetivo, 16.0 / 60.0)
	for k in 3:
		_pokes[k].modulate = Color(1, 1, 1, _pokes[k].modulate.a) if k == i else Color(color_oscuro, _pokes[k].modulate.a)
		if k == i and _sitio[k] != 2:
			_saltar(k, true)
		elif k != i and _sitio[k] != 0:
			_saltar(k, false)


func _mostrar_cursor() -> void:
	_cursor.visible = true
	_cursor.position = _pos_ball(eleccion) - Vector2(0, cursor_alto)


## PselPoke_Update: dos saltos con su parábola (atrás -> en medio -> delante, o al revés); al llegar
## delante, el tipo y el nombre y el grito (pokeArrived).
func _saltar(i: int, al_frente: bool) -> void:
	if _saltando[i]:
		return
	_saltando[i] = true
	var orden := [1, 2] if al_frente else [1, 0]
	for paso in orden.size():
		var desde := _pokes[i].position
		var hasta := _pos_ds(POSICIONES[i][orden[paso]])
		var esc0 := _pokes[i].scale.x
		var esc1 := escala_pokemon * float(ESCALAS[orden[paso]]) / 16.0
		for f in salto_frames:
			var t := float(f + 1) / salto_frames
			_pokes[i].position = desde.lerp(hasta, t) - Vector2(0, sin(t * PI) * salto_altura * escala_escenario * 0.5)
			_pokes[i].scale = Vector2.ONE * lerpf(esc0, esc1, t)
			await _frame()
		_poner(i, orden[paso])
		if paso == 0:
			for f in espera_medio:
				await _frame()
	_saltando[i] = false
	# Si mientras saltaba se eligió otro (o el mismo otra vez), se corrige.
	if eleccion == i and _sitio[i] != 2 or eleccion != i and _sitio[i] != 0:
		_saltar(i, eleccion == i)
		return
	if al_frente and eleccion == i and estado == "elegir":
		_tipo.text = config.texto_tipo % [config.tipo(i), config.nombre(i)]
		_tipo.visible = true
		_grito(config.especie(i))


func _si_no() -> bool:
	var caja := PksChoiceBox.new(PackedStringArray(["Sí", "No"]), 0, true, 1)
	caja.layer = AprenderMovimiento.capa_encima(self, 41)
	add_child(caja)
	_previas = RpgInput.read_held()
	while true:
		await _frame()
		var held := RpgInput.read_held()
		var nuevas := held & ~_previas
		_previas = held
		if caja.update(nuevas):
			break
	var si := caja.result == 0
	caja.queue_free()
	return si


## Escribe el texto letra a letra (A lo escribe de golpe) y espera a que acabe.
func _escribir(t: String) -> void:
	_texto.text = t
	_texto.visible_characters = 0
	_escribiendo = true
	var previas := RpgInput.read_held()
	var n := 0.0
	while _texto.visible_characters < t.length() and _texto.visible_characters != -1:
		await _frame()
		var held := RpgInput.read_held()
		if held & ~previas & (RpgInput.A | RpgInput.B):
			break
		previas = held
		n += letras_por_frame
		_texto.visible_characters = int(n)
	_texto.visible_characters = -1
	_escribiendo = false


func _fundido(alfa: float, color: Color, frames: int) -> void:
	_velo.color = Color(color, 1.0 - alfa)
	if frames <= 0:
		_velo.color.a = alfa
		return
	var tw := create_tween()
	tw.tween_property(_velo, "color:a", alfa, frames / 60.0)
	await tw.finished


func _frame() -> void:
	await get_tree().process_frame


func _process(delta: float) -> void:
	if _cursor != null and _cursor.visible and _cursor_cuadros.size() > 1:
		_t += delta
		_cursor.texture = _cursor_cuadros[int(_t * 30.0) % _cursor_cuadros.size()]


func _gui_input(event: InputEvent) -> void:
	# Un clic o un toque en una Ball (sPselTouchRects: círculos de 27 píxeles de la DS).
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and estado == "elegir":
		for i in 3:
			if _balls[i].visible and event.position.distance_to(_pos_ball(i)) <= 27.0 * escala_escenario:
				_clic = i
				accept_event()
				return


func _sonar(s: AudioStream) -> void:
	AprenderMovimiento.sonar(self, s)


func _grito(especie: String) -> void:
	var ruta := "res://audio/cries/%s.ogg" % BattleStageView.sprite_id(especie)
	if ResourceLoader.exists(ruta):
		var p := AudioStreamPlayer.new()
		p.bus = &"Cries"
		p.stream = load(ruta)
		add_child(p)
		p.finished.connect(p.queue_free)
		p.play()


## Tras elegir, como el evento de aspertia_city.s: da el Pokémon (ConfigInicial.dar), la fanfarria
## SEQ_ME_POKEGET con «¡X eligió a Y!» y, si `texto_mote` no está vacío, «¿Quieres ponerle un mote?»
## (Sí: la pantalla de nombres del Pokémon). `ui`: "decir" y "preguntar" como en AprenderMovimiento.
## Devuelve el Pokémon. Corrutina.
static func recibir(host: Node, cfg: ConfigInicial, indice: int, ui: Dictionary) -> PartyPokemon:
	if cfg == null:
		cfg = ConfigInicial.cargar()
	var pk := cfg.dar(indice)
	if pk == null:
		return null
	var jugador := PlayerData.current.player_name if PlayerData.current != null else ""
	NovaScript.play_fanfare("res://audio/me/pokemon_get.ogg")
	await AprenderMovimiento._decir(ui, cfg.texto_eligio % [jugador, pk.display_name()])
	while NovaScript.fanfare_playing():
		await host.get_tree().process_frame
	if not cfg.texto_mote.is_empty() and await AprenderMovimiento._preguntar(ui, cfg.texto_mote % pk.display_name()):
		var s := NameInputScreen.open_pokemon(host, pk)
		var mote: String = await s.finished
		if not mote.is_empty():
			pk.nickname = mote
	return pk


## Para NovaScript.register_screen("starter", ...) (comando choosestarter): la pantalla y, al elegir,
## `recibir` con la caja de mensajes del mapa. Pone VAR_RESULT (0-2), STR_VAR_1 (el elegido) y
## STR_VAR_2 (el del rival), y emite `closed` al acabar.
static func open_for_script(map: Node, _args: Array) -> Node:
	var sesion := AprenderMovimiento.SesionScript.new()
	map.add_child(sesion)
	_sesion_script(map, sesion)
	return sesion


static func _sesion_script(map: Node, sesion: Node) -> void:
	var cfg := ConfigInicial.cargar()
	var e := open_overlay(map, cfg)
	var i: int = await e.elegido
	var caja: Variant = map.get("message_box")
	var ui := AprenderMovimiento.ui_caja_mapa(map, caja)
	await recibir(map, cfg, i, ui)
	NovaScript.set_var("VAR_RESULT", i)
	NovaScript.set_string_var("STR_VAR_1", cfg.nombre(i))
	var rival := BattleDex.get_species(cfg.especie_rival(i))
	NovaScript.set_string_var("STR_VAR_2", rival.name if rival != null else cfg.especie_rival(i))
	sesion.emit_signal("closed")
	sesion.queue_free()
