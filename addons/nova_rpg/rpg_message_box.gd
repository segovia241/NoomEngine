class_name RpgMessageBox
extends CanvasLayer
## Caja de mensajes como la de Black 2 / White 2 (src/ov036/talkmsgwin.c, field_msgbg.c y
## src/system/printsys.c de pokebw2), con su aspecto en un EstiloMensajeBW2 (data/mensajes/*.tres:
## dialogo, grito, pensamiento, cartel_0…3, sistema; docs/MENSAJES.md):
##   - el marco de piezas de 8×8 de B2W2 (normal, de pinchos u ondulado; carteles; sistema) y, si
##     alguien habla (`quien`), la cola hacia él; la caja va arriba o abajo según dónde esté
##     (ActorMsgWin_CreateAtAutoPos) y se abre creciendo desde la punta de la cola;
##   - el texto letra a letra a la velocidad de Opciones (lenta: una cada 3 fotogramas de la DS,
##     media: una cada uno, rápida: dos; con A o B, más deprisa), en líneas de 16 píxeles: cuando la
##     caja está llena espera a A con la flecha (que sube y baja) y sube una línea; un párrafo en
##     blanco ("\n\n") es otra página (la caja se limpia);
##   - los carteles entran y salen deslizándose.
## Con `hold` (show_message(texto, true), el «message» de los scripts) la última página no se
## cierra con A: se queda escrita (is_printed) hasta close(), para preguntar Sí/No debajo.
##
## Lo mueve `update(botones recién pulsados)` una vez por fotograma (RpgMap.step, Campo3DBW2): las
## animaciones van en fotogramas de 60 (los de B2W2 son de 30: se cuentan dobles).

signal closed

## Estilos de la plantilla: res://data/mensajes/<nombre>.tres.
const ESTILOS := "res://data/mensajes"
const ESTILO_DEFECTO := "dialogo"
## El escenario de la DS en Nova: 320×180 a ×2 (640×360).
const ANCHO_DS := 320
const ALTO_DS := 180

enum Estado { CERRADA, ABRIENDO, ESCRIBIENDO, ESPERA_LINEA, SUBIENDO, ESPERA_PAGINA, ESPERA_FIN, RETENIDA }

## Estilo por defecto (nombre de data/mensajes) cuando show_message no dice otro; lo comparten todas
## las cajas (el menú DEBUG > Mensajes lo cambia).
static var estilo_defecto := ESTILO_DEFECTO
## Escala de los píxeles de la DS.
var escala := 2.0
## El estilo del mensaje abierto.
var estilo: EstiloMensajeBW2
## Quién habla: un Node2D, un Node3D o un Callable() -> Vector2 (punto en la pantalla); null = nadie.
var quien: Variant = null

var _estado: Estado = Estado.CERRADA
var _open := false
var _hold := false
var _paginas: PackedStringArray = []
var _pagina := 0
var _lineas: PackedStringArray = []
var _primera := 0        # primera línea visible
var _linea := 0          # línea que se escribe
var _letras := 0         # letras escritas de esa línea
var _espera := 0         # fotogramas hasta la siguiente letra
var _rapido := false
var _subida := 0.0       # píxeles subidos al pasar de línea (0…alto_linea)
var _anim := 0           # fotogramas de abrir / cerrar / deslizar
var _cerrando := false
var _flecha_t := 0
var _abajo := true
var _caja := Rect2()      # interior de la caja, en píxeles de la DS
var _punta := Vector2()   # punta de la cola, en píxeles de la DS (o NAN)
var _escenario: Control
var _marco: Control
var _texto: Control
var _recorte: Control
var _sonido: AudioStreamPlayer
## Lo escrito de la página (oculto; como el Label de la caja anterior, lo leen las pruebas).
var _label: Label
static var _estilos: Dictionary = {}
static var _shader_texto: Shader


