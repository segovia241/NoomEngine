class_name Personajes3D
extends RefCounted
## Los personajes del mapa (NPC, los OW) de un mapa 3D en el editor: los nodos hijos de «Personajes» de
## la escena, con el script Personaje3DBW2 de la plantilla (scripts/maps3d/personaje3d_bw2.gd). Se leen y
## escriben con TscnDocumento (lo que no se toca queda byte a byte) y cada cambio es un Comando3D (un
## paso de deshacer). Como en Godot, las propiedades con su valor por defecto no se escriben.
##
## Un personaje: {nombre, graficos (res:// de un RpgObjectGraphics, data/characters/…), casilla
## (Vector2i del mundo), mirando (1 abajo, 2 arriba, 3 izquierda, 4 derecha), comportamiento (0 quieto,
## 1 mirar alrededor, 2 deambular), radio, mensaje, estilo, semilla, entrenador (TRAINER_X), vision_tipo
## (0 sin visión, 1 al frente, 2 a todos lados) y vision (casillas)}.

const NODO := "Personajes"
const SCRIPT := "res://scripts/maps3d/personaje3d_bw2.gd"
const CARPETA_GRAFICOS := "data/characters"
const COMPORTAMIENTOS := ["Quieto", "Mirar alrededor", "Deambular"]
## Personaje3DBW2.Vision: cómo ve un entrenador al jugador.
const VISIONES := ["Sin visión", "Al frente", "A todos lados"]
## mirando -> [nombre, fila de la hoja (andar arriba, abajo, izquierda, derecha)].
const DIRECCIONES := {1: ["Abajo", 1], 2: ["Arriba", 0], 3: ["Izquierda", 2], 4: ["Derecha", 3]}
## Propiedad de la escena, clave del diccionario y valor por defecto (el de Personaje3DBW2).
const CAMPOS := [
	["en_casilla", "casilla", Vector2i.ZERO],
	["mirando", "mirando", 1],
	["comportamiento", "comportamiento", 0],
	["radio", "radio", 2],
	["mensaje", "mensaje", ""],
	["estilo_mensaje", "estilo", ""],
	["semilla", "semilla", 0],
	["cartel", "cartel", false],
	["entrenador", "entrenador", ""],
	["vision_tipo", "vision_tipo", 0],
	["vision", "vision", 0],
]


static func nuevo(casilla: Vector2i, graficos: String = "") -> Dictionary:
	return {"nombre": "", "graficos": graficos, "casilla": casilla, "mirando": 1, "comportamiento": 0,
		"radio": 2, "mensaje": "", "estilo": "", "semilla": 0, "cartel": false, "entrenador": "", "vision_tipo": 0,
		"vision": 0}


## Los personajes de la escena, en su orden.
static func lista(doc: Mapa3DDoc) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if doc.tscn.nodo(NODO) == null:
		return out
	for s in doc.tscn.hijos(NODO):
		out.append(_leer(doc, s))
	return out


static func uno(doc: Mapa3DDoc, nombre: String) -> Dictionary:
	var s := doc.tscn.nodo(NODO + "/" + nombre)
	return {} if s == null else _leer(doc, s)


static func _leer(doc: Mapa3DDoc, s: TscnSeccion) -> Dictionary:
	var d := nuevo(Vector2i.ZERO)
	d["nombre"] = s.nombre()
	var g: Variant = s.valor("graficos")
	if g is TscnRef and (g as TscnRef).es_ext():
		var e := doc.tscn.ext((g as TscnRef).id)
		if e != null:
			d["graficos"] = e.atributo("path")
	for c: Array in CAMPOS:
		var v: Variant = s.valor(c[0])
		if v != null:
			d[c[1]] = v
	return d


## La casilla en la que hay un personaje (o "").
static func en_casilla(doc: Mapa3DDoc, c: Vector2i) -> String:
	for p in lista(doc):
		if p["casilla"] == c:
			return p["nombre"]
	return ""


static func nombre_libre(doc: Mapa3DDoc, base: String) -> String:
	var limpio := base.validate_node_name().replace(" ", "_")
	if limpio.is_empty():
		limpio = "Personaje"
	if doc.tscn.nodo(NODO + "/" + limpio) == null:
		return limpio
	var i := 2
	while doc.tscn.nodo("%s/%s%d" % [NODO, limpio, i]) != null:
		i += 1
	return "%s%d" % [limpio, i]


## Añade un personaje (con un nombre libre a partir del suyo). Devuelve el nombre.
static func anadir(doc: Mapa3DDoc, d: Dictionary) -> String:
	if doc.tscn.nodo(NODO) == null:
		doc.tscn.anadir_nodo(NODO, "Node3D", ".", [])
	var base: String = d.get("nombre", "")
	if base.is_empty():
		base = str(d.get("graficos", "")).get_file().get_basename().capitalize().replace(" ", "")
	var nombre := nombre_libre(doc, base)
	var s := doc.tscn.anadir_nodo(nombre, "Node3D", NODO, [])
	s.poner_crudo("script", 'ExtResource("%s")' % doc.tscn.anadir_ext("Script", SCRIPT))
	_escribir(doc, s, d)
	doc.cambiado.emit()
	return nombre


