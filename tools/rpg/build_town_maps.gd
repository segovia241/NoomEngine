extends SceneTree
## Genera los mapas del pueblo, la Ruta 1 y el Centro Pokémon en _templates/project_base/
## (data/tilesets/unova_*.tres, scenes/maps/pokecenter.tscn, route_1.tscn y map_test.tscn retocado):
##   1. regenera la plantilla y crea un proyecto temporal con NovaProjectManager;
##   2. ejecuta tools/rpg/town_builder.gd dentro de ese proyecto (rutas res:// del proyecto);
##   3. copia lo generado a la plantilla (sin UIDs de importación, que cambian por proyecto)
##      y vuelve a regenerar la plantilla.
##   godot --headless --editor --path . --script res://tools/rpg/build_town_maps.gd
## Antes: python3 tools/rpg/build_town_assets.py (tilesets, cartel, música y sonidos).
## Retoca el map_test.tscn que haya (se puede relanzar: quita lo que añadió antes); después de
## build_map_test.gd hay que volver a lanzarlo.

const OUTPUTS := {"data/tilesets": ["unova_outside.tres", "unova_pokecenter.tres", "emerald.tres"],
	"scenes/maps": ["map_test.tscn", "pokecenter.tscn", "route_1.tscn"]}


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
	DirAccess.copy_absolute(ProjectSettings.globalize_path("res://tools/rpg/town_builder.gd"), proj.path_join("_town_builder.gd"))
	var exe := OS.get_executable_path()
	var out: Array = []
	OS.execute(exe, ["--headless", "--editor", "--path", proj, "--quit"], out, true)
	out = []
	var code := OS.execute(exe, ["--headless", "--path", proj, "--script", "res://_town_builder.gd"], out, true)
	var log_text := "".join(out)
	for line in log_text.split("\n"):
		if "ERROR" in line or "TOWN_BUILDER" in line:
			print(line)
	if code != 0 or not "TOWN_BUILDER OK" in log_text:
		push_error("El constructor de los mapas falló (código %d)" % code)
		quit(1)
		return
	var dest := ProjectSettings.globalize_path("res://_templates/project_base")
	for rel in OUTPUTS:
		_copy_files(proj.path_join(rel), dest.path_join(rel), OUTPUTS[rel])
	_build_template()
	_remove_recursive(base)
	print("Mapas generados en _templates/project_base/scenes/maps/ (map_test, pokecenter, route_1)")
	quit()


func _build_template() -> void:
	var builder: EditorScript = load("res://scripts/executable/prepare_template.gd").new()
	builder._run()


## Copia .tres/.tscn quitando los UID de las referencias externas (cada proyecto importa las
## imágenes con UID propios; con la ruta basta). Las .tscn que ya existan en el destino no se
## copian (decisión 6 del editor de mapas: las escenas existentes se editan a mano en Nova).
static func _copy_files(src: String, dst: String, files: Array) -> void:
	DirAccess.make_dir_recursive_absolute(dst)
	var re := RegEx.create_from_string('(\\[ext_resource[^\\]]*?) uid="uid://[a-z0-9]+"')
	for f in files:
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
