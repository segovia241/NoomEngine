extends Node
## Modo colisión del editor de layouts de Nova: en un proyecto nuevo crea un layout (raíz
## RpgMap), pinta un tile, activa el modo colisión, pinta permisos (bloqueado y agua a
## elevación 1), guarda, y comprueba dentro del proyecto que RpgMap lee esas colisiones.
##   godot --headless --path . res://tests/test_layout_collision.tscn

var failures := 0

const PROBE := """extends Node
func _ready() -> void:
	var map: RpgMap = load("%s").instantiate()
	map.auto_step = false
	add_child(map)
	var ok := map.get_collision_at(2, 2) == 1 and map.get_elevation_at(2, 2) == 3
	ok = ok and map.get_collision_at(3, 3) == 0 and map.get_elevation_at(3, 3) == 1
	ok = ok and map.get_collision_at(0, 0) == 0 and map.get_collision_at(-1, 0) == 1
	ok = ok and not map.permissions.visible
	print("PROBE ", "OK" if ok else "FAIL", " ", map.get_collision_at(2, 2), map.get_elevation_at(2, 2), " ", map.get_elevation_at(3, 3))
	get_tree().quit(0 if ok else 1)
"""


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	var base := OS.get_temp_dir().path_join("nova_layout_collision_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	check(manager.create_project(base, "Colisiones") == OK, "proyecto creado")
	var proj := manager.project_path
	NovaProject.path_project = proj

	var creator: Button = load("res://main/Tool/layout/btn_create_layout.gd").new()
	var scene_abs: String = creator.create_layout_scene("Prueba")
	creator.free()
	check(not scene_abs.is_empty(), "escena del layout creada")
	check(FileAccess.get_file_as_string(scene_abs).contains("res://addons/nova_rpg/rpg_map.gd"), "la raíz del layout es un RpgMap")
	var entity := layout_entity.new()
	entity.set_layout_name("Prueba")
	entity.set_size_map(Vector2i(10, 10))
	entity.set_scene_path(NovaProject.to_resource_path(scene_abs))

	var board: layout_board_control = load("res://main/Tool/layout/layout_board.tscn").instantiate()
	add_child(board)
	board.auto_save = false
	board.load_layout(entity)
	check(board.add_layer("Ground") == "", "capa Ground")
	board.apply_tile_set_to_selected("res://data/tilesets/emerald.tres")
	board.set_brush("res://data/tilesets/emerald.tres", [{"offset": Vector2i.ZERO, "coords": Vector2i(1, 0)}])
	_paint(board, Vector2i(0, 0))

	check(board.set_collision_mode(true) == "", "modo colisión activado")
	check(board.get_selected_layer().name_layer == "Permissions", "selecciona la capa Permissions")
	check(board.get_selected_layer().tile_set_path == board.PERMISSIONS_TILE_SET, "con el tileset de permisos")
	check(is_equal_approx(board.get_selected_layer().tile_map_layer.modulate.a, board.collision_opacity), "semitransparente")
	board.set_brush(board.PERMISSIONS_TILE_SET, [{"offset": Vector2i.ZERO, "coords": Vector2i(1, 3)}])
	_paint(board, Vector2i(2, 2))
	board.set_brush(board.PERMISSIONS_TILE_SET, [{"offset": Vector2i.ZERO, "coords": Vector2i(0, 1)}])
	_paint(board, Vector2i(3, 3))
	board.undo()
	check(board.get_selected_layer().tile_map_layer.get_cell_source_id(Vector2i(3, 3)) == -1, "deshacer")
	board.redo()
	check(board.get_selected_layer().tile_map_layer.get_cell_atlas_coords(Vector2i(3, 3)) == Vector2i(0, 1), "rehacer")
	check(board.set_collision_mode(false) == "", "modo colisión desactivado")
	check(board.get_selected_layer().name_layer == "Ground", "vuelve a la capa anterior")
	check(board.find_layer("Permissions") >= 0 and board.layers_data[board.find_layer("Permissions")].tile_map_layer.modulate.a == 0.0,
		"fuera del modo colisión no se ve")
	board.save_current_layout()
	var text := FileAccess.get_file_as_string(scene_abs)
	check(text.contains('[node name="Permissions" type="TileMapLayer"') and text.contains("permissions.tres"), "guardado en la escena")

	# Dentro del proyecto: RpgMap lee las colisiones pintadas
	var f := FileAccess.open(proj.path_join("probe.gd"), FileAccess.WRITE)
	f.store_string(PROBE % entity.get_scene_path())
	f.close()
	f = FileAccess.open(proj.path_join("probe.tscn"), FileAccess.WRITE)
	f.store_string('[gd_scene format=3]\n\n[ext_resource type="Script" path="res://probe.gd" id="1"]\n\n[node name="Probe" type="Node"]\nscript = ExtResource("1")\n')
	f.close()
	var exe := OS.get_executable_path()
	var out: Array = []
	OS.execute("timeout", ["300", exe, "--headless", "--editor", "--path", proj, "--quit"], out, true)
	out = []
	var code := OS.execute("timeout", ["120", exe, "--headless", "--path", proj, "res://probe.tscn"], out, true)
	var log_text := "".join(out)
	check(code == 0 and "PROBE OK" in log_text, "RpgMap lee la colisión y la elevación pintadas (código %d)" % code)
	if code != 0:
		print(log_text.left(1500))

	board.queue_free()
	_remove_recursive(base)
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _paint(board: layout_board_control, cell: Vector2i) -> void:
	var pos := Vector2(cell * 16) + Vector2(8, 8)
	board.pointer_pressed(pos, false)
	board.pointer_released(pos)


func _remove_recursive(path: String) -> void:
	for d in DirAccess.get_directories_at(path):
		_remove_recursive(path.path_join(d))
	for fl in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(fl))
	DirAccess.remove_absolute(path)