func _ready() -> void:
	layer = 10
	_escenario = Control.new()
	_escenario.name = "Escenario"
	_escenario.size = Vector2(ANCHO_DS, ALTO_DS)
	_escenario.scale = Vector2(escala, escala)
	_escenario.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_escenario.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_escenario)
	_marco = Control.new()
	_marco.name = "Marco"
	_marco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marco.size = _escenario.size
	_marco.draw.connect(_dibujar_marco)
	_escenario.add_child(_marco)
	_recorte = Control.new()
	_recorte.name = "Recorte"
	_recorte.clip_contents = true
	_recorte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marco.add_child(_recorte)
	_texto = Control.new()
	_texto.name = "Texto"
	_texto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_texto.draw.connect(_dibujar_texto)
	_recorte.add_child(_texto)
	_sonido = AudioStreamPlayer.new()
	_sonido.bus = &"SFX"
	add_child(_sonido)
	_label = Label.new()
	_label.visible = false
	add_child(_label)
	_escenario.visible = false


# --- API -----------------------------------------------------------------------------------------

func is_open() -> bool:
	return _open


## Abre un mensaje. `nombre_estilo`: el de data/mensajes ("" = estilo_defecto); `hablante`: quién
## habla (ver `quien`; null = nadie: sin cola).
func show_message(text: String, hold := false, nombre_estilo := "", hablante: Variant = null) -> void:
	estilo = estilo_por_nombre(nombre_estilo if not nombre_estilo.is_empty() else estilo_defecto)
	quien = hablante
	_hold = hold
	_paginas = text.split("\n\n")
	_pagina = 0
	_open = true
	_cerrando = false
	_colocar()
	_empezar_pagina()
	_escenario.visible = true
	if estilo.deslizar:
		_anim = 0
		_estado = Estado.ABRIENDO
	elif estilo.abrir_creciendo and _hay_cola():
		_anim = 0
		_estado = Estado.ABRIENDO
	else:
		_estado = Estado.ESCRIBIENDO
	_actualizar_dibujo()


## El cierre se anima solo (quien maneja la caja deja de llamar a update() al cerrarse).
func _physics_process(_delta: float) -> void:
	if _cerrando:
		_animar_cierre()


## Un fotograma (con los botones recién pulsados, máscara de RpgInput).
func update(new_keys: int) -> void:
	if not _open:
		return
	var a := new_keys & (RpgInput.A | RpgInput.B) != 0
	_flecha_t += 1
	match _estado:
		Estado.ABRIENDO:
			_anim += 1
			if _anim >= _fotogramas_entrada():
				_estado = Estado.ESCRIBIENDO
		Estado.ESCRIBIENDO:
			if a:
				_rapido = true
			_escribir()
		Estado.ESPERA_LINEA:
			if a:
				_seguir()
				_estado = Estado.SUBIENDO
				_subida = 0.0
		Estado.SUBIENDO:
			# printsys: sube la línea 4 píxeles por fotograma de la DS (2 a 60).
			_subida += 2.0
			if _subida >= estilo.alto_linea:
				_subida = 0.0
				_primera += 1
				_estado = Estado.ESCRIBIENDO
		Estado.ESPERA_PAGINA:
			if a:
				_seguir()
				_pagina += 1
				_empezar_pagina()
				_estado = Estado.ESCRIBIENDO
		Estado.ESPERA_FIN:
			if a:
				_seguir()
				_cerrar()
				return
		Estado.RETENIDA:
			pass
	_actualizar_dibujo()


## ¿Mensaje retenido (hold)?
func is_holding() -> bool:
	return _open and _hold


## ¿Ya se ha escrito entero (la última página)? (waitmessage)
func is_printed() -> bool:
	return _open and (_estado == Estado.RETENIDA or _estado == Estado.ESPERA_FIN)


## Cierra el mensaje (closemessage, o al soltar un script).
func close() -> void:
	if not _open:
		return
	_cerrar()


## El estado (para las pruebas): «escribiendo», «espera_linea»...
func estado() -> String:
	return Estado.keys()[_estado].to_lower()


## Las líneas visibles con lo escrito de cada una (para las pruebas).
func lineas_visibles() -> PackedStringArray:
	var out := PackedStringArray()
	for i in range(_primera, mini(_primera + estilo.lineas + 1, _lineas.size())):
		if i < _linea:
			out.append(_lineas[i])
		elif i == _linea:
			out.append(_lineas[i].substr(0, _letras))
	return out


