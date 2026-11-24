class_name TrainerCardScreen
extends CanvasLayer
## La ficha de entrenador de B2W2 (FICHA en el menú del mapa): pokebw2 src/ov186/trainer_card.c (la
## ficha, su giro y sus teclas), trcard_bmp.c (dónde va cada texto) y badge_view.c (las medallas).
##
## - Anverso: el dibujo del jugador, NOMBRE, N.º ID, TIEMPO, POKéDEX (vistos, si tiene la Pokédex) y
##   DINERO, en las filas de sTrCardBmpWinDefs (casillas 4, 6, 8, 10 y 13; los valores a la derecha).
## - Reverso: las ocho medallas (GameBadges) en el recuadro de la firma; las que faltan, en sombra.
## - ← / → (o A) giran la ficha (TrainerCard_FlipSeq: se estrecha con un coseno, cambia de cara y se
##   ensancha; SEQ_SE_SW_CARD_06) y B la cierra (SEQ_SE_SW_CARD_04).
## Los gráficos los hace tools/rpg/build_bw2_ficha_entrenador.py (graphics/ui/ficha_entrenador/).
##
##   var f := TrainerCardScreen.open_overlay(self)   # self = el mapa (2D o 3D)
##   f.closed.connect(func(): ...)

signal closed

const DIR := "res://graphics/ui/ficha_entrenador/"
const SE_GIRAR := "res://audio/sfx/ui/ficha_girar.ogg"
const SE_CERRAR := "res://audio/sfx/ui/ficha_cerrar.ogg"
## Tamaño de la ficha (la pantalla de abajo de la DS).
const TAM := Vector2(256, 192)
## FlipSeq: el ángulo sube 0x400 de 0x4000 por fotograma a 30 fps: 16 pasos a cada lado, 32
## fotogramas aquí.
const FOTOGRAMAS_GIRO := 32
## El fondo se desplaza 1 píxel cada 2 VBlank en diagonal (TrainerCard_VBlank: -(frame / 2)).
const VELOCIDAD_FONDO := 30.0
## Filas del anverso (sTrCardBmpWinDefs, en píxeles): x de la etiqueta, y, y dónde acaba el valor
## (PrintRight: x de la ventana + ancho - margen).
const FILA_X := 24
const FILAS := {"nombre": [32, 152], "id": [48, 152], "tiempo": [64, 152], "pokedex": [80, 152], "dinero": [104, 232]}
## Dónde va el dibujo del jugador (TrainerCard_DrawTrainer: casillas 21, 2).
const POS_ENTRENADOR := Vector2(168, 16)
## El recuadro de la firma del reverso, donde van las medallas (4 × 2).
const RECUADRO_MEDALLAS := Rect2(32, 88, 192, 62)

var pd: PlayerData
## 0 = anverso, 1 = reverso.
var lado := 0
var girando := false
var _prev := 0
var _fondo: TextureRect
var _ficha: Control
var _anverso: Control
var _reverso: Control
var _valores := {}
var _medallas: Array[TextureRect] = []
var _sonido: AudioStreamPlayer
var _giro := 0
var _cerrada := false


static func open_overlay(host: Node, player_data: PlayerData = null) -> TrainerCardScreen:
	var s := TrainerCardScreen.new()
	s.pd = player_data if player_data != null else PlayerData.current
	host.add_child(s)
	return s


func _init() -> void:
	layer = 30


func _ready() -> void:
	RpgInput.ensure_actions()
	_prev = RpgInput.read_held()   # la A que la abrió no cuenta
	var raiz := Control.new()
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	GameTheme.apply(raiz)
	add_child(raiz)
	_fondo = TextureRect.new()
	_fondo.texture = _tex("fondo.png")
	_fondo.stretch_mode = TextureRect.STRETCH_TILE
	_fondo.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_fondo.position = Vector2(-256, -256)
	raiz.add_child(_fondo)
	_ficha = Control.new()
	_ficha.size = TAM
	_ficha.pivot_offset = TAM / 2
	raiz.add_child(_ficha)
	_anverso = _cara("anverso.png")
	_reverso = _cara("reverso.png")
	_montar_anverso()
	_montar_reverso()
	_reverso.visible = false
	_sonido = AudioStreamPlayer.new()
	_sonido.bus = &"SFX"
	add_child(_sonido)
	get_viewport().size_changed.connect(_colocar)
	_colocar()
	refrescar()


func _tex(nombre: String) -> Texture2D:
	return load(DIR + nombre) as Texture2D if ResourceLoader.exists(DIR + nombre) else null


func _cara(fondo: String) -> Control:
	var c := Control.new()
	c.size = TAM
	_ficha.add_child(c)
	var t := TextureRect.new()
	t.texture = _tex(fondo)
	c.add_child(t)
	return c


func _etiqueta(padre: Control, texto: String, pos: Vector2, derecha := -1.0) -> Label:
	var l := Label.new()
	l.theme_type_variation = GameTheme.ETIQUETA_MENSAJE
	l.text = texto
	l.position = pos
	if derecha >= 0.0:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		l.position = Vector2(pos.x, pos.y)
		l.size = Vector2(derecha - pos.x, 16)
	padre.add_child(l)
	return l


