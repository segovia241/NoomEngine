class_name NovaTemplateArchive
extends RefCounted
## Plantilla de proyecto de Nova: un único archivo con todos los archivos que se copian a
## cada proyecto nuevo (addons con sus .gd y .gd.uid, el Dex en .tres de texto, la escena
## de título, gráficos y audio), byte a byte, comprimido con Zstandard.
##
## Sustituye a los .zip: ZIPReader de Godot busca cada archivo recorriendo el índice del zip,
## así que extraer miles de archivos tardaba ~20 s; este formato se lee de una vez (~0,1 s) y
## la creación del proyecto queda limitada por la escritura al disco.
##
## Por qué un archivo empaquetado y no copiar res:// directamente: en Nova exportado los .gd
## van compilados, los .tres convertidos a binario y las imágenes importadas; el archivo de
## plantilla viaja dentro del ejecutable sin transformar (export_presets: include_filter).
##
## Contenido (store_var de un Dictionary):
##   {"format": 1, "godot": "4.x...", "files": {"addons/nova_battle/...": PackedByteArray, ...}}
## Las rutas son relativas a la raíz del proyecto destino y usan "/".
##
## Ver / extraer: godot --headless --path . --script res://tools/template_archive_tool.gd -- list

const FORMAT := 1
const EXTENSION := "novatpl"


## Escribe la plantilla. `files`: ruta relativa -> PackedByteArray. Se ordenan las rutas para
## que el archivo sea reproducible (mismo contenido -> mismos bytes).
static func write(path: String, files: Dictionary) -> Error:
	var sorted: Dictionary = {}
	var keys := files.keys()
	keys.sort()
	for k in keys:
		sorted[k] = files[k]
	var f := FileAccess.open_compressed(path, FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD)
	if f == null:
		return FileAccess.get_open_error()
	f.store_var({"format": FORMAT, "godot": "%d.%d" % [Engine.get_version_info().major, Engine.get_version_info().minor], "files": sorted})
	var err := f.get_error()
	f.close()
	return err


## Lee la plantilla. Devuelve {} si no existe o no es válida.
static func read(path: String) -> Dictionary:
	var f := FileAccess.open_compressed(path, FileAccess.READ, FileAccess.COMPRESSION_ZSTD)
	if f == null:
		return {}
	var data: Variant = f.get_var()
	f.close()
	if not data is Dictionary or data.get("format") != FORMAT or not data.get("files") is Dictionary:
		push_error("[NovaTemplateArchive] Formato no reconocido: %s" % path)
		return {}
	return data


## Extrae todos los archivos de la plantilla en `dest_dir` (se crean las carpetas).
static func extract(path: String, dest_dir: String) -> Error:
	var data := read(path)
	if data.is_empty():
		return ERR_FILE_UNRECOGNIZED
	var made: Dictionary = {}
	var files: Dictionary = data["files"]
	for rel in files:
		var full := dest_dir.path_join(rel)
		var parent := full.get_base_dir()
		if not made.has(parent):
			var err := DirAccess.make_dir_recursive_absolute(parent)
			if err != OK:
				return err
			made[parent] = true
		var out := FileAccess.open(full, FileAccess.WRITE)
		if out == null:
			push_error("[NovaTemplateArchive] No se pudo escribir '%s'" % full)
			return FileAccess.get_open_error()
		out.store_buffer(files[rel])
		out.close()
	return OK


## Reúne en `files` los archivos de `source_dir` (recursivo) bajo el prefijo `dest_prefix`.
## `extensions` vacío = todas. Se omiten .gdignore.
static func collect(source_dir: String, dest_prefix: String, extensions: Array, files: Dictionary) -> Error:
	var dir := DirAccess.open(source_dir)
	if dir == null:
		return DirAccess.get_open_error()
	for sub in dir.get_directories():
		var err := collect(source_dir.path_join(sub), dest_prefix.path_join(sub), extensions, files)
		if err != OK:
			return err
	for entry in dir.get_files():
		if entry == ".gdignore":
			continue
		if not extensions.is_empty() and not extensions.has(entry.get_extension().to_lower()):
			continue
		var src := source_dir.path_join(entry)
		var bytes := FileAccess.get_file_as_bytes(src)
		if bytes.is_empty() and FileAccess.get_open_error() != OK:
			return FileAccess.get_open_error()
		files[dest_prefix.path_join(entry).trim_prefix("/")] = bytes
	return OK
