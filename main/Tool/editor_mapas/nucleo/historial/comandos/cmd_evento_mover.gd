## Mover uno o varios eventos (y el jugador) un delta de casillas. id = MOVER_EVENTOS: al arrastrar,
## los pasos con los mismos eventos se funden en uno (el delta se suma). Deshacer devuelve la línea
## position de cada uno a como estaba (en su sitio, o quitada si no estaba): el texto queda igual.
## Paquete 2A (CONTRATOS.md, 8.1).
class_name CmdEventoMover
extends Comando

var eventos: Array[EventoDoc] = []
var delta: Vector2i = Vector2i.ZERO

var _inicio: Array[Vector2i] = []     # casilla de cada evento antes del primer hacer
var _estados: Array[Dictionary] = []  # EventosInstantanea.estado_prop de position antes


func _init() -> void:
	id = Id.MOVER_EVENTOS


## null si no hay eventos o el delta (limitado para que no salgan del mapa) es cero.
static func de(mapa: MapaDoc, lista: Array[EventoDoc], d: Vector2i) -> CmdEventoMover:
	var cmd := CmdEventoMover.new()
	for e in lista:
		if e != null and not e in cmd.eventos:
			cmd.eventos.append(e)
	if cmd.eventos.is_empty():
		return null
	cmd.delta = limitar(mapa, cmd.eventos, d)
	return cmd if cmd.delta != Vector2i.ZERO else null


## El delta recortado para que todos los eventos queden dentro del mapa (con su tamaño).
static func limitar(mapa: MapaDoc, lista: Array[EventoDoc], d: Vector2i) -> Vector2i:
	var r := d
	for e in lista:
		var c := e.casilla()
		var maximo := (mapa.tamano - e.tamano()).max(Vector2i.ZERO)
		r.x = clampi(r.x, -c.x, maximo.x - c.x) if c.x >= 0 and c.x <= maximo.x else r.x
		r.y = clampi(r.y, -c.y, maximo.y - c.y) if c.y >= 0 and c.y <= maximo.y else r.y
	return r


## Para HerrPuntero.fabrica_mover (eventos, delta) -> Comando: necesita el mapa activo.
static func fabrica(sesion: SesionEditor) -> Callable:
	return func(lista: Array[EventoDoc], d: Vector2i) -> Comando:
		return CmdEventoMover.de(sesion.mapa, lista, d) if sesion != null and sesion.mapa != null else null


func hacer(_mapa: MapaDoc) -> void:
	if _inicio.is_empty():
		for e in eventos:
			_inicio.append(e.casilla())
			_estados.append(EventosInstantanea.estado_prop(e.seccion, "position"))
	for i in eventos.size():
		eventos[i].poner_casilla(_inicio[i] + delta)


func deshacer(_mapa: MapaDoc) -> void:
	for i in eventos.size():
		var e := eventos[i]
		EventosInstantanea.restaurar_prop(e.seccion, "position", _estados[i])
		var m := e.mapa
		if m != null:
			m.evento_cambiado.emit(e, &"casilla")


func nombre() -> String:
	return "Mover %s" % (eventos[0].nombre if eventos.size() == 1 else "%d eventos" % eventos.size())


## Con los mismos eventos (otro paso del arrastre, ya hecho): suma su delta.
func fusionar(otro: Comando) -> bool:
	if not (otro is CmdEventoMover):
		return false
	var o := otro as CmdEventoMover
	if o.eventos.size() != eventos.size():
		return false
	for e in o.eventos:
		if not e in eventos:
			return false
	delta += o.delta
	return true


func vacio() -> bool:
	return eventos.is_empty() or delta == Vector2i.ZERO
