class_name CapaEventos
extends Node2D
## Capa de eventos del lienzo (paquete 2B; diseño: docs/EDITOR_MAPAS_DISENO.md, fase 2 y 4.3).
##
## Dibuja, en coordenadas del mapa (va dentro del «Mundo» del LienzoMapa, así que el zoom y el
## desplazamiento le llegan solos), los eventos del MapaDoc:
## - PNJ y objetos (ObjectEvent) y el jugador (PlayerAvatar): con su SPRITE DE OVERWORLD REAL (el
##   RpgObjectGraphics de «graphics», leído del .tres del proyecto), en el fotograma quieto de la
##   dirección a la que mira (la inicial de su movement_type) y con los pies en su casilla, como
##   ObjectEvent._editor_preview. Sin sprite: un icono.
## - Warps, carteles, objetos ocultos y puntos de curación: un icono de color con su letra.
## - Disparadores (RpgCoordEvent): su rectángulo (size) relleno y con borde.
## Los elegidos (SesionEditor.eventos_elegidos) van resaltados en rojo de Nova. Se ven en el modo
## Eventos y, en los demás, si la opción «eventos_en_mapa» está puesta.
##
## Elegir y arrastrar lo hace la herramienta Puntero (HerrPuntero en modo EVENTOS, con el
## CmdEventoMover de 2A en `fabrica_mover`): la capa solo se redibuja con evento_cambiado, así que
## lo arrastrado se ve moverse en vivo. Doble clic en un warp emite `abrir_destino` (la pestaña abre
## el mapa destino y elige su warp; Porymap F15).
##
## Uso (lo monta la pestaña, vía INT):
##   var capa := CapaEventos.new(); capa.conectar(lienzo)
##   capa.abrir_destino.connect(func(ruta, warp): ...)
## conectar() se mete bajo lienzo/Mundo, encima de las capas; sigue el mapa del lienzo solo.

## Doble clic en un warp: abrir su mapa destino y elegir su warp de llegada.
signal abrir_destino(ruta_res: String, warp: StringName)

const Datos := preload("res://main/Tool/editor_mapas/ui/inspector/datos_evento.gd")
const Graficos := preload("res://main/Tool/editor_mapas/ui/inspector/graficos_overworld.gd")

const TAM := 16
const ALFA_DISPARADOR := 0.28
const ALFA_ICONO := 0.85
const ALFA_ELEGIDO := 0.25
## Grosor de los bordes en píxeles de PANTALLA (se divide por el zoom).
const GROSOR := 1.0
const GROSOR_ELEGIDO := 2.0

var lienzo: LienzoMapa
var mapa: MapaDoc
## Si es false, no se dibuja aunque toque (para la prueba o para esconderla a mano).
var activa: bool = true

## Lo del último dibujo, para la prueba y para buscar por píxel:
## [{"evento": EventoDoc, "tipo": StringName, "rect": Rect2 (mundo), "grafico": String (ruta_res o ""),
##   "direccion": int, "region": Rect2, "volteado": bool, "elegido": bool}]
var dibujados: Array[Dictionary] = []

var _sesion: SesionEditor
var _fuente: Font


func _init() -> void:
	name = "Eventos"
	z_index = RenderingServer.CANVAS_ITEM_Z_MAX - 3     # encima de las capas; debajo de permisos y datos
	z_as_relative = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_fuente = ThemeDB.fallback_font


# --- API -------------------------------------------------------------------------------------------

## Se mete en el lienzo (bajo su nodo «Mundo») y escucha su sesión, su vista y su entrada.
func conectar(l: LienzoMapa) -> void:
	desconectar()
	lienzo = l
	if lienzo == null:
		return
	var mundo := lienzo.get_node_or_null("Mundo")
	if get_parent() != null:
		get_parent().remove_child(self)
	(mundo if mundo != null else lienzo).add_child(self)
	lienzo.vista_cambiada.connect(_al_cambiar_vista)
	lienzo.gui_input.connect(_al_entrada_lienzo)
	_poner_sesion(lienzo.sesion)
	_poner_mapa(lienzo.mapa)


func desconectar() -> void:
	if lienzo != null and is_instance_valid(lienzo):
		if lienzo.vista_cambiada.is_connected(_al_cambiar_vista):
			lienzo.vista_cambiada.disconnect(_al_cambiar_vista)
		if lienzo.gui_input.is_connected(_al_entrada_lienzo):
			lienzo.gui_input.disconnect(_al_entrada_lienzo)
	_poner_sesion(null)
	_poner_mapa(null)
	lienzo = null


## Si se dibuja ahora (modo Eventos u opción «eventos_en_mapa»).
func se_ve() -> bool:
	if not activa or mapa == null:
		return false
	if _sesion == null:
		return true
	return _sesion.modo == SesionEditor.Modo.EVENTOS or bool(_sesion.opcion(&"eventos_en_mapa"))


