extends Node

## Pruebas del importador de tilesets. Ejecutar:
##   godot --headless --path . res://tests/test_tileset_importer.tscn

var failures: int = 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func make_png(path: String, w: int, h: int, color: Color) -> void:
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(color)
	img.save_png(path)


func md5(path: String) -> String:
	return FileAccess.get_md5(path)


func _ready() -> void:
	var nova: Node = get_node("/root/NovaProject")
	var base: String = OS.get_temp_dir().path_join("nova_importer_test_%d" % Time.get_ticks_usec())
	var proj: String = base.path_join("proj")
	var ext: String = base.path_join("ext")
	DirAccess.make_dir_recursive_absolute(proj)
	DirAccess.make_dir_recursive_absolute(ext)
	nova.path_project = proj

	var tsdir: String = nova.get_path_tileset()
	var gdir: String = nova.get_path_tileset_graphics()

	print("1) Import normal")
	make_png(ext.path_join("Outside.png"), 64, 32, Color.RED)
	var r: String = TilesetImporter.import_atlas(ext.path_join("Outside.png"), "Outside", Vector2i(16, 16))
	check(r == "res://data/tilesets/Outside.tres", "devuelve ruta res:// (%s)" % r)
	check(FileAccess.file_exists(gdir.path_join("Outside.png")), "PNG copiado")
	var tres_md5: String = md5(tsdir.path_join("Outside.tres"))
	var png_md5: String = md5(gdir.path_join("Outside.png"))
	var tres_text: String = FileAccess.get_file_as_string(tsdir.path_join("Outside.tres"))
	check(tres_text.count("/0 = 0") == 8, "4x2 = 8 tiles")

	print("2) Mismo nombre de tileset: no sobrescribe")
	r = TilesetImporter.import_atlas(ext.path_join("Outside.png"), "Outside", Vector2i(16, 16))
	check(r.is_empty(), "falla")
	check(not TilesetImporter.last_error.is_empty(), "da motivo: " + TilesetImporter.last_error)
	check(md5(tsdir.path_join("Outside.tres")) == tres_md5, ".tres intacto")

	print("3) PNG distinto con mismo nombre (el bug original)")
	make_png(ext.path_join("Outside.png"), 128, 8032, Color.BLUE)
	r = TilesetImporter.import_atlas(ext.path_join("Outside.png"), "Outside_b", Vector2i(16, 16))
	check(r.is_empty(), "falla")
	check(not TilesetImporter.last_error.is_empty(), "da motivo: " + TilesetImporter.last_error)
	check(md5(gdir.path_join("Outside.png")) == png_md5, "PNG existente intacto")
	check(not FileAccess.file_exists(tsdir.path_join("Outside_b.tres")), "no se crea .tres huérfano")

	print("4) PNG idéntico con otro nombre de tileset: reutiliza")
	make_png(ext.path_join("Outside.png"), 64, 32, Color.RED)
	r = TilesetImporter.import_atlas(ext.path_join("Outside.png"), "Outside_copy", Vector2i(16, 16))
	check(not r.is_empty(), "funciona (%s)" % r)
	check(md5(gdir.path_join("Outside.png")) == png_md5, "PNG intacto")
	check(TilesetImporter.last_error.is_empty(), "last_error se limpia")

	print("5) Entradas inválidas")
	check(TilesetImporter.import_atlas(ext.path_join("nope.png"), "X", Vector2i(16, 16)).is_empty(), "PNG inexistente")
	check(TilesetImporter.import_atlas(ext.path_join("Outside.png"), "Y", Vector2i(0, 16)).is_empty(), "tile 0")
	check(TilesetImporter.import_atlas(ext.path_join("Outside.png"), "Z", Vector2i(999, 999)).is_empty(), "tile > imagen")
	check(not FileAccess.file_exists(tsdir.path_join("Z.tres")), "sin .tres para tile > imagen")

	print("6) PNG ya dentro del proyecto: no se copia ni toca")
	var inside: String = gdir.path_join("Inside.png")
	make_png(inside, 32, 32, Color.GREEN)
	var inside_md5: String = md5(inside)
	r = TilesetImporter.import_atlas(inside, "Inside", Vector2i(16, 16))
	check(not r.is_empty() and md5(inside) == inside_md5, "ok e intacto")

	print("7) Nombre con espacios")
	make_png(ext.path_join("Dungeon cave.png"), 32, 32, Color.BLACK)
	r = TilesetImporter.import_atlas(ext.path_join("Dungeon cave.png"), "Dungeon cave", Vector2i(16, 16))
	check(r == "res://data/tilesets/Dungeon cave.tres", "ruta con espacio (%s)" % r)

	print("8) list_tile_sets / tile_set_exists")
	check(TilesetImporter.tile_set_exists("Outside"), "exists true")
	check(not TilesetImporter.tile_set_exists("Nada"), "exists false")
	check(TilesetImporter.list_tile_sets().size() == 4, "lista 4 (%d)" % TilesetImporter.list_tile_sets().size())

	print("9) Godot abre el proyecto generado sin errores ni cuelgue")
	var f := FileAccess.open(proj.path_join("project.godot"), FileAccess.WRITE)
	f.store_string('config_version=5\n[application]\nconfig/name="T"\n')
	f.close()
	var output: Array = []
	var t0: int = Time.get_ticks_msec()
	var code: int = OS.execute("timeout", ["60", OS.get_executable_path(), "--headless", "--editor", "--path", proj, "--quit"], output, true)
	var log_text: String = "".join(output)
	check(code == 0, "termina (código %d, %d ms)" % [code, Time.get_ticks_msec() - t0])
	check(not "ERROR" in log_text, "sin ERROR en el log")

	_remove_recursive(base)
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _remove_recursive(path: String) -> void:
	for d in DirAccess.get_directories_at(path):
		_remove_recursive(path.path_join(d))
	for f in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(f))
	DirAccess.remove_absolute(path)
