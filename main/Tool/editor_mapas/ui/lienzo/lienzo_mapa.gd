class_name LienzoMapa
extends Control
## El lienzo del editor de mapas (paquete 1A; diseño: docs/EDITOR_MAPAS_DISENO.md, 3.5 y 4.1).
##
## Dibuja las TileMapLayer REALES del MapaDoc (las de CapaDoc.capa: pintar en el modelo se ve sin
## copiar nada) bajo un Node2D, con filtro nearest y recortadas al rectángulo del lienzo. El zoom es la
## escala de ese Node2D y el desplazamiento su posición: no se reconstruye nada al hacer zoom. Godot agrupa las
## TileMapLayer en cuadrantes y descarta los que no se ven; lo demás (rejilla, cursor, vista previa,
## números) es una única superposición que solo dibuja el rectángulo visible (superposicion.gd).
##
## Árbol:
##   LienzoMapa (Control, clip_contents; sin fondo: se ve el PanelHundido de detrás)
##   ├─ Mundo (Node2D: escala = zoom, posición = desplazamiento)
##   │  ├─ Borde        las capas de «Border», atenuadas (opción «borde»)
##   │  ├─ Capas        las capas gráficas del mapa, en el orden de la escena
##   │  ├─ Permisos     la capa Permissions con su TileSet y opacidad (colisión / modo COLISION)
##   │  └─ Datos        dos Sprite2D de 1 píxel por casilla: elevación y comportamiento
##   └─ Superposicion   (pantalla) rejilla, límite, números, vista previa, contorno, cursor
##
## No es un SubViewportContainer (como decía el diseño, 3.5): Nova usa stretch «canvas_items» (base
## 1920×1080 en una ventana menor), y un SubViewport se dibuja a tamaño lógico y luego se reduce, con
## lo que las líneas de 1 px de la rejilla desaparecen y los tiles pierden píxeles. Dibujando en el
## canvas de la ventana con clip_contents todo sale a la resolución real y sin textura intermedia.
##
## Ratón: rueda = zoom en el puntero (Mayús + rueda = desplazar en horizontal); botón central,
## Espacio + arrastrar o arrastrar con la herramienta Mover = desplazar; gestos de panel táctil.
## Botones izquierdo y derecho van a la herramienta activa de la sesión (pulsar / arrastrar /
## soltar, Esc = cancelar) y cada casilla nueva bajo el ratón a SesionEditor.mover_cursor y
## Herramienta.mover_cursor.
## Atajos (manejar_atajo): Ctrl++ / Ctrl+= acercar, Ctrl+− alejar, Ctrl+0 100 %, Ctrl+9 ajustar,
## Ctrl+G rejilla, C cursor.
##
## Sin sesión (mostrar_mapa directamente) también funciona: entonces las opciones son locales.
## Las capas son del MapaDoc: el lienzo las mete en su árbol y las saca al cambiar de mapa o al
## liberarse (nunca las libera).

signal vista_cambiada(zoom: float, desplazamiento: Vector2)

const _Vista := preload("res://main/Tool/editor_mapas/ui/lienzo/controles_vista.gd")
const _Superposicion := preload("res://main/Tool/editor_mapas/ui/lienzo/superposicion.gd")

## Forma del ratón para cada Herramienta.Cursor (en su orden; CONTRATOS.md 6.1).
const _CURSORES: Array[int] = [CURSOR_ARROW, CURSOR_CROSS, CURSOR_POINTING_HAND, CURSOR_CROSS,
	CURSOR_DRAG, CURSOR_MOVE, CURSOR_CROSS, CURSOR_CROSS, CURSOR_CROSS]
## Las opciones de SesionEditor.OPCIONES que usa el lienzo (con su valor inicial) cuando no hay sesión.
const _OPCIONES_LOCALES: Dictionary = {&"rejilla": true, &"borde": true, &"cursor": true,
	&"opacidad_colision": 0.5, &"capa_activa": "", &"foco_capa": false}
const COLOR_BORDE := Color(0.5, 0.5, 0.56, 1.0)
const ALFA_FUERA_DE_FOCO := 0.3
const ALFA_DATOS := 0.5

