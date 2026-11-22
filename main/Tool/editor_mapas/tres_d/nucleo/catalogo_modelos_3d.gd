class_name CatalogoModelos3D
extends RefCounted
## Los modelos 3D (.glb) que se pueden colocar en un mapa 3D. La categoría de cada uno es la CARPETA
## en la que está (la paleta la enseña entre paréntesis):
##   - los del proyecto, en graphics/bw2_campo/props/ (props de B2W2 por carpeta: puertas, carteles,
##     comunes, aspertia_city…, naturaleza; tools/rpg/bw2_biblioteca.py) y los importados por el usuario
##     (graphics/modelos3d/<nombre>/<nombre>.glb, carpeta «modelos3d»);
##   - la BIBLIOTECA de Nova con todos los props de B2W2 (extraido/bw2/mapas3d/props/, la crea
##     tools/rpg/extraer_bw2_mapas.py; no se versiona). Tienen la misma ruta que tendrán en el
##     proyecto: al usarlos, `traer` los copia (con sus texturas) a graphics/bw2_campo/.
## `importar` copia un .glb de cualquier carpeta a graphics/modelos3d/.

const IMPORTADOS := "graphics/modelos3d"
const BW2 := "graphics/bw2_campo"
## Carpetas del proyecto donde se buscan modelos.
const CARPETAS := [BW2 + "/props", IMPORTADOS]
## La biblioteca de Nova (relativa a la raíz de Nova): su contenido va a graphics/bw2_campo/.
const BIBLIOTECA := "res://extraido/bw2/mapas3d"

var raiz_abs: String = ""
## Carpeta de la biblioteca (absoluta); "" = sin biblioteca.
var biblioteca_abs: String = ""
## [{nombre, categoria, ruta (res:// en el proyecto), abs, biblioteca (aún no está en el proyecto)}]
## ordenados por categoría y nombre.
var modelos: Array[Dictionary] = []
var error: String = ""


static func de(raiz: String, con_biblioteca: bool = true) -> CatalogoModelos3D:
	var c := CatalogoModelos3D.new()
	c.raiz_abs = raiz
	if con_biblioteca:
		var b := ProjectSettings.globalize_path(BIBLIOTECA)
		if DirAccess.dir_exists_absolute(b.path_join("props")):
			c.biblioteca_abs = b
	c.refrescar()
	return c


func refrescar() -> void:
	modelos.clear()
	var vistos := {}
	for rel: String in CARPETAS:
		var base := raiz_abs.path_join(rel)
		if DirAccess.dir_exists_absolute(base):
			_buscar(base, rel, false, vistos, 0)
	if not biblioteca_abs.is_empty():
		_buscar(biblioteca_abs.path_join("props"), BW2 + "/props", true, vistos, 0)
	modelos.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return [a["categoria"], a["nombre"]] < [b["categoria"], b["nombre"]])


func categorias() -> PackedStringArray:
	var out := PackedStringArray()
	for m in modelos:
		if not out.has(m["categoria"]):
			out.append(m["categoria"])
	out.sort()
	return out


