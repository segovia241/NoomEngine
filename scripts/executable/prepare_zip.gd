@tool
extends EditorScript

## Addons que se instalan en cada proyecto nuevo (cada uno queda como
## addons/<nombre>/ dentro del proyecto destino).
const SOURCE_ADDON_DIRS: Array[String] = [
	"res://addons/NovaTest",
	"res://addons/nova_battle",
]
const OUTPUT_ZIP := "res://_templates/nova_core.zip"

## Archivos base del proyecto (escena principal, gráficos, audio...). Se
## descomprimen en la raíz de cada proyecto nuevo. La carpeta lleva .gdignore
## para que Nova no importe esos recursos; se copian tal cual (todas las
## extensiones).
const PROJECT_BASE_DIR := "res://_templates/project_base"
const PROJECT_BASE_ZIP := "res://_templates/nova_project_base.zip"

## Extensiones de los addons. Los .gd.uid viajan con sus scripts para que los UIDs
## sean idénticos en Nova y en cada proyecto (los .tres del Dex los referencian).
const INCLUDED_EXTENSIONS: Array[String] = [
	"gd",
	"uid",
	"json",
]

## Carpetas de Nova que se copian tal cual a la misma ruta en cada proyecto nuevo
## (dentro de nova_project_base.zip): origen -> [ruta en el proyecto, extensiones].
## El Dex (res://data/dex) está en la misma ruta en Nova y en los proyectos, así las
## referencias entre .tres funcionan en ambos.
const PROJECT_SHARED_DIRS: Dictionary = {
	"res://data/dex": ["data/dex", ["tres"]],
}

var _quiet: bool = false


func _run() -> void:
	print("")
	print("========================================")
	print(" Nova Core - Build Template ZIP")
	print("========================================")

	for source_dir in SOURCE_ADDON_DIRS:
		if not DirAccess.dir_exists_absolute(source_dir):
			push_error("No existe la carpeta fuente: %s" % source_dir)
			return

	var output_dir := OUTPUT_ZIP.get_base_dir()

	var err := DirAccess.make_dir_recursive_absolute(output_dir)
	if err != OK:
		push_error(
			"No se pudo crear la carpeta de salida '%s'. Error: %d"
			% [output_dir, err]
		)
		return

	# Borrar el ZIP anterior para evitar confusiones.
	if FileAccess.file_exists(OUTPUT_ZIP):
		err = DirAccess.remove_absolute(OUTPUT_ZIP)

		if err != OK:
			push_error(
				"No se pudo eliminar el ZIP anterior '%s'. Error: %d"
				% [OUTPUT_ZIP, err]
			)
			return

	var packer := ZIPPacker.new()

	err = packer.open(OUTPUT_ZIP)
	if err != OK:
		push_error(
			"No se pudo crear el ZIP '%s'. Error: %d"
			% [OUTPUT_ZIP, err]
		)
		return

	for source_dir in SOURCE_ADDON_DIRS:
		var root_folder_name := source_dir.trim_suffix("/").get_file()

		err = _add_directory_recursive(packer, source_dir, root_folder_name)

		if err != OK:
			packer.close()
			push_error("Error empaquetando '%s'. Error: %d" % [source_dir, err])
			return

	err = packer.close()
	if err != OK:
		push_error(
			"Error cerrando el ZIP '%s'. Error: %d"
			% [OUTPUT_ZIP, err]
		)
		return

	print("")
	print("ZIP creado correctamente:")
	print("  %s" % OUTPUT_ZIP)
	print("")
	print("Extensiones incluidas:")
	print("  %s" % ", ".join(INCLUDED_EXTENSIONS))
	print("")
	print("Contenido raíz:")
	for source_dir in SOURCE_ADDON_DIRS:
		print("  %s/" % source_dir.trim_suffix("/").get_file())
	print("")
	if not _build_project_base_zip():
		return
	print("")
	print("Listo para usar desde NovaProjectManager.")
	print("========================================")