func _montar_anverso() -> void:
	var foto := TextureRect.new()
	foto.name = "Entrenador"
	foto.texture = _tex("entrenador_chica.png" if pd != null and pd.appearance == 1 else "entrenador_chico.png")
	foto.position = POS_ENTRENADOR
	_anverso.add_child(foto)
	var nombres := {"nombre": "NOMBRE", "id": "N.º ID", "tiempo": "TIEMPO", "pokedex": "POKéDEX", "dinero": "DINERO"}
	for k in FILAS:
		var f: Array = FILAS[k]
		_etiqueta(_anverso, nombres[k], Vector2(FILA_X, f[0] - 2))
		_valores[k] = _etiqueta(_anverso, "", Vector2(FILA_X, f[0] - 2), f[1])


func _montar_reverso() -> void:
	_valores["medallas"] = _etiqueta(_reverso, "", Vector2(24, 30), 232)
	_etiqueta(_reverso, "MEDALLAS", Vector2(24, 30))
	var celda := Vector2(RECUADRO_MEDALLAS.size.x / 4, RECUADRO_MEDALLAS.size.y / 2)
	for i in GameBadges.count():
		var t := TextureRect.new()
		t.name = "Medalla%d" % (i + 1)
		t.texture = GameBadges.icon(i)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.position = RECUADRO_MEDALLAS.position + Vector2(i % 4, i / 4) * celda + Vector2(2, 1)
		t.size = celda - Vector2(4, 2)
		t.tooltip_text = GameBadges.name_of(i)
		_reverso.add_child(t)
		_medallas.append(t)


## Vuelve a escribir los datos (por si cambian con la ficha abierta).
func refrescar() -> void:
	if pd == null:
		return
	_valores["nombre"].text = pd.player_name
	_valores["id"].text = "%05d" % pd.trainer_id
	var segundos := int(pd.play_seconds())
	_valores["tiempo"].text = "%d:%02d" % [segundos / 3600, (segundos / 60) % 60]
	_valores["pokedex"].text = str(pd.pokedex.seen_count())
	_valores["dinero"].text = "%d $" % pd.money
	var n := 0
	for i in _medallas.size():
		var tiene := GameBadges.has(i, pd)
		n += 1 if tiene else 0
		# Las que faltan, en sombra (la caja de B2W2 deja su hueco).
		_medallas[i].modulate = Color.WHITE if tiene else Color(0, 0, 0, 0.35)
	_valores["medallas"].text = "%d / %d" % [n, _medallas.size()]


## ¿Tiene la medalla `i` a la vista? (para las pruebas)
func medalla_visible(i: int) -> bool:
	return i >= 0 and i < _medallas.size() and _medallas[i].modulate == Color.WHITE


func _colocar() -> void:
	var vista := get_viewport().get_visible_rect().size
	if not girando:
		var escala := _escala_base()
		_ficha.scale = Vector2(escala, escala)
	_ficha.position = ((vista - TAM) / 2).floor()
	_fondo.size = vista + Vector2(512, 512)


func _escala_base() -> float:
	var vista := get_viewport().get_visible_rect().size
	return maxf(1.0, floorf(minf(vista.x / TAM.x, vista.y / TAM.y)))


func _sonar(ruta: String) -> void:
	if ResourceLoader.exists(ruta):
		_sonido.stream = load(ruta)
		_sonido.play()


## TrainerCard_FlipSeq: se estrecha (coseno), cambia de cara a la mitad y se ensancha.
func girar() -> void:
	if girando:
		return
	girando = true
	_giro = 0
	_sonar(SE_GIRAR)


func _physics_process(delta: float) -> void:
	if _cerrada:
		return
	_fondo.position -= Vector2.ONE * VELOCIDAD_FONDO * delta
	if _fondo.position.x <= -512:
		_fondo.position += Vector2(256, 256)
	var base := _escala_base()
	if girando:
		_giro += 1
		var mitad := FOTOGRAMAS_GIRO / 2
		var t := float(_giro) / mitad
		if _giro == mitad:
			lado = 1 - lado
			_anverso.visible = lado == 0
			_reverso.visible = lado == 1
			refrescar()
		var angulo := t * PI / 2 if _giro <= mitad else (2.0 - t) * PI / 2
		_ficha.scale = Vector2(maxf(cos(angulo), 1.0 / 32.0) * base, base)
		if _giro >= FOTOGRAMAS_GIRO:
			girando = false
			_ficha.scale = Vector2(base, base)
	var held := RpgInput.read_held()
	var keys := held & ~_prev
	_prev = held
	if keys == 0 or girando:
		return
	if keys & RpgInput.B:
		cerrar()
	elif keys & (RpgInput.LEFT | RpgInput.RIGHT | RpgInput.A):
		girar()


func cerrar() -> void:
	if _cerrada:
		return
	_cerrada = true
	_sonar(SE_CERRAR)
	visible = false
	closed.emit()
	# Que se oiga el sonido de cerrar antes de borrarse.
	if _sonido.playing:
		_sonido.finished.connect(queue_free)
	else:
		queue_free()
