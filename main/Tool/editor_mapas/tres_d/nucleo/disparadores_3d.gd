class_name Disparadores3D
extends RefCounted
## Las casillas disparadoras de un mapa 3D en el editor: los nodos de «Disparadores» de la escena (script
## Disparador3DBW2 de la plantilla), leídos y escritos con TscnDocumento, con deshacer (comandos Crear,
## Cambiar, Borrar). Cada una: casilla (esquina noroeste), ancho, alto, .pks y etiqueta.

const NODO := "Disparadores"
const SCRIPT := "res://scripts/maps3d/disparador3d_bw2.gd"
## Propiedad de la escena, clave y valor por defecto (el de Disparador3DBW2).
const CAMPOS := [["en_casilla", "casilla", Vector2i.ZERO], ["ancho", "ancho", 1], ["alto", "alto", 1],
	["script_pks", "script", ""], ["etiqueta", "etiqueta", ""]]


static func nuevo(c: Vector2i) -> Dictionary:
	return {"nombre": "", "casilla": c, "ancho": 1, "alto": 1, "script": "", "etiqueta": ""}


static func lista(doc: Mapa3DDoc) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if doc.tscn.nodo(NODO) == null:
		return out
	for s in doc.tscn.hijos(NODO):
		out.append(_leer(s))
	return out


static func uno(doc: Mapa3DDoc, nombre: String) -> Dictionary:
	var s := doc.tscn.nodo(NODO + "/" + nombre)
	return {} if s == null else _leer(s)


static func _leer(s: TscnSeccion) -> Dictionary:
	var d := nuevo(Vector2i.ZERO)
	d["nombre"] = s.nombre()
	for c: Array in CAMPOS:
		var v: Variant = s.valor(c[0])
		if v != null:
			d[c[1]] = v
	return d


## El disparador que cubre la casilla ("" ninguno).
static func en_casilla(doc: Mapa3DDoc, c: Vector2i) -> String:
	for d in lista(doc):
		if Rect2i(d["casilla"], Vector2i(int(d["ancho"]), int(d["alto"]))).has_point(c):
			return d["nombre"]
	return ""


static func anadir(doc: Mapa3DDoc, d: Dictionary) -> String:
	if doc.tscn.nodo(NODO) == null:
		doc.tscn.anadir_nodo(NODO, "Node3D", ".", [])
	var base: String = d.get("nombre", "")
	if base.is_empty():
		base = "Disparador"
	var nombre := base.validate_node_name()
	var i := 2
	while doc.tscn.nodo(NODO + "/" + nombre) != null:
		nombre = "%s%d" % [base.validate_node_name(), i]
		i += 1
	var s := doc.tscn.anadir_nodo(nombre, "Node3D", NODO, [])
	s.poner_crudo("script", 'ExtResource("%s")' % doc.tscn.anadir_ext("Script", SCRIPT))
	_escribir(s, d)
	doc.cambiado.emit()
	return nombre


static func poner(doc: Mapa3DDoc, nombre: String, d: Dictionary) -> void:
	var s := doc.tscn.nodo(NODO + "/" + nombre)
	if s == null:
		return
	var datos := _leer(s)
	datos.merge(d, true)
	_escribir(s, datos)
	doc.cambiado.emit()


static func quitar(doc: Mapa3DDoc, nombre: String) -> void:
	if doc.tscn.nodo(NODO + "/" + nombre) == null:
		return
	doc.tscn.quitar_nodo(NODO + "/" + nombre)
	doc.tscn.limpiar_huerfanos()
	doc.cambiado.emit()


static func _escribir(s: TscnSeccion, d: Dictionary) -> void:
	for c: Array in CAMPOS:
		if not d.has(c[1]):
			continue
		var v: Variant = d[c[1]]
		if typeof(c[2]) == TYPE_INT:
			v = int(v)
		if v == c[2]:
			s.quitar(c[0])
		else:
			s.poner(c[0], v)


class Crear extends Comando3D:
	var datos: Dictionary
	var creado := ""

	func _init(d: Dictionary) -> void:
		datos = d

	func aplicar(doc: Mapa3DDoc) -> void:
		creado = Disparadores3D.anadir(doc, datos)

	func nombre() -> String:
		return "Añadir disparador"


class Cambiar extends Comando3D:
	var nodo: String
	var cambio: Dictionary
	var texto: String

	func _init(n: String, c: Dictionary, t := "Cambiar disparador") -> void:
		nodo = n
		cambio = c
		texto = t

	func aplicar(doc: Mapa3DDoc) -> void:
		Disparadores3D.poner(doc, nodo, cambio)

	func nombre() -> String:
		return texto


class Borrar extends Comando3D:
	var nodo: String

	func _init(n: String) -> void:
		nodo = n

	func aplicar(doc: Mapa3DDoc) -> void:
		Disparadores3D.quitar(doc, nodo)

	func nombre() -> String:
		return "Borrar disparador"
