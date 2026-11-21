class_name IndiceMapas
extends RefCounted
## Índice de mapas del proyecto: res://data/mapas/indice.json (decisión 3). Grupos (con el orden de
## la lista) y sección de cada mapa. Formato, versión 1:
##   {"version": 1, "grupos": [{"nombre": "Pueblos", "mapas": ["res://scenes/maps/x.tscn"]}],
##    "secciones": {"res://scenes/maps/x.tscn": "PUEBLO_X"}}
## Las claves desconocidas se conservan al reescribir (también «generados», que ya no se usa).
## Un mapa está como mucho en un grupo.

signal cambiado

const VERSION := 1

var ruta_abs: String = ""
var error: String = ""
var version: int = VERSION
var grupos: Array[Dictionary] = []    # [{"nombre": String, "mapas": PackedStringArray}]
var secciones: Dictionary = {}        # {ruta_res: id de location}

var _extra: Dictionary = {}           # claves desconocidas del archivo, en su orden
var _extra_grupos: Array = []         # claves desconocidas de cada grupo (mismo índice que grupos)


## Si no existe: vacío, sin error. Si no se entiende: vacío, con error.
static func leer(ruta_abs: String) -> IndiceMapas:
	var ind := IndiceMapas.new()
	ind.ruta_abs = ruta_abs
	if not FileAccess.file_exists(ruta_abs):
		return ind
	var texto := FileAccess.get_file_as_string(ruta_abs)
	var json := JSON.new()
	if json.parse(texto) != OK:
		ind.error = "El índice de mapas (%s) no se entiende: línea %d, %s." % [ruta_abs.get_file(),
			json.get_error_line(), json.get_error_message()]
		return ind
	var datos: Variant = json.data
	if not datos is Dictionary:
		ind.error = "El índice de mapas (%s) no es un objeto JSON." % ruta_abs.get_file()
		return ind
	ind._cargar(datos)
	return ind


func _cargar(datos: Dictionary) -> void:
	version = int(datos.get("version", VERSION))
	var vistos := {}
	for g in datos.get("grupos", []):
		if not g is Dictionary:
			continue
		var nombre := str(g.get("nombre", ""))
		if nombre.is_empty() or _buscar_grupo(nombre) >= 0:
			continue
		var mapas := PackedStringArray()
		for m in g.get("mapas", []):
			var ruta := str(m)
			if ruta.is_empty() or vistos.has(ruta):
				continue
			vistos[ruta] = true
			mapas.append(ruta)
		grupos.append({"nombre": nombre, "mapas": mapas})
		var extra := {}
		for k in g:
			if k != "nombre" and k != "mapas":
				extra[k] = g[k]
		_extra_grupos.append(extra)
	var secs: Variant = datos.get("secciones", {})
	if secs is Dictionary:
		for k in secs:
			if not str(secs[k]).is_empty():
				secciones[str(k)] = str(secs[k])
	for k in datos:
		if not k in ["version", "grupos", "secciones"]:
			_extra[k] = datos[k]


## .tmp + renombrar; crea data/mapas/.
func guardar() -> Error:
	error = ""
	if ruta_abs.is_empty():
		push_error("IndiceMapas.guardar: sin ruta")
		return ERR_INVALID_PARAMETER
	var lista_grupos: Array = []
	for i in grupos.size():
		var g := {"nombre": grupos[i]["nombre"], "mapas": Array(grupos[i]["mapas"])}
		if i < _extra_grupos.size():
			for k in _extra_grupos[i]:
				g[k] = _extra_grupos[i][k]
		lista_grupos.append(g)
	var claves := secciones.keys()
	claves.sort()
	var secs := {}
	for k in claves:
		secs[k] = secciones[k]
	var datos := {"version": version, "grupos": lista_grupos, "secciones": secs}
	for k in _extra:
		datos[k] = _extra[k]
	var texto := JSON.stringify(datos, "\t", false) + "\n"
	var carpeta := ruta_abs.get_base_dir()
	if not DirAccess.dir_exists_absolute(carpeta) and DirAccess.make_dir_recursive_absolute(carpeta) != OK:
		error = "No se pudo crear la carpeta %s." % carpeta
		return ERR_FILE_CANT_WRITE
	var tmp := ruta_abs + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		error = "No se pudo escribir %s." % tmp
		return ERR_FILE_CANT_WRITE
	f.store_string(texto)
	f.close()
	if DirAccess.rename_absolute(tmp, ruta_abs) != OK:
		DirAccess.remove_absolute(tmp)
		error = "No se pudo renombrar %s." % tmp
		return ERR_FILE_CANT_WRITE
	return OK


func nombres_grupos() -> PackedStringArray:
	var res := PackedStringArray()
	for g in grupos:
		res.append(g["nombre"])
	return res


## «» = sin grupo.
func grupo_de(ruta_res: String) -> String:
	for g in grupos:
		if (g["mapas"] as PackedStringArray).has(ruta_res):
			return g["nombre"]
	return ""


func mapas_de(grupo: String) -> PackedStringArray:
	var i := _buscar_grupo(grupo)
	return PackedStringArray(grupos[i]["mapas"]) if i >= 0 else PackedStringArray()


