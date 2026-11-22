## Pegar eventos del portapapeles (EventosMapa.copiar, también de otro mapa del proyecto). Cada uno
## va a su contenedor (el mismo padre si existe; si no, el de su clase), con un nombre libre,
## unique_id nuevos y los ext_resource que le falten al mapa. Con destino, el grupo se coloca con
## su esquina de arriba a la izquierda en esa casilla (si no, en sus casillas de origen); los que
## quedarían fuera del mapa se meten dentro. Paquete 2A (CONTRATOS.md, 8.1).
class_name CmdEventoPegar
extends CmdEventoBase

var portapapeles: Dictionary = {}
var destino: Vector2i = Vector2i(-1, -1)
## Desplazamiento de las casillas respecto a las de origen (lo calcula de()).
var desplazamiento: Vector2i = Vector2i.ZERO
var etiqueta: String = "Pegar"


## null si el portapapeles está vacío. destino (-1, -1) = en sus casillas de origen.
static func de(mapa: MapaDoc, datos: Dictionary, casilla_destino: Vector2i = Vector2i(-1, -1)) -> CmdEventoPegar:
	var lista: Array = datos.get("eventos", [])
	if lista.is_empty():
		return null
	var cmd := CmdEventoPegar.new()
	cmd.portapapeles = datos.duplicate(true)
	cmd.destino = casilla_destino
	if casilla_destino.x >= 0 and casilla_destino.y >= 0:
		var esquina: Vector2i = lista[0]["casilla"]
		for ev: Dictionary in lista:
			esquina = esquina.min(ev["casilla"])
		cmd.desplazamiento = casilla_destino - esquina
	return cmd


func nombre() -> String:
	var n: int = (portapapeles.get("eventos", []) as Array).size()
	return "%s %s" % [etiqueta, "1 evento" if n == 1 else "%d eventos" % n]


func _aplicar(mapa: MapaDoc) -> void:
	_secciones_nuevas = []
	var ext: Dictionary = portapapeles.get("ext", {})
	for ev: Dictionary in portapapeles.get("eventos", []):
		var clase: StringName = ev.get("clase", &"")
		var padre := str(ev.get("padre", "."))
		if mapa.doc.nodo(padre) == null:
			padre = EventosMapa.PADRES.get(clase, ".")
		padre = EventosMapa.contenedor(mapa, padre)
		var bloque := EventosMapa.bloque_para(mapa, str(ev["bloque"]), ext)
		var base := EventosMapa._nombre_bloque(bloque)
		bloque = EventosMapa.renombrar_bloque(bloque, EventosMapa.nombre_libre(mapa, base, padre))
		var e := EventosMapa.reinsertar_evento(mapa, bloque, padre)
		if e == null:
			push_error("CmdEventoPegar: no se pudo pegar %s (%s)" % [base, mapa.doc.error])
			continue
		var c: Vector2i = ev.get("casilla", e.casilla()) + desplazamiento
		c = c.clamp(Vector2i.ZERO, (mapa.tamano - e.tamano()).max(Vector2i.ZERO))
		e.poner_casilla(c)
		if e.clase == &"ObjectEvent" and int(e.valor(&"local_id")) != 0:
			e.poner(&"local_id", EventosMapa.siguiente_local_id(mapa))
		_secciones_nuevas.append(e.seccion)
