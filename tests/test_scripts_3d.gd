extends Node
## Carteles y scripts .pks en los mapas 3D desde el editor (docs/EDITOR_MAPAS_3D_TILES.md, «Scripts»),
## sobre un proyecto nuevo:
##   - editor: un NPC y un cartel («Añadir cartel») con su etiqueta de un .pks (selector: «Nueva
##     etiqueta», elegir otra), el .pks escrito en Nova con la comprobación del compilador, una casilla
##     disparadora (herramienta Disparadores) con su script, deshacer y guardar;
##   - juego (tests/data/scripts_3d_probe.gd.txt): hablar con el NPC corre su script (lock, faceplayer,
##     msgbox, setflag, release), el cartel el suyo (MSGBOX_SIGN, sin girarse) y pisar la casilla el suyo
##     una sola vez (flag).
##   timeout 900 godot --headless --path . res://tests/test_scripts_3d.tscn

const ESCENA := "res://main/Tool/editor_mapas/editor_mapas.tscn"
const PKS := """// Scripts del mapa de ejemplo (prueba test_scripts_3d).

script EjemploTiles_Npc {
    lock
    faceplayer
    msgbox("¡Hola, {PLAYER}! Esto es un script .pks en un mapa 3D.")
    setflag(FLAG_PRUEBA_NPC_3D)
    release
}

script EjemploTiles_Cartel {
    msgbox("CARTEL DE PRUEBA", MSGBOX_SIGN)
}

script EjemploTiles_Casilla {
    if (!flag(FLAG_PRUEBA_CASILLA_3D)) {
        lock
        msgbox("Has pisado la casilla.")
        setflag(FLAG_PRUEBA_CASILLA_3D)
        release
    }
}
"""

var failures := 0
var _base := ""
var _proj := ""
var editor: EditorMapas


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	_base = NovaTemp.dir().path_join("nova_scripts_3d_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(_base)
	var manager := NovaProjectManager.new()
	var ok := manager.create_project(_base.path_join("proyecto"), "Scripts3D") == OK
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


## Elige la etiqueta `nombre` en un selector de script (como si se eligiera en su lista).
func _etiqueta(sel: SelectorScript3D, nombre: String) -> bool:
	for i in sel.lista_etiqueta.item_count:
		if sel.lista_etiqueta.get_item_text(i) == nombre:
			sel.lista_etiqueta.select(i)
			sel.lista_etiqueta.item_selected.emit(i)
			return true
	return false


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
	check(e3.abrir("ejemplo_tiles") == OK, "abrir el mapa de ejemplo")
	var he := e3.herr_eventos
	e3.herramienta(VistaMapa3D.Herramienta.EVENTOS)
	# Un NPC con una etiqueta nueva.
	e3.vista.trazo_eventos.emit(0, Vector2i(9, 8))
	e3.vista.trazo_eventos.emit(2, Vector2i(9, 8))
	var npc := he.anadir(he.casilla_libre)
	check(not npc.is_empty() and he.selector_script.visible, "añadir un NPC: el panel tiene su script")
	var et := he.selector_script.nueva_etiqueta()
	var ruta := ScriptsPks3D.del_mapa("ejemplo_tiles")
	check(not et.is_empty() and ScriptsPks3D.etiquetas(_proj, ruta).has(et) and Personajes3D.uno(e3.doc, npc)["etiqueta"] == et,
			"«Nueva etiqueta»: la añade a %s con un ejemplo y la pone al NPC (%s)" % [ruta, et])
	check(ScriptsPks3D.comprobar(ScriptsPks3D.leer(_proj, ruta)).is_empty(), "el ejemplo compila")
	# El .pks escrito en Nova.
	var dlg := he.selector_script.dialogo
	he.selector_script.boton_editar.pressed.emit()
	check(dlg.visible and dlg.texto.text.contains(et), "«Editar script…» abre el .pks")
	dlg.texto.text = "script Roto {\n    msgbox(\"sin cerrar\"\n}\n"
	check(not dlg.guardar().is_empty() and dlg.aviso.text.contains("no compila"), "un .pks que no compila: lo dice")
	dlg.texto.text = PKS
	check(dlg.guardar().is_empty() and dlg.aviso.text.contains("compila sin errores"), "el .pks bueno se guarda y compila")
	dlg.hide()
	check(_etiqueta(he.selector_script, "EjemploTiles_Npc") and Personajes3D.uno(e3.doc, npc)["etiqueta"] == "EjemploTiles_Npc", "elegir la etiqueta del NPC")
	# Un cartel con su script.
	var cartel := he.anadir_cartel(Vector2i(11, 8))
	var pc := Personajes3D.uno(e3.doc, cartel)
	check(not cartel.is_empty() and bool(pc["cartel"]) and pc["estilo"] == "cartel_0" and String(pc["graficos"]).is_empty(), "«Añadir cartel»: sin gráfico, estilo cartel_0")
	he.campo_mensaje.text = "Texto del cartel"
	he.campo_mensaje.focus_exited.emit()
	check(Personajes3D.uno(e3.doc, cartel)["mensaje"] == "Texto del cartel", "editar el texto del cartel")
	check(_etiqueta(he.selector_script, "EjemploTiles_Cartel"), "y su script")
	# Una casilla disparadora.
	var hd := e3.herr_disparadores
	e3.herramienta(VistaMapa3D.Herramienta.DISPARADORES)
	check(hd.visible and hd.boton.get_parent() == e3.barra_herr.fila, "herramienta Disparadores en el grupo Eventos, con su panel")
	e3.vista.trazo_eventos.emit(0, Vector2i(9, 10))
	e3.vista.trazo_eventos.emit(2, Vector2i(9, 10))
	var dsp := hd.anadir(hd.casilla_libre)
	check(not dsp.is_empty() and _etiqueta(hd.selector_script, "EjemploTiles_Casilla"), "añadir un disparador en (9, 10) con su script")
	check(Disparadores3D.uno(e3.doc, dsp)["etiqueta"] == "EjemploTiles_Casilla" and hd._cajas.mesh != null, "se ve en la vista (caja magenta)")
	e3.deshacer()
	check(Disparadores3D.uno(e3.doc, dsp)["etiqueta"] == "", "deshacer")
	e3.rehacer()
	check(e3.guardar() == OK, "guardar")
	var doc := Mapa3DDoc.abrir(_proj, "ejemplo_tiles")
	check(Disparadores3D.lista(doc).size() == 1 and Personajes3D.uno(doc, npc)["etiqueta"] == "EjemploTiles_Npc", "la escena guardada tiene el script del NPC y el disparador")
	editor.check_3d.button_pressed = false


func _juego() -> void:
	print("  -- en el juego")
	var f := FileAccess.open(_proj.path_join("scripts_esperado.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify({"npc": [9, 8], "cartel": [11, 8], "casilla": [9, 10]}))
	f.close()
	var fl := FileAccess.open(_proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/scripts_3d_probe.gd.txt"))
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