## Rectángulo que ocupa un evento en el mapa (píxeles del mundo): el sprite, el icono o el
## rectángulo del disparador.
func rect_de(e: EventoDoc) -> Rect2:
	var esquina := Vector2(e.casilla() * TAM)
	var t := Datos.tipo_de(e)
	if t == &"disparador":
		return Rect2(esquina, Vector2(e.tamano() * TAM))
	var g := Datos.grafico_de(e)
	if g != null and g.texture != null:
		return Rect2(esquina + Graficos.desplazamiento(g), Vector2(g.frame_size))
	return Rect2(esquina, Vector2(TAM, TAM))


## El evento cuyo dibujo está bajo un píxel del mundo (el de encima), o null. Para elegir por el
## sprite (Porymap F10, «por sprite») si se quiere en vez de por casilla.
func evento_en_pixel(p: Vector2) -> EventoDoc:
	for i in range(dibujados.size() - 1, -1, -1):
		if (dibujados[i]["rect"] as Rect2).has_point(p):
			return dibujados[i]["evento"]
	return null


func dibujo_de(e: EventoDoc) -> Dictionary:
	for d: Dictionary in dibujados:
		if d["evento"] == e:
			return d
	return {}


# --- Sesión y mapa ---------------------------------------------------------------------------------

func _process(_delta: float) -> void:
	# El lienzo cambia de mapa con la sesión (o con mostrar_mapa sin sesión): se sigue aquí.
	if lienzo == null or not is_instance_valid(lienzo):
		return
	if lienzo.sesion != _sesion:
		_poner_sesion(lienzo.sesion)
	if lienzo.mapa != mapa:
		_poner_mapa(lienzo.mapa)


func _poner_sesion(s: SesionEditor) -> void:
	if _sesion != null:
		for par in _conexiones_sesion():
			if _sesion.is_connected(par[0], par[1]):
				_sesion.disconnect(par[0], par[1])
	_sesion = s
	if _sesion != null:
		for par in _conexiones_sesion():
			_sesion.connect(par[0], par[1])
	queue_redraw()


func _conexiones_sesion() -> Array:
	return [[&"eventos_elegidos_cambiados", _al_cambiar_elegidos], [&"modo_cambiado", _al_cambiar_modo],
		[&"opcion_cambiada", _al_cambiar_opcion]]


func _poner_mapa(m: MapaDoc) -> void:
	if mapa != null:
		if mapa.eventos_cambiados.is_connected(queue_redraw):
			mapa.eventos_cambiados.disconnect(queue_redraw)
		if mapa.evento_cambiado.is_connected(_al_cambiar_evento):
			mapa.evento_cambiado.disconnect(_al_cambiar_evento)
	mapa = m
	if mapa != null:
		mapa.eventos_cambiados.connect(queue_redraw)
		mapa.evento_cambiado.connect(_al_cambiar_evento)
	dibujados = []
	queue_redraw()


func _al_cambiar_elegidos(_e: Array) -> void:
	queue_redraw()


func _al_cambiar_modo(_m: int) -> void:
	queue_redraw()


func _al_cambiar_opcion(clave: StringName, _v: Variant) -> void:
	if clave == &"eventos_en_mapa":
		queue_redraw()


func _al_cambiar_evento(_e: EventoDoc, _prop: StringName) -> void:
	queue_redraw()


func _al_cambiar_vista(_z: float, _d: Vector2) -> void:
	queue_redraw()


## Doble clic izquierdo sobre un warp (en el modo en que se ven los eventos): abrir su destino.
func _al_entrada_lienzo(ev: InputEvent) -> void:
	var b := ev as InputEventMouseButton
	if b == null or not b.pressed or not b.double_click or b.button_index != MOUSE_BUTTON_LEFT:
		return
	if not se_ve() or lienzo == null:
		return
	var c := lienzo.pixel_a_casilla(b.position)
	var e := mapa.evento_en(c)
	if e == null:
		e = evento_en_pixel(lienzo.vista.pantalla_a_mundo(b.position))
	if e == null or e.clase != &"RpgWarp":
		return
	var destino := Datos.destino_warp(e)
	if str(destino[0]).is_empty():
		if _sesion != null:
			_sesion.avisar("El warp «%s» no tiene mapa destino." % e.nombre, SesionEditor.TipoEstado.AVISO)
		return
	abrir_destino.emit(destino[0], destino[1])


# --- Dibujo ----------------------------------------------------------------------------------------

