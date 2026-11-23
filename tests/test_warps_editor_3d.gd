extends Node
## Warps en el editor de mapas 3D (herramienta Warps; docs/EDITOR_MAPAS_3D_TILES.md, «Warps»), sobre un
## proyecto nuevo desde la plantilla:
##   - editor: poner un warp en una casilla, elegir su destino (mapas 3D y 2D), llegar a una casilla, tipo
##     (pisar, borde), dirección, transición; moverlo arrastrando, borrarlo (Supr), deshacer y rehacer
##     (el historial guarda el JSON del mapa) y guardar;
##   - juego (tests/data/warps_editor_3d_probe.gd.txt): un warp de pisar lleva a una casilla de otro mapa
##     3D mirando hacia donde se dijo, y uno de borde lleva a una casilla de un mapa 2D.
##   timeout 900 godot --headless --path . res://tests/test_warps_editor_3d.tscn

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
	_base = NovaTemp.dir().path_join("nova_warps_editor_3d_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(_base)
	var manager := NovaProjectManager.new()
	var ok := manager.create_project(_base.path_join("proyecto"), "WarpsEditor3D") == OK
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


func _sel(lista: OptionButton, i: int) -> void:
	lista.select(i)
	lista.item_selected.emit(i)


func _editor() -> void:
	print("  -- editor")
	editor = (load(ESCENA) as PackedScene).instantiate() as EditorMapas
	add_child(editor)
	editor.size = Vector2(1500, 850)
	await get_tree().process_frame
	editor.abrir_proyecto(_proj)
	editor.check_3d.button_pressed = true
	await get_tree().process_frame
	var e3 := editor.editor_3d
	check(e3.abrir("ejemplo_tiles") == OK, "abrir el mapa de ejemplo")
	var hw := e3.herr_warps
	check(hw.boton.get_parent() == e3.barra_herr.fila, "botón Warps en el grupo Eventos de la barra")
	e3.herramienta(VistaMapa3D.Herramienta.WARPS)
	check(hw.visible and e3.derecha.visible and not e3.herr_eventos.visible, "la herramienta Warps enseña su panel a la derecha")
	var antes := Warps3D.lista(e3.doc).size()
	# Clic en una casilla sin warp: la apunta; «Añadir warp».
	e3.vista.trazo_eventos.emit(0, Vector2i(5, 10))
	e3.vista.trazo_eventos.emit(2, Vector2i(5, 10))
	check(hw.casilla_libre == Vector2i(5, 10) and hw.elegido == -1, "clic en una casilla vacía la apunta")
	var i1 := hw.anadir(hw.casilla_libre)
	check(i1 == antes and Warps3D.lista(e3.doc).size() == antes + 1 and hw.datos_box.visible, "Añadir warp en (5, 10)")
	# Destino: la Ruta de Teselia, a la casilla (10, 30) mirando arriba.
	var k3 := -1
	var k2 := -1
	for i in hw._destinos.size():
		if hw._destinos[i][0] == "3d:ruta_tiles":
			k3 = i
		if hw._destinos[i][0] == "2d:res://scenes/maps/route_1.tscn":
			k2 = i
	check(k3 >= 0 and k2 >= 0, "la lista de destinos tiene mapas 3D y 2D (%d)" % hw._destinos.size())
	_sel(hw.lista_destino, k3)
	hw.casilla_a_casilla.button_pressed = true
	hw.campo_dx.value = 10
	hw.campo_dz.value = 30
	_sel(hw.lista_dir_destino, hw.lista_dir_destino.get_item_index(1))
	var w1: Dictionary = Warps3D.lista(e3.doc)[i1]
	check(w1["zona"] == "ruta_tiles" and str(w1["casilla_destino"]) == str([10, 30]) and int(w1["direccion_destino"]) == 1 and w1["tipo"] == "ninguno",
			"warp de pisar a la Ruta de Teselia, casilla (10, 30), mirando arriba (%s)" % w1)
	# El segundo: un borde al este hacia el mapa 2D route_1, casilla (5, 5), con fundido a blanco.
	var i2 := hw.anadir(Vector2i(27, 11))
	_sel(hw.lista_destino, k2)
	check(hw.campo_warp_2d.get_parent().visible and not hw.lista_warp_destino.get_parent().visible, "destino 2D: se pide el warp 2D por nombre")
	hw.casilla_a_casilla.button_pressed = true
	hw.campo_dx.value = 5
	hw.campo_dz.value = 5
	_sel(hw.lista_tipo, 4)
	_sel(hw.lista_direccion, hw.lista_direccion.get_item_index(4))
	_sel(hw.lista_transicion, 2)
	var w2: Dictionary = Warps3D.lista(e3.doc)[i2]
	check(w2.get("mapa2d", "") == "res://scenes/maps/route_1.tscn" and w2["tipo"] == "borde" and int(w2["direccion"]) == 4
			and int(w2["transicion"]) == 1 and str(w2["casilla_destino"]) == str([5, 5]) and String(w2.get("zona", "")) == "",
			"warp de borde al este hacia el mapa 2D route_1 (5, 5) con fundido a blanco (%s)" % w2)
	# Moverlo arrastrando y deshacer.
	e3.vista.trazo_eventos.emit(0, Vector2i(27, 11))
	e3.vista.trazo_eventos.emit(1, Vector2i(26, 11))
	e3.vista.trazo_eventos.emit(2, Vector2i(26, 11))
	check(Warps3D.casilla(Warps3D.lista(e3.doc)[i2]) == Vector2i(26, 11), "arrastrarlo lo mueve")
	e3.deshacer()
	check(Warps3D.casilla(Warps3D.lista(e3.doc)[i2]) == Vector2i(27, 11), "deshacer lo devuelve (el JSON del mapa en el historial)")
	# Borrar con Supr, deshacer.
	var i3 := hw.anadir(Vector2i(8, 8))
	e3.vista.grab_focus()
	var ev := InputEventKey.new()
	ev.keycode = KEY_DELETE
	ev.pressed = true
	hw.elegir(i3)
	check(e3.atajo(ev) and Warps3D.lista(e3.doc).size() == antes + 2, "Supr borra el warp elegido")
	e3.deshacer()
	check(Warps3D.lista(e3.doc).size() == antes + 3, "deshacer lo vuelve a poner")
	e3.rehacer()
	check(Warps3D.lista(e3.doc).size() == antes + 2, "rehacer lo quita")
	check(e3.guardar() == OK, "guardar")
	var doc := Mapa3DDoc.abrir(_proj, "ejemplo_tiles")
	check(Warps3D.lista(doc).size() == antes + 2 and Warps3D.lista(doc)[i2]["tipo"] == "borde", "el JSON guardado tiene los warps")
	var tecla := InputEventKey.new()
	tecla.keycode = KEY_6
	tecla.pressed = true
	e3.herramienta(VistaMapa3D.Herramienta.SELECCIONAR)
	e3.vista.grab_focus()
	check(e3.atajo(tecla) and e3.vista.herramienta == VistaMapa3D.Herramienta.WARPS, "la tecla 6 pone la herramienta Warps")
	editor.check_3d.button_pressed = false


func _juego() -> void:
	print("  -- en el juego")
	var fl := FileAccess.open(_proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/warps_editor_3d_probe.gd.txt"))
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
