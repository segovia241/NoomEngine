## Puntero (P) con lo de eventos de la fase 2 (Porymap F10, F11, F14). Sustituye a HerrPuntero con
## el mismo id (&"puntero": SesionEditor.registrar_herramienta lo cambia): en los modos Mapa y
## Colisión hace lo mismo que él; en el modo Eventos:
##   - clic en un evento: lo elige (Ctrl: lo añade o lo quita de la selección) y arrastrar mueve
##     todos los elegidos (CmdEventoMover, una entrada por arrastre; sin salir del mapa);
##   - arrastrar desde una casilla vacía: rectángulo de selección (con Ctrl, se suma a la que hay);
##     un clic en vacío sin arrastrar deselecciona;
##   - Mayús + arrastrar desde vacío: mueve todos los eventos del mapa (F14);
##   - clic derecho arrastrando: regla (de HerrPuntero).
## Paquete 2A.
class_name HerrEventoPuntero
extends HerrPuntero

var _caja: bool = false               # rectángulo de selección en curso
var _caja_suma: bool = false
var _elegidos_previos: Array[EventoDoc] = []
var _arrastrando: bool = false        # moviendo eventos (los elegidos o, con Mayús, todos)
var _a_mover: Array[EventoDoc] = []
var _aplicado: Vector2i = Vector2i.ZERO


func pulsar(c: Vector2i, boton: MouseButton, mods: int) -> void:
	var m := _mapa()
	if m == null or _modo() != SesionEditor.Modo.EVENTOS or boton != MOUSE_BUTTON_LEFT:
		super(c, boton, mods)
		return
	_inicio = c
	_fin = c
	_cursor = c
	var e := m.evento_en(c)
	if e == null:
		if mods & KEY_MASK_SHIFT != 0:
			var todos: Array[EventoDoc] = m.eventos.duplicate()
			if m.jugador != null:
				todos.append(m.jugador)
			_empezar_arrastre(todos)
			return
		_caja = true
		_caja_suma = _ctrl(mods)
		_elegidos_previos = sesion.eventos_elegidos.duplicate()
		vista_previa_cambiada.emit()
		return
	var elegidos: Array[EventoDoc] = sesion.eventos_elegidos.duplicate()
	if _ctrl(mods):
		if e in elegidos:
			elegidos.erase(e)
		else:
			elegidos.append(e)
		sesion.elegir_eventos(elegidos)
		return
	if not e in elegidos:
		elegidos = [e]
		sesion.elegir_eventos(elegidos)
	_empezar_arrastre(sesion.eventos_elegidos)


func arrastrar(c: Vector2i, mods: int) -> void:
	if _caja:
		_cursor = c
		_fin = c
		_elegir_caja()
		vista_previa_cambiada.emit()
		return
	if not _arrastrando:
		super(c, mods)
		return
	_cursor = c
	var m := _mapa()
	# Paso hasta donde va el ratón desde la casilla pulsada; CmdEventoMover lo recorta en el borde.
	var paso := (c - _inicio) - _aplicado
	if paso == Vector2i.ZERO:
		return
	var cmd := CmdEventoMover.de(m, _a_mover, paso)
	if cmd != null:
		sesion.ejecutar(cmd)
		_aplicado += cmd.delta


func soltar(c: Vector2i, mods: int) -> void:
	if _caja:
		_caja = false
		_fin = c
		if _fin == _inicio and not _caja_suma:
			var ninguno: Array[EventoDoc] = []
			sesion.elegir_eventos(ninguno)
		else:
			_elegir_caja()
		vista_previa_cambiada.emit()
		return
	if _arrastrando:
		_arrastrando = false
		sesion.historial().cerrar_fusion()
		vista_previa_cambiada.emit()
		return
	super(c, mods)


func cancelar() -> void:
	if _caja:
		_caja = false
		sesion.elegir_eventos(_elegidos_previos)
	if _arrastrando:
		_arrastrando = false
		var h := sesion.historial()
		h.cerrar_fusion()
		if _aplicado != Vector2i.ZERO:
			h.deshacer()
		_aplicado = Vector2i.ZERO
	super()


func en_trazo() -> bool:
	return _caja or _arrastrando or super()


func contorno() -> Rect2i:
	if _caja:
		return _rect_entre(_inicio, _fin)
	return super()


func cursor() -> Cursor:
	return Cursor.MOVER if _arrastrando else super()


# --- Interno -----------------------------------------------------------------------------------

func _empezar_arrastre(lista: Array[EventoDoc]) -> void:
	_a_mover = lista.duplicate()
	_arrastrando = not _a_mover.is_empty()
	_aplicado = Vector2i.ZERO
	if _arrastrando:
		sesion.historial().abrir_fusion()


func _elegir_caja() -> void:
	var m := _mapa()
	var r := _rect_entre(_inicio, _fin)
	var lista: Array[EventoDoc] = []
	if _caja_suma:
		lista.assign(_elegidos_previos)
	for e in m.eventos_en(r):
		if not e in lista:
			lista.append(e)
	sesion.elegir_eventos(lista)
