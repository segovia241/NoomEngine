class_name EventosMapa
extends RefCounted
## Altas y bajas de eventos en un MapaDoc, sin historial (las usan los CmdEvento*). Son los
## añadidos de MapaDoc del contrato (8.1: anadir_evento, quitar_evento, reinsertar_evento,
## nombre_libre) como funciones estáticas con el mapa delante, para no tocar mapa_doc.gd (es de
## INT); MapaDoc puede reenviarlas tal cual. Además: los tipos que se pueden crear, el
## portapapeles de copiar/pegar y `sincronizar`, que rehace MapaDoc.eventos tras un cambio de
## estructura conservando los EventoDoc (la misma sección = el mismo EventoDoc).

## Lo que se puede crear con el lápiz de eventos y el botón «+» (en este orden). Cada uno:
## {"nombre": String, "clase": StringName, "padre": String, "base": String (nombre del nodo),
##  "props": Dictionary {prop: valor de EventoDoc.poner}, "local_id": bool (le da uno nuevo)}.
## Carteles y objetos ocultos son, hasta RpgBgEvent (fase 5), ObjectEvent sin gráfico.
const TIPOS: Dictionary = {
	&"pnj": {"nombre": "PNJ", "clase": &"ObjectEvent", "padre": "Objects", "base": "Pnj",
		"props": {}, "local_id": true},
	&"entrenador": {"nombre": "Entrenador", "clase": &"ObjectEvent", "padre": "Objects", "base": "Entrenador",
		"props": {&"trainer_type": 1, &"trainer_range": 3}, "local_id": true},
	&"objeto": {"nombre": "Objeto", "clase": &"ObjectEvent", "padre": "Objects", "base": "Objeto",
		"props": {&"graphics": "res://data/characters/item_ball.tres", &"movement_type": 0}, "local_id": true},
	&"cartel": {"nombre": "Cartel", "clase": &"ObjectEvent", "padre": "Objects", "base": "Cartel",
		"props": {&"movement_type": 76, &"message": "..."}, "local_id": false},
	&"oculto": {"nombre": "Objeto oculto", "clase": &"ObjectEvent", "padre": "Objects", "base": "ObjetoOculto",
		"props": {&"movement_type": 76}, "local_id": true},
	&"warp": {"nombre": "Warp", "clase": &"RpgWarp", "padre": "Warps", "base": "Warp",
		"props": {}, "local_id": false},
	&"disparador": {"nombre": "Disparador", "clase": &"RpgCoordEvent", "padre": "Eventos", "base": "Disparador",
		"props": {}, "local_id": false},
}
## Script del motor de cada clase que se puede crear.
const SCRIPTS: Dictionary = {
	&"ObjectEvent": ObjetoDoc.SCRIPT,
	&"RpgWarp": WarpDoc.SCRIPT,
	&"RpgCoordEvent": DisparadorDoc.SCRIPT,
}
## Contenedor por defecto de cada clase (el de las escenas de la plantilla).
const PADRES: Dictionary = {&"ObjectEvent": "Objects", &"RpgWarp": "Warps", &"RpgCoordEvent": "Eventos"}
const _META := &"nova_evento_doc"


## Nombre libre entre los hijos de padre: base, base2, base3… (como Godot).
static func nombre_libre(m: MapaDoc, base: String, padre: String) -> String:
	var b := base.validate_node_name()
	if b.is_empty():
		b = "Evento"
	var usados := {}
	if m.doc.nodo(padre) != null:
		for s in m.doc.hijos(padre):
			usados[s.nombre()] = true
	if not usados.has(b):
		return b
	# «Pnj2» → base «Pnj»
	var re := RegEx.create_from_string("^(.*?)(\\d+)$")
	var r := re.search(b)
	var raiz := r.get_string(1) if r != null and not r.get_string(1).is_empty() else b
	var n := 2
	while usados.has("%s%d" % [raiz, n]):
		n += 1
	return "%s%d" % [raiz, n]


