extends SceneTree
## Genera la escena base del RPG y sus recursos en _templates/project_base/ (data/tilesets,
## data/characters, scenes/maps/map_test.tscn):
##   1. regenera la plantilla y crea un proyecto temporal con NovaProjectManager;
##   2. ejecuta tools/rpg/map_builder.gd dentro de ese proyecto (rutas res:// del proyecto);
##   3. copia lo generado a la plantilla (sin UIDs de importación, que cambian por proyecto)
##      y vuelve a regenerar la plantilla.
##   godot --headless --editor --path . --script res://tools/rpg/build_map_test.gd
## Requiere ../PokeDestiny y haber ejecutado antes tools/rpg/build_assets.py.

const OUTPUTS := ["data/tilesets", "data/characters", "scenes/maps"]


func _initialize() -> void:
	var base := OS.get_temp_dir().path_join("nova_rpg_build_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	_build_template()
	var manager := NovaProjectManager.new()
	if manager.create_project(base, "RpgBuild") != OK:
		push_error("No se pudo crear el proyecto temporal")
		quit(1)
		return
	var proj := manager.project_path
	DirAccess.copy_absolute(ProjectSettings.globalize_path("res://tools/rpg/map_builder.gd"), proj.path_join("_map_builder.gd"))
	var exe := OS.get_executable_path()
	var out: Array = []
	OS.execute(exe, ["--headless", "--editor", "--path", proj, "--quit"], out, true)
	OS.set_environment("POKEDESTINY_MAP", ProjectSettings.globalize_path("res://").path_join("../PokeDestiny/Pkm_Framework/mockup/map_test.tscn").simplify_path())
	OS.set_environment("BEHAVIORS_DIR", ProjectSettings.globalize_path("res://tools/rpg/data"))
	out = []
	var code := OS.execute(exe, ["--headless", "--path", proj, "--script", "res://_map_builder.gd"], out, true)
	var log_text := "".join(out)
	for line in log_text.split("\n"):
		if "ERROR" in line or "MAP_BUILDER" in line:
			print(line)
	if code != 0 or not "MAP_BUILDER OK" in log_text:
		push_error("El constructor del mapa falló (código %d)" % code)
		quit(1)
		return
	var dest := ProjectSettings.globalize_path("res://_templates/project_base")
	for rel in OUTPUTS:
		_copy_dir(proj.path_join(rel), dest.path_join(rel))
	_build_template()
	_remove_recursive(base)
	print("Escena base generada en _templates/project_base/scenes/maps/map_test.tscn")
	quit()


func _build_template() -> void:
	var builder: EditorScript = load("res://scripts/executable/prepare_template.gd").new()
	builder._run()


## Copia .tres/.tscn quitando los UID de las referencias externas (cada proyecto importa las
## imágenes con UID propios; con la ruta basta). Las .tscn que ya existan en el destino no se
## copian (decisión 6 del editor de mapas: las escenas existentes se editan a mano en Nova).
static func _copy_dir(src: String, dst: String) -> void:
	DirAccess.make_dir_recursive_absolute(dst)
	var re := RegEx.create_from_string('(\\[ext_resource[^\\]]*?) uid="uid://[a-z0-9]+"')
	for f in DirAccess.get_files_at(src):
		if not (f.ends_with(".tres") or f.ends_with(".tscn")):
			continue
		if not EscenasProtegidas.puede_escribir(dst.path_join(f)):
			print("%s ya existe, no se reescribe" % dst.path_join(f))
			continue
		var text := FileAccess.get_file_as_string(src.path_join(f))
		text = re.sub(text, "$1", true)
		var out := FileAccess.open(dst.path_join(f), FileAccess.WRITE)
		out.store_string(text)
		out.close()


func _remove_recursive(path: String) -> void:
	for d in DirAccess.get_directories_at(path):
		_remove_recursive(path.path_join(d))
	for f in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(f))
	DirAccess.remove_absolute(path)