var vista := _Vista.new()
## La pone conectar_sesion (null = sin sesión: opciones locales).
var sesion: SesionEditor
var mapa: MapaDoc
## Superposiciones de datos propias del lienzo (no son opciones de la sesión).
var ver_colision: bool = false:
	set(v):
		ver_colision = v
		_aplicar_permisos()
var ver_elevacion: bool = false:
	set(v):
		ver_elevacion = v
		_aplicar_datos()
var ver_comportamientos: bool = false:
	set(v):
		ver_comportamientos = v
		_aplicar_datos()
## Si es false, el lienzo no atiende atajos por su cuenta (la pestaña llama a manejar_atajo).
var atajos_propios: bool = true

var _mundo: Node2D
var _nodo_borde: Node2D
var _nodo_capas: Node2D
var _nodo_permisos: Node2D
var _sprite_elevacion: Sprite2D
var _sprite_comportamiento: Sprite2D
var _superposicion: Node2D

var _opciones: Dictionary = _OPCIONES_LOCALES.duplicate()
var _ocultas: Dictionary = {}          # {ruta: true}
var _vistas: Dictionary = {}           # {ruta_res: [zoom, desplazamiento]} al cambiar de mapa
var _ajustar_pendiente: bool = false
var _herramienta: Herramienta          # la conectada (vista_previa_cambiada)
var _vista_previa: Array = []
var _raton_dentro: bool = false
var _raton: Vector2 = Vector2.ZERO
var _casilla: Vector2i = Vector2i(-99999, -99999)
var _trazo: int = MOUSE_BUTTON_NONE    # botón con el que se está pintando
var _paneando: bool = false
var _espacio: bool = false
var _img_elevacion: Image
var _img_comportamiento: Image
var _comp_cache: Dictionary = {}       # {casilla: comportamiento} de las que se ven con números
var _comp_por_id: Dictionary = {}      # {metatile: comportamiento}
var _capas_bloque: Dictionary = {}     # {"Bottom": CapaDoc, …} las que hay (para leer metatiles deprisa)


func _init() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	focus_mode = FOCUS_CLICK
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_mundo = _nodo("Mundo", self)
	_nodo_borde = _nodo("Borde", _mundo)
	_nodo_borde.modulate = COLOR_BORDE
	_nodo_capas = _nodo("Capas", _mundo)
	_nodo_permisos = _nodo("Permisos", _mundo)
	var datos := _nodo("Datos", _mundo)
	datos.z_index = RenderingServer.CANVAS_ITEM_Z_MAX - 1
	datos.z_as_relative = false
	_sprite_elevacion = _sprite_datos("Elevacion", datos)
	_sprite_comportamiento = _sprite_datos("Comportamiento", datos)
	_superposicion = _Superposicion.new()
	_superposicion.name = "Superposicion"
	_superposicion.lienzo = self
	add_child(_superposicion)


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_RESIZED:
			if _ajustar_pendiente and size.x > 0 and size.y > 0:
				_ajustar_pendiente = false
				ajustar()
			_redibujar()
		NOTIFICATION_MOUSE_ENTER:
			_raton_dentro = true
		NOTIFICATION_MOUSE_EXIT:
			_raton_dentro = false
			_casilla = Vector2i(-99999, -99999)
			_redibujar()
		NOTIFICATION_PREDELETE:
			# Las TileMapLayer son del MapaDoc: se sacan antes de que el árbol las libere.
			_soltar_capas()


# --- API pública -----------------------------------------------------------------------------------

## Escucha la sesión: el mapa activo, el modo, la herramienta, la selección, el cursor y las opciones.
func conectar_sesion(s: SesionEditor) -> void:
	if sesion != null:
		for par in _conexiones_sesion():
			if sesion.is_connected(par[0], par[1]):
				sesion.disconnect(par[0], par[1])
	sesion = s
	if sesion == null:
		return
	for par in _conexiones_sesion():
		sesion.connect(par[0], par[1])
	_al_cambiar_herramienta(&"")
	mostrar_mapa(sesion.mapa)