## La ruta del contenedor (lo crea, Node2D hijo de la raíz, si falta). "" si padre no vale.
static func contenedor(m: MapaDoc, padre: String) -> String:
	if padre.is_empty() or padre == ".":
		return "."
	if m.doc.nodo(padre) != null:
		return m.doc.nodo(padre).ruta()
	if padre.contains("/"):
		return ""
	var s := m.doc.anadir_nodo(padre, "Node2D", ".", [])
	return s.ruta() if s != null else ""


## Añade un nodo del motor (clase con script en SCRIPTS) en la casilla c. padre «Objects», «Warps» o
## «Eventos» (lo crea si falta). props: [[prop, valor de EventoDoc.poner], ...] (los RECURSO, como
## ruta_res). El nombre debe estar libre (nombre_libre). Devuelve el EventoDoc, o null (y m.doc.error).
static func anadir_evento(m: MapaDoc, clase: StringName, nombre: String, padre: String, c: Vector2i, props: Array = []) -> EventoDoc:
	if not SCRIPTS.has(clase):
		push_error("EventosMapa.anadir_evento: no se crean eventos de clase «%s»" % clase)
		return null
	var p := contenedor(m, padre)
	if p.is_empty():
		return null
	var id := m.doc.anadir_ext("Script", SCRIPTS[clase])
	var iniciales: Array = []
	if c != Vector2i.ZERO:
		iniciales.append(["position", Vector2(c * MapaDoc.TILE)])
	iniciales.append(["script", TscnRef.ext(id)])
	var sec := m.doc.anadir_nodo(nombre, "Node2D", p, iniciales)
	if sec == null:
		return null
	sincronizar(m)
	var e := evento_de(m, sec)
	for par: Array in props:
		e.poner(par[0], par[1])
	return e


## Quita el nodo del evento (con sus hijos y [connection]) y devuelve su bloque_nodo (para deshacer).
static func quitar_evento(m: MapaDoc, e: EventoDoc) -> String:
	var bloque := m.doc.bloque_nodo(e.ruta)
	m.doc.quitar_nodo(e.ruta)
	sincronizar(m)
	return bloque


## Vuelve a meter un bloque_nodo (de quitar_evento o del portapapeles) bajo padre, delante del
## hermano antes_de ("" = al final). Los unique_id se renuevan si chocan. Devuelve el EventoDoc o null.
static func reinsertar_evento(m: MapaDoc, bloque: String, padre: String, antes_de: String = "") -> EventoDoc:
	var p := contenedor(m, padre)
	if p.is_empty():
		return null
	var texto := _ids_unicos(m, bloque)
	var nombre := _nombre_bloque(texto)
	if m.doc.insertar_bloque(texto, p, antes_de) != OK:
		return null
	sincronizar(m)
	var ruta := nombre if p == "." else p + "/" + nombre
	return m.evento_por_ruta(ruta)


## El siguiente local_id libre de los ObjectEvent del mapa (el mayor + 1).
static func siguiente_local_id(m: MapaDoc) -> int:
	var mayor := 0
	for e: EventoDoc in m.eventos:
		if e.clase == &"ObjectEvent":
			mayor = maxi(mayor, int(e.valor(&"local_id")))
	return mayor + 1


## Rehace m.eventos y m.jugador desde las secciones (como MapaDoc._cargar), conservando el
## EventoDoc de cada sección que ya lo tenía y poniendo al día su ruta. No emite señales.
static func sincronizar(m: MapaDoc) -> void:
	var nuevos: Array[EventoDoc] = []
	var jugador: EventoDoc = null
	var raiz := m.doc.raiz()
	for sec: TscnSeccion in m.doc.nodos():
		if sec == raiz:
			continue
		var s := m._script_de(sec)
		if s.is_empty():
			continue
		var cls := m.proyecto.clases.clase_motor(s)
		if not cls in MapaDoc.CLASES_EVENTO:
			continue
		var e := evento_de(m, sec, cls)
		if cls == &"PlayerAvatar":
			if jugador == null:
				jugador = e
		else:
			nuevos.append(e)
	m.eventos = nuevos
	m.jugador = jugador


