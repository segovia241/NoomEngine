class_name NovaProjectManager
extends RefCounted

const TEMPLATE_ADDONS_ZIP := "res://_templates/nova_core.zip"
## Escena principal, gráficos y audio base; se descomprime en la raíz del proyecto.
const TEMPLATE_PROJECT_BASE_ZIP := "res://_templates/nova_project_base.zip"
const MAIN_SCENE_PATH := "res://scenes/system/title_screen.tscn"

## Resolución interna de los proyectos (pixel art, 16:9).
const GAME_WIDTH := 640
const GAME_HEIGHT := 360
## Tamaño inicial de la ventana (escala x2).
const WINDOW_SCALE := 2

var project_path: String = ""
var project_name: String = ""


func create_project(parent_path: String, name: String) -> Error:
	var folder_name := _sanitize_folder_name(name)
	if folder_name.is_empty():
		return ERR_INVALID_PARAMETER

	var new_project_path := parent_path.path_join(folder_name)
	if DirAccess.dir_exists_absolute(new_project_path):
		return ERR_ALREADY_EXISTS

	var error := DirAccess.make_dir_recursive_absolute(new_project_path)
	if error != OK:
		return error

	error = _create_project_structure(new_project_path)
	if error != OK:
		return error

	error = _install_template_addons(new_project_path)
	if error != OK:
		return error

	error = _install_project_base(new_project_path)
	if error != OK:
		return error

	error = _create_godot_project(new_project_path, name)
	if error != OK:
		return error

	error = NovaProjectManifest.create(new_project_path, name)
	if error != OK:
		return error

	project_path = new_project_path
	project_name = name
	return OK


func open_project(path: String) -> Error:
	if not NovaProjectManifest.is_valid_project(path):
		return ERR_INVALID_DATA

	var data := NovaProjectManifest.read(path)
	project_path = path
	project_name = data.get("project_name", path.get_file())
	return OK


func _create_project_structure(path: String) -> Error:
	var folders: Array[String] = [
		"addons",
		"data",
		"data/scenes",
		"data/scenes/layouts",
		"data/regions",
		"data/maps",
		"data/layouts",
		"data/locations",
		"data/tilesets",
		"data/groups",
		"data/pokemon",
		"data/items",
		"data/trainers",
		"graphics",
		"graphics/tilesets",
		"graphics/characters",
		"graphics/pokemon",
		"graphics/ui",
		"audio",
		"audio/bgm",
		"audio/sfx",
		"scenes",
		"scenes/maps",
		"scenes/ui",
		"scenes/system",
		"scripts"
	]
	for folder in folders:
		var folder_path := path.path_join(folder)
		var error := DirAccess.make_dir_recursive_absolute(folder_path)
		if error != OK:
			return error
	return OK