## Cambia los datos de un personaje (`d` puede traer solo algunas claves; «nombre» lo renombra).
static func poner(doc: Mapa3DDoc, nombre: String, d: Dictionary) -> String:
	var s := doc.tscn.nodo(NODO + "/" + nombre)
	if s == null:
		return ""
	var datos := _leer(doc, s)
	datos.merge(d, true)
	var final := nombre
	var nuevo_nombre := str(datos["nombre"]).validate_node_name()
	if not nuevo_nombre.is_empty() and nuevo_nombre != nombre and doc.tscn.nodo(NODO + "/" + nuevo_nombre) == null:
		if doc.tscn.renombrar_nodo(NODO + "/" + nombre, nuevo_nombre) == OK:
			final = nuevo_nombre
			s = doc.tscn.nodo(NODO + "/" + final)
	_escribir(doc, s, datos)
	doc.tscn.limpiar_huerfanos()
	doc.cambiado.emit()
	return final


static func quitar(doc: Mapa3DDoc, nombre: String) -> void:
	if doc.tscn.nodo(NODO + "/" + nombre) == null:
		return
	doc.tscn.quitar_nodo(NODO + "/" + nombre)
	doc.tscn.limpiar_huerfanos()
	doc.cambiado.emit()


static func _escribir(doc: Mapa3DDoc, s: TscnSeccion, d: Dictionary) -> void:
	var g := str(d.get("graficos", ""))
	if g.is_empty():
		s.quitar("graficos")
	else:
		s.poner_crudo("graficos", 'ExtResource("%s")' % doc.tscn.anadir_ext("Resource", g))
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


# --- Gráficos ----------------------------------------------------------------------------------------

## Los gráficos de personaje del proyecto (RpgObjectGraphics de data/characters/, res://), ordenados.
static func graficos_disponibles(raiz_abs: String) -> PackedStringArray:
	var out := PackedStringArray()
	_buscar(raiz_abs, CARPETA_GRAFICOS, out)
	out.sort()
	return out


static func _buscar(raiz_abs: String, rel: String, out: PackedStringArray) -> void:
	var abs_dir := raiz_abs.path_join(rel)
	for f in DirAccess.get_files_at(abs_dir):
		if f.ends_with(".tres") and "RpgObjectGraphics" in FileAccess.get_file_as_string(abs_dir.path_join(f)).left(300):
			out.append("res://" + rel.path_join(f))
	for d in DirAccess.get_directories_at(abs_dir):
		_buscar(raiz_abs, rel.path_join(d), out)


## La hoja (textura) de un RpgObjectGraphics del proyecto, leída del disco (Nova no la importa).
static func hoja(raiz_abs: String, graficos: String) -> Texture2D:
	if graficos.is_empty():
		return null
	var texto := FileAccess.get_file_as_string(raiz_abs.path_join(graficos.trim_prefix("res://")))
	var re := RegEx.create_from_string('type="Texture2D"[^\\]]*path="([^"]+)"')
	var m := re.search(texto)
	if m == null:
		re = RegEx.create_from_string('path="([^"]+)"[^\\]]*type="Texture2D"')
		m = re.search(texto)
	if m == null:
		return null
	return CapaTerreno3D._textura(raiz_abs.path_join(m.get_string(1).trim_prefix("res://")))


## El cuadro de la hoja (32 × 32, columna quieto) del personaje mirando a `mirando`.
static func cuadro(mirando: int) -> Rect2:
	var fila: int = DIRECCIONES.get(mirando, DIRECCIONES[1])[1]
	return Rect2(0, fila * 32, 32, 32)


# --- Cambios con deshacer -----------------------------------------------------------------------------

class Crear extends Comando3D:
	var datos: Dictionary
	var creado := ""

	func _init(d: Dictionary) -> void:
		datos = d

	func aplicar(doc: Mapa3DDoc) -> void:
		creado = Personajes3D.anadir(doc, datos)

	func nombre() -> String:
		return "Añadir personaje"


class Cambiar extends Comando3D:
	var cual: String
	var datos: Dictionary
	var texto: String
	var resultado := ""

	func _init(nombre_personaje: String, d: Dictionary, nombre_texto := "Cambiar personaje") -> void:
		cual = nombre_personaje
		datos = d
		texto = nombre_texto

	func aplicar(doc: Mapa3DDoc) -> void:
		resultado = Personajes3D.poner(doc, cual, datos)

	func nombre() -> String:
		return texto


class Borrar extends Comando3D:
	var cual: String

	func _init(nombre_personaje: String) -> void:
		cual = nombre_personaje

	func aplicar(doc: Mapa3DDoc) -> void:
		Personajes3D.quitar(doc, cual)

	func nombre() -> String:
		return "Borrar personaje"