## Enseña un mapa (null = nada). Recuerda el zoom de cada mapa; la primera vez lo ajusta.
func mostrar_mapa(m: MapaDoc) -> void:
	if m == mapa:
		_montar()
		return
	if mapa != null:
		_vistas[mapa.ruta_res] = [vista.zoom, vista.desplazamiento]
		if mapa.celdas_cambiadas.is_connected(_al_cambiar_celdas):
			mapa.celdas_cambiadas.disconnect(_al_cambiar_celdas)
			mapa.tamano_cambiado.disconnect(_al_cambiar_tamano)
			mapa.borde_cambiado.disconnect(_redibujar)
	_soltar_capas()
	mapa = m
	_ocultas = {}
	_comp_cache = {}
	_comp_por_id = {}
	if mapa == null:
		_montar()
		return
	mapa.celdas_cambiadas.connect(_al_cambiar_celdas)
	mapa.tamano_cambiado.connect(_al_cambiar_tamano)
	mapa.borde_cambiado.connect(_redibujar)
	_montar()
	if _vistas.has(mapa.ruta_res):
		vista.zoom = _vistas[mapa.ruta_res][0]
		vista.desplazamiento = _vistas[mapa.ruta_res][1]
		_aplicar_vista()
	else:
		ajustar()


func zoom() -> float:
	return vista.zoom


## Pone el zoom (1.0 = 100 %) dejando quieto el punto de pantalla `punto` (por defecto, el centro).
func poner_zoom(z: float, punto: Vector2 = Vector2(-1, -1)) -> void:
	if punto.x < 0:
		punto = size * 0.5
	if vista.poner_zoom(z, punto):
		_aplicar_vista()


func acercar(punto: Vector2 = Vector2(-1, -1)) -> void:
	poner_zoom(vista.nivel(1), _punto_zoom(punto))


func alejar(punto: Vector2 = Vector2(-1, -1)) -> void:
	poner_zoom(vista.nivel(-1), _punto_zoom(punto))


func zoom_100() -> void:
	poner_zoom(1.0, _punto_zoom(Vector2(-1, -1)))


## Zoom para ver el mapa entero, centrado. Si el lienzo aún no tiene tamaño, lo hace al tenerlo.
func ajustar() -> void:
	if mapa == null:
		return
	if size.x <= 0 or size.y <= 0:
		_ajustar_pendiente = true
		return
	vista.ajustar(Rect2(Vector2.ZERO, Vector2(mapa.tamano * MapaDoc.TILE)), size)
	_aplicar_vista()


## Desplaza la vista (píxeles de pantalla; positivo = el mapa va a la derecha / abajo).
func desplazar(delta: Vector2) -> void:
	vista.desplazar(delta)
	_aplicar_vista()


func centrar_en(c: Vector2i) -> void:
	vista.centrar((Vector2(c) + Vector2(0.5, 0.5)) * MapaDoc.TILE, size)
	_aplicar_vista()


## Píxel local del lienzo → casilla del mapa (de 16 px; puede estar fuera del mapa).
func pixel_a_casilla(p: Vector2) -> Vector2i:
	var w := vista.pantalla_a_mundo(p)
	return Vector2i(floori(w.x / MapaDoc.TILE), floori(w.y / MapaDoc.TILE))


## Esquina superior izquierda de una casilla, en píxeles locales del lienzo.
func casilla_a_pixel(c: Vector2i) -> Vector2:
	return vista.mundo_a_pantalla(Vector2(c * MapaDoc.TILE))


## Píxel local → celda de una capa en SU rejilla (8 px en «Buildings» de map_test, 16 en las demás).
func pixel_a_celda(p: Vector2, ruta_capa: String) -> Vector2i:
	var t := _tam_tile(ruta_capa)
	var w := vista.pantalla_a_mundo(p)
	return Vector2i(floori(w.x / t.x), floori(w.y / t.y))


## Casillas que se ven (aunque sea en parte).
func rect_casillas_visible() -> Rect2i:
	var r := vista.rect_visible(size)
	var a := Vector2i(floori(r.position.x / MapaDoc.TILE), floori(r.position.y / MapaDoc.TILE))
	var b := Vector2i(ceili(r.end.x / MapaDoc.TILE), ceili(r.end.y / MapaDoc.TILE))
	return Rect2i(a, b - a)


