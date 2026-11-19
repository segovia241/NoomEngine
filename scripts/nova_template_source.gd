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
	"res://addons/nova_rpg",
	"res://addons/nova_script",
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
