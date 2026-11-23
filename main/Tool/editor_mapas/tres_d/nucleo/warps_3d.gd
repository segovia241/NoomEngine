class_name Warps3D
extends RefCounted
## Los warps de un mapa 3D en el editor (el «warps» de data/mapas3d/<zona>.json, que juega Warps3DBW2):
## leerlos, ponerlos, moverlos, cambiarlos y borrarlos con deshacer (el historial guarda el JSON), y la
## lista de los mapas a los que pueden llevar (los 3D de data/mapas3d y los 2D de scenes/maps).
## docs/EDITOR_MAPAS_3D_TILES.md, «Warps».
##
## Un warp: casilla [x, z], ancho, alto, tipo (Warps3DBW2.TIPOS: ninguno = pisar, puerta, entrar,
## felpudo, borde, acceso, baldosa), direccion (1 arriba, 2 abajo, 3 izquierda, 4 derecha) y el destino:
##   - mapa 3D: zona y warp (índice de sus warps) o casilla_destino [x, z] (+ direccion_destino);
##   - mapa 2D: mapa2d (res:// de la escena) y warp_2d (nombre de su RpgWarp) o casilla_destino;
##   - transicion: -1 la de las tablas de B2W2, o una de TRANSICIONES.

const CARPETA_2D := "scenes/maps"
const TIPOS := [["ninguno", "Pisar"], ["puerta", "Puerta"], ["entrar", "Entrar (empujando)"],
	["felpudo", "Felpudo"], ["borde", "Borde (empujar hacia su dirección)"], ["acceso", "Acceso"], ["baldosa", "Baldosa"]]
const DIRECCIONES := [[1, "Arriba"], [2, "Abajo"], [3, "Izquierda"], [4, "Derecha"]]
## [valor de TransicionBW2, nombre]; -1 = las tablas de B2W2 según el tipo de las dos zonas.
const TRANSICIONES := [[-1, "Automática (B2W2)"], [0, "Fundido a negro"], [1, "Fundido a blanco"], [2, "Edificio"],
	[9, "Cortinilla hacia donde se mira"], [5, "Cortinilla arriba"], [6, "Cortinilla abajo"],
	[7, "Cortinilla izquierda"], [8, "Cortinilla derecha"]]


static func lista(doc: Mapa3DDoc) -> Array:
	return doc.info.get("warps", [])


static func nuevo(c: Vector2i) -> Dictionary:
	return {"casilla": [c.x, c.y], "ancho": 1, "alto": 1, "tipo": "ninguno", "direccion": 2, "zona": "", "warp": 0}


static func casilla(w: Dictionary) -> Vector2i:
	var o: Array = w.get("casilla", [0, 0])
	return Vector2i(int(o[0]), int(o[1]))


## El índice del warp que ocupa la casilla (-1 si ninguno).
static func en_casilla(doc: Mapa3DDoc, c: Vector2i) -> int:
	var l := lista(doc)
	for i in l.size():
		var w: Dictionary = l[i]
		var o := casilla(w)
		if Rect2i(o, Vector2i(maxi(1, int(w.get("ancho", 1))), maxi(1, int(w.get("alto", 1))))).has_point(c):
			return i
	return -1


## Texto del destino para la vista y el panel.
static func destino_texto(w: Dictionary) -> String:
	var m2 := String(w.get("mapa2d", ""))
	var base := ("2D " + m2.get_file().get_basename()) if not m2.is_empty() else String(w.get("zona", ""))
	if base.is_empty():
		return "sin destino"
	if w.has("casilla_destino"):
		var cd: Array = w["casilla_destino"]
		return "%s (%d, %d)" % [base, int(cd[0]), int(cd[1])]
	if not m2.is_empty():
		return "%s · %s" % [base, String(w.get("warp_2d", "centro"))]
	return "%s · warp %d" % [base, int(w.get("warp", 0))]


## Mapas a los que se puede ir: [[clave, texto]] con «3d:<zona>» y «2d:<res://…tscn>».
static func destinos(raiz_abs: String) -> Array:
	var out := []
	for z in Mapa3DDoc.zonas(raiz_abs):
		out.append(["3d:" + z, "3D · " + z])
	var en2d: Array = []
	_buscar_2d(raiz_abs, CARPETA_2D, en2d)
	en2d.sort()
	for r: String in en2d:
		out.append(["2d:" + r, "2D · " + r.trim_prefix("res://" + CARPETA_2D + "/").get_basename()])
	return out