## Rejilla en la que trabajan el cursor y la herramienta: la de la capa activa (opción «capa_activa»)
## si su tileset no es de 16 px; si no, la casilla (16).
func tam_rejilla() -> Vector2i:
	var ruta: String = str(opcion(&"capa_activa"))
	return _tam_tile(ruta) if not ruta.is_empty() else Vector2i(MapaDoc.TILE, MapaDoc.TILE)


func poner_capa_visible(ruta: String, visible_: bool) -> void:
	if visible_:
		_ocultas.erase(ruta)
	else:
		_ocultas[ruta] = true
	_aplicar_capas()
	_aplicar_permisos()


func capa_visible(ruta: String) -> bool:
	return not _ocultas.has(ruta)


## La opción de la sesión (o la local si no hay sesión).
func opcion(clave: StringName) -> Variant:
	if sesion != null:
		return sesion.opcion(clave)
	return _opciones.get(clave)


## Cambia una opción en la sesión (que avisa con opcion_cambiada) o, sin sesión, en el lienzo.
func poner_opcion(clave: StringName, valor: Variant) -> void:
	if sesion != null:
		sesion.poner_opcion(clave, valor)
	else:
		_opciones[clave] = valor
		_al_cambiar_opcion(clave, valor)


## Atajos de vista. Devuelve true si el evento era uno de ellos.
func manejar_atajo(ev: InputEvent) -> bool:
	var k := ev as InputEventKey
	if k == null or not k.pressed:
		return false
	var ctrl := k.is_command_or_control_pressed()
	var tecla := k.keycode
	if k.echo and not (ctrl and tecla in [KEY_EQUAL, KEY_PLUS, KEY_KP_ADD, KEY_MINUS, KEY_KP_SUBTRACT]):
		return false
	if tecla == KEY_ESCAPE and _trazo != MOUSE_BUTTON_NONE:
		var h := _herr()
		_trazo = MOUSE_BUTTON_NONE
		if h != null:
			h.cancelar()
		return true
	if ctrl and not k.alt_pressed:
		match tecla:
			KEY_EQUAL, KEY_PLUS, KEY_KP_ADD:
				acercar()
				return true
			KEY_MINUS, KEY_KP_SUBTRACT:
				alejar()
				return true
			KEY_0, KEY_KP_0:
				zoom_100()
				return true
			KEY_9, KEY_KP_9:
				ajustar()
				return true
			KEY_G:
				poner_opcion(&"rejilla", not bool(opcion(&"rejilla")))
				return true
	elif not k.shift_pressed and not k.alt_pressed and tecla == KEY_C:
		poner_opcion(&"cursor", not bool(opcion(&"cursor")))
		return true
	return false


## Lo que la superposición dibuja de la herramienta (copia de Herramienta.vista_previa()).
func vista_previa_actual() -> Array:
	return _vista_previa


func contorno_actual() -> Rect2i:
	var h := _herr()
	return h.contorno() if h != null else Rect2i()


## Si se dibuja el cursor: opción «cursor», ratón encima y sin desplazar.
func cursor_visible() -> bool:
	return mapa != null and _raton_dentro and not _paneando and bool(opcion(&"cursor"))


## Rectángulo del cursor en la rejilla de tam_rejilla(): la casilla bajo el ratón o, con el lápiz,
## el tamaño de la selección (el pincel).
func rect_cursor() -> Rect2i:
	var tam := Vector2i.ONE
	var h := _herr()
	if sesion != null and h != null and h.id() == &"lapiz" and sesion.seleccion != null:
		tam = sesion.seleccion.tam
	return Rect2i(_casilla, tam.max(Vector2i.ONE))


## Comportamiento (custom data «behavior», RpgConst.MB_*) del metatile de una casilla; 0 si no hay.
func comportamiento_en(c: Vector2i) -> int:
	if _comp_cache.has(c):
		return _comp_cache[c]
	var b := _calcular_comportamiento(c)
	_comp_cache[c] = b
	return b


## Estadísticas del último dibujo de la superposición (las usa la prueba de rendimiento).
func estadisticas() -> Dictionary:
	return {"dibujo_us": _superposicion.ultimo_dibujo_us, "lineas_rejilla": _superposicion.lineas_rejilla,
		"salto_rejilla": _superposicion.salto_rejilla, "vista_previa": _superposicion.elementos_vista_previa,
		"numeros": _superposicion.numeros_dibujados, "dibujos": _superposicion.dibujos}


