class_name Mapa3DDoc
extends RefCounted
## Un mapa 3D de B2W2 abierto en el editor: su escena (scenes/maps3d/<zona>.tscn: Trozos y Props,
## script Mapa3DBW2) editada con TscnDocumento, que respeta el texto (lo que no se toca queda byte a
## byte), y sus datos (data/mapas3d/<zona>.json: terreno, cámara, llegada, modos de repetición).
##
## Los props son las instancias hijas de «Props»: {nombre, modelo (res://), transform}. Se cambian
## con las funciones de aquí, sin historial: el historial (Historial3D) guarda el texto antes y
## después de cada comando, así que deshacer deja la escena exactamente como estaba.

const ESCENAS := "scenes/maps3d"
const DATOS := "data/mapas3d"
const PROPS := "Props"

signal cambiado

var raiz_abs: String = ""
var zona: String = ""
var tscn: TscnDocumento
var info: Dictionary = {}
var terreno: Terreno3D
var error: String = ""
## El JSON tal como está en el disco (para escribirlo solo si cambia).
var _info_disco := ""


## Zonas con mapa 3D en el proyecto (data/mapas3d/<zona>.json con su escena).
static func zonas(raiz: String) -> PackedStringArray:
	var out := PackedStringArray()
	for f in DirAccess.get_files_at(raiz.path_join(DATOS)):
		if f.ends_with(".json") and FileAccess.file_exists(raiz.path_join(ESCENAS).path_join(f.get_basename() + ".tscn")):
			out.append(f.get_basename())
	out.sort()
	return out


static func abrir(raiz: String, nombre_zona: String) -> Mapa3DDoc:
	var d := Mapa3DDoc.new()
	d.raiz_abs = raiz
	d.zona = nombre_zona
	d.tscn = TscnDocumento.leer(d.ruta_escena_abs())
	if d.tscn == null or not d.tscn.error.is_empty():
		d.error = "No se pudo leer %s" % d.ruta_escena_abs()
		return d
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(d.ruta_datos_abs()))
	d.info = parsed if parsed is Dictionary else {}
	d._info_disco = d.texto_info()
	d.terreno = Terreno3D.desde(d.info)
	d.terreno.poner_capa(CapaTerreno3D.leer(d))
	d.terreno.poner_tiles(Tiles3DDoc.leer(d))
	if d.tscn.nodo(PROPS) == null:
		d.tscn.anadir_nodo(PROPS, "Node3D", ".", [])
	d.tipos_de_props()
	d.cambiado.connect(d.tipos_de_props)
	return d


## Las casillas que pisan los props con su tipo de casilla (`tipo_casilla_modelos` del JSON) al terreno.
func tipos_de_props() -> void:
	terreno.tipos_de_props.clear()
	var por_modelo: Dictionary = info.get("tipo_casilla_modelos", {})
	if por_modelo.is_empty():
		return
	for p in props():
		if por_modelo.has(p["modelo"]):
			terreno.tipos_de_props[Terreno3D.casilla_de((p["transform"] as Transform3D).origin)] = int(por_modelo[p["modelo"]])


func ruta_escena_res() -> String:
	return "res://%s/%s.tscn" % [ESCENAS, zona]


func ruta_escena_abs() -> String:
	return raiz_abs.path_join(ESCENAS).path_join(zona + ".tscn")


func ruta_datos_abs() -> String:
	return raiz_abs.path_join(DATOS).path_join(zona + ".json")


func a_abs(ruta_res: String) -> String:
	return raiz_abs.path_join(ruta_res.trim_prefix("res://"))


func a_res(ruta: String) -> String:
	var r := ruta.replace("\\", "/")
	var base := raiz_abs.replace("\\", "/").trim_suffix("/") + "/"
	return "res://" + r.trim_prefix(base) if r.begins_with(base) else r


