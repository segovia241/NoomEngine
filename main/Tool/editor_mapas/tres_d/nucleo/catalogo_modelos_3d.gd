class_name CatalogoModelos3D
extends RefCounted
## Los modelos 3D (.glb) que se pueden colocar en un mapa 3D, por categorías:
##   - los props de B2W2 de la plantilla (graphics/bw2_campo/props/exterior/models/<lote>/<prop>/), un
##     grupo por lote (aspertia_city…);
##   - la vegetación de B2W2 (graphics/bw2_campo/props/naturaleza/<nombre>/model.glb), en «Naturaleza»;
##   - los importados por el usuario (graphics/modelos3d/<nombre>/<nombre>.glb), en «Importados».
## Añadir uno es copiar su .glb (y sus texturas) a graphics/modelos3d/: `importar` lo hace desde
## cualquier carpeta. Para que salgan más carpetas, se añaden a CARPETAS.

const IMPORTADOS := "graphics/modelos3d"
## [carpeta del proyecto, categoría] ("" = la carpeta del modelo dentro de la carpeta).
const CARPETAS := [
	["graphics/bw2_campo/props/exterior/models", ""],
	# Árboles, hierba alta, flores y jardineras sacados de los trozos (tools/rpg/build_bw2_naturaleza.py).
	["graphics/bw2_campo/props/naturaleza", "Naturaleza"],
	[IMPORTADOS, "Importados"],
]

var raiz_abs: String = ""
## [{nombre, categoria, ruta (res://), abs}] ordenados por categoría y nombre.
var modelos: Array[Dictionary] = []
var error: String = ""


static func de(raiz: String) -> CatalogoModelos3D:
	var c := CatalogoModelos3D.new()
	c.raiz_abs = raiz
	c.refrescar()
	return c


func refrescar() -> void:
	modelos.clear()
	for par: Array in CARPETAS:
		var base := raiz_abs.path_join(par[0])
		if not DirAccess.dir_exists_absolute(base):
			continue
		_buscar(base, par[0], par[1], 0)
	modelos.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return [a["categoria"], a["nombre"]] < [b["categoria"], b["nombre"]])


func categorias() -> PackedStringArray:
	var out := PackedStringArray()
	for m in modelos:
		if not out.has(m["categoria"]):
			out.append(m["categoria"])
	return out


func filtrar(categoria: String, texto: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var t := texto.strip_edges().to_lower()
	for m in modelos:
		if not categoria.is_empty() and m["categoria"] != categoria:
			continue
		if not t.is_empty() and not (t in String(m["nombre"]).to_lower()):
			continue
		out.append(m)
	return out


func por_ruta(ruta_res: String) -> Dictionary:
	for m in modelos:
		if m["ruta"] == ruta_res:
			return m
	return {}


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


func _buscar(dir_abs: String, rel: String, categoria: String, nivel: int) -> void:
	for f in DirAccess.get_files_at(dir_abs):
		if f.get_extension().to_lower() != "glb":
			continue
		var carpeta := dir_abs.get_file()
		var cat := categoria
		if cat.is_empty():
			# props de B2W2: <lote>/<prop>/model.glb -> categoría el lote, nombre el prop.
			cat = dir_abs.get_base_dir().get_file()
		var nombre := carpeta if f == "model.glb" else f.get_basename()
		modelos.append({"nombre": nombre, "categoria": cat, "ruta": "res://" + rel.path_join(f), "abs": dir_abs.path_join(f)})
	if nivel >= 3:
		return
	for d in DirAccess.get_directories_at(dir_abs):
		_buscar(dir_abs.path_join(d), rel.path_join(d), categoria, nivel + 1)