# --- Entrada ---------------------------------------------------------------------------------------

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton:
		_boton(ev as InputEventMouseButton)
	elif ev is InputEventMouseMotion:
		_movimiento(ev as InputEventMouseMotion)
	elif ev is InputEventPanGesture:
		desplazar(-(ev as InputEventPanGesture).delta * 24.0)
		accept_event()
	elif ev is InputEventMagnifyGesture:
		var g := ev as InputEventMagnifyGesture
		poner_zoom(vista.zoom * g.factor, g.position)
		accept_event()
	elif ev is InputEventKey:
		if (ev as InputEventKey).keycode == KEY_SPACE:
			_espacio = (ev as InputEventKey).pressed
		if manejar_atajo(ev):
			accept_event()


func _input(ev: InputEvent) -> void:
	# Espacio se mira aunque el lienzo no tenga el foco (no se consume: los campos lo siguen recibiendo).
	var k := ev as InputEventKey
	if k != null and k.keycode == KEY_SPACE and is_visible_in_tree():
		_espacio = k.pressed


func _unhandled_key_input(ev: InputEvent) -> void:
	if not atajos_propios or not is_visible_in_tree():
		return
	var foco := get_viewport().gui_get_focus_owner()
	if foco is LineEdit or foco is TextEdit:
		return
	if manejar_atajo(ev):
		get_viewport().set_input_as_handled()


func _boton(ev: InputEventMouseButton) -> void:
	_raton = ev.position
	match ev.button_index:
		MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
			if ev.pressed:
				var signo := 1 if ev.button_index == MOUSE_BUTTON_WHEEL_UP else -1
				if ev.shift_pressed:
					desplazar(Vector2(signo * 48.0, 0))
				else:
					poner_zoom(vista.nivel(signo), ev.position)
			accept_event()
			return
		MOUSE_BUTTON_WHEEL_LEFT, MOUSE_BUTTON_WHEEL_RIGHT:
			if ev.pressed:
				desplazar(Vector2(48.0 if ev.button_index == MOUSE_BUTTON_WHEEL_LEFT else -48.0, 0))
			accept_event()
			return
		MOUSE_BUTTON_MIDDLE:
			_poner_paneo(ev.pressed)
			accept_event()
			return
	if ev.button_index != MOUSE_BUTTON_LEFT and ev.button_index != MOUSE_BUTTON_RIGHT:
		return
	accept_event()
	if ev.pressed:
		grab_focus()
		var h := _herr()
		# Espacio + arrastrar o la herramienta Mover (M): desplazar la vista.
		var mover := h != null and h.id() == &"mover"
		if ev.button_index == MOUSE_BUTTON_LEFT and (_espacio or mover or Input.is_key_pressed(KEY_SPACE)):
			_poner_paneo(true)
			return
		if _trazo != MOUSE_BUTTON_NONE or _paneando or mapa == null:
			return
		_actualizar_casilla(ev.position, _mods(ev))
		if h != null:
			_trazo = ev.button_index
			h.pulsar(_casilla, ev.button_index, _mods(ev))
	else:
		if _paneando and ev.button_index == MOUSE_BUTTON_LEFT:
			_poner_paneo(false)
			return
		if ev.button_index == _trazo:
			_trazo = MOUSE_BUTTON_NONE
			var h := _herr()
			if h != null:
				h.soltar(_casilla_de(ev.position), _mods(ev))


func _movimiento(ev: InputEventMouseMotion) -> void:
	_raton = ev.position
	_raton_dentro = true
	if _paneando:
		desplazar(ev.relative)
		accept_event()
		return
	if mapa == null:
		return
	var c := _casilla_de(ev.position)
	if c == _casilla:
		return
	_actualizar_casilla(ev.position, _mods(ev))
	var h := _herr()
	if h != null:
		if _trazo != MOUSE_BUTTON_NONE:
			h.arrastrar(c, _mods(ev))
		else:
			h.mover_cursor(c, _mods(ev))


