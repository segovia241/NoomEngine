extends Node
## La cabecera de un mapa 3D en el editor («Mapa…», DialogoCabecera3D; docs/EDITOR_MAPAS_3D_TILES.md,
## «Cabecera»), sobre un proyecto nuevo: nombre, cartel, música, clima, tipo, entorno, encuentros, cámara y
## fondo; sin cambios no hay paso de deshacer; deshacer y rehacer; guardar. En el juego
## (tests/data/cabecera_3d_probe.gd.txt) Mapa3DBW2 usa cada cosa.
##   timeout 900 godot --headless --path . res://tests/test_cabecera_3d.tscn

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
	_base = NovaTemp.dir().path_join("nova_cabecera_3d_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(_base)
	var manager := NovaProjectManager.new()
	var ok := manager.create_project(_base.path_join("proyecto"), "Cabecera3D") == OK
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


func _indice(lista: OptionButton, texto: String) -> int:
	for i in lista.item_count:
		if lista.get_item_text(i) == texto:
			return i
	return -1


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
	check(e3.boton_cabecera.text == "Mapa…" and e3.boton_cabecera.get_parent() == e3.barra and not e3.boton_cabecera.disabled, "botón «Mapa…» en la barra")
	var d := e3.dialogo_cabecera
	e3.boton_cabecera.pressed.emit()
	check(d.visible and d.campo_nombre.text == "Prado de ejemplo", "abre la cabecera con el nombre del mapa")
	var pasos := e3.historial.entradas().size()
	d.hide()
	check(not d.aplicar() and e3.historial.entradas().size() == pasos, "sin cambios, no hay paso de deshacer")
	d.campo_nombre.text = "Prado Nuevo"
	d.lista_cartel.select(d.lista_cartel.get_item_index(1))
	var im := _indice(d.lista_musica, "aspertia_city")
	d.lista_musica.select(im)
	d.lista_clima.select(_indice(d.lista_clima, RpgWeather.NAMES[RpgWeather.Kind.RAIN]))
	d.casilla_exterior.button_pressed = false
	d.lista_zona.select(d.lista_zona.get_item_index(2))
	d.lista_entorno.select(1)
	var ie := _indice(d.lista_encuentros, "route_1")
	d.lista_encuentros.select(ie)
	d.campo_distancia.value = 200
	d.campo_inclinacion.value = 45
	d.campo_vision.value = 30
	d.color_fondo.color = Color(0.9, 0.5, 0.2)
	check(im > 0 and ie > 0, "listas de música y encuentros del proyecto")
	check(d.aplicar() and e3.historial.entradas().size() == pasos + 1, "aplicar: un paso de deshacer")
	var info := e3.doc.info
	check(info["nombre"] == "Prado Nuevo" and int(info.get("cartel", 1)) == 1 and String(info["pista_musica"]).ends_with("aspertia_city.tres")
			and info["clima"] == "RAIN" and info["exterior"] == false and int(info["efecto_transicion"]) == 2 and info["entorno"] == "cave"
			and String(info["encuentros"]).ends_with("route_1.tres"), "el JSON del mapa tiene la cabecera nueva")
	check(absf(float(info["camara"]["distancia"]) - 200.0) < 0.01 and absf(Cabecera3D.a_grados(float(info["camara"]["pitch"])) - 45.0) < 0.01
			and absf(Cabecera3D.a_grados(float(info["camara"]["fov"])) * 2.0 - 30.0) < 0.02, "y la cámara (200, 45°, 30°)")
	e3.deshacer()
	check(e3.doc.info["nombre"] == "Prado de ejemplo" and not e3.doc.info.has("encuentros"), "deshacer devuelve la cabecera de antes")
	e3.rehacer()
	check(e3.doc.info["nombre"] == "Prado Nuevo", "rehacer")
	check(e3.guardar() == OK and Mapa3DDoc.abrir(_proj, "ejemplo_tiles").info["nombre"] == "Prado Nuevo", "guardar")
	editor.check_3d.button_pressed = false


func _juego() -> void:
	print("  -- en el juego")
	var fl := FileAccess.open(_proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/cabecera_3d_probe.gd.txt"))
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
