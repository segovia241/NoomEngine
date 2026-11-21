extends Node
## Sprites del mapa (overworld) de B2W2 en la plantilla (tools/rpg/build_bw2_overworld.py, con
## tools/extract/bw2_overworld.py):
##   1. las hojas de graphics/characters/bw2/: tamaños, transparencia (solo alfa 0 o 255, esquinas
##      vacías), como mucho 15 colores, y el orden: cada celda es, píxel a píxel, el fotograma de
##      pokebw2 que dice indice.json (si ../pokebw2 está al lado), p. ej. «Nate mirando abajo
##      quieto» = el fotograma 3 de res/field/actors/hero/sprite.png;
##   2. en un proyecto nuevo (tests/data/bw2_overworld_probe.gd.txt): los RpgObjectGraphics cargan y
##      el jugador (Nate) y un PNJ (el joven) se dibujan y animan en map_test al andar en cada
##      dirección (y el jugador al correr).
##   godot --headless --path . res://tests/test_bw2_overworld.tscn
## Con BW2_OVERWORLD_CAPTURE=<carpeta> la sonda se lanza con ventana y guarda capturas allí.

const TPL := "res://_templates/project_base/"
var failures := 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	_check_sheets()
	await _check_in_project()
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _image(path: String) -> Image:
	return Image.load_from_file(ProjectSettings.globalize_path(path) if path.begins_with("res://") else path)


func _pokebw2() -> String:
	var d := ProjectSettings.globalize_path("res://").trim_suffix("/")
	while d.get_base_dir() != d and not d.is_empty():
		var cand := d.get_base_dir().path_join("pokebw2")
		if DirAccess.dir_exists_absolute(cand.path_join("res/field/actors")):
			return cand
		d = d.get_base_dir()
	return ""


## ¿La celda (cx, cy) de `sheet` es el fotograma `frame` (volteado si `flip`) de `src`? Lo opaco igual
## de color; lo transparente, el color del índice 0 en pokebw2 (el de la esquina de su fotograma).
func _cell_matches(sheet: Image, cx: int, cy: int, src: Image, frame: int, flip: bool, size: int) -> bool:
	var bg := src.get_pixel(frame * size, 0)
	var opaque := 0
	for y in size:
		for x in size:
			var sx := frame * size + (size - 1 - x if flip else x)
			var a := sheet.get_pixel(cx * size + x, cy * size + y)
			var b := src.get_pixel(sx, y)
			if a.a8 == 0:
				if not b.is_equal_approx(bg):
					return false
			else:
				opaque += 1
				if a.r8 != b.r8 or a.g8 != b.g8 or a.b8 != b.b8:
					return false
	return opaque > 20


