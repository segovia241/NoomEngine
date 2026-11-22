## Renombrar el nodo de un evento (campo «Nombre» del inspector). Cambia el name= del nodo, el
## parent= de sus hijos y las [connection] (TscnDocumento.renombrar_nodo); deshacer vuelve al
## nombre de antes y deja el texto igual. Paquete 2A.
class_name CmdEventoRenombrar
extends Comando

var evento: EventoDoc
var anterior: String = ""
var nuevo: String = ""


## null si el nombre no vale, es el mismo o ya lo tiene un hermano (la interfaz avisa).
static func de(mapa: MapaDoc, e: EventoDoc, nombre_nuevo: String) -> CmdEventoRenombrar:
	if e == null:
		return null
	var n := nombre_nuevo.strip_edges()
	if n.is_empty() or n.validate_node_name() != n or n == e.nombre:
		return null
	var padre := e.seccion.atributo("parent")
	var ruta_nueva := n if padre == "." or padre.is_empty() else padre + "/" + n
	if mapa.doc.nodo(ruta_nueva) != null:
		return null
	var cmd := CmdEventoRenombrar.new()
	cmd.evento = e
	cmd.anterior = e.nombre
	cmd.nuevo = n
	return cmd


func nombre() -> String:
	return "Renombrar %s a %s" % [anterior, nuevo]


func hacer(mapa: MapaDoc) -> void:
	_cambiar(mapa, anterior, nuevo)


func deshacer(mapa: MapaDoc) -> void:
	_cambiar(mapa, nuevo, anterior)


func _cambiar(mapa: MapaDoc, de_nombre: String, a_nombre: String) -> void:
	var padre := evento.seccion.atributo("parent")
	var ruta := de_nombre if padre == "." or padre.is_empty() else padre + "/" + de_nombre
	var afectadas: Array[TscnSeccion] = []
	for s in mapa.doc.secciones:
		if s.cabecera == "connection" or s.cabecera == "editable" or (s.cabecera == "node" and s != mapa.doc.raiz()):
			afectadas.append(s)
	if mapa.doc.renombrar_nodo(ruta, a_nombre) != OK:
		push_error("CmdEventoRenombrar: %s" % mapa.doc.error)
		return
	for s in afectadas:
		EventosInstantanea.normalizar(s)
	EventosMapa.sincronizar(mapa)
	mapa.eventos_cambiados.emit()
	mapa.evento_cambiado.emit(evento, &"name")