## Lo escrito de la página, con sus saltos de línea originales.
func texto_escrito() -> String:
	if not _open or _pagina >= _paginas.size():
		return ""
	var n := _letras
	for k in mini(_linea, _lineas.size()):
		n += _lineas[k].length() + 1
	return _paginas[_pagina].substr(0, n).strip_edges(false, true) if _linea >= _lineas.size() else _paginas[_pagina].substr(0, n)


## La caja (interior, en píxeles de la DS) y si va abajo.
func caja() -> Rect2:
	return _caja


func va_abajo() -> bool:
	return _abajo


## Los estilos que hay en data/mensajes (sus nombres).
static func estilos_disponibles() -> PackedStringArray:
	var out := PackedStringArray()
	for f in DirAccess.get_files_at(ESTILOS):
		var n := f.trim_suffix(".remap")
		if n.ends_with(".tres"):
			out.append(n.get_basename())
	out.sort()
	return out


## Un estilo de data/mensajes (o uno sencillo si no está).
static func estilo_por_nombre(nombre: String) -> EstiloMensajeBW2:
	if _estilos.has(nombre):
		return _estilos[nombre]
	var ruta := ESTILOS.path_join(nombre + ".tres")
	var e: EstiloMensajeBW2 = load(ruta) as EstiloMensajeBW2 if ResourceLoader.exists(ruta) else null
	if e == null:
		e = EstiloMensajeBW2.new()
		e.marco = EstiloMensajeBW2.Marco.NUEVE
		e.con_cola = false
	_estilos[nombre] = e
	return e


# --- Texto ---------------------------------------------------------------------------------------

## Fotogramas (a 60) por letra y letras por paso según Opciones (text_speed.c: 3, 1, -2 a 30).
func _velocidad() -> Vector2i:
	if _rapido:
		return Vector2i(1, 4)
	match clampi(int(GameSettings.value("text_speed")), 0, 2):
		0:
			return Vector2i(6, 1)
		1:
			return Vector2i(2, 1)
	return Vector2i(1, 2)


func _escribir() -> void:
	if _espera > 0:
		_espera -= 1
		return
	var v := _velocidad()
	for i in v.y:
		if _linea >= _lineas.size():
			break
		if _letras < _lineas[_linea].length():
			_letras += 1
		if _letras >= _lineas[_linea].length():
			_linea += 1
			_letras = 0
			if _linea >= _lineas.size():
				break
			if _linea - _primera >= estilo.lineas:
				break
	_espera = v.x - 1
	if _linea >= _lineas.size():
		_rapido = false
		if _pagina < _paginas.size() - 1:
			_estado = Estado.ESPERA_PAGINA
		elif _hold:
			_estado = Estado.RETENIDA
		else:
			_estado = Estado.ESPERA_FIN
		_flecha_t = 0
	elif _linea - _primera >= estilo.lineas:
		_rapido = false
		_estado = Estado.ESPERA_LINEA
		_flecha_t = 0


func _empezar_pagina() -> void:
	_lineas = _partir(_paginas[_pagina] if _pagina < _paginas.size() else "")
	_primera = 0
	_linea = 0
	_letras = 0
	_espera = 0
	_rapido = false
	_subida = 0.0


## Parte el texto en líneas que caben en la caja (por palabras; "\n" fuerza el salto).
func _partir(texto: String) -> PackedStringArray:
	var ancho := _caja.size.x - estilo.margen.x * 2 - 2
	var out := PackedStringArray()
	for parrafo in texto.split("\n"):
		var linea := ""
		for palabra in parrafo.split(" "):
			var prueba := palabra if linea.is_empty() else linea + " " + palabra
			if linea.is_empty() or _ancho_texto(prueba) <= ancho:
				linea = prueba
			else:
				out.append(linea)
				linea = palabra
		out.append(linea)
	return out


func _fuente() -> Font:
	return estilo.fuente if estilo != null and estilo.fuente != null else ThemeDB.fallback_font


func _tam_fuente() -> int:
	var f := _fuente()
	return int(f.fixed_size) if f is FontFile and (f as FontFile).fixed_size > 0 else 12


func _ancho_texto(t: String) -> float:
	return _fuente().get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, _tam_fuente()).x