func _check_sheets() -> void:
	var idx: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TPL + "graphics/characters/bw2/indice.json"))
	check(idx != null and idx.size() == 11, "indice.json: 9 PNJ + Nate y Rosa (%d)" % (idx.size() if idx else -1))
	if idx == null:
		return
	var sizes := {"andar": Vector2i(96, 128), "andar_correr": Vector2i(96, 256), "bici": Vector2i(96, 128),
		"bici_quieto": Vector2i(32, 128), "surf": Vector2i(32, 128)}
	var bw2 := _pokebw2()
	if bw2.is_empty():
		print("  (sin ../pokebw2: no se comparan los píxeles con el original)")
	var compared := 0
	for name in idx:
		for sheet in idx[name]["hojas"]:
			var h: Dictionary = idx[name]["hojas"][sheet]
			var path := TPL + "graphics/characters/bw2/%s/%s" % [name, h["archivo"]]
			var im := _image(path)
			if im == null:
				check(false, "carga " + path)
				continue
			im.convert(Image.FORMAT_RGBA8)
			var ok_size: bool = im.get_size() == sizes[sheet] and h["columnas"] * 32 == im.get_width() and h["filas"] * 32 == im.get_height()
			var alpha_ok := true
			var colors := {}
			for y in im.get_height():
				for x in im.get_width():
					var c := im.get_pixel(x, y)
					if c.a8 != 0 and c.a8 != 255:
						alpha_ok = false
					elif c.a8 == 255:
						colors[c.to_rgba32()] = true
			var corners := im.get_pixel(0, 0).a8 == 0 and im.get_pixel(im.get_width() - 1, im.get_height() - 1).a8 == 0
			check(ok_size and alpha_ok and corners and colors.size() > 3 and colors.size() <= 15,
				"%s/%s: %s, alfa 0/255, fondo transparente, %d colores" % [name, sheet, im.get_size(), colors.size()])
			if bw2.is_empty():
				continue
			var rel: String = h.get("pokebw2", idx[name].get("pokebw2", ""))
			var src := _image(bw2.path_join("res/field/actors/%s/sprite.png" % rel))
			src.convert(Image.FORMAT_RGBA8)
			var bad := []
			var cells: Array = h["celdas"]
			for r in cells.size():
				for c in cells[r].size():
					var cell: Array = cells[r][c]
					if not _cell_matches(im, c, r, src, int(cell[0]), bool(cell[1]), 32):
						bad.append(Vector2i(c, r))
					compared += 1
			check(bad.is_empty(), "%s/%s: cada celda es su fotograma de pokebw2 %s (malas: %s)" % [name, sheet, rel, bad])
	if not bw2.is_empty():
		# El orden, a mano (no solo lo que dice el índice):
		var hero := _image(bw2.path_join("res/field/actors/hero/sprite.png"))
		hero.convert(Image.FORMAT_RGBA8)
		var nate := _image(TPL + "graphics/characters/bw2/nate/andar_correr.png")
		nate.convert(Image.FORMAT_RGBA8)
		check(_cell_matches(nate, 0, 1, hero, 3, false, 32), "Nate mirando abajo quieto (fila 1, col 0) = fotograma 3 de hero")
		check(_cell_matches(nate, 0, 0, hero, 0, false, 32) and _cell_matches(nate, 0, 3, hero, 9, false, 32),
			"arriba = fotograma 0, derecha = fotograma 9")
		check(_cell_matches(nate, 1, 2, hero, 7, false, 32) and _cell_matches(nate, 2, 2, hero, 8, false, 32),
			"izquierda: pasos = fotogramas 7 y 8")
		check(_cell_matches(nate, 0, 5, hero, 15, false, 32), "correr abajo quieto (fila 5) = fotograma 15")
		var ten := _image(bw2.path_join("res/field/actors/10/sprite.png"))
		ten.convert(Image.FORMAT_RGBA8)
		var rival := _image(TPL + "graphics/characters/bw2/rival/andar.png")
		rival.convert(Image.FORMAT_RGBA8)
		check(_cell_matches(rival, 0, 3, ten, 4, true, 32) and _cell_matches(rival, 2, 0, ten, 1, true, 32),
			"PNJ de 7 fotogramas: la derecha es la izquierda volteada y el paso 2 el paso 1 volteado")
		print("  (%d celdas comparadas con pokebw2)" % compared)


func _check_in_project() -> void:
	var base := OS.get_temp_dir().path_join("nova_bw2_overworld_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	check(manager.create_project(base, "Bw2Overworld") == OK, "proyecto creado")
	var proj := manager.project_path
	for f in ["graphics/characters/bw2/nate/andar_correr.png", "graphics/characters/bw2/youngster/andar.png",
			"data/characters/bw2/nate.tres", "data/characters/bw2/rosa_surf.tres", "data/characters/bw2/rival.tres"]:
		check(FileAccess.file_exists(proj.path_join(f)), "en el proyecto: " + f)
	var fl := FileAccess.open(proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/bw2_overworld_probe.gd.txt"))
	fl.close()
	fl = FileAccess.open(proj.path_join("probe.tscn"), FileAccess.WRITE)
	fl.store_string('[gd_scene format=3]\n\n[ext_resource type="Script" path="res://probe.gd" id="1"]\n\n[node name="Probe" type="Node"]\nscript = ExtResource("1")\n')
	fl.close()
	var exe := OS.get_executable_path()
	var out: Array = []
	OS.execute("timeout", ["300", exe, "--headless", "--import", "--path", proj], out, true)
	out = []
	var args := ["600", exe, "--path", proj, "res://probe.tscn"]
	var capture := OS.get_environment("BW2_OVERWORLD_CAPTURE")
	if capture.is_empty():
		args.insert(2, "--headless")
	else:
		args.append_array(["--", capture])
	var code := OS.execute("timeout", args, out, true)
	var text := "".join(out)
	for line in text.split("\n"):
		if line.begins_with("  OK") or line.begins_with("  FAIL") or line.begins_with("PROBE") or line.begins_with("captura") or "SCRIPT ERROR" in line or "Parse Error" in line:
			print("    ", line.left(400))
	check(code == 0 and "PROBE OK" in text, "prueba dentro del proyecto (código %d)" % code)
	_remove_recursive(base)


func _remove_recursive(path: String) -> void:
	for d in DirAccess.get_directories_at(path):
		_remove_recursive(path.path_join(d))
	for f in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(f))
	DirAccess.remove_absolute(path)
