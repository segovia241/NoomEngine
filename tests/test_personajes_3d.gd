extends Node
## Personajes del mapa (NPC, los OW) y warps en el editor de mapas 3D (Personajes3D, HerrEventos3D;
## docs/EDITOR_MAPAS_3D.md, «Personajes y warps») sobre un proyecto nuevo desde la plantilla, con Ciudad Hiún:
##   - núcleo: leer los personajes de la escena, añadir, mover, girar, cambiar mensaje y gráfico,
##     renombrar y borrar, cada cambio un paso de deshacer byte a byte; sin escribir los valores por
##     defecto; guardar y volver a leer;
##   - interfaz: el botón Personajes (5), los sprites en la vista con el cuadro de su dirección, los warps,
##     elegir con un clic, arrastrar a otra casilla (un paso de deshacer), el panel, añadir y borrar;
##   - en el juego (tests/data/personajes_3d_probe.gd.txt): el personaje que puso el editor está en su
##     casilla, mirando a su dirección, con su gráfico y su mensaje, y el borrado ya no.
##   timeout 900 godot --headless --path . res://tests/test_personajes_3d.tscn

const ESCENA := "res://main/Tool/editor_mapas/editor_mapas.tscn"
const ZONA := "aspertia_city"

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
	_base = NovaTemp.dir().path_join("nova_personajes_3d_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(_base)
	var manager := NovaProjectManager.new()
	var ok := manager.create_project(_base, "Personajes3D") == OK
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
	var doc := Mapa3DDoc.abrir(_proj, ZONA)
	var original := doc.texto()
	var lista := Personajes3D.lista(doc)
	check(lista.size() == 4, "lee los 4 personajes de la plantilla (%d)" % lista.size())
	var joven := Personajes3D.uno(doc, "Joven")
	check(joven.get("graficos") == "res://data/characters/bw2/youngster.tres" and joven.get("casilla") == Vector2i(39, 764) and int(joven.get("mirando")) == 1, "el Joven: gráfico, casilla y dirección por defecto")
	var monta := Personajes3D.uno(doc, "Montanero")
	check(int(monta["mirando"]) == 3 and int(monta["comportamiento"]) == 1 and "Teselia" in str(monta["mensaje"]), "el Montañero: mirando, comportamiento y mensaje de varias líneas")
	check(Personajes3D.en_casilla(doc, Vector2i(45, 752)) == "Chica", "quién está en una casilla")
	var graficos := Personajes3D.graficos_disponibles(_proj)
	check(graficos.has("res://data/characters/bw2/lass.tres") and graficos.size() >= 10, "gráficos del proyecto (%d)" % graficos.size())
	check(Personajes3D.hoja(_proj, "res://data/characters/bw2/youngster.tres") != null, "lee la hoja del gráfico del disco")
	var h := Historial3D.new(doc)
	# Añadir uno.
	var c := Personajes3D.Crear.new(Personajes3D.nuevo(Vector2i(44, 766), "res://data/characters/bw2/lass.tres"))
	check(h.ejecutar(c) and c.creado == "Lass", "añadir un personaje (nombre del gráfico: %s)" % c.creado)
	var t := doc.texto()
	check("[node name=\"Lass\" type=\"Node3D\" parent=\"Personajes\"]" in t and "en_casilla = Vector2i(44, 766)" in t, "va en la escena bajo Personajes")
	var bloque := doc.tscn.bloque_nodo("Personajes/Lass")
	check(not "mirando" in bloque and not "radio" in bloque and not "mensaje" in bloque, "sin los valores por defecto")
	check(t.count("data/characters/bw2/lass.tres") == 1, "reutiliza el recurso del gráfico que ya había")
	var c2 := Personajes3D.Crear.new(Personajes3D.nuevo(Vector2i(44, 767), "res://data/characters/bw2/lass.tres"))
	h.ejecutar(c2)
	check(c2.creado == "Lass2", "otro con el mismo gráfico: nombre libre (%s)" % c2.creado)
	h.deshacer()
	# Cambiarlo.
	h.ejecutar(Personajes3D.Cambiar.new("Lass", {"casilla": Vector2i(45, 766), "mirando": 4, "mensaje": "¡Hola!\n\nAdiós.", "comportamiento": 2, "radio": 3}))
	var l := Personajes3D.uno(doc, "Lass")
	check(l["casilla"] == Vector2i(45, 766) and int(l["mirando"]) == 4 and l["mensaje"] == "¡Hola!\n\nAdiós." and int(l["comportamiento"]) == 2 and int(l["radio"]) == 3, "mover, girar, comportamiento, radio y mensaje")
	h.ejecutar(Personajes3D.Cambiar.new("Lass", {"graficos": "res://data/characters/bw2/hiker.tres"}))
	check(Personajes3D.uno(doc, "Lass")["graficos"] == "res://data/characters/bw2/hiker.tres", "cambiar el gráfico")
	var r := Personajes3D.Cambiar.new("Lass", {"nombre": "Paseante"})
	h.ejecutar(r)
	check(r.resultado == "Paseante" and Personajes3D.uno(doc, "Paseante")["mensaje"] == "¡Hola!\n\nAdiós." and Personajes3D.uno(doc, "Lass").is_empty(), "renombrar")
	h.ejecutar(Personajes3D.Cambiar.new("Paseante", {"mirando": 1, "radio": 2, "comportamiento": 0}))
	bloque = doc.tscn.bloque_nodo("Personajes/Paseante")
	check(not "mirando" in bloque and not "radio" in bloque and not "comportamiento" in bloque, "volver al valor por defecto lo quita de la escena")
	h.ejecutar(Personajes3D.Borrar.new("Chica"))
	check(Personajes3D.uno(doc, "Chica").is_empty() and Personajes3D.lista(doc).size() == 4, "borrar")
	var final := doc.texto()
	var pasos := h.entradas().size()
	for i in pasos:
		h.deshacer()
	check(doc.texto() == original, "deshacer los %d cambios: la escena byte a byte" % pasos)
	for i in pasos:
		h.rehacer()
	check(doc.texto() == final, "rehacerlos")
	for i in pasos:
		h.deshacer()
	check(doc.guardar() == OK, "guardar")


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
	var he := e3.herr_eventos
	check(he != null and he.boton != null and he.boton.get_parent() == e3.barra_herr.fila, "botón Personajes en la barra de herramientas (grupo Eventos)")
	check(he.sprites.size() == 4, "los 4 personajes se ven en la vista (%d)" % he.sprites.size())
	var s: Sprite3D = he.sprites.get("Montanero")
	check(s != null and s.texture != null and s.region_rect == Rect2(0, 64, 32, 32), "con su gráfico, mirando a la izquierda (fila 2)")
	var cm := Terreno3D.centro_casilla(Vector2i(50, 765))
	check(s != null and is_equal_approx(s.position.x, cm.x) and is_equal_approx(s.position.z, cm.z) and absf(s.position.y - e3.doc.terreno.altura_en(cm)) < 0.01, "de pie en su casilla")
	check(he._warps.mesh != null, "los warps se ven")
	var k := InputEventKey.new()
	k.keycode = KEY_5
	k.pressed = true
	e3.vista.grab_focus()
	check(e3.atajo(k) and he.activo() and he.boton.button_pressed, "5 pone la herramienta Personajes")
	check(he.visible and not e3.paleta.visible and not e3.inspector.visible, "a la derecha, el panel de personajes")
	# Clic en el Joven: lo elige; arrastrarlo dos casillas: un paso de deshacer.
	var n := e3.historial.entradas().size()
	var antes := e3.doc.texto()
	e3.vista.trazo_eventos.emit(0, Vector2i(39, 764))
	check(he.elegido == "Joven" and he._datos_box.visible and he.campo_nombre.text == "Joven", "clic en el Joven: elegido y en el panel")
	e3.vista.trazo_eventos.emit(1, Vector2i(40, 764))
	e3.vista.trazo_eventos.emit(1, Vector2i(41, 764))
	check(e3.doc.texto() == antes, "mientras se arrastra, la escena no cambia")
	e3.vista.trazo_eventos.emit(2, Vector2i(41, 764))
	check(e3.historial.entradas().size() == n + 1 and Personajes3D.uno(e3.doc, "Joven")["casilla"] == Vector2i(41, 764), "soltar: movido, un paso de deshacer")
	check(he.sprites.has("Joven") and is_equal_approx((he.sprites["Joven"] as Sprite3D).position.x, Terreno3D.centro_casilla(Vector2i(41, 764)).x), "el sprite, en la casilla nueva")
	# El panel cambia la dirección y el mensaje.
	he.lista_mirando.select(he.lista_mirando.get_item_index(2))
	he.lista_mirando.item_selected.emit(he.lista_mirando.get_item_index(2))
	check(int(Personajes3D.uno(e3.doc, "Joven")["mirando"]) == 2 and (he.sprites["Joven"] as Sprite3D).region_rect.position.y == 0, "girar desde el panel (arriba: fila 0)")
	he.campo_mensaje.text = "Editado en Nova."
	he.campo_mensaje.focus_exited.emit()
	check(Personajes3D.uno(e3.doc, "Joven")["mensaje"] == "Editado en Nova.", "cambiar el mensaje desde el panel")
	# Una casilla vacía: se apunta y se añade ahí.
	var libre := Vector2i(46, 766)
	e3.vista.trazo_eventos.emit(0, libre)
	e3.vista.trazo_eventos.emit(2, libre)
	check(he.elegido.is_empty() and he.casilla_libre == libre and "(46, 766)" in he.boton_anadir.text, "clic en una casilla vacía: la apunta para añadir")
	he.boton_anadir.pressed.emit()
	var nuevo := he.elegido
	check(not nuevo.is_empty() and Personajes3D.uno(e3.doc, nuevo)["casilla"] == libre and he.sprites.has(nuevo), "añadir personaje ahí (%s)" % nuevo)
	check(he.anadir(libre).is_empty(), "no se ponen dos en la misma casilla")
	he.lista_mirando.select(he.lista_mirando.get_item_index(4))
	he.lista_mirando.item_selected.emit(he.lista_mirando.get_item_index(4))
	he.campo_mensaje.text = "Soy nuevo."
	he.campo_mensaje.focus_exited.emit()
	# Borrar a la Chica con Supr.
	e3.vista.trazo_eventos.emit(0, Vector2i(45, 752))
	e3.vista.trazo_eventos.emit(2, Vector2i(45, 752))
	k.keycode = KEY_DELETE
	e3.vista.grab_focus()
	check(e3.atajo(k) and Personajes3D.uno(e3.doc, "Chica").is_empty() and not he.sprites.has("Chica"), "Supr borra el elegido")
	e3.deshacer()
	check(not Personajes3D.uno(e3.doc, "Chica").is_empty() and he.sprites.has("Chica"), "deshacer lo devuelve")
	e3.rehacer()
	k.keycode = KEY_1
	e3.atajo(k)
	check(not he.visible and e3.paleta.visible, "Seleccionar vuelve a la paleta y el inspector")
	check(e3.guardar() == OK, "guardar")
	var p := Personajes3D.uno(e3.doc, nuevo)
	esperado = {"nombre": nuevo, "casilla": [libre.x, libre.y], "mirando": int(p["mirando"]), "mensaje": p["mensaje"],
		"graficos": p["graficos"], "borrado": "Chica"}
	editor.check_3d.button_pressed = false


func _juego() -> void:
	print("  -- en el juego")
	var f := FileAccess.open(_proj.path_join("personajes_esperado.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(esperado))
	f.close()
	var fl := FileAccess.open(_proj.path_join("probe.gd"), FileAccess.WRITE)
	fl.store_string(FileAccess.get_file_as_string("res://tests/data/personajes_3d_probe.gd.txt"))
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
