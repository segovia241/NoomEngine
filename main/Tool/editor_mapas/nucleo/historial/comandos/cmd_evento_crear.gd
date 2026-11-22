## Crear un evento de uno de los tipos de EventosMapa.TIPOS (o de una clase con sus props) en una
## casilla. Paquete 2A (CONTRATOS.md, 8.1).
class_name CmdEventoCrear
extends CmdEventoBase

var tipo: StringName = &""
var clase: StringName = &""
var nombre_nodo: String = ""
var padre: String = ""
var casilla: Vector2i = Vector2i.ZERO
## [[prop, valor de EventoDoc.poner], ...] tras crearlo.
var props: Array = []


## Un evento del tipo (&"pnj", &"warp", &"disparador"…: EventosMapa.TIPOS) en la casilla c, con
## props extra {prop: valor} (los RECURSO como ruta_res; los que no existen en el proyecto no se
## ponen). null si el tipo no existe o la casilla está fuera del mapa.
static func de(mapa: MapaDoc, tipo_evento: StringName, c: Vector2i, extra: Dictionary = {}) -> CmdEventoCrear:
	if not EventosMapa.TIPOS.has(tipo_evento) or not mapa.dentro(c):
		return null
	var t: Dictionary = EventosMapa.TIPOS[tipo_evento]
	var cmd := CmdEventoCrear.new()
	cmd.tipo = tipo_evento
	cmd.clase = t["clase"]
	cmd.casilla = c
	cmd.padre = mapa.doc.nodo(t["padre"]).ruta() if mapa.doc.nodo(t["padre"]) != null else String(t["padre"])
	cmd.nombre_nodo = EventosMapa.nombre_libre(mapa, t["base"], cmd.padre)
	var todas: Dictionary = (t["props"] as Dictionary).duplicate()
	todas.merge(extra, true)
	if t["local_id"] and not todas.has(&"local_id"):
		todas[&"local_id"] = EventosMapa.siguiente_local_id(mapa)
	var muestra := EventoDoc.desde_seccion(null, TscnSeccion.new(), cmd.clase)
	for p: StringName in todas:
		var campo := muestra.campo(p)
		if campo != null and campo.tipo == CampoEvento.Tipo.RECURSO and not str(todas[p]).is_empty() \
				and not mapa.proyecto.existe(str(todas[p])):
			continue
		cmd.props.append([p, todas[p]])
	return cmd


func nombre() -> String:
	var t: Dictionary = EventosMapa.TIPOS.get(tipo, {})
	return "Crear %s %s" % [str(t.get("nombre", clase)).to_lower(), nombre_nodo]


func _aplicar(mapa: MapaDoc) -> void:
	var e := EventosMapa.anadir_evento(mapa, clase, nombre_nodo, padre, casilla, props)
	if e == null:
		push_error("CmdEventoCrear: no se pudo crear %s en %s (%s)" % [nombre_nodo, padre, mapa.doc.error])
		return
	_secciones_nuevas = [e.seccion]
