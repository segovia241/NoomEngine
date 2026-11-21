extends RefCounted
## Lectura rápida de cabeceras de .tres para el paquete de proyecto (sin class_name: solo
## lo usan los archivos de nucleo/proyecto/). No es un analizador completo: solo saca las
## propiedades de una línea de los recursos pequeños (map_entity, layout_entity,
## location_entity...). La raíz de una escena la lee TscnDocumento.leer_raiz. Para leer y escribir escenas de verdad está TscnDocumento (nucleo/tscn/).

const _ATRIBUTO := "(\\w+)=(\"(?:[^\"\\\\]|\\\\.)*\"|[^\\s\\]]+)"
const _REF := "^(ExtResource|SubResource)\\(\\s*\"([^\"]*)\"\\s*\\)$"

static var _re_atributo: RegEx
static var _re_ref: RegEx


static func _regex_atributo() -> RegEx:
	if _re_atributo == null:
		_re_atributo = RegEx.create_from_string(_ATRIBUTO)
	return _re_atributo


static func _regex_ref() -> RegEx:
	if _re_ref == null:
		_re_ref = RegEx.create_from_string(_REF)
	return _re_ref


## Atributos de la cabecera de una sección: «[node name="X" type="Node2D"]» → {"name": "X", ...}
## (sin comillas).
static func atributos(linea: String) -> Dictionary:
	var res := {}
	var dentro := linea.strip_edges()
	if dentro.begins_with("["):
		dentro = dentro.substr(1)
	if dentro.ends_with("]"):
		dentro = dentro.left(-1)
	for m in _regex_atributo().search_all(dentro):
		res[m.get_string(1)] = sin_comillas(m.get_string(2))
	return res


static func sin_comillas(valor: String) -> String:
	var v := valor.strip_edges()
	if v.length() >= 2 and v.begins_with("\"") and v.ends_with("\""):
		return v.substr(1, v.length() - 2).c_unescape()
	if v.begins_with("&\"") and v.ends_with("\"") and v.length() >= 3:
		return v.substr(2, v.length() - 3).c_unescape()
	return v


## «ExtResource("2_x")» → ["ExtResource", "2_x"]; si no es una referencia, [].
static func referencia(valor: String) -> Array:
	var m := _regex_ref().search(valor.strip_edges())
	if m == null:
		return []
	return [m.get_string(1), m.get_string(2)]


static func _nombre_seccion(linea: String) -> String:
	var fin := linea.find(" ")
	var fin2 := linea.find("]")
	if fin < 0 or (fin2 >= 0 and fin2 < fin):
		fin = fin2
	return linea.substr(1, fin - 1) if fin > 1 else ""


## Un .tres pequeño: {"cabecera": {atributos del gd_resource}, "ext": {id: {"path", "type"}},
## "sub": {id: {propiedad: crudo}}, "resource": {propiedad: crudo}} o {} si no se puede leer.
## Solo las propiedades de una línea (las de varias líneas se saltan).
static func leer_recurso(ruta_abs: String) -> Dictionary:
	if not FileAccess.file_exists(ruta_abs):
		return {}
	var texto := FileAccess.get_file_as_string(ruta_abs)
	var res := {"cabecera": {}, "ext": {}, "sub": {}, "resource": {}}
	var actual: Dictionary = {}
	var hay_cabecera := false
	for linea in texto.split("\n"):
		var limpia := linea.strip_edges()
		if limpia.is_empty() or limpia.begins_with(";"):
			continue
		if limpia.begins_with("[") and limpia.ends_with("]"):
			var seccion := _nombre_seccion(limpia)
			var attrs := atributos(limpia)
			actual = {}
			match seccion:
				"gd_resource", "gd_scene":
					res["cabecera"] = attrs
					hay_cabecera = true
				"ext_resource":
					res["ext"][attrs.get("id", "")] = {"path": attrs.get("path", ""), "type": attrs.get("type", "")}
				"sub_resource":
					res["sub"][attrs.get("id", "")] = actual
				"resource":
					actual = res["resource"]
			continue
		var igual := limpia.find(" = ")
		if igual <= 0:
			continue
		actual[limpia.left(igual).strip_edges()] = limpia.substr(igual + 3).strip_edges()
	return res if hay_cabecera else {}


## La primera línea con contenido de un archivo de texto («» si no se puede).
static func primera_linea(ruta_abs: String) -> String:
	var f := FileAccess.open(ruta_abs, FileAccess.READ)
	if f == null:
		return ""
	while not f.eof_reached():
		var l := f.get_line().strip_edges()
		if not l.is_empty():
			return l
	return ""
