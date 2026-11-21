## Puntero (P; Porymap B5): no pinta.
## - Modos Mapa y Colisión: arrastrar marca una zona del mapa (`zona`, la recuadra `contorno()`);
##   un clic sin arrastrar la quita.
## - Modo Eventos (F10–F11): clic elige el evento de la casilla (Ctrl: lo añade o lo quita de la
##   selección; en una casilla vacía, deselecciona) y arrastrar mueve los elegidos. El comando de
##   mover lo da la fase 2 (2A, `CmdEventoMover`) por `fabrica_mover`; sin ella no se mueve nada.
##   Clic derecho arrastrando: regla (F20), la distancia en `regla()`.
class_name HerrPuntero
extends Herramienta

const COLOR_REGLA := Color(1.0, 0.85, 0.2, 0.5)

## (eventos: Array[EventoDoc], delta: Vector2i) -> Comando (o null). La pone 2A.
var fabrica_mover: Callable = Callable()
## Zona marcada en modo Mapa / Colisión (Rect2i() = ninguna).
var zona: Rect2i = Rect2i()

var _marcando: bool = false
var _fin: Vector2i = Vector2i.ZERO
var _moviendo: bool = false
var _movido: bool = false
var _regla: bool = false


func id() -> StringName:
	return &"puntero"


func nombre() -> String:
	return "Puntero"


func atajo() -> Key:
	return KEY_P


func modos() -> Array[int]:
	return [SesionEditor.Modo.MAPA, SesionEditor.Modo.COLISION, SesionEditor.Modo.EVENTOS]


func pulsar(c: Vector2i, boton: MouseButton, mods: int) -> void:
	var m := _mapa()
	if m == null:
		return
	_inicio = c
	_fin = c
	_cursor = c
	if _modo() != SesionEditor.Modo.EVENTOS:
		if boton == MOUSE_BUTTON_LEFT:
			_marcando = true
			vista_previa_cambiada.emit()
		return
	if boton == MOUSE_BUTTON_RIGHT:
		_regla = true
		vista_previa_cambiada.emit()
		return
	if boton != MOUSE_BUTTON_LEFT:
		return
	var e := m.evento_en(c)
	var elegidos: Array[EventoDoc] = sesion.eventos_elegidos.duplicate()
	if _ctrl(mods):
		if e != null:
			if e in elegidos:
				elegidos.erase(e)
			else:
				elegidos.append(e)
			sesion.elegir_eventos(elegidos)
		return
	if e == null:
		if not elegidos.is_empty():
			var ninguno: Array[EventoDoc] = []
			sesion.elegir_eventos(ninguno)
		return
	if not e in elegidos:
		var solo: Array[EventoDoc] = [e]
		sesion.elegir_eventos(solo)
	_moviendo = fabrica_mover.is_valid()
	_movido = false
	_ultimo = c
	if _moviendo:
		sesion.historial().abrir_fusion()


func arrastrar(c: Vector2i, _mods: int) -> void:
	_cursor = c
	if _marcando or _regla:
		_fin = c
		vista_previa_cambiada.emit()
		return
	if not _moviendo or c == _ultimo:
		return
	var cmd: Variant = fabrica_mover.call(sesion.eventos_elegidos, c - _ultimo)
	if cmd is Comando:
		sesion.ejecutar(cmd)
		_movido = true
	_ultimo = c


func soltar(c: Vector2i, _mods: int) -> void:
	if _marcando:
		_marcando = false
		_fin = c
		zona = Rect2i() if _fin == _inicio else _rect_entre(_inicio, _fin).intersection(Rect2i(Vector2i.ZERO, _mapa().tamano))
		vista_previa_cambiada.emit()
	if _regla:
		_regla = false
		vista_previa_cambiada.emit()
	if _moviendo:
		_moviendo = false
		sesion.historial().cerrar_fusion()


func cancelar() -> void:
	_marcando = false
	_regla = false
	if _moviendo:
		_moviendo = false
		var h := sesion.historial()
		h.cerrar_fusion()
		if _movido:
			h.deshacer()           # la entrada del arrastre (fusionada) entera
	vista_previa_cambiada.emit()


func en_trazo() -> bool:
	return _marcando or _moviendo or _regla


func vista_previa() -> Array[Dictionary]:
	var r: Array[Dictionary] = []
	if _regla:
		for c in [_inicio, _fin]:
			r.append({"casilla": c, "color": COLOR_REGLA})
	return r


func contorno() -> Rect2i:
	if _marcando:
		return _rect_entre(_inicio, _fin)
	if _regla:
		return _rect_entre(_inicio, _fin)
	return zona


func cursor() -> Cursor:
	return Cursor.MOVER if _moviendo else Cursor.FLECHA


## Distancia en casillas de la regla (clic derecho arrastrando en modo Eventos). Público nuevo.
func regla() -> Vector2i:
	return _fin - _inicio if _regla else Vector2i.ZERO