func _seguir() -> void:
	if estilo.sonido_seguir != null:
		_sonido.stream = estilo.sonido_seguir
		_sonido.play()


# --- Abrir y cerrar ------------------------------------------------------------------------------

func _fotogramas_entrada() -> int:
	if estilo.deslizar:
		return ceili(48.0 / (estilo.velocidad_deslizar / 2.0))
	return estilo.fotogramas_abrir * 2


func _cerrar() -> void:
	_open = false
	_hold = false
	_estado = Estado.CERRADA
	var anima := estilo != null and (estilo.deslizar or (estilo.abrir_creciendo and _hay_cola()))
	if anima:
		_cerrando = true
		_anim = 0
	else:
		_escenario.visible = false
	closed.emit()


func _animar_cierre() -> void:
	_anim += 1
	var total := ceili(48.0 / (estilo.velocidad_deslizar / 2.0)) if estilo.deslizar else estilo.fotogramas_cerrar * 2
	if _anim >= total:
		_cerrando = false
		if not _open:
			_escenario.visible = false
	_actualizar_dibujo()


# --- Colocación ----------------------------------------------------------------------------------

## El punto de quien habla en la pantalla del juego (640×360), o NAN.
func punto_de_quien() -> Vector2:
	if quien is Callable and (quien as Callable).is_valid():
		return (quien as Callable).call()
	if quien is Node3D and is_instance_valid(quien) and (quien as Node3D).is_inside_tree():
		var n := quien as Node3D
		var cam := n.get_viewport().get_camera_3d()
		if cam != null:
			return cam.unproject_position(n.global_position + Vector3(0, 24, 0))
	if quien is Node2D and is_instance_valid(quien) and (quien as Node2D).is_inside_tree():
		return (quien as Node2D).get_global_transform_with_canvas() * Vector2(0, -20)
	return Vector2(NAN, NAN)


func _hay_cola() -> bool:
	return estilo != null and estilo.con_cola and not is_nan(_punta.x)


func _colocar() -> void:
	var p := punto_de_quien() / escala
	_punta = p
	var sep := estilo.separacion_piezas * 8
	var lados := 16 if estilo.marco == EstiloMensajeBW2.Marco.CARTEL else 8
	var ancho := estilo.ancho_piezas * 8 if estilo.ancho_piezas > 0 else ANCHO_DS - sep * 2 - (lados - 8) * 2
	var alto := estilo.lineas * estilo.alto_linea
	match estilo.posicion:
		EstiloMensajeBW2.Posicion.ARRIBA:
			_abajo = false
		EstiloMensajeBW2.Posicion.ABAJO:
			_abajo = true
		_:
			_abajo = is_nan(p.y) or p.y < ALTO_DS / 2.0
	var x := floorf((ANCHO_DS - ancho) / 2.0)
	var y := float(ALTO_DS - 8 - alto) if _abajo else 8.0
	_caja = Rect2(x, y, ancho, alto)


# --- Dibujo --------------------------------------------------------------------------------------

func _actualizar_dibujo() -> void:
	if not is_inside_tree():
		return
	_label.text = texto_escrito()
	if _hay_cola() and quien != null:
		_punta = punto_de_quien() / escala
	var t := 1.0
	var desliz := 0.0
	if _estado == Estado.ABRIENDO or _cerrando:
		var total := float(_fotogramas_entrada()) if not _cerrando else (ceili(48.0 / (estilo.velocidad_deslizar / 2.0)) if estilo.deslizar else estilo.fotogramas_cerrar * 2.0)
		t = clampf(float(_anim) / maxf(1.0, total), 0.0, 1.0)
		if _cerrando:
			t = 1.0 - t
	if estilo.deslizar:
		desliz = (1.0 - t) * 48.0 * (1.0 if _abajo else -1.0)
		_marco.scale = Vector2.ONE
		_marco.position = Vector2(0, desliz)
	elif t < 1.0 and _hay_cola():
		# Crece desde la punta de la cola.
		_marco.pivot_offset = _punta
		_marco.scale = Vector2(t, t)
		_marco.position = Vector2.ZERO
	else:
		_marco.scale = Vector2.ONE
		_marco.position = Vector2.ZERO
	var escribe := _estado != Estado.ABRIENDO and not _cerrando
	_recorte.visible = escribe
	_recorte.position = _caja.position + Vector2(estilo.margen)
	_recorte.size = _caja.size - Vector2(estilo.margen)
	_texto.size = _recorte.size + Vector2(0, estilo.alto_linea)
	_texto.position = Vector2(0, -_subida)
	if _texto.material == null or (_texto.material as ShaderMaterial).get_shader_parameter("letra") != estilo.color_letra:
		_texto.material = _material_texto()
	_marco.queue_redraw()
	_texto.queue_redraw()


