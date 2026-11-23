class_name NovaTemplateSource
extends RefCounted
## Qué lleva cada proyecto nuevo de Nova: los addons, la base del proyecto y el Dex. Lo usan la
## plantilla (scripts/executable/prepare_template.gd, que lo empaqueta en el .novatpl) y el sandbox
## (NovaSandbox, que lo copia directamente a un proyecto de pruebas).

## Addons que se instalan en cada proyecto nuevo (cada uno queda como addons/<nombre>/).
## Los .gd.uid viajan con sus scripts para que los UIDs sean idénticos en Nova y en cada
## proyecto (los .tres del Dex los referencian): así las clases son las mismas y el
## proyecto se puede seguir editando con Nova.
const SOURCE_ADDON_DIRS: Array[String] = [
	"res://addons/NovaTest",
	"res://addons/nova_battle",
	"res://addons/nova_embed",
	"res://addons/nova_rpg",
	"res://addons/nova_script",
	"res://addons/nova_tiles3d",
]
const ADDON_EXTENSIONS: Array = ["gd", "uid", "json", "gdshader"]

## Archivos base del proyecto (escena principal, gráficos, audio...), a la raíz de cada
## proyecto nuevo. La carpeta lleva .gdignore para que Nova no importe esos recursos; se
## copian tal cual (todas las extensiones).
const PROJECT_BASE_DIR := "res://_templates/project_base"

## Carpetas de Nova que se copian a la misma ruta en cada proyecto: origen -> [ruta, extensiones].
## El Dex (res://data/dex) está en la misma ruta en Nova y en los proyectos, así las
## referencias entre .tres funcionan en ambos.
const PROJECT_SHARED_DIRS: Dictionary = {
	"res://data/dex": ["data/dex", ["tres", "res"]],
}


## Todos los archivos de la plantilla: ruta en el proyecto -> bytes.
static func collect_all(files: Dictionary) -> Error:
	for source_dir in SOURCE_ADDON_DIRS:
		var err := _collect(source_dir, "addons/" + source_dir.get_file(), ADDON_EXTENSIONS, files)
		if err != OK:
			return err
	var err2 := _collect(PROJECT_BASE_DIR, "", [], files)
	if err2 != OK:
		return err2
	for src in PROJECT_SHARED_DIRS:
		var err3 := _collect(src, PROJECT_SHARED_DIRS[src][0], PROJECT_SHARED_DIRS[src][1], files)
		if err3 != OK:
			return err3
	return OK


static func _collect(src: String, prefix: String, extensions: Array, files: Dictionary) -> Error:
	if not DirAccess.dir_exists_absolute(src):
		push_error("No existe la carpeta fuente: %s" % src)
		return ERR_FILE_NOT_FOUND
	var err := NovaTemplateArchive.collect(src, prefix, extensions, files)
	if err != OK:
		push_error("Error leyendo %s (%d)" % [src, err])
	return err


## Archivos nuevos que se pueden traer de un proyecto a la plantilla si se crean allí: escenas,
## recursos, scripts, shaders y scripts .pks bajo estas carpetas (los gráficos y sonidos nuevos
## entran por las herramientas de tools/). Los que ya venían de la plantilla vuelven siempre al
## editarlos, sean del tipo que sean.
const PULLABLE_EXTENSIONS: Array = ["tscn", "tres", "gd", "gdshader", "pks"]
const PULLABLE_DIRS: Array = ["scenes/", "scripts/", "data/"]


## Ruta en Nova (res://) de la que sale el archivo `rel` de un proyecto, o "" si no es de la plantilla.
##   addons/nova_rpg/x.gd      -> res://addons/nova_rpg/x.gd
##   data/dex/...              -> ""   (el Dex lo generan las herramientas: no se trae)
##   scenes/ui/bag.tscn        -> res://_templates/project_base/scenes/ui/bag.tscn
static func source_path(rel: String) -> String:
	for dir in SOURCE_ADDON_DIRS:
		var prefix := "addons/" + dir.get_file() + "/"
		if rel.begins_with(prefix):
			return dir.path_join(rel.trim_prefix(prefix))
	for src in PROJECT_SHARED_DIRS:
		if rel.begins_with(String(PROJECT_SHARED_DIRS[src][0]) + "/"):
			return ""
	return PROJECT_BASE_DIR.path_join(rel)


## ¿Un archivo nuevo de un proyecto (que no venía de la plantilla) se trae a la plantilla?
##   - addons de Nova: sus scripts, .uid, json y shaders (ADDON_EXTENSIONS);
##   - el resto: PULLABLE_EXTENSIONS bajo PULLABLE_DIRS (sin los .uid de los scripts: la plantilla
##     no los lleva, se crean en cada proyecto);
##   - nunca lo que genera Godot o Nova, el Dex, ni archivos ocultos o que empiezan por «_».
static func is_pullable_new_file(rel: String) -> bool:
	var ext := rel.get_extension().to_lower()
	for part in rel.split("/"):
		if part.begins_with(".") or part.begins_with("_"):
			return false
	if rel.begins_with("addons/"):
		var addon := rel.get_slice("/", 1)
		var known := false
		for dir in SOURCE_ADDON_DIRS:
			known = known or dir.get_file() == addon
		return known and ADDON_EXTENSIONS.has(ext)
	if not PULLABLE_EXTENSIONS.has(ext) or source_path(rel).is_empty():
		return false
	for d in PULLABLE_DIRS:
		if rel.begins_with(d):
			return true
	return false