## El EventoDoc de una sección (el mismo objeto mientras alguien lo tenga); lo crea si no hay.
static func evento_de(m: MapaDoc, sec: TscnSeccion, cls: StringName = &"") -> EventoDoc:
	var w: Variant = sec.get_meta(_META) if sec.has_meta(_META) else null
	var e: EventoDoc = (w as WeakRef).get_ref() as EventoDoc if w is WeakRef else null
	if e == null:
		for x: EventoDoc in m.eventos + ([m.jugador] if m.jugador != null else []):
			if x.seccion == sec:
				e = x
				break
	if e == null:
		if cls == &"":
			cls = m.proyecto.clases.clase_motor(m._script_de(sec))
		e = EventoDoc.desde_seccion(m, sec, cls)
	sec.set_meta(_META, weakref(e))
	e.actualizar_ruta()
	return e


# --- Portapapeles ------------------------------------------------------------------------------

## Lo que se lleva al copiar (vale para pegar en otro mapa del mismo proyecto):
## {"version": 1, "origen": ruta_res, "eventos": [{"bloque": String, "clase": StringName,
##  "padre": String, "casilla": Vector2i}], "ext": {id: [tipo, ruta_res]}}. El jugador no se copia.
static func copiar(m: MapaDoc, eventos: Array[EventoDoc]) -> Dictionary:
	var lista: Array = []
	var ext := {}
	var re := RegEx.create_from_string("ExtResource\\(\\s*\"([^\"]+)\"\\s*\\)")
	for e in eventos:
		if e == null or e.clase == &"PlayerAvatar" or e.seccion == null:
			continue
		var bloque := m.doc.bloque_nodo(e.ruta)
		if bloque.is_empty():
			continue
		for r in re.search_all(bloque):
			var id := r.get_string(1)
			var s := m.doc.ext(id)
			if s != null:
				ext[id] = [s.atributo("type"), s.atributo("path")]
		var padre := e.seccion.atributo("parent")
		lista.append({"bloque": bloque, "clase": e.clase, "padre": padre if not padre.is_empty() else ".",
			"casilla": e.casilla()})
	return {"version": 1, "origen": m.ruta_res, "eventos": lista, "ext": ext}


## El bloque con sus ExtResource traducidos a los ids de m (añade los que falten).
static func bloque_para(m: MapaDoc, bloque: String, ext: Dictionary) -> String:
	var re := RegEx.create_from_string("ExtResource\\(\\s*\"([^\"]+)\"\\s*\\)")
	var cambios := {}
	for r in re.search_all(bloque):
		var id := r.get_string(1)
		if cambios.has(id) or not ext.has(id):
			continue
		cambios[id] = m.doc.anadir_ext(str(ext[id][0]), str(ext[id][1]))
	var out := ""
	var desde := 0
	for r in re.search_all(bloque):
		var id := r.get_string(1)
		out += bloque.substr(desde, r.get_start() - desde)
		out += "ExtResource(\"%s\")" % cambios.get(id, id)
		desde = r.get_end()
	return out + bloque.substr(desde)


## El bloque con otro nombre en su primer [node].
static func renombrar_bloque(bloque: String, nombre: String) -> String:
	var re := RegEx.create_from_string("^\\[node name=\"[^\"]*\"")
	var r := re.search(bloque)
	if r == null:
		return bloque
	return "[node name=\"%s\"" % nombre + bloque.substr(r.get_end())


static func _nombre_bloque(bloque: String) -> String:
	var r := RegEx.create_from_string("^\\[node name=\"([^\"]*)\"").search(bloque)
	return r.get_string(1) if r != null else ""


## Los unique_id del bloque que ya están en el documento pasan a ser nuevos.
static func _ids_unicos(m: MapaDoc, bloque: String) -> String:
	var usados := {}
	for s in m.doc.nodos():
		if s.atributos.has("unique_id"):
			usados[str(s.atributos["unique_id"])] = true
	var re := RegEx.create_from_string("(?m)^(\\[node [^\\n]*unique_id=)(\\d+)")
	var out := ""
	var desde := 0
	for r in re.search_all(bloque):
		var id := r.get_string(2)
		out += bloque.substr(desde, r.get_start() - desde) + r.get_string(1)
		if usados.has(id):
			var nuevo := m.doc._unique_id_nuevo()
			out += str(nuevo)
			usados[str(nuevo)] = true
		else:
			out += id
			usados[id] = true
		desde = r.get_end()
	return out + bloque.substr(desde)
