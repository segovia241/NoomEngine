## Lápiz de eventos (Porymap F13), modo Eventos: clic en una casilla vacía crea un evento del tipo
## elegido (`tipo`, uno de EventosMapa.TIPOS; &"pnj" al empezar) con `props` extra (por ejemplo el
## gráfico elegido en el selector de sprites), lo elige y, sin soltar, se arrastra para colocarlo
## (todo es una entrada del historial: crear y mover se agrupan al soltar). Clic en un evento: lo
## elige. Clic derecho: vuelve al puntero. Paquete 2A.
##
## Atajo N, como el lápiz de pintar (que no vale en Eventos): SesionEditor.herramienta_por_atajo
## devuelve la primera registrada con esa tecla, así que hace falta que elija la que vale en el
## modo (petición a INT).
class_name HerrEventoLapiz
extends Herramienta

const COLOR_VISTA := Color(0.3, 0.75, 1.0, 0.45)

## Qué se crea (EventosMapa.TIPOS).
var tipo: StringName = &"pnj"
## {prop: valor de EventoDoc.poner} extra para el nuevo (los RECURSO como ruta_res).
var props: Dictionary = {}

var _crear: CmdEventoCrear = null
var _mover: CmdEventoMover = null
var _nuevo: EventoDoc = null


func id() -> StringName:
	return &"evento_lapiz"


func nombre() -> String:
	return "Lápiz de eventos"


func atajo() -> Key:
	return KEY_N


func modos() -> Array[int]:
	return [SesionEditor.Modo.EVENTOS]


func pulsar(c: Vector2i, boton: MouseButton, mods: int) -> void:
	var m := _mapa()
	if m == null:
		return
	if boton == MOUSE_BUTTON_RIGHT:
		if sesion.herramienta_por_id(&"puntero") != null:
			sesion.poner_herramienta(&"puntero")
		return
	if boton != MOUSE_BUTTON_LEFT:
		return
	_inicio = c
	_cursor = c
	var e := m.evento_en(c)
	if e != null:
		var solo: Array[EventoDoc] = [e]
		sesion.elegir_eventos(solo)
		return
	var cmd := CmdEventoCrear.de(m, tipo, c, props)
	if cmd == null:
		if not m.dentro(c):
			sesion.avisar("Los eventos van dentro del mapa.", SesionEditor.TipoEstado.AVISO)
		else:
			sesion.avisar("No se puede crear un evento de tipo «%s»." % tipo, SesionEditor.TipoEstado.ERROR)
		return
	cmd.hacer(m)
	_crear = cmd
	var nuevos := cmd.creados(m)
	_nuevo = nuevos[0] if not nuevos.is_empty() else null
	if _nuevo != null:
		sesion.elegir_eventos(nuevos)
	vista_previa_cambiada.emit()


func arrastrar(c: Vector2i, _mods: int) -> void:
	_cursor = c
	if _crear == null or _nuevo == null:
		return
	var m := _mapa()
	var objetivo := _crear.casilla + (_mover.delta if _mover != null else Vector2i.ZERO)
	var paso := c - objetivo
	if paso == Vector2i.ZERO:
		return
	var lista: Array[EventoDoc] = [_nuevo]
	var cmd := CmdEventoMover.de(m, lista, paso)
	if cmd == null:
		return
	cmd.hacer(m)
	if _mover == null:
		_mover = cmd
	else:
		_mover.fusionar(cmd)
	vista_previa_cambiada.emit()


func soltar(_c: Vector2i, _mods: int) -> void:
	if _crear == null:
		return
	var lista: Array[Comando] = [_crear]
	if _mover != null and not _mover.vacio():
		lista.append(_mover)
	var h := sesion.historial()
	if h != null:
		h.apilar_hecho(CmdGrupo.de(lista, _crear.nombre()) if lista.size() > 1 else _crear)
	_crear = null
	_mover = null
	_nuevo = null
	vista_previa_cambiada.emit()


## Esc a medias: quita el evento recién creado.
func cancelar() -> void:
	var m := _mapa()
	if _crear != null and m != null:
		if _mover != null:
			_mover.deshacer(m)
		_crear.deshacer(m)
		var ninguno: Array[EventoDoc] = []
		sesion.elegir_eventos(ninguno)
	_crear = null
	_mover = null
	_nuevo = null
	vista_previa_cambiada.emit()


func en_trazo() -> bool:
	return _crear != null


## La casilla bajo el cursor, si está libre y dentro (dónde se crearía).
func vista_previa() -> Array[Dictionary]:
	var r: Array[Dictionary] = []
	var m := _mapa()
	if m != null and _crear == null and _hay_cursor and m.dentro(_cursor) and m.evento_en(_cursor) == null:
		r.append({"casilla": _cursor, "color": COLOR_VISTA})
	return r


func cursor() -> Cursor:
	return Cursor.LAPIZ
