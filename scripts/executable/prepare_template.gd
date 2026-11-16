@tool
extends EditorScript
## Genera la plantilla de proyecto de Nova (_templates/nova_template.novatpl), con todo lo
## que se copia a cada proyecto nuevo. Ejecutar desde el editor (File > Run) o sin abrirlo:
##   godot --headless --editor --path . --script res://tools/battle/build_template.gd
## Formato y motivo: scripts/nova_template_archive.gd.

## Addons que se instalan en cada proyecto nuevo (cada uno queda como addons/<nombre>/).
## Los .gd.uid viajan con sus scripts para que los UIDs sean idénticos en Nova y en cada
## proyecto (los .tres del Dex los referencian): así las clases son las mismas y el
## proyecto se puede seguir editando con Nova.
const SOURCE_ADDON_DIRS: Array[String] = [
	"res://addons/NovaTest",
	"res://addons/nova_battle",
	"res://addons/nova_rpg",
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

const OUTPUT := "res://_templates/nova_template." + NovaTemplateArchive.EXTENSION


func _run() -> void:
	print("== Nova: plantilla de proyecto")
	var files: Dictionary = {}
	for source_dir in SOURCE_ADDON_DIRS:
		if _collect(source_dir, "addons/" + source_dir.get_file(), ADDON_EXTENSIONS, files) != OK:
			return
	if _collect(PROJECT_BASE_DIR, "", [], files) != OK:
		return
	for src in PROJECT_SHARED_DIRS:
		if _collect(src, PROJECT_SHARED_DIRS[src][0], PROJECT_SHARED_DIRS[src][1], files) != OK:
			return

	DirAccess.make_dir_recursive_absolute(OUTPUT.get_base_dir())
	var err := NovaTemplateArchive.write(OUTPUT, files)
	if err != OK:
		push_error("No se pudo escribir %s (%d)" % [OUTPUT, err])
		return
	var size := FileAccess.open(OUTPUT, FileAccess.READ).get_length()
	print("Plantilla creada: %s (%d archivos, %.1f MB)" % [OUTPUT, files.size(), size / 1048576.0])


func _collect(src: String, prefix: String, extensions: Array, files: Dictionary) -> Error:
	if not DirAccess.dir_exists_absolute(src):
		push_error("No existe la carpeta fuente: %s" % src)
		return ERR_FILE_NOT_FOUND
	var err := NovaTemplateArchive.collect(src, prefix, extensions, files)
	if err != OK:
		push_error("Error leyendo %s (%d)" % [src, err])
	return err