func _actualizar_casilla(p: Vector2, _m: int) -> void:
	var c := _casilla_de(p)
	if c == _casilla:
		return
	_casilla = c
	if sesion != null:
		sesion.mover_cursor(c)
	_redibujar()


func _casilla_de(p: Vector2) -> Vector2i:
	var t := tam_rejilla()
	var w := vista.pantalla_a_mundo(p)
	return Vector2i(floori(w.x / t.x), floori(w.y / t.y))


func _mods(ev: InputEventWithModifiers) -> int:
	return ev.get_modifiers_mask() & (KEY_MASK_SHIFT | KEY_MASK_CMD_OR_CTRL | KEY_MASK_ALT)


func _poner_paneo(si: bool) -> void:
	_paneando = si
	_aplicar_cursor_raton()
	_redibujar()


func _punto_zoom(punto: Vector2) -> Vector2:
	if punto.x >= 0:
		return punto
	return _raton if _raton_dentro else size * 0.5


# --- Sesión ----------------------------------------------------------------------------------------

func _conexiones_sesion() -> Array:
	return [[&"mapa_activado", _al_activar_mapa], [&"modo_cambiado", _al_cambiar_modo],
		[&"herramienta_cambiada", _al_cambiar_herramienta], [&"seleccion_cambiada", _al_cambiar_seleccion],
		[&"cursor_movido", _al_mover_cursor], [&"opcion_cambiada", _al_cambiar_opcion]]


func _al_activar_mapa(_ruta: String) -> void:
	mostrar_mapa(sesion.mapa)


func _al_cambiar_modo(_modo: int) -> void:
	_aplicar_permisos()


func _al_cambiar_herramienta(_id: StringName) -> void:
	if _herramienta != null and _herramienta.vista_previa_cambiada.is_connected(_al_cambiar_vista_previa):
		_herramienta.vista_previa_cambiada.disconnect(_al_cambiar_vista_previa)
	_trazo = MOUSE_BUTTON_NONE
	_herramienta = _herr()
	if _herramienta != null:
		_herramienta.vista_previa_cambiada.connect(_al_cambiar_vista_previa)
	_al_cambiar_vista_previa()
	_aplicar_cursor_raton()


func _al_cambiar_vista_previa() -> void:
	var h := _herr()
	_vista_previa = h.vista_previa() if h != null else []
	_redibujar()


func _al_cambiar_seleccion(_s: Variant) -> void:
	_redibujar()


func _al_mover_cursor(_c: Vector2i, _valida: bool) -> void:
	_redibujar()


func _al_cambiar_opcion(clave: StringName, _valor: Variant) -> void:
	match clave:
		&"borde":
			_nodo_borde.visible = bool(opcion(&"borde"))
		&"opacidad_colision":
			_aplicar_permisos()
		&"capa_activa", &"foco_capa":
			_aplicar_capas()
	_redibujar()


func _herr() -> Herramienta:
	return sesion.herramienta if sesion != null else null


# --- Mapa: montar las capas y responder a sus cambios ---------------------------------------------

func _montar() -> void:
	_soltar_capas()
	_capas_bloque = {}
	if mapa != null:
		for n: String in CatalogoMetatiles.CAPAS:
			var k := mapa.capa(n)
			if k != null:
				_capas_bloque[n] = k
	if mapa != null:
		for k: CapaDoc in mapa.capas_borde:
			_meter(k, _nodo_borde)
			k.capa.z_index = 0          # en la escena llevan z 2000/3000; aquí van debajo, atenuadas
		for k: CapaDoc in mapa.capas:
			_meter(k, _nodo_capas)
			_copiar_aspecto(k)
		if mapa.permisos != null:
			_meter(mapa.permisos, _nodo_permisos)
	_nodo_borde.visible = bool(opcion(&"borde"))
	_aplicar_capas()
	_aplicar_permisos()
	_img_elevacion = null
	_img_comportamiento = null
	_aplicar_datos()
	_redibujar()


func _meter(k: CapaDoc, padre: Node2D) -> void:
	if k.capa == null or not is_instance_valid(k.capa):
		return
	if k.capa.get_parent() != null:
		k.capa.get_parent().remove_child(k.capa)
	padre.add_child(k.capa)


