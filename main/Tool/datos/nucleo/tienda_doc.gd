class_name TiendaDoc
extends RefCounted
## Una tienda del proyecto: un bloque `mart Nombre { ITEM_X … ITEM_NONE }` de un script .pks (lo
## que abre `pokemart(Nombre)`; docs/SCRIPTING.md). Se edita el texto del bloque y nada más del
## archivo: la cabecera (`mart Nombre (local) {`) y lo de fuera quedan igual.
## Los objetos van como ids de GameItem («pokeball»); en el .pks, como ITEM_POKEBALL
## (NovaScript.item_id quita «ITEM_», pasa a minúsculas y quita los «_»).

const _RE_MART := "(?m)^[ \\t]*mart[ \\t]+([A-Za-z_][A-Za-z0-9_]*)[^{\\n]*\\{"

var id: String = ""                 # «<script>:<nombre>», el id en la lista
var nombre: String = ""             # el del mart (MapTest_Mart)
var script_res: String = ""         # res://scripts/maps/map_test.pks
var objetos: PackedStringArray = [] # ids de GameItem, en orden
var error: String = ""
var proyecto: ProyectoDatos
var _leidos: PackedStringArray = []
## id -> la constante tal cual estaba escrita (ITEM_POKE_BALL), para no cambiarla al guardar.
var _constantes: Dictionary = {}


## Todas las tiendas de los .pks del proyecto.
static func listar(p: ProyectoDatos) -> Array[TiendaDoc]:
	var out: Array[TiendaDoc] = []
	var re := RegEx.create_from_string(_RE_MART)
	for ruta in p.scripts_pks():
		var texto := FileAccess.get_file_as_string(p.a_abs(ruta))
		for m in re.search_all(texto):
			var t := TiendaDoc.new()
			t.proyecto = p
			t.nombre = m.get_string(1)
			t.script_res = ruta
			t.id = "%s:%s" % [ruta.get_file().get_basename(), t.nombre]
			var cuerpo := _cuerpo(texto, m.get_end())
			t.objetos = _objetos_de(texto.substr(cuerpo.x, cuerpo.y - cuerpo.x), t._constantes)
			t._leidos = t.objetos.duplicate()
			out.append(t)
	return out


## Una tienda nueva al final de un .pks (se escribe al guardar).
static func crear(p: ProyectoDatos, script: String, nombre_mart: String) -> TiendaDoc:
	var t := TiendaDoc.new()
	t.proyecto = p
	t.script_res = script
	t.nombre = nombre_mart.strip_edges().replace(" ", "_")
	t.id = "%s:%s" % [script.get_file().get_basename(), t.nombre]
	t._leidos = PackedStringArray(["<nueva>"])
	if not RegEx.create_from_string("^[A-Za-z_][A-Za-z0-9_]*$").search(t.nombre):
		t.error = "Nombre de tienda no válido: «%s» (letras, dígitos y _)" % nombre_mart
	elif not FileAccess.file_exists(p.a_abs(script)):
		t.error = "No existe el script %s" % script
	else:
		for otra in listar(p):
			if otra.nombre == t.nombre:
				t.error = "Ya hay una tienda %s (en %s)" % [t.nombre, otra.script_res.get_file()]
	return t


## ITEM_POKE_BALL -> pokeball (como NovaScript.item_id).
static func id_de_constante(c: String) -> String:
	return c.trim_prefix("ITEM_").to_lower().replace("_", "")


static func constante_de(id_objeto: String) -> String:
	return "ITEM_" + id_objeto.to_upper()


func modificado() -> bool:
	return objetos != _leidos


func guardar() -> Error:
	var ruta := proyecto.a_abs(script_res)
	var texto := FileAccess.get_file_as_string(ruta)
	var lineas := PackedStringArray()
	for o in objetos:
		lineas.append("    " + String(_constantes.get(o, constante_de(o))))
	lineas.append("    ITEM_NONE")
	var bloque := "\n".join(lineas) + "\n"
	var re := RegEx.create_from_string(_RE_MART)
	var hecho := false
	for m in re.search_all(texto):
		if m.get_string(1) != nombre:
			continue
		var c := _cuerpo(texto, m.get_end())
		# Del salto de línea tras «{» hasta la línea de «}».
		var desde := m.get_end()
		var inicio_linea_cierre := texto.rfind("\n", c.y - 1) + 1
		if texto.substr(inicio_linea_cierre, c.y - inicio_linea_cierre).strip_edges().is_empty():
			texto = texto.substr(0, desde) + "\n" + bloque + texto.substr(inicio_linea_cierre)
		else:
			texto = texto.substr(0, desde) + "\n" + bloque + texto.substr(c.y)
		hecho = true
		break
	if not hecho:
		if _leidos != PackedStringArray(["<nueva>"]):
			error = "Ya no está la tienda %s en %s" % [nombre, script_res.get_file()]
			return ERR_DOES_NOT_EXIST
		texto = texto.rstrip("\n") + "\n\n// Tienda (Nova > Datos > Tiendas): pokemart(%s)\nmart %s {\n%s}\n" % [nombre, nombre, bloque]
	var f := FileAccess.open(ruta, FileAccess.WRITE)
	if f == null:
		error = "No se pudo escribir %s" % script_res
		return ERR_FILE_CANT_WRITE
	f.store_string(texto)
	f.close()
	_leidos = objetos.duplicate()
	error = ""
	return OK


## Vector2i(inicio, fin) del texto entre «{» (desde) y su «}» (fin = la posición de «}»).
static func _cuerpo(texto: String, desde: int) -> Vector2i:
	var fin := texto.find("}", desde)
	return Vector2i(desde, fin if fin >= 0 else texto.length())


static func _objetos_de(cuerpo: String, constantes: Dictionary) -> PackedStringArray:
	var out := PackedStringArray()
	for linea in cuerpo.split("\n"):
		var l := linea
		var com := l.find("//")
		if com >= 0:
			l = l.substr(0, com)
		for tok in l.replace(",", " ").split(" ", false):
			var t := tok.strip_edges()
			if t.is_empty():
				continue
			if t == "ITEM_NONE":
				return out
			out.append(id_de_constante(t))
			constantes[id_de_constante(t)] = t
	return out