func filtrar(categoria: String, texto: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var t := texto.strip_edges().to_lower()
	for m in modelos:
		if not categoria.is_empty() and m["categoria"] != categoria:
			continue
		if not t.is_empty() and not (t in String(m["nombre"]).to_lower()) and not (t in String(m["categoria"]).to_lower()):
			continue
		out.append(m)
	return out


func por_ruta(ruta_res: String) -> Dictionary:
	for m in modelos:
		if m["ruta"] == ruta_res:
			return m
	return {}


## Deja el modelo en el proyecto: si es de la biblioteca, lo copia con sus texturas (misma ruta
## relativa, así que las rutas del GLB siguen valiendo). Devuelve OK si ya está o se copió.
func traer(ruta_res: String) -> Error:
	error = ""
	var destino := raiz_abs.path_join(ruta_res.trim_prefix("res://"))
	if FileAccess.file_exists(destino):
		return OK
	var m := por_ruta(ruta_res)
	if m.is_empty() or not m.get("biblioteca", false):
		error = "No existe el modelo %s." % ruta_res
		return ERR_FILE_NOT_FOUND
	var origen: String = m["abs"]
	var base_bib := biblioteca_abs
	var base_proy := raiz_abs.path_join(BW2)
	DirAccess.make_dir_recursive_absolute(destino.get_base_dir())
	if DirAccess.copy_absolute(origen, destino) != OK:
		error = "No se pudo copiar %s." % origen
		return ERR_FILE_CANT_WRITE
	for img: Dictionary in ModeloGlb.leer_json(origen).get("images", []):
		var uri := str(img.get("uri", ""))
		if uri.is_empty() or uri.begins_with("data:"):
			continue
		var png := origen.get_base_dir().path_join(uri.uri_decode()).simplify_path()
		var rel := png.trim_prefix(base_bib.trim_suffix("/") + "/")
		var dest_png := base_proy.path_join(rel)
		if not FileAccess.file_exists(dest_png):
			DirAccess.make_dir_recursive_absolute(dest_png.get_base_dir())
			DirAccess.copy_absolute(png, dest_png)
	m["biblioteca"] = false
	m["abs"] = destino
	return OK


## Copia un .glb de cualquier carpeta a graphics/modelos3d/<nombre>/<nombre>.glb con las texturas
## que use (las rutas de las imágenes pasan a ser las de la carpeta nueva). Devuelve su res:// o ""
## (y `error`). Las imágenes que van dentro del .glb no hacen falta copiarlas.
func importar(origen_abs: String, nombre: String = "") -> String:
	error = ""
	if origen_abs.get_extension().to_lower() != "glb":
		error = "Solo se pueden importar modelos .glb (glTF binario)."
		return ""
	var gltf := ModeloGlb.leer_json(origen_abs)
	if gltf.is_empty():
		error = "%s no es un .glb válido." % origen_abs.get_file()
		return ""
	var base := (nombre if not nombre.is_empty() else origen_abs.get_file().get_basename()).validate_filename().replace(" ", "_")
	var carpeta := raiz_abs.path_join(IMPORTADOS).path_join(base)
	var n := 2
	while DirAccess.dir_exists_absolute(carpeta):
		carpeta = raiz_abs.path_join(IMPORTADOS).path_join("%s_%d" % [base, n])
		n += 1
	DirAccess.make_dir_recursive_absolute(carpeta)
	var dir_origen := origen_abs.get_base_dir()
	for img: Dictionary in gltf.get("images", []):
		var uri := str(img.get("uri", ""))
		if uri.is_empty() or uri.begins_with("data:"):
			continue
		var png := dir_origen.path_join(uri.uri_decode()).simplify_path()
		if not FileAccess.file_exists(png):
			error = "No se encuentra la textura %s del modelo." % uri
			continue
		var destino := carpeta.path_join(png.get_file())
		DirAccess.copy_absolute(png, destino)
		img["uri"] = png.get_file()
	var glb := carpeta.path_join(carpeta.get_file() + ".glb")
	if ModeloGlb.escribir_json(origen_abs, glb, gltf) != OK:
		error = "No se pudo escribir %s." % glb
		return ""
	refrescar()
	return "res://" + IMPORTADOS.path_join(carpeta.get_file()).path_join(glb.get_file())


## Busca .glb bajo dir_abs. El nombre es el de la carpeta del modelo (o el del archivo si no se
## llama model.glb) y la categoría la carpeta que la contiene. `rel` es la ruta en el proyecto.
func _buscar(dir_abs: String, rel: String, de_biblioteca: bool, vistos: Dictionary, nivel: int) -> void:
	for f in DirAccess.get_files_at(dir_abs):
		if f.get_extension().to_lower() != "glb":
			continue
		var ruta := "res://" + rel.path_join(f)
		if vistos.has(ruta):
			continue
		vistos[ruta] = true
		var es_model := f == "model.glb"
		var nombre := dir_abs.get_file() if es_model else f.get_basename()
		var categoria := dir_abs.get_base_dir().get_file()
		modelos.append({"nombre": nombre, "categoria": categoria, "ruta": ruta, "abs": dir_abs.path_join(f),
			"biblioteca": de_biblioteca})
	if nivel >= 4:
		return
	for d in DirAccess.get_directories_at(dir_abs):
		if d == "texturas" or d == "textures":
			continue
		_buscar(dir_abs.path_join(d), rel.path_join(d), de_biblioteca, vistos, nivel + 1)