func _material_texto() -> ShaderMaterial:
	if _shader_texto == null:
		_shader_texto = Shader.new()
		_shader_texto.code = """shader_type canvas_item;
// La fuente de B2W2 trae la letra en rojo, la sombra en verde y el tercer color en azul (PrintSys).
uniform vec4 letra : source_color;
uniform vec4 sombra : source_color;
uniform vec4 extra : source_color;
uniform bool indexada = true;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (indexada) {
		if (c.a < 0.5) discard;
		COLOR = c.r > 0.5 ? letra : (c.g > 0.5 ? sombra : extra);
	} else {
		COLOR = c * letra;
	}
}
"""
	var m := ShaderMaterial.new()
	m.shader = _shader_texto
	m.set_shader_parameter("letra", estilo.color_letra)
	m.set_shader_parameter("sombra", estilo.color_sombra)
	m.set_shader_parameter("extra", estilo.color_extra)
	m.set_shader_parameter("indexada", estilo.fuente != null)
	return m


func _dibujar_texto() -> void:
	if estilo == null:
		return
	var f := _fuente()
	var tam := _tam_fuente()
	var base := f.get_ascent(tam)
	var y := 0.0
	for i in range(_primera, mini(_primera + estilo.lineas + 1, _lineas.size())):
		var t := ""
		if i < _linea:
			t = _lineas[i]
		elif i == _linea:
			t = _lineas[i].substr(0, _letras)
		if not t.is_empty():
			_texto.draw_string(f, Vector2(0, y + base), t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam)
		y += estilo.alto_linea


func _dibujar_marco() -> void:
	if estilo == null or (not _open and not _cerrando):
		return
	var c := _caja
	# El interior.
	_marco.draw_rect(c, estilo.color_fondo)
	var tex := estilo.textura_marco
	if tex != null:
		match estilo.marco:
			EstiloMensajeBW2.Marco.CARTEL:
				_marco_cartel(tex, c)
			EstiloMensajeBW2.Marco.NUEVE:
				_marco_nueve(tex, c)
			_:
				_marco_dialogo(tex, c)
	else:
		_marco.draw_rect(c.grow(1), estilo.color_borde_cola, false, 1.0)
	if _hay_cola():
		_dibujar_cola(c)
	# La flecha de «pulsa A».
	var espera := _estado in [Estado.ESPERA_LINEA, Estado.ESPERA_PAGINA, Estado.ESPERA_FIN]
	if espera and estilo.flecha != null and _open:
		var salto: int = [0, 1, 2][(_flecha_t / 8) % 3]
		var fp := c.position + c.size - Vector2(8, 8 + salto)
		_marco.draw_texture(estilo.flecha, fp)


## Una pieza de 8×8 de la tira (índice), en `celda` (píxeles de la DS), volteada si hace falta.
func _pieza(tex: Texture2D, indice: int, celda: Vector2, h := false, v := false) -> void:
	var cols := maxi(1, tex.get_width() / 8)
	var src := Rect2((indice % cols) * 8, (indice / cols) * 8, 8, 8)
	# Volteo como en la pantalla de la DS (0x400 horizontal, 0x800 vertical): con una escala de −1
	# (un rectángulo de tamaño negativo no se dibuja).
	_marco.draw_set_transform(celda + Vector2(8 if h else 0, 8 if v else 0), 0.0, Vector2(-1 if h else 1, -1 if v else 1))
	_marco.draw_texture_rect_region(tex, Rect2(0, 0, 8, 8), src)
	_marco.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Piezas de los marcos de diálogo de talkmsgwin.c (TalkMsgWin_Draw*Frame): para cada tipo, la
