extends Node
## Saltos de salientes, puentes de dos niveles y objetos de varias casillas en los mapas 3D por tiles
## (docs/EDITOR_MAPAS_3D_TILES.md, «Salientes, puentes y objetos grandes»), sobre un proyecto nuevo:
##   - editor: en un mapa nuevo con el tileset Teselia, con las herramientas de la barra: una meseta con un
##     saliente (Subir + Salto), un río hundido (Rectángulo + Bajar) con un puente (Puente), una casa
##     grande (3 × 2) y un árbol grande (2 × 2); la malla con la cara del saliente y el tablero;
##   - juego (tests/data/estructuras_3d_probe.gd.txt): saltar el saliente (con su arco) y no poder subirlo,
##     cruzar el río por encima del puente, pasar por debajo surfeando y chocar con la huella de la casa.
##   timeout 900 godot --headless --path . res://tests/test_estructuras_3d.tscn

const ESCENA := "res://main/Tool/editor_mapas/editor_mapas.tscn"

var failures := 0
var _base := ""
var _proj := ""
var editor: EditorMapas


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	_base = NovaTemp.dir().path_join("nova_estructuras_3d_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(_base)
	var manager := NovaProjectManager.new()
	var ok := manager.create_project(_base.path_join("proyecto"), "Estructuras3D") == OK
	check(ok, "proyecto creado desde la plantilla")
	if ok:
		_proj = manager.project_path
		await _editor()
		_juego()
	if editor != null:
		editor.free()
	ModeloGlb.vaciar_cache()
	Tileset3D.vaciar_cache()
	_borrar(_base)
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _editor() -> void:
	print("  -- editor")
	editor = (load(ESCENA) as PackedScene).instantiate() as EditorMapas
	add_child(editor)
	editor.size = Vector2(1500, 900)
	await get_tree().process_frame
	editor.abrir_proyecto(_proj)
	editor.check_3d.button_pressed = true
	await get_tree().process_frame
	var e3 := editor.editor_3d
	# Un mapa nuevo con el tileset Teselia («Nuevo…»).
	e3.nuevo_mapa()
	var d := e3.dialogo_nuevo
	d.campo_zona.text = "estructuras"
	d.campo_zona.text_changed.emit("estructuras")
	d.campo_ancho.value = 16
	d.campo_alto.value = 12
	for i in d._tilesets.size():
		if d._tilesets[i].ends_with("teselia.json"):
			d.lista_tileset.select(i)
			d.lista_tileset.item_selected.emit(i)
	d.hide()
	d.confirmed.emit()
	await get_tree().process_frame
	check(e3.doc != null and e3.doc.zona == "estructuras" and e3.doc.terreno.tiles.tileset.ruta.ends_with("teselia.json"), "mapa nuevo de 16 × 12 con el tileset Teselia")
	var h := e3.herr_tiles
	var ts := h.tileset()
	var t := {}
	for id in ts.orden:
		t[ts.tile(id)["nombre"]] = id
	var botones := {}
	for n in e3.barra_herr.fila.get_children():
		if n is Button:
			botones[(n as Button).text] = n
	check(botones.has("Salto") and botones.has("Puente"), "la barra tiene Salto y Puente (grupo Altura)")
	# Meseta de 8 (2..5, 2..4) y su saliente al sur.
	e3.paleta_tiles.paso_cambiado.emit(8)
	e3.herramienta_tiles(HerrTiles3D.Herr.SUBIR)
	var meseta: Array[Vector2i] = RejillaTiles3D.rectangulo(Vector2i(2, 2), Vector2i(5, 4))
	check(h.trazo(meseta) and e3.doc.terreno.tiles.altura_de(Vector2i(3, 3)) == 8, "Subir: una meseta a 8")
	e3.herramienta_tiles(HerrTiles3D.Herr.SALTO)
	check(h.trazo([Vector2i(2, 4), Vector2i(3, 4), Vector2i(4, 4), Vector2i(5, 4)]) and e3.doc.terreno.tiles.salto_en(Vector2i(3, 4)) == 3, "Salto: el borde sur de la meseta, hacia el sur")
	check(not e3.doc.terreno.puede_pasar(Vector2i(3, 5), Vector2i(3, 4)) and e3.doc.terreno.puede_pasar(Vector2i(3, 4), Vector2i(3, 5)), "un escalón de 8 que solo se baja (saltando)")
	# El río (columna 8), hundido a -16, y su puente a la altura de la orilla.
	e3.paleta_tiles.paso_cambiado.emit(16)
	h.tile_sel = t["Río"]
	e3.herramienta_tiles(HerrTiles3D.Herr.RECTANGULO)
	h.empezar(Vector2i(8, 0))
	h.seguir(Vector2i(8, 11))
	check(h.terminar() and e3.doc.terreno.tiles.suelo_en(Vector2i(8, 5)) == t["Río"], "Rectángulo: un río de norte a sur")
	e3.herramienta_tiles(HerrTiles3D.Herr.BAJAR)
	var rio: Array[Vector2i] = RejillaTiles3D.rectangulo(Vector2i(8, 0), Vector2i(8, 11))
	check(h.trazo(rio) and e3.doc.terreno.tiles.altura_de(Vector2i(8, 5)) == -16, "Bajar: el río a -16")
	h.tile_sel = t["Puente"]
	e3.herramienta_tiles(HerrTiles3D.Herr.PUENTE)
	check(h.trazo([Vector2i(7, 6), Vector2i(8, 6), Vector2i(9, 6)]), "Puente: arrastrar de orilla a orilla")
	var pt := e3.doc.terreno.tiles.puente_en(Vector2i(8, 6))
	check(pt.size() == 3 and int(pt[0]) == 0 and int(pt[1]) == t["Puente"] and int(pt[2]) == 0 and e3.doc.terreno.tiles.puente_en(Vector2i(7, 6)).is_empty(),
			"el tablero sobre el río (altura 0, eje este-oeste), no sobre las orillas (%s)" % [pt])
	# Objetos grandes.
	e3.herramienta_tiles(HerrTiles3D.Herr.PINCEL)
	h.tile_sel = t["Casa grande"]
	check(h.trazo([Vector2i(11, 2)]) and e3.doc.terreno.bloquea(Vector2i(13, 3)) and not e3.doc.terreno.bloquea(Vector2i(14, 3)), "Casa grande en (11, 2): bloquea sus 3 × 2 casillas")
	h.tile_sel = t["Árbol grande"]
	check(h.trazo([Vector2i(2, 8)]) and e3.doc.terreno.bloquea(Vector2i(3, 9)), "Árbol grande en (2, 8): 2 × 2")
	var sup := {}
	for mi: MeshInstance3D in h._mallas.get_children():
		for s in mi.mesh.get_surface_count():
			sup[mi.mesh.surface_get_name(s)] = true
	check(sup.has(ts.salto) and sup.has(ts.tile(t["Puente"])["tapa"]) and sup.has(ts.tile(t["Casa grande"])["pared"]), "la vista: la cara del saliente, el tablero y la casa")
	# La goma quita primero el puente (antes que la casilla del río).
	e3.herramienta_tiles(HerrTiles3D.Herr.GOMA)
	h.trazo([Vector2i(8, 6)])
	check(e3.doc.terreno.tiles.puente_en(Vector2i(8, 6)).is_empty() and e3.doc.terreno.tiles.tiene(Vector2i(8, 6)), "goma: quita el puente y deja el río")
	e3.deshacer()
	check(not e3.doc.terreno.tiles.puente_en(Vector2i(8, 6)).is_empty(), "deshacer lo devuelve")
	# El sitio de llegada del mapa, en la orilla oeste.
	e3.doc.info["llegada"] = [6, 6]
	check(e3.guardar() == OK, "guardar")
	editor.check_3d.button_pressed = false


func _juego() -> void:
	print("  -- en el juego")
	var fl := FileAccess.open(_proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/estructuras_3d_probe.gd.txt"))
	fl.close()
	fl = FileAccess.open(_proj.path_join("probe.tscn"), FileAccess.WRITE)
	fl.store_string('[gd_scene format=3]\n\n[ext_resource type="Script" path="res://probe.gd" id="1"]\n\n[node name="Probe" type="Node"]\nscript = ExtResource("1")\n')
	fl.close()
	var exe := OS.get_executable_path()
	var out: Array = []
	OS.execute("timeout", ["300", exe, "--headless", "--import", "--path", _proj], out, true)
	out = []
	var code := OS.execute("timeout", ["300", exe, "--headless", "--path", _proj, "res://probe.tscn"], out, true)
	var text := "".join(out)
	for line in text.split("\n"):
		if line.begins_with("  OK") or line.begins_with("  FAIL") or line.begins_with("PROBE") or "SCRIPT ERROR" in line or "Parse Error" in line:
			print("    ", line.left(300))
	check("PROBE OK" in text, "prueba dentro del proyecto (código %d)" % code)


func _borrar(path: String) -> void:
	for d in DirAccess.get_directories_at(path):
		_borrar(path.path_join(d))
	for f in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(f))
	DirAccess.remove_absolute(path)