## Los trozos del mapa: [{nombre, modelo, centro: Vector3}].
func trozos() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for s in tscn.hijos("Trozos"):
		var t := leer_transform(s.crudo("transform"))
		out.append({"nombre": s.nombre(), "modelo": _modelo_de(s), "centro": t.origin})
	return out


## Los props, en el orden de la escena: [{nombre, modelo, transform}].
func props() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for s in tscn.hijos(PROPS):
		out.append({"nombre": s.nombre(), "modelo": _modelo_de(s), "transform": leer_transform(s.crudo("transform"))})
	return out


func prop(nombre: String) -> Dictionary:
	var s := tscn.nodo(PROPS + "/" + nombre)
	if s == null:
		return {}
	return {"nombre": nombre, "modelo": _modelo_de(s), "transform": leer_transform(s.crudo("transform"))}


func tiene(nombre: String) -> bool:
	return tscn.nodo(PROPS + "/" + nombre) != null


## Un nombre libre a partir de `base` (base_00, base_01…, como los genera el generador).
func nombre_libre(base: String) -> String:
	var limpio := base.validate_node_name().replace(" ", "_")
	if limpio.is_empty():
		limpio = "prop"
	var i := 0
	while tiene("%s_%02d" % [limpio, i]):
		i += 1
	return "%s_%02d" % [limpio, i]


# --- Cambios (sin historial) ---------------------------------------------------------------------

## Añade un prop (instancia de `modelo`, res://) con ese nombre. Devuelve el nombre o "".
func anadir(nombre: String, modelo: String, t: Transform3D, antes_de: String = "") -> String:
	if tiene(nombre):
		error = "Ya hay un prop «%s»" % nombre
		return ""
	if not modelo.begins_with("res://") or not FileAccess.file_exists(a_abs(modelo)):
		error = "No existe el modelo «%s»" % modelo
		return ""
	var id := tscn.anadir_ext("PackedScene", modelo)
	var s := tscn.anadir_instancia(nombre, id, PROPS, [], PROPS + "/" + antes_de if not antes_de.is_empty() else "")
	if s == null:
		error = tscn.error
		return ""
	s.poner_crudo("transform", escribir_transform(t))
	cambiado.emit()
	return nombre


func poner_transform(nombre: String, t: Transform3D) -> void:
	var s := tscn.nodo(PROPS + "/" + nombre)
	if s == null:
		return
	s.poner_crudo("transform", escribir_transform(t))
	cambiado.emit()


func quitar(nombre: String) -> void:
	if not tiene(nombre):
		return
	tscn.quitar_nodo(PROPS + "/" + nombre)
	tscn.limpiar_huerfanos()
	cambiado.emit()


## Vuelve a un texto de la escena (deshacer / rehacer del historial).
func poner_texto(texto: String) -> void:
	var ruta := tscn.ruta_abs
	var fecha := tscn.fecha_mod
	tscn = TscnDocumento.desde_texto(texto)
	tscn.ruta_abs = ruta
	tscn.fecha_mod = fecha
	terreno.poner_capa(CapaTerreno3D.leer(self))
	terreno.poner_tiles(Tiles3DDoc.leer(self))
	cambiado.emit()


func texto() -> String:
	return tscn.texto()


## El JSON del mapa en texto (para el historial).
func texto_info() -> String:
	return JSON.stringify(info, "", true)


## Vuelve a un JSON del historial.
func poner_info(texto_json: String) -> void:
	if texto_json.is_empty() or texto_json == texto_info():
		return
	var d: Variant = JSON.parse_string(texto_json)
	if d is Dictionary:
		info = d


## Los warps del mapa (los del JSON: casilla, ancho, alto, zona y warp de destino, dirección y tipo;
## Warps3DBW2). Se guardan con `guardar_datos`.
func warps() -> Array:
	return info.get("warps", [])


func poner_warps(lista: Array) -> void:
	info["warps"] = lista