static func _buscar_2d(raiz_abs: String, rel: String, out: Array) -> void:
	var dir := raiz_abs.path_join(rel)
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".tscn"):
			out.append("res://" + rel.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		_buscar_2d(raiz_abs, rel.path_join(d), out)


## La clave de destino de un warp («3d:zona», «2d:res://…» o «»).
static func clave_destino(w: Dictionary) -> String:
	if not String(w.get("mapa2d", "")).is_empty():
		return "2d:" + String(w["mapa2d"])
	return "3d:" + String(w["zona"]) if not String(w.get("zona", "")).is_empty() else ""


## Pone el destino de una clave en el warp.
static func poner_destino(w: Dictionary, clave: String) -> void:
	if clave.begins_with("2d:"):
		w["mapa2d"] = clave.trim_prefix("2d:")
		w["zona"] = ""
		w.erase("warp")
	else:
		w.erase("mapa2d")
		w.erase("warp_2d")
		w["zona"] = clave.trim_prefix("3d:")
		if not w.has("warp"):
			w["warp"] = 0


## Los warps de un mapa 3D de destino ([[índice, texto]]).
static func warps_de_zona(raiz_abs: String, zona: String) -> Array:
	var out := []
	var ruta := raiz_abs.path_join(Mapa3DDoc.DATOS).path_join(zona + ".json")
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(ruta)) if FileAccess.file_exists(ruta) else null
	if not d is Dictionary:
		return out
	var l: Array = (d as Dictionary).get("warps", [])
	for i in l.size():
		out.append([i, "%d: (%d, %d) → %s" % [i, casilla(l[i]).x, casilla(l[i]).y, destino_texto(l[i])]])
	return out


## Los warps (RpgWarp, por nombre) de una escena de mapa 2D.
static func warps_de_2d(raiz_abs: String, escena: String) -> PackedStringArray:
	var out := PackedStringArray()
	var doc := TscnDocumento.leer(raiz_abs.path_join(escena.trim_prefix("res://")))
	if doc == null:
		return out
	var ids := {}
	for e in doc.secciones:
		if e.cabecera == "ext_resource" and String(e.atributo("path")).ends_with("rpg_warp.gd"):
			ids[e.atributo("id")] = true
	for s in doc.nodos():
		var sc: Variant = s.valor("script")
		if sc is TscnRef and ids.has((sc as TscnRef).id):
			out.append(s.nombre())
	return out


# --- Comandos (un paso de deshacer cada uno) ---------------------------------------------------------

## Añade un warp (en `creado` el índice).
class Crear extends Comando3D:
	var datos: Dictionary
	var creado := -1

	func _init(d: Dictionary) -> void:
		datos = d

	func aplicar(doc: Mapa3DDoc) -> void:
		var l: Array = Warps3D.lista(doc).duplicate(true)
		l.append(datos.duplicate(true))
		doc.info["warps"] = l
		creado = l.size() - 1
		doc.cambiado.emit()

	func nombre() -> String:
		return "Añadir warp"


## Cambia campos de un warp (`cambio`: solo las claves que cambian; valor null = quitar la clave).
class Cambiar extends Comando3D:
	var indice: int
	var cambio: Dictionary
	var texto: String

	func _init(i: int, c: Dictionary, nombre_texto := "Cambiar warp") -> void:
		indice = i
		cambio = c
		texto = nombre_texto

	func aplicar(doc: Mapa3DDoc) -> void:
		var l: Array = Warps3D.lista(doc).duplicate(true)
		if indice < 0 or indice >= l.size():
			return
		var w: Dictionary = l[indice]
		for k in cambio:
			if cambio[k] == null:
				w.erase(k)
			else:
				w[k] = cambio[k]
		doc.info["warps"] = l
		doc.cambiado.emit()

	func nombre() -> String:
		return texto


class Borrar extends Comando3D:
	var indice: int

	func _init(i: int) -> void:
		indice = i

	func aplicar(doc: Mapa3DDoc) -> void:
		var l: Array = Warps3D.lista(doc).duplicate(true)
		if indice < 0 or indice >= l.size():
			return
		l.remove_at(indice)
		doc.info["warps"] = l
		doc.cambiado.emit()

	func nombre() -> String:
		return "Borrar warp"