## esquina, las piezas junto a la esquina (arriba y al lado), el borde de arriba y el del lado.
const PIEZAS := {
	EstiloMensajeBW2.Marco.DIALOGO_NORMAL: {"esquina": 1, "junto_arriba": -1, "junto_lado": -1, "arriba": 3, "lado": 4, "cola": 2},
	EstiloMensajeBW2.Marco.DIALOGO_PINCHOS: {"esquina": 9, "junto_arriba": 0xa, "junto_lado": 0xb, "arriba": 6, "lado": 7, "cola": 8},
	# En el ondulado, 0x11 solo se voltea en vertical y 0x12 solo en horizontal (TalkMsgWin_DrawBumpyFrame).
	EstiloMensajeBW2.Marco.DIALOGO_ONDULADO: {"esquina": 0xc, "junto_arriba": 0x11, "junto_lado": 0x12, "arriba": 0xe, "lado": 0xf, "cola": 0xd, "junto_un_sentido": true},
}


func _marco_dialogo(tex: Texture2D, c: Rect2) -> void:
	var p: Dictionary = PIEZAS.get(estilo.marco, PIEZAS[EstiloMensajeBW2.Marco.DIALOGO_NORMAL])
	var w := int(c.size.x / 8)
	var h := int(c.size.y / 8)
	var x0 := c.position.x
	var y0 := c.position.y
	var junto := int(p["junto_arriba"]) >= 0
	var desde := 1 if junto else 0
	var hasta := w - 1 if junto else w
	# Bordes.
	for i in range(desde, hasta):
		_pieza(tex, p["arriba"], Vector2(x0 + i * 8, y0 - 8))
		_pieza(tex, p["arriba"], Vector2(x0 + i * 8, y0 + h * 8), false, true)
	for j in range(desde, h - (1 if junto else 0)):
		_pieza(tex, p["lado"], Vector2(x0 - 8, y0 + j * 8))
		_pieza(tex, p["lado"], Vector2(x0 + w * 8, y0 + j * 8), true, false)
	# Esquinas (y las piezas de junto a ellas).
	for esq in [[false, false], [true, false], [false, true], [true, true]]:
		var fh: bool = esq[0]
		var fv: bool = esq[1]
		var ex := x0 + w * 8 if fh else x0 - 8
		var ey := y0 + h * 8 if fv else y0 - 8
		_pieza(tex, p["esquina"], Vector2(ex, ey), fh, fv)
		if junto:
			var uno: bool = p.get("junto_un_sentido", false)
			_pieza(tex, p["junto_arriba"], Vector2(ex + (-8 if fh else 8), ey), fh and not uno, fv)
			_pieza(tex, p["junto_lado"], Vector2(ex, ey + (-8 if fv else 8)), fh, fv and not uno)


func _marco_cartel(tex: Texture2D, c: Rect2) -> void:
	# MsgBGPrinter_DrawBgWinFrame: 6×3 piezas; los lados son de 2 piezas.
	var w := int(c.size.x / 8)
	var h := int(c.size.y / 8)
	var x0 := c.position.x
	var y0 := c.position.y
	var filas := [[0, 1, 2, 4, 5], [6, 7, 8, 10, 11], [12, 13, 14, 16, 17]]
	for f in 3:
		var y := y0 - 8 if f == 0 else (y0 + h * 8 if f == 2 else 0.0)
		var cuantas := 1 if f != 1 else h
		for k in cuantas:
			var yy := y if f != 1 else y0 + k * 8
			var t: Array = filas[f]
			_pieza(tex, t[0], Vector2(x0 - 16, yy))
			_pieza(tex, t[1], Vector2(x0 - 8, yy))
			if f != 1:
				for i in w:
					_pieza(tex, t[2], Vector2(x0 + i * 8, yy))
			_pieza(tex, t[3], Vector2(x0 + w * 8, yy))
			_pieza(tex, t[4], Vector2(x0 + w * 8 + 8, yy))


