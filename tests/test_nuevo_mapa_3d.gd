extends Node
## Mapas 3D nuevos desde el editor (NuevoMapa3D, «Nuevo…» de la barra; docs/EDITOR_MAPAS_3D.md, «Mapas
## nuevos») sobre un proyecto nuevo desde la plantilla:
##   - núcleo: zona válida, crear el JSON y la escena (solo la capa de terreno), abrirlo en el editor, el
##     rayo del ratón cae en el suelo y en el vacío de alrededor (para ampliarlo), subir una meseta, ampliar
##     fuera del rectángulo, guardar;
##   - interfaz: el botón Nuevo…, el diálogo (zona repetida no deja crear), crear y abrir el mapa;
##   - en el juego (tests/data/nuevo_mapa_3d_probe.gd.txt): se juega sin trozos de B2W2.
##   timeout 900 godot --headless --path . res://tests/test_nuevo_mapa_3d.tscn

const ESCENA := "res://main/Tool/editor_mapas/editor_mapas.tscn"

var failures := 0
var _base := ""
var _proj := ""
var editor: EditorMapas
var esperado := {}


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	_base = NovaTemp.dir().path_join("nova_nuevo_mapa_3d_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(_base)
	var manager := NovaProjectManager.new()
	var ok := manager.create_project(_base, "NuevoMapa3D") == OK
	check(ok, "proyecto creado desde la plantilla")
	if ok:
		_proj = manager.project_path
		_nucleo()
		await _interfaz()
		_juego()
	if editor != null:
		editor.free()
	ModeloGlb.vaciar_cache()
	_borrar(_base)
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _nucleo() -> void:
	print("  -- núcleo")
	check(not NuevoMapa3D.zona_valida(_proj, "aspertia_city").is_empty(), "no deja repetir una zona")
	check(not NuevoMapa3D.zona_valida(_proj, "Ruta Nueva").is_empty(), "la zona va en minúsculas y _")
	var juegos := NuevoMapa3D.juegos_de_texturas(_proj)
	check(not juegos.is_empty() and juegos[0].ends_with("aspertia_city"), "juegos de texturas con las de la capa (%s)" % ", ".join(juegos))
	check(NuevoMapa3D.crear(_proj, "prado", "Prado", 12, 10, "", CapaTerreno3D.MAT_HIERBA) == OK, "crear un mapa de 12 × 10")
	check(NuevoMapa3D.crear(_proj, "prado", "", 4, 4) != OK, "no se crea dos veces")
	check(Mapa3DDoc.zonas(_proj).has("prado"), "sale en los mapas del editor")
	var doc := Mapa3DDoc.abrir(_proj, "prado")
	check(doc.error.is_empty() and doc.trozos().is_empty(), "se abre, sin trozos")
	check(doc.terreno.capa.celdas.size() == 120 and int(doc.info["llegada"][0]) == 6 and int(doc.info["llegada"][1]) == 5, "120 casillas de la capa y la llegada en medio")
	check(not doc.terreno.bloquea(Vector2i(3, 3)) and doc.terreno.bloquea(Vector2i(-1, 3)), "se pisa dentro; fuera, no")
	var centro := Terreno3D.centro_casilla(Vector2i(6, 5))
	var hit: Variant = doc.terreno.rayo(centro + Vector3(0, 200, 150), Vector3(0, -200, -150))
	check(hit != null and (hit as Vector3).distance_to(centro) < 1.0, "el rayo del ratón cae en el suelo")
	var fuera := Terreno3D.centro_casilla(Vector2i(16, 5))
	check(doc.terreno.rayo(fuera + Vector3(0, 200, 150), Vector3(0, -200, -150)) != null, "y en el vacío de al lado (para ampliar)")
	check(doc.terreno.rayo(Terreno3D.centro_casilla(Vector2i(300, 5)) + Vector3(0, 200, 150), Vector3(0, -200, -150)) == null, "pero no lejísimos")
	var h := Historial3D.new(doc)
	var meseta := Vector2i(3, 2)
	var capa := doc.terreno.capa.duplicar()
	for k in CapaTerreno3D.pincel(meseta, 3):
		capa.poner_altura(k, 16, CapaTerreno3D.MAT_HIERBA)
	var ampliada := Vector2i(12, 5)
	capa.poner_altura(ampliada, 0, CapaTerreno3D.MAT_CAMINO)
	check(h.ejecutar(ComandoTerreno3D.new(capa, "Subir")), "subir una meseta y ampliar una casilla")
	check(doc.guardar() == OK, "guardar")
	esperado = {"zona": "prado", "llegada": [6, 5], "meseta": [meseta.x, meseta.y], "ampliada": [ampliada.x, ampliada.y]}


func _interfaz() -> void:
	print("  -- interfaz")
	editor = (load(ESCENA) as PackedScene).instantiate() as EditorMapas
	add_child(editor)
	editor.size = Vector2(1400, 800)
	await get_tree().process_frame
	editor.abrir_proyecto(_proj)
	editor.check_3d.button_pressed = true
	await get_tree().process_frame
	var e3 := editor.editor_3d
	check(e3.boton_nuevo != null and not e3.boton_nuevo.disabled, "botón Nuevo… en la barra")
	e3.nuevo_mapa()
	var d := e3.dialogo_nuevo
	check(d.visible and d.lista_texturas.item_count > 0, "abre el diálogo con los juegos de texturas")
	d.campo_zona.text = "prado"
	d.campo_zona.text_changed.emit("prado")
	check(d.get_ok_button().disabled and "Ya hay" in d.aviso.text, "zona repetida: no deja crear")
	d.campo_zona.text = "playa"
	d.campo_zona.text_changed.emit("playa")
	d.campo_nombre.text = "Playa"
	d.campo_ancho.value = 8
	d.campo_alto.value = 6
	check(d.modo() == DialogoNuevoMapa3D.MODO_TILES, "por defecto, el mapa nuevo es por tiles")
	# Este, con la capa de terreno de antes (los de tiles: tests/test_tiles3d.gd).
	d.lista_modo.select(DialogoNuevoMapa3D.MODO_CAPA)
	d.lista_modo.item_selected.emit(DialogoNuevoMapa3D.MODO_CAPA)
	d.lista_material.select(CapaTerreno3D.MAT_ARENA)
	check(not d.get_ok_button().disabled, "zona libre: se puede crear")
	d.hide()
	d.confirmed.emit()
	await get_tree().process_frame
	check(e3.doc != null and e3.doc.zona == "playa", "crea el mapa y lo abre")
	var hay := false
	for i in e3.zonas.item_count:
		hay = hay or e3.zonas.get_item_text(i) == "playa"
	check(hay, "sale en el desplegable de mapas")
	check(e3.doc.terreno.capa.celdas.size() == 48 and CapaTerreno3D.material(int(e3.doc.terreno.capa.celdas[Vector2i(0, 0)][1])) == CapaTerreno3D.MAT_ARENA, "8 × 6 de arena")
	check(e3.herr_terreno._malla.mesh != null and e3.herr_terreno._malla.mesh.get_surface_count() > 0, "la vista dibuja el suelo")
	editor.check_3d.button_pressed = false


func _juego() -> void:
	print("  -- en el juego")
	var f := FileAccess.open(_proj.path_join("nuevo_esperado.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(esperado))
	f.close()
	var fl := FileAccess.open(_proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/nuevo_mapa_3d_probe.gd.txt"))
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