## Saca del árbol las TileMapLayer del mapa (son del MapaDoc: si nadie las tiene, las libera CapaDoc).
func _soltar_capas() -> void:
	for padre: Node2D in [_nodo_borde, _nodo_capas, _nodo_permisos]:
		if padre == null:
			continue
		for n: Node in padre.get_children():
			padre.remove_child(n)


## Lo que se ve de la capa en la escena: posición, modulate, self_modulate, z_index y visible.
func _copiar_aspecto(k: CapaDoc) -> void:
	var s := k.seccion
	if s == null:
		return
	var pos: Variant = s.valor("position", Vector2.ZERO)
	k.capa.position = pos if pos is Vector2 else Vector2.ZERO
	var mod: Variant = s.valor("modulate", Color.WHITE)
	k.capa.modulate = mod if mod is Color else Color.WHITE
	var smod: Variant = s.valor("self_modulate", Color.WHITE)
	k.capa.self_modulate = smod if smod is Color else Color.WHITE
	var z: Variant = s.valor("z_index", 0)
	k.capa.z_index = int(z) if (z is int or z is float) else 0
	var vis: Variant = s.valor("visible", true)
	if vis is bool and not vis:
		_ocultas[k.ruta] = true


func _aplicar_capas() -> void:
	if mapa == null:
		return
	var activa: String = str(opcion(&"capa_activa"))
	var foco := bool(opcion(&"foco_capa")) and not activa.is_empty()
	for k: CapaDoc in mapa.capas:
		if not is_instance_valid(k.capa):
			continue
		k.capa.visible = not _ocultas.has(k.ruta)
		var base: Color = k.seccion.valor("modulate", Color.WHITE) if k.seccion != null else Color.WHITE
		if not base is Color:
			base = Color.WHITE
		if foco and k.ruta != activa:
			base.a *= ALFA_FUERA_DE_FOCO
		k.capa.modulate = base
	for k: CapaDoc in mapa.capas_borde:
		if is_instance_valid(k.capa):
			k.capa.visible = not _ocultas.has(k.ruta)


func _aplicar_permisos() -> void:
	if _nodo_permisos == null:
		return
	var modo_col := sesion != null and sesion.modo == SesionEditor.Modo.COLISION
	_nodo_permisos.visible = mapa != null and mapa.permisos != null and (ver_colision or modo_col) \
		and not _ocultas.has(MapaDoc.PERMISOS)
	_nodo_permisos.z_index = RenderingServer.CANVAS_ITEM_Z_MAX - 2
	_nodo_permisos.z_as_relative = false
	if mapa != null and mapa.permisos != null and is_instance_valid(mapa.permisos.capa):
		mapa.permisos.capa.modulate = Color(1, 1, 1, clampf(float(opcion(&"opacidad_colision")), 0.0, 1.0))


func _aplicar_datos() -> void:
	if _sprite_elevacion == null:
		return
	var elev := ver_elevacion and mapa != null and mapa.permisos != null
	var comp := ver_comportamientos and mapa != null and mapa.es_de_metatiles()
	if elev and _img_elevacion == null:
		_img_elevacion = Image.create_empty(maxi(mapa.tamano.x, 1), maxi(mapa.tamano.y, 1), false, Image.FORMAT_RGBA8)
		_pintar_elevacion(Rect2i(Vector2i.ZERO, mapa.tamano))
		_sprite_elevacion.texture = ImageTexture.create_from_image(_img_elevacion)
	if comp and _img_comportamiento == null:
		_img_comportamiento = Image.create_empty(maxi(mapa.tamano.x, 1), maxi(mapa.tamano.y, 1), false, Image.FORMAT_RGBA8)
		_pintar_comportamiento(Rect2i(Vector2i.ZERO, mapa.tamano))
		_sprite_comportamiento.texture = ImageTexture.create_from_image(_img_comportamiento)
	_sprite_elevacion.visible = elev
	_sprite_comportamiento.visible = comp
	_redibujar()