func _marco_nueve(tex: Texture2D, c: Rect2) -> void:
	var w := int(c.size.x / 8)
	var h := int(c.size.y / 8)
	var x0 := c.position.x
	var y0 := c.position.y
	for i in w:
		_pieza(tex, 1, Vector2(x0 + i * 8, y0 - 8))
		_pieza(tex, 7, Vector2(x0 + i * 8, y0 + h * 8))
	for j in h:
		_pieza(tex, 3, Vector2(x0 - 8, y0 + j * 8))
		_pieza(tex, 5, Vector2(x0 + w * 8, y0 + j * 8))
	_pieza(tex, 0, Vector2(x0 - 8, y0 - 8))
	_pieza(tex, 2, Vector2(x0 + w * 8, y0 - 8))
	_pieza(tex, 6, Vector2(x0 - 8, y0 + h * 8))
	_pieza(tex, 8, Vector2(x0 + w * 8, y0 + h * 8))


## La cola: el hueco del borde (la pieza de la cola de B2W2, 2 veces, hacia donde está quien habla)
## y un triángulo de ahí a su punta, blanco con el borde gris (TalkMsgWin_DrawPolygons).
func _dibujar_cola(c: Rect2) -> void:
	var w := int(c.size.x / 8)
	var col := clampi(int((_punta.x - c.position.x) / 8.0) - 1, 1, w - 3)
	var bx := c.position.x + col * 8
	# Caja abajo: quien habla está arriba, la cola sale por el borde de arriba; y al revés.
	var fila := c.position.y - 8 if _abajo else c.end.y
	# Sin pieza de cola, la base va pegada a la caja.
	var borde := c.position.y if _abajo else c.end.y
	var tex := estilo.textura_marco
	if tex != null and estilo.marco != EstiloMensajeBW2.Marco.CARTEL and estilo.marco != EstiloMensajeBW2.Marco.NUEVE:
		var pz: Dictionary = PIEZAS.get(estilo.marco, PIEZAS[EstiloMensajeBW2.Marco.DIALOGO_NORMAL])
		_pieza(tex, pz["cola"], Vector2(bx, fila), false, not _abajo)
		_pieza(tex, pz["cola"], Vector2(bx + 8, fila), false, not _abajo)
		# La pieza de la cola es transparente por fuera (la línea del borde y el hueco empiezan unas
		# filas más adentro): la base del triángulo va donde la pieza ya es opaca de lado a lado, para
		# que la cola salga pegada a la caja sin dejar una franja transparente.
		var dentro := _filas_transparentes_cola(tex, pz["cola"])
		borde = fila + dentro if _abajo else fila + 8 - dentro
	# La base cubre las dos piezas enteras (16 píxeles).
	var a := Vector2(bx, borde)
	var b := Vector2(bx + 16, borde)
	var punta := _punta
	# Que no llegue a tocar a quien habla: se queda a 6 píxeles.
	var dir := punta - (a + b) / 2.0
	if dir.length() > 6.0:
		punta -= dir.normalized() * 6.0
	if (punta.y < borde) != _abajo:
		return
	_marco.draw_colored_polygon(PackedVector2Array([a, b, punta]), estilo.color_fondo)
	_marco.draw_line(a + Vector2(0.5, 0), punta, estilo.color_borde_cola, 1.0)
	_marco.draw_line(b - Vector2(0.5, 0), punta, estilo.color_borde_cola, 1.0)


var _cache_filas_cola := {}

## Cuántas filas (desde fuera) de la pieza de la cola no son opacas de lado a lado.
func _filas_transparentes_cola(tex: Texture2D, indice: int) -> int:
	var clave := "%d:%d" % [tex.get_instance_id(), indice]
	if _cache_filas_cola.has(clave):
		return _cache_filas_cola[clave]
	var filas := 3   # la pieza del marco normal de B2W2
	var img := tex.get_image()
	if img != null:
		if img.is_compressed():
			img.decompress()
		var cols := maxi(1, img.get_width() / 8)
		var x0 := (indice % cols) * 8
		var y0 := (indice / cols) * 8
		filas = 8
		for y in 8:
			var llena := true
			for x in 8:
				if img.get_pixel(x0 + x, y0 + y).a < 0.5:
					llena = false
					break
			if llena:
				filas = y
				break
	_cache_filas_cola[clave] = filas
	return filas
