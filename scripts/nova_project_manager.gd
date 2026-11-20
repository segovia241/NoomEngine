class_name NovaProjectManager
extends RefCounted

## Addons, Dex, escena principal, gráficos y audio base (ver NovaTemplateArchive); se
## extrae en la raíz del proyecto. Se genera con scripts/executable/prepare_template.gd.
const TEMPLATE_PATH := "res://_templates/nova_template." + NovaTemplateArchive.EXTENSION
const MAIN_SCENE_PATH := "res://scenes/system/title_screen.tscn"

## Resolución interna de los proyectos (pixel art, 16:9).
const GAME_WIDTH := 640
const GAME_HEIGHT := 360
## Tamaño inicial de la ventana (escala x2).
const WINDOW_SCALE := 2
## Autoloads de los addons (nombre -> script), si el addon está en el proyecto.
## NovaEmbed: «Jugar en Nova» (docs/JUGAR_EN_NOVA.md); sin --nova-embed no hace nada.
const ADDON_AUTOLOADS: Dictionary = {
	"NovaEmbed": "res://addons/nova_embed/nova_embed.gd",
}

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

	error = _install_template(new_project_path)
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
	var autoload_section := build_autoload_section(path)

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
%s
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

[nova_battle]

sprites/animated_frame_size=160

camera/enabled=true

[internationalization]

locale/fallback="es"
locale/test=""

[nova_rpg]

battle/exp_gain=true
battle/exp_share=true
battle/evolution_in_battle=false
evolution/can_cancel=true
overworld/followers=1
overworld/camera_b2w2=true
language="es"
shaders/overworld=true
shaders/overworld_strength=100

[physics]

common/physics_ticks_per_second=60
common/max_physics_steps_per_frame=8

%s
[rendering]

textures/canvas_textures/default_texture_filter=0
2d/snap/snap_2d_transforms_to_pixel=true
2d/snap/snap_2d_vertices_to_pixel=true
renderer/rendering_method="gl_compatibility"
renderer/rendering_method.mobile="gl_compatibility"
""" % [
		name, main_scene_line, version_string, autoload_section,
		GAME_WIDTH, GAME_HEIGHT, GAME_WIDTH * WINDOW_SCALE, GAME_HEIGHT * WINDOW_SCALE,
		plugins_section, _build_input_section(),
	]

	file.store_string(content)
	file.close()
	return OK


## Sección [autoload] con los autoloads de los addons que tiene el proyecto ("" si ninguno).
static func build_autoload_section(target_project_path: String) -> String:
	var lines: Array[String] = []
	for autoload_name in ADDON_AUTOLOADS:
		var script: String = ADDON_AUTOLOADS[autoload_name]
		if FileAccess.file_exists(target_project_path.path_join(script.trim_prefix("res://"))):
			lines.append('%s="*%s"' % [autoload_name, script])
	if lines.is_empty():
		return ""
	return "\n[autoload]\n\n%s\n" % "\n".join(lines)


## Controles del RPG base (RpgInput): las acciones nova_* con teclado y mando.
func _build_input_section() -> String:
	var out := "[input]\n\n"
	for action in RpgInput.DEFAULT_KEYS:
		var events: Array[String] = []
		for key in RpgInput.DEFAULT_KEYS[action]:
			events.append('Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":0,"physical_keycode":%d,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null)' % key)
		for b in RpgInput.DEFAULT_JOY_BUTTONS[action]:
			events.append('Object(InputEventJoypadButton,"resource_local_to_scene":false,"resource_name":"","device":-1,"button_index":%d,"pressure":0.0,"pressed":false,"script":null)' % b)
		out += '%s={\n"deadzone": 0.2,\n"events": [%s]\n}\n' % [action, ", ".join(events)]
	return out + "\n"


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
# Instalación de la plantilla (addons, Dex y archivos base)
# ---------------------------------------------------------------------------

## Copia la plantilla (addons, Dex, escena de título, gráficos, audio) a la raíz del
## proyecto, byte a byte: los .gd y .gd.uid son idénticos a los de Nova.
func _install_template(target_project_path: String) -> Error:
	if not FileAccess.file_exists(TEMPLATE_PATH):
		# No hay plantilla, no es error: simplemente no se instala nada
		print("[NovaProjectManager] No hay plantilla en %s, se omite." % TEMPLATE_PATH)
		return OK
	var err := NovaTemplateArchive.extract(TEMPLATE_PATH, target_project_path)
	if err != OK:
		push_error("[NovaProjectManager] Error instalando la plantilla: %s" % error_string(err))
	return err