func _create_godot_project(path: String, name: String) -> Error:
	var file_path := path.path_join("project.godot")
	var file := FileAccess.open(file_path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()

	var engine_version := Engine.get_version_info()
	var version_string := "%d.%d" % [engine_version.major, engine_version.minor]

	var plugins_section := _build_enabled_plugins_section(path)

	var main_scene_line := ""
	var main_scene_file := path.path_join(MAIN_SCENE_PATH.trim_prefix("res://"))
	if FileAccess.file_exists(main_scene_file):
		main_scene_line = "run/main_scene=\"%s\"\n" % MAIN_SCENE_PATH

	# Configuración pensada para pixel art: resolución interna 640x360,
	# escalado por enteros del viewport y filtro de texturas Nearest.
	var content := """; Engine configuration file.

config_version=5

[application]

config/name="%s"
%sconfig/features=PackedStringArray("%s", "GL Compatibility")

[display]

window/size/viewport_width=%d
window/size/viewport_height=%d
window/size/window_width_override=%d
window/size/window_height_override=%d
window/stretch/mode="viewport"
window/stretch/aspect="keep"
window/stretch/scale_mode="integer"
%s
[importer_defaults]

texture={
"compress/mode": 0,
"detect_3d/compress_to": 0,
"mipmaps/generate": false
}

[rendering]

textures/canvas_textures/default_texture_filter=0
2d/snap/snap_2d_transforms_to_pixel=true
2d/snap/snap_2d_vertices_to_pixel=true
renderer/rendering_method="gl_compatibility"
renderer/rendering_method.mobile="gl_compatibility"
""" % [
		name, main_scene_line, version_string,
		GAME_WIDTH, GAME_HEIGHT, GAME_WIDTH * WINDOW_SCALE, GAME_HEIGHT * WINDOW_SCALE,
		plugins_section,
	]

	file.store_string(content)
	file.close()
	return OK


func _build_enabled_plugins_section(target_project_path: String) -> String:
	var plugins := _scan_addons_for_plugins(target_project_path)
	if plugins.is_empty():
		return ""

	var quoted: Array[String] = []
	for p in plugins:
		quoted.append("\"%s\"" % p)

	return "\n[editor_plugins]\n\nenabled=PackedStringArray(%s)\n" % ", ".join(quoted)


func _scan_addons_for_plugins(target_project_path: String) -> Array[String]:
	var result: Array[String] = []
	var target_addons_dir := target_project_path.path_join("addons")

	if not DirAccess.dir_exists_absolute(target_addons_dir):
		return result

	var dir := DirAccess.open(target_addons_dir)
	if dir == null:
		return result

	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		if dir.current_is_dir() and not entry.begins_with("."):
			var cfg_path := target_addons_dir.path_join(entry).path_join("plugin.cfg")
			var plugin_name := _read_plugin_name(cfg_path)
			if not plugin_name.is_empty():
				result.append(plugin_name)
		entry = dir.get_next()
	dir.list_dir_end()

	return result


func _read_plugin_name(plugin_cfg_path: String) -> String:
	if not FileAccess.file_exists(plugin_cfg_path):
		return ""

	var file := FileAccess.open(plugin_cfg_path, FileAccess.READ)
	if file == null:
		return ""

	var text := file.get_as_text()
	file.close()

	for line in text.split("\n"):
		var l := line.strip_edges()
		if l.begins_with("name="):
			return l.substr(5).strip_edges().trim_prefix("\"").trim_suffix("\"")

	return ""


func _sanitize_folder_name(value: String) -> String:
	var result := value.strip_edges()
	result = result.replace(" ", "_")
	return result


# ---------------------------------------------------------------------------
# Instalación de la plantilla de addons desde zip
# ---------------------------------------------------------------------------

func _install_template_addons(target_project_path: String) -> Error:
	if not FileAccess.file_exists(TEMPLATE_ADDONS_ZIP):
		# No hay plantilla, no es error: simplemente no se instala nada
		print("[NovaProjectManager] No hay plantilla en %s, se omite." % TEMPLATE_ADDONS_ZIP)
		return OK

	var dest_root := target_project_path.path_join("addons")
	var err := DirAccess.make_dir_recursive_absolute(dest_root)
	if err != OK:
		return err

	err = _unzip_to(TEMPLATE_ADDONS_ZIP, dest_root)
	if err != OK:
		push_error("[NovaProjectManager] Error descomprimiendo plantilla: %d" % err)
		return err

	return OK

func _install_project_base(target_project_path: String) -> Error:
	if not FileAccess.file_exists(TEMPLATE_PROJECT_BASE_ZIP):
		print("[NovaProjectManager] No hay plantilla en %s, se omite." % TEMPLATE_PROJECT_BASE_ZIP)
		return OK

	var err := _unzip_to(TEMPLATE_PROJECT_BASE_ZIP, target_project_path)
	if err != OK:
		push_error("[NovaProjectManager] Error descomprimiendo base del proyecto: %d" % err)
	return err


func _unzip_to(zip_path: String, dest_dir: String) -> Error:
	var reader := ZIPReader.new()
	var err := reader.open(zip_path)
	if err != OK:
		push_error("[NovaProjectManager] No se pudo abrir el zip: %s (%d)" % [zip_path, err])
		return err

	var files := reader.get_files()
	for file_path in files:
		# file_path es relativo dentro del zip, ej. "nova_core/plugin.cfg"
		var full_path := dest_dir.path_join(file_path)

		# Entrada de carpeta (termina en "/")
		if file_path.ends_with("/"):
			DirAccess.make_dir_recursive_absolute(full_path)
			continue

		# Asegurar que existe la carpeta padre
		var parent := full_path.get_base_dir()
		DirAccess.make_dir_recursive_absolute(parent)

		# Leer bytes y escribir
		var bytes: PackedByteArray = reader.read_file(file_path)

		var out := FileAccess.open(full_path, FileAccess.WRITE)
		if out == null:
			var open_err := FileAccess.get_open_error()
			reader.close()
			push_error("[NovaProjectManager] No se pudo escribir '%s': %d" % [full_path, open_err])
			return open_err

		out.store_buffer(bytes)
		out.close()

	reader.close()
	return OK