func crear_grupo(nombre: String, posicion: int = -1) -> Error:
	error = ""
	if nombre.strip_edges().is_empty():
		error = "El grupo necesita un nombre."
		return ERR_INVALID_PARAMETER
	if _buscar_grupo(nombre) >= 0:
		error = "Ya hay un grupo «%s»." % nombre
		return ERR_ALREADY_EXISTS
	var pos := grupos.size() if posicion < 0 or posicion > grupos.size() else posicion
	grupos.insert(pos, {"nombre": nombre, "mapas": PackedStringArray()})
	_extra_grupos.insert(mini(pos, _extra_grupos.size()), {})
	cambiado.emit()
	return OK


func renombrar_grupo(nombre: String, nuevo: String) -> Error:
	error = ""
	var i := _buscar_grupo(nombre)
	if i < 0:
		error = "No hay ningún grupo «%s»." % nombre
		return ERR_DOES_NOT_EXIST
	if nuevo == nombre:
		return OK
	if nuevo.strip_edges().is_empty():
		error = "El grupo necesita un nombre."
		return ERR_INVALID_PARAMETER
	if _buscar_grupo(nuevo) >= 0:
		error = "Ya hay un grupo «%s»." % nuevo
		return ERR_ALREADY_EXISTS
	grupos[i]["nombre"] = nuevo
	cambiado.emit()
	return OK


## Solo si está vacío (si no, ERR_BUSY).
func borrar_grupo(nombre: String) -> Error:
	error = ""
	var i := _buscar_grupo(nombre)
	if i < 0:
		error = "No hay ningún grupo «%s»." % nombre
		return ERR_DOES_NOT_EXIST
	if not (grupos[i]["mapas"] as PackedStringArray).is_empty():
		error = "El grupo «%s» tiene mapas: sácalos antes de borrarlo." % nombre
		return ERR_BUSY
	grupos.remove_at(i)
	if i < _extra_grupos.size():
		_extra_grupos.remove_at(i)
	cambiado.emit()
	return OK


func mover_grupo(nombre: String, posicion: int) -> void:
	var i := _buscar_grupo(nombre)
	if i < 0:
		push_error("IndiceMapas.mover_grupo: no existe el grupo «%s»" % nombre)
		return
	var g: Dictionary = grupos[i]
	var extra: Dictionary = _extra_grupos[i] if i < _extra_grupos.size() else {}
	grupos.remove_at(i)
	if i < _extra_grupos.size():
		_extra_grupos.remove_at(i)
	var pos := clampi(posicion, 0, grupos.size()) if posicion >= 0 else grupos.size()
	grupos.insert(pos, g)
	_extra_grupos.insert(mini(pos, _extra_grupos.size()), extra)
	if pos != i:
		cambiado.emit()


## «» = sacarlo de su grupo. Si el grupo no existe, se crea al final.
func poner_en_grupo(ruta_res: String, grupo: String, posicion: int = -1) -> void:
	_sacar(ruta_res)
	if not grupo.is_empty():
		var i := _buscar_grupo(grupo)
		if i < 0:
			grupos.append({"nombre": grupo, "mapas": PackedStringArray()})
			_extra_grupos.append({})
			i = grupos.size() - 1
		var mapas: PackedStringArray = grupos[i]["mapas"]
		var pos := mapas.size() if posicion < 0 or posicion > mapas.size() else posicion
		mapas.insert(pos, ruta_res)
		grupos[i]["mapas"] = mapas
	cambiado.emit()


func seccion_de(ruta_res: String) -> String:
	return secciones.get(ruta_res, "")


## «» = quitar.
func poner_seccion(ruta_res: String, seccion: String) -> void:
	if seccion.is_empty():
		if not secciones.has(ruta_res):
			return
		secciones.erase(ruta_res)
	else:
		if secciones.get(ruta_res, "") == seccion:
			return
		secciones[ruta_res] = seccion
	cambiado.emit()


## Cambia la ruta en grupos y secciones (al mover o renombrar la escena).
func renombrar_mapa(ruta_res: String, nueva: String) -> void:
	if ruta_res == nueva:
		return
	for g in grupos:
		var mapas: PackedStringArray = g["mapas"]
		var i := mapas.find(ruta_res)
		if i >= 0:
			mapas[i] = nueva
			g["mapas"] = mapas
	if secciones.has(ruta_res):
		secciones[nueva] = secciones[ruta_res]
		secciones.erase(ruta_res)
	cambiado.emit()


func quitar_mapa(ruta_res: String) -> void:
	_sacar(ruta_res)
	secciones.erase(ruta_res)
	cambiado.emit()


func _buscar_grupo(nombre: String) -> int:
	for i in grupos.size():
		if grupos[i]["nombre"] == nombre:
			return i
	return -1


func _sacar(ruta_res: String) -> void:
	for g in grupos:
		var mapas: PackedStringArray = g["mapas"]
		var i := mapas.find(ruta_res)
		if i >= 0:
			mapas.remove_at(i)
			g["mapas"] = mapas