## Escribe data/mapas3d/<zona>.json tal como está `info`.
func guardar_datos() -> Error:
	var f := FileAccess.open(ruta_datos_abs(), FileAccess.WRITE)
	if f == null:
		error = "No se pudo escribir %s" % ruta_datos_abs()
		return ERR_FILE_CANT_WRITE
	f.store_string(JSON.stringify(info, "\t", false))
	f.close()
	_info_disco = texto_info()
	return OK


## Guarda la escena y apunta en el JSON el modo de repetición de los modelos nuevos (el juego lo
## necesita para el material de la DS: Godot lo pierde al importar).
func guardar() -> Error:
	var err := tscn.guardar(ruta_escena_abs())
	if err != OK:
		error = tscn.error
		return err
	var rep: Dictionary = info.get("repeticion", {})
	var cambio := false
	for p in props():
		var m: String = p["modelo"]
		if not rep.has(m):
			rep[m] = ModeloGlb.repeticion(ModeloGlb.leer_json(a_abs(m)))
			cambio = true
	# Los modelos con `tipo_casilla` en su data.json (la hierba alta…) ponen ese tipo en su casilla
	# en el juego (Mapa3DBW2.tipos_de_props).
	var tipos: Dictionary = info.get("tipo_casilla_modelos", {})
	for p in props():
		var m: String = p["modelo"]
		var dj := a_abs(m).get_base_dir().path_join("data.json")
		if not tipos.has(m) and FileAccess.file_exists(dj):
			var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(dj))
			if d is Dictionary and (d as Dictionary).has("tipo_casilla"):
				tipos[m] = int(d["tipo_casilla"])
				cambio = true
	if cambio:
		info["tipo_casilla_modelos"] = tipos
		info["repeticion"] = rep
	# Warps y cabecera: se escribe si el JSON cambió.
	if cambio or texto_info() != _info_disco:
		var f := FileAccess.open(ruta_datos_abs(), FileAccess.WRITE)
		if f == null:
			error = "No se pudo escribir %s" % ruta_datos_abs()
			return ERR_FILE_CANT_WRITE
		f.store_string(JSON.stringify(info))
		f.close()
		_info_disco = texto_info()
	return OK


# --- Transform3D en el texto -----------------------------------------------------------------------

## «Transform3D(xx, xy, xz, yx, yy, yz, zx, zy, zz, ox, oy, oz)», la base por filas (como Godot 4).
static func escribir_transform(t: Transform3D) -> String:
	var b := t.basis
	var v := [b.x.x, b.y.x, b.z.x, b.x.y, b.y.y, b.z.y, b.x.z, b.y.z, b.z.z, t.origin.x, t.origin.y, t.origin.z]
	var partes := PackedStringArray()
	for x: float in v:
		partes.append(_num(x))
	return "Transform3D(" + ", ".join(partes) + ")"


static func leer_transform(texto_crudo: String) -> Transform3D:
	var t := texto_crudo.strip_edges()
	if not t.begins_with("Transform3D(") or not t.ends_with(")"):
		return Transform3D.IDENTITY
	var n := t.trim_prefix("Transform3D(").trim_suffix(")").split(",")
	if n.size() != 12:
		return Transform3D.IDENTITY
	var f: Array[float] = []
	for x in n:
		f.append(x.strip_edges().to_float())
	var b := Basis(Vector3(f[0], f[3], f[6]), Vector3(f[1], f[4], f[7]), Vector3(f[2], f[5], f[8]))
	return Transform3D(b, Vector3(f[9], f[10], f[11]))


static func _num(x: float) -> String:
	if absf(x) < 1e-6:
		return "0"
	var r := snappedf(x, 0.00001)
	if is_equal_approx(r, roundf(r)):
		return str(int(roundf(r)))
	return String.num(r, 5)


func _modelo_de(s: TscnSeccion) -> String:
	var inst := s.atributo("instance")
	var m := RegEx.create_from_string("ExtResource\\(\"([^\"]+)\"\\)").search(inst)
	if m == null:
		return ""
	var e := tscn.ext(m.get_string(1))
	return e.atributo("path") if e != null else ""