func _add_directory_recursive(
	packer: ZIPPacker,
	source_dir: String,
	zip_dir: String,
	extensions: Array = INCLUDED_EXTENSIONS
) -> Error:
	var dir := DirAccess.open(source_dir)

	if dir == null:
		var err := DirAccess.get_open_error()

		push_error(
			"No se pudo abrir la carpeta '%s'. Error: %d"
			% [source_dir, err]
		)

		return err

	dir.list_dir_begin()

	var entry := dir.get_next()

	while entry != "":
		if entry == "." or entry == "..":
			entry = dir.get_next()
			continue

		var source_path := source_dir.path_join(entry)
		var zip_path := zip_dir.path_join(entry)

		if dir.current_is_dir():
			zip_path = zip_path.replace("\\", "/")

			var err := _add_directory_recursive(
				packer,
				source_path,
				zip_path,
				extensions
			)

			if err != OK:
				dir.list_dir_end()
				return err

		else:
			var skip := entry == ".gdignore"
			if not extensions.is_empty() and not _is_extension_included(source_path, extensions):
				skip = true
			if skip:
				if not _quiet:
					print(" - Omitido: %s" % zip_path)
				entry = dir.get_next()
				continue

			var err := _add_file(
				packer,
				source_path,
				zip_path
			)

			if err != OK:
				dir.list_dir_end()
				return err

		entry = dir.get_next()

	dir.list_dir_end()

	return OK


func _is_extension_included(file_path: String, extensions: Array = INCLUDED_EXTENSIONS) -> bool:
	var extension := file_path.get_extension().to_lower()

	for included_extension in extensions:
		if extension == included_extension.to_lower().trim_prefix("."):
			return true

	return false


func _add_file(
	packer: ZIPPacker,
	source_path: String,
	zip_path: String
) -> Error:
	zip_path = zip_path.replace("\\", "/")

	var file := FileAccess.open(source_path, FileAccess.READ)

	if file == null:
		var err_a := FileAccess.get_open_error()

		push_error(
			"No se pudo leer '%s'. Error: %d"
			% [source_path, err_a]
		)

		return err_a

	var data := file.get_buffer(file.get_length())
	file.close()

	var err := packer.start_file(zip_path)

	if err != OK:
		push_error(
			"No se pudo agregar '%s' al ZIP. Error: %d"
			% [zip_path, err]
		)

		return err

	err = packer.write_file(data)

	if err != OK:
		push_error(
			"No se pudo escribir '%s' dentro del ZIP. Error: %d"
			% [zip_path, err]
		)

		return err

	err = packer.close_file()

	if err != OK:
		push_error(
			"No se pudo cerrar '%s' dentro del ZIP. Error: %d"
			% [zip_path, err]
		)

		return err

	if not _quiet:
		print(" + %s" % zip_path)

	return OK


func _build_project_base_zip() -> bool:
	if not DirAccess.dir_exists_absolute(PROJECT_BASE_DIR):
		push_error("No existe la carpeta fuente: %s" % PROJECT_BASE_DIR)
		return false
	if FileAccess.file_exists(PROJECT_BASE_ZIP):
		DirAccess.remove_absolute(PROJECT_BASE_ZIP)

	var packer := ZIPPacker.new()
	var err := packer.open(PROJECT_BASE_ZIP)
	if err != OK:
		push_error("No se pudo crear el ZIP '%s'. Error: %d" % [PROJECT_BASE_ZIP, err])
		return false

	# zip_dir vacío: el contenido queda en la raíz del zip.
	err = _add_directory_recursive(packer, PROJECT_BASE_DIR, "", [])
	_quiet = true
	for src in PROJECT_SHARED_DIRS:
		if err != OK:
			break
		if not DirAccess.dir_exists_absolute(src):
			push_error("No existe %s (genera el Dex con tools/battle/build_dex.gd)" % src)
			err = ERR_FILE_NOT_FOUND
			break
		err = _add_directory_recursive(packer, src, PROJECT_SHARED_DIRS[src][0], PROJECT_SHARED_DIRS[src][1])
	_quiet = false
	packer.close()
	if err != OK:
		push_error("Error empaquetando '%s'. Error: %d" % [PROJECT_BASE_DIR, err])
		return false

	print("ZIP base de proyecto creado: %s" % PROJECT_BASE_ZIP)
	return true
