class_name RegaloDoc
extends RefCounted
## Un Pokémon de regalo del proyecto: una llamada `givemon(SPECIES_X, NIVEL[, ITEM_Y])` de un script
## .pks (docs/SCRIPTING_REFERENCIA.md). Se cambia solo el texto de esa llamada.
## Aún no hay una estructura de datos para los regalos ni para elegir el inicial (docs/NOVA_DATOS.md,
## «Huecos»): por eso se editan donde están, en los scripts.

const _RE := "givemon\\(\\s*([A-Za-z0-9_]+)\\s*,\\s*([A-Za-z0-9_x]+)\\s*(?:,\\s*([A-Za-z0-9_]+)\\s*)?\\)"

var id: String = ""             # «map_test.pks:73»
var script_res: String = ""
var linea: int = 0              # 1 = la primera
var especie: String = ""        # id de Showdown («eevee»)
var nivel: int = 5
var objeto: String = ""         # id de GameItem («» = ninguno)
var error: String = ""
var proyecto: ProyectoDatos
var _original: String = ""      # la llamada tal cual se leyó
var _leido: Array = []


static func listar(p: ProyectoDatos) -> Array[RegaloDoc]:
	var out: Array[RegaloDoc] = []
	var re := RegEx.create_from_string(_RE)
	for ruta in p.scripts_pks():
		var lineas := FileAccess.get_file_as_string(p.a_abs(ruta)).split("\n")
		for i in lineas.size():
			var sin_com := lineas[i].split("//")[0]
			for m in re.search_all(sin_com):
				var r := RegaloDoc.new()
				r.proyecto = p
				r.script_res = ruta
				r.linea = i + 1
				r.id = "%s:%d" % [ruta.get_file(), i + 1]
				r._original = m.get_string(0)
				r.especie = m.get_string(1).trim_prefix("SPECIES_").to_lower().replace("_", "")
				r.nivel = int(m.get_string(2)) if m.get_string(2).is_valid_int() else 5
				var it := m.get_string(3)
				r.objeto = "" if it.is_empty() or it == "ITEM_NONE" else TiendaDoc.id_de_constante(it)
				r._leido = [r.especie, r.nivel, r.objeto]
				out.append(r)
	return out


func llamada() -> String:
	var t := "givemon(SPECIES_%s, %d" % [especie.to_upper(), nivel]
	if not objeto.is_empty():
		t += ", " + TiendaDoc.constante_de(objeto)
	return t + ")"


func modificado() -> bool:
	return [especie, nivel, objeto] != _leido


func guardar() -> Error:
	var ruta := proyecto.a_abs(script_res)
	var lineas := FileAccess.get_file_as_string(ruta).split("\n")
	if linea < 1 or linea > lineas.size() or not lineas[linea - 1].contains(_original):
		error = "La línea %d de %s ya no tiene %s" % [linea, script_res.get_file(), _original]
		return ERR_DOES_NOT_EXIST
	var nueva := llamada()
	lineas[linea - 1] = lineas[linea - 1].replace(_original, nueva)
	var f := FileAccess.open(ruta, FileAccess.WRITE)
	if f == null:
		error = "No se pudo escribir %s" % script_res
		return ERR_FILE_CANT_WRITE
	f.store_string("\n".join(lineas))
	f.close()
	_original = nueva
	_leido = [especie, nivel, objeto]
	error = ""
	return OK