func _al_cambiar_celdas(ruta: String, rect: Rect2i) -> void:
	var r := rect.intersection(Rect2i(Vector2i.ZERO, mapa.tamano))
	if r.size.x > 0 and r.size.y > 0:
		if ruta == MapaDoc.PERMISOS and _img_elevacion != null:
			_pintar_elevacion(r)
			(_sprite_elevacion.texture as ImageTexture).update(_img_elevacion)
		if ruta in CatalogoMetatiles.CAPAS:
			for y in range(r.position.y, r.end.y):
				for x in range(r.position.x, r.end.x):
					_comp_cache.erase(Vector2i(x, y))
			if _img_comportamiento != null:
				_pintar_comportamiento(r)
				(_sprite_comportamiento.texture as ImageTexture).update(_img_comportamiento)
	_redibujar()


func _al_cambiar_tamano(_t: Vector2i) -> void:
	_comp_cache = {}
	_montar()


func _pintar_elevacion(r: Rect2i) -> void:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			var v := mapa.permisos.celda(Vector2i(x, y))
			_img_elevacion.set_pixel(x, y, Color(0, 0, 0, 0) if v.x < 0 else color_elevacion(v.z))


func _pintar_comportamiento(r: Rect2i) -> void:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			var c := Vector2i(x, y)
			var b := _calcular_comportamiento(c)
			_comp_cache[c] = b
			_img_comportamiento.set_pixel(x, y, color_comportamiento(b))


func _calcular_comportamiento(c: Vector2i) -> int:
	if mapa == null or not mapa.es_de_metatiles() or not mapa.dentro(c):
		return 0
	var cat := mapa.tileset_metatiles.catalogo()
	if cat == null:
		return 0
	var celdas := {}
	for n: String in _capas_bloque:
		celdas[n] = (_capas_bloque[n] as CapaDoc).celda(c)
	var id := cat.id_de(celdas)
	if id < 0:
		return 0
	if not _comp_por_id.has(id):
		_comp_por_id[id] = cat.comportamiento(id)
	return _comp_por_id[id]


## Color de la superposición de elevación (0..15; un tono por nivel).
static func color_elevacion(e: int) -> Color:
	return Color.from_hsv(fposmod(e / 16.0 + 0.55, 1.0), 0.75, 1.0, ALFA_DATOS)


## Color de la superposición de comportamiento (0 = MB_NORMAL, transparente).
static func color_comportamiento(b: int) -> Color:
	if b <= 0:
		return Color(0, 0, 0, 0)
	return Color.from_hsv(fposmod(b * 0.618034, 1.0), 0.8, 1.0, ALFA_DATOS)


# --- Vista -----------------------------------------------------------------------------------------

func _aplicar_vista() -> void:
	_mundo.scale = Vector2(vista.zoom, vista.zoom)
	_mundo.position = vista.desplazamiento
	if _raton_dentro and mapa != null and not _paneando:
		_actualizar_casilla(_raton, 0)
	_redibujar()
	vista_cambiada.emit(vista.zoom, vista.desplazamiento)


func _aplicar_cursor_raton() -> void:
	if _paneando:
		mouse_default_cursor_shape = CURSOR_DRAG
		return
	var h := _herr()
	var i: int = int(h.cursor()) if h != null else 0
	mouse_default_cursor_shape = _CURSORES[i] if i >= 0 and i < _CURSORES.size() else CURSOR_ARROW


func _redibujar() -> void:
	if _superposicion != null:
		_superposicion.queue_redraw()


func _tam_tile(ruta_capa: String) -> Vector2i:
	if mapa == null or ruta_capa.is_empty():
		return Vector2i(MapaDoc.TILE, MapaDoc.TILE)
	var k := mapa.capa(ruta_capa)
	if k == null or k.tileset == null:
		return Vector2i(MapaDoc.TILE, MapaDoc.TILE)
	return k.tileset.tam_tile


static func _nodo(nombre: String, padre: Node) -> Node2D:
	var n := Node2D.new()
	n.name = nombre
	padre.add_child(n)
	return n


static func _sprite_datos(nombre: String, padre: Node) -> Sprite2D:
	var s := Sprite2D.new()
	s.name = nombre
	s.centered = false
	s.scale = Vector2(MapaDoc.TILE, MapaDoc.TILE)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.visible = false
	padre.add_child(s)
	return s