func _draw() -> void:
	dibujados = []
	if not se_ve():
		return
	var zoom := lienzo.zoom() if lienzo != null else 1.0
	var px := 1.0 / maxf(zoom, 0.01)          # un píxel de pantalla en píxeles del mundo
	var elegidos: Array = _sesion.eventos_elegidos if _sesion != null else []
	# Orden de dibujo: disparadores debajo; luego iconos y sprites de arriba abajo (los de más abajo
	# tapan a los de detrás, como en el juego); el jugador al final de su fila.
	var lista: Array[EventoDoc] = []
	lista.append_array(mapa.eventos)
	if mapa.jugador != null:
		lista.append(mapa.jugador)
	var ordenados: Array = []
	for i in lista.size():
		var e := lista[i]
		var t := Datos.tipo_de(e)
		ordenados.append([0 if t == &"disparador" else 1, e.casilla().y, i, e, t])
	ordenados.sort_custom(func(a: Array, b: Array) -> bool:
		if a[0] != b[0]:
			return a[0] < b[0]
		if a[1] != b[1]:
			return a[1] < b[1]
		return a[2] < b[2])
	for o: Array in ordenados:
		var e: EventoDoc = o[3]
		var d := _dibujar_evento(e, o[4], px)
		d["elegido"] = e in elegidos
		dibujados.append(d)
	# La selección, encima de todo.
	for d: Dictionary in dibujados:
		if d["elegido"]:
			var r: Rect2 = d["rect"]
			var casilla := Rect2(Vector2((d["evento"] as EventoDoc).casilla() * TAM), Vector2(TAM, TAM))
			draw_rect(casilla, Color(NovaEstilo.ACENTO, ALFA_ELEGIDO), true)
			draw_rect(r.grow(px), NovaEstilo.ACENTO_CLARO, false, GROSOR_ELEGIDO * px)


func _dibujar_evento(e: EventoDoc, tipo: StringName, px: float) -> Dictionary:
	var esquina := Vector2(e.casilla() * TAM)
	var info := Datos.info_tipo(tipo)
	var color: Color = info[3]
	var d := {"evento": e, "tipo": tipo, "rect": Rect2(esquina, Vector2(TAM, TAM)), "grafico": "",
		"direccion": 0, "region": Rect2(), "volteado": false, "elegido": false}
	if tipo == &"disparador":
		var r := Rect2(esquina, Vector2(e.tamano() * TAM))
		draw_rect(r, Color(color, ALFA_DISPARADOR), true)
		draw_rect(r, color, false, GROSOR * px)
		_letra(esquina, info[2], color.darkened(0.6))
		d["rect"] = r
		return d
	var g := Datos.grafico_de(e)
	if g != null and g.texture != null:
		var dir := Datos.direccion_de(e)
		var f := Graficos.fotograma(g, dir)
		var region: Rect2 = f[0]
		var volteado: bool = f[1]
		var r := Rect2(esquina + Graficos.desplazamiento(g), Vector2(g.frame_size))
		if volteado:
			draw_set_transform(Vector2(r.position.x + r.size.x, r.position.y), 0.0, Vector2(-1, 1))
			draw_texture_rect_region(g.texture, Rect2(Vector2.ZERO, r.size), region)
			draw_set_transform(Vector2.ZERO)
		else:
			draw_texture_rect_region(g.texture, r, region)
		d["rect"] = r
		d["grafico"] = Datos.ruta_recurso(e, &"graphics")
		d["direccion"] = dir
		d["region"] = region
		d["volteado"] = volteado
		return d
	# Icono: cuadrado de color con su letra (warp, cartel, oculto, curación, objeto sin sprite).
	var caja := Rect2(esquina + Vector2(1, 1), Vector2(TAM - 2, TAM - 2))
	draw_rect(caja, Color(color, ALFA_ICONO), true)
	draw_rect(caja, color.darkened(0.5), false, GROSOR * px)
	_letra(esquina, info[2], Color(0.05, 0.05, 0.06))
	if tipo == &"warp":
		# Flecha pequeña hacia donde se sale (exit_direction), como pista de la puerta.
		_flecha(esquina, int(e.valor(&"exit_direction")) if e.valor(&"exit_direction") is int else 1, color.darkened(0.6), px)
	return d


func _letra(esquina: Vector2, letra: String, color: Color) -> void:
	if _fuente == null:
		return
	var tam_letra := 11
	var ancho := _fuente.get_string_size(letra, HORIZONTAL_ALIGNMENT_LEFT, -1, tam_letra).x
	draw_string(_fuente, esquina + Vector2((TAM - ancho) * 0.5, 12), letra, HORIZONTAL_ALIGNMENT_LEFT, -1, tam_letra, color)


func _flecha(esquina: Vector2, dir: int, color: Color, px: float) -> void:
	var c := esquina + Vector2(TAM, TAM) * 0.5
	var v: Vector2 = [Vector2.ZERO, Vector2.DOWN, Vector2.UP, Vector2.LEFT, Vector2.RIGHT][clampi(dir, 0, 4)]
	if v == Vector2.ZERO:
		return
	var punta := c + v * 7.0
	draw_line(punta, punta - v * 3.0 + v.orthogonal() * 2.5, color, GROSOR * px * 1.5)
	draw_line(punta, punta - v * 3.0 - v.orthogonal() * 2.5, color, GROSOR * px * 1.5)
