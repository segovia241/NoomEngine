extends Node
## Editor de mapas, fase 2C (scripts .pks): en un proyecto nuevo desde la plantilla, PksEtiquetas
## lista los .pks y sus etiquetas con el compilador de addons/nova_script (scripts, mapscripts,
## textos, tiendas; líneas), la caché por fecha y texto, el aviso de etiqueta que no existe (y de
## otro archivo, de texto que no es script, de archivo que no compila); «Nuevo script» de cada
## plantilla en un .pks que ya existe y en un mapa sin script_file (crea el archivo y lo pone),
## sin romper el archivo (lo nuevo compila con PksProgram y el mensaje sale tal cual); y la
## interfaz: SelectorScriptPks (desplegables, aviso, «Nuevo» con aplicar, modo mapa) y PanelPks
## (abrir en la etiqueta, compilar al vuelo con el error, guardar).
##   timeout 900 godot --headless --path . res://tests/test_editor_mapas_pks.tscn

const MAP_TEST := "res://scripts/maps/map_test.pks"
const EMERALD := "res://scripts/maps/emerald_town.pks"

var failures := 0
var _base := ""


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	_base = OS.get_temp_dir().path_join("nova_editor_mapas_pks_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(_base)
	var manager := NovaProjectManager.new()
	var ok := manager.create_project(_base, "ProyectoPks") == OK
	check(ok, "proyecto creado desde la plantilla")
	if ok:
		var proy := ProyectoMapas.abrir(manager.project_path)
		check(proy.error.is_empty(), "ProyectoMapas abierto (%s)" % proy.error)
		_probar_listar(proy)
		_probar_avisos(proy)
		_probar_cache(proy)
		_probar_nuevo(proy)
		_probar_nuevo_sin_pks(proy)
		_probar_no_rompe(proy)
		await _probar_selector(proy)
		await _probar_panel(proy)
	await _terminar()


func _terminar() -> void:
	PksEtiquetas.limpiar_cache()
	LectorTileset.vaciar_cache()   # la caché estática retiene texturas hasta la salida
	for w in get_tree().root.get_children():
		if w is Window:
			w.queue_free()
	await get_tree().process_frame
	_borrar_carpeta(_base)
	check(not DirAccess.dir_exists_absolute(_base), "carpeta temporal borrada")
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _borrar_carpeta(ruta: String) -> void:
	if not ruta.begins_with(OS.get_temp_dir()):
		push_error("Solo se borran carpetas temporales: " + ruta)
		return
	var d := DirAccess.open(ruta)
	if d == null:
		return
	d.include_hidden = true
	for sub in d.get_directories():
		_borrar_carpeta(ruta.path_join(sub))
	for f in d.get_files():
		DirAccess.remove_absolute(ruta.path_join(f))
	DirAccess.remove_absolute(ruta)


func _leer(proy: ProyectoMapas, ruta: String) -> String:
	return proy.leer_texto(ruta)


func _escribir(proy: ProyectoMapas, ruta: String, texto: String) -> void:
	var f := FileAccess.open(proy.a_abs(ruta), FileAccess.WRITE)
	f.store_string(texto)
	f.close()


## El texto del primer msgbox del script (compilado con PksProgram, como lo ejecuta el juego).
func _texto_msgbox(p: PksProgram, etiqueta: String) -> String:
	if not p.labels.has(etiqueta):
		return "<sin etiqueta>"
	for i in range(p.labels[etiqueta], p.ops.size()):
		var o: Dictionary = p.ops[i]
		if o["op"] == "msgbox":
			return p.text(o["args"][0])
		if o["op"] == "end":
			break
	return "<sin msgbox>"


func _compila(proy: ProyectoMapas, ruta: String) -> PksProgram:
	return PksProgram.from_source(_leer(proy, ruta), ruta)


# --- Listar ---------------------------------------------------------------------------------

func _probar_listar(proy: ProyectoMapas) -> void:
	print("-- listar")
	var todos := PksEtiquetas.listar(proy)
	var rutas := PackedStringArray()
	for pk in todos:
		rutas.append(pk.ruta_res)
		check(pk.error.is_empty(), "%s compila (%s)" % [pk.ruta_res, pk.error])
	check(MAP_TEST in rutas and EMERALD in rutas, "listar encuentra los .pks de la plantilla (%s)" % ", ".join(rutas))

	var mt := PksEtiquetas.de_archivo(proy, MAP_TEST)
	var scripts := mt.etiquetas()
	print("     map_test: ", ", ".join(scripts))
	check(scripts.size() == 15, "map_test.pks: 15 scripts (%d)" % scripts.size())
	check("MapTest_EventScript_JovenTeo" in scripts and "MapTest_EventScript_Vecinos" in scripts, "map_test: están JovenTeo y Vecinos")
	check(not "MapTest_Mart" in scripts and not "MapTest_MapScripts" in scripts, "map_test: la tienda y los mapscripts no salen como scripts")
	var con_texto := false
	for e in scripts:
		con_texto = con_texto or e.contains("_Text_") or e.contains("_Movement_")
	check(not con_texto, "map_test: los textos y movimientos en línea no salen como scripts")
	check(mt.etiquetas([PksEtiquetas.Tipo.MAPSCRIPTS]) == PackedStringArray(["MapTest_MapScripts"]), "map_test: sus mapscripts")
	check(mt.tipo_de("MapTest_Mart") == PksEtiquetas.Tipo.TIENDA, "map_test: MapTest_Mart es una tienda")
	check(mt.tipo_de("MapTest_EventScript_JovenTeo_Text_0") == PksEtiquetas.Tipo.TEXTO, "map_test: los textos en línea son TEXTO")
	# Todas las etiquetas que salen en el ensamblador están (lo que ejecuta el juego).
	var faltan := 0
	for l in mt.programa.labels:
		if not mt.info.has(l):
			faltan += 1
	check(faltan == 0, "map_test: todas las de PksProgram.labels están (%d faltan)" % faltan)
	check(mt.linea_de("MapTest_EventScript_JovenTeo") == 30, "map_test: JovenTeo en la línea 30 (%d)" % mt.linea_de("MapTest_EventScript_JovenTeo"))
	check(mt.linea_de("MapTest_MapScripts") == 12, "map_test: MapScripts en la línea 12 (%d)" % mt.linea_de("MapTest_MapScripts"))
	check(mt.linea_de("NoExiste") == -1, "linea_de de una que no está: -1")

	var et := PksEtiquetas.de_archivo(proy, EMERALD)
	print("     emerald_town: ", ", ".join(et.etiquetas()))
	check(et.etiquetas().size() == 7, "emerald_town.pks: 7 scripts (%d)" % et.etiquetas().size())
	check(et.linea_de("EmeraldTown_EventScript_Vecina") == 6, "emerald_town: Vecina en la línea 6")
	check(et.linea_de("EmeraldTown_Mart") == 64, "emerald_town: la tienda en la línea 64")

	# Lo que dicen las escenas de la plantilla existe (de_mapa con el script_file de cada mapa).
	for mapa_ruta in ["res://scenes/maps/map_test.tscn", "res://scenes/maps/emerald_town.tscn", "res://scenes/maps/emerald_pokecenter.tscn"]:
		var mapa := MapaDoc.abrir(mapa_ruta, proy)
		var pk := PksEtiquetas.de_mapa(mapa)
		var malos := PackedStringArray()
		var n := 0
		for e in mapa.eventos:
			var v: Variant = e.valor(&"script_label")
			if v is String and not (v as String).is_empty():
				n += 1
				if not pk.existe(v):
					malos.append(v)
		check(n > 0 and malos.is_empty(), "%s: los %d script_label existen %s" % [mapa_ruta.get_file(), n, malos])
	var r1 := PksEtiquetas.de_mapa(MapaDoc.abrir("res://scenes/maps/route_1.tscn", proy))
	check(r1.ruta_res.is_empty() and not r1.error.is_empty() and r1.etiquetas().is_empty(), "route_1 (sin script_file): sin etiquetas y con error")


# --- Avisos ---------------------------------------------------------------------------------

func _probar_avisos(proy: ProyectoMapas) -> void:
	print("-- avisos")
	var mt := PksEtiquetas.de_archivo(proy, MAP_TEST)
	check(mt.comprobar("MapTest_EventScript_Guia") == "", "etiqueta que existe: sin aviso")
	check(mt.comprobar("") == "", "vacío: sin aviso")
	var a := mt.comprobar("MapTest_EventScript_NoExiste")
	check(a.contains("no está") and a.contains("map_test.pks"), "etiqueta inexistente: aviso («%s»)" % a)
	check(not mt.existe("MapTest_EventScript_NoExiste"), "existe() da false")
	check(mt.existe(EMERALD + ":EmeraldTown_EventScript_Vecina"), "«res://…/emerald_town.pks:Etiqueta» existe")
	a = mt.comprobar(EMERALD + ":EmeraldTown_EventScript_Nadie")
	check(a.contains("emerald_town.pks") and a.contains("no está"), "de otro archivo que no la tiene: aviso («%s»)" % a)
	a = mt.comprobar("res://scripts/no_hay.pks:Algo")
	check(a.contains("No existe"), "archivo que no existe: aviso («%s»)" % a)
	a = mt.comprobar("MapTest_Mart")
	check(a.contains("no es un script"), "una tienda no es un script («%s»)" % a)
	var r1 := PksEtiquetas.de_mapa(MapaDoc.abrir("res://scenes/maps/route_1.tscn", proy))
	a = r1.comprobar("Algo")
	check(a.contains("script_file"), "mapa sin script_file: aviso («%s»)" % a)
	check(PksEtiquetas.separar("res://a/b.pks:X", "res://m.pks") == {"ruta": "res://a/b.pks", "etiqueta": "X"}, "separar con archivo")
	check(PksEtiquetas.separar("X", "res://m.pks") == {"ruta": "res://m.pks", "etiqueta": "X"}, "separar sin archivo")
	check(PksEtiquetas.unir("res://m.pks", "X", "res://m.pks") == "X" and PksEtiquetas.unir("res://o.pks", "X", "res://m.pks") == "res://o.pks:X", "unir")


# --- Caché ----------------------------------------------------------------------------------

func _probar_cache(proy: ProyectoMapas) -> void:
	print("-- caché")
	var a := PksEtiquetas.de_archivo(proy, EMERALD)
	var b := PksEtiquetas.de_archivo(proy, EMERALD)
	check(a == b, "sin cambios en disco: el mismo objeto (no recompila)")
	var t0 := Time.get_ticks_usec()
	for i in 20:
		PksEtiquetas.de_archivo(proy, MAP_TEST)
	var ms := (Time.get_ticks_usec() - t0) / 1000.0
	check(ms < 200.0, "20 lecturas con caché de map_test: %.1f ms" % ms)
	var texto := _leer(proy, EMERALD)
	_escribir(proy, EMERALD, texto + "\nscript EmeraldTown_EventScript_Cache {\n    end\n}\n")
	var c := PksEtiquetas.de_archivo(proy, EMERALD)
	check(c != a and c.info.has("EmeraldTown_EventScript_Cache"), "al cambiar el archivo (mismo segundo): se recompila")
	# Archivo roto: error del compilador y las etiquetas de la última vez que compiló.
	_escribir(proy, EMERALD, texto + "\nscript Roto {\n    msgbox(\"sin cerrar\"\n}\n")
	var d := PksEtiquetas.de_archivo(proy, EMERALD)
	check(not d.error.is_empty() and d.error.contains("line"), "archivo roto: error del compilador («%s»)" % d.error)
	check(d.etiquetas_antiguas and d.info.has("EmeraldTown_EventScript_Vecina"), "archivo roto: quedan las etiquetas de la última vez")
	var av := d.comprobar("EmeraldTown_EventScript_Vecina")
	check(av.contains("no compila"), "archivo roto: el aviso lo dice («%s»)" % av)
	_escribir(proy, EMERALD, texto)
	check(PksEtiquetas.de_archivo(proy, EMERALD).error.is_empty(), "arreglado: compila otra vez")


# --- Nuevo script ---------------------------------------------------------------------------

func _probar_nuevo(proy: ProyectoMapas) -> void:
	print("-- nuevo script en map_test.pks")
	var antes := _leer(proy, MAP_TEST)
	var mt := PksEtiquetas.de_archivo(proy, MAP_TEST)
	check(PksEtiquetas.prefijo(MAP_TEST) == "MapTest" and PksEtiquetas.prefijo(EMERALD) == "EmeraldTown", "prefijo: MapTest, EmeraldTown")
	check(mt.etiqueta_propuesta("Vigía") == "MapTest_EventScript_Vigia", "etiqueta propuesta sin tildes («%s»)" % mt.etiqueta_propuesta("Vigía"))
	check(mt.etiqueta_propuesta("Guia") == "MapTest_EventScript_Guia2", "etiqueta propuesta libre si ya existe («%s»)" % mt.etiqueta_propuesta("Guia"))
	check(mt.tipo_de("MapTest_EventScript_Guia_1") == PksEtiquetas.Tipo.INTERNO, "los trozos del compilador (Guia_1) son INTERNO")
	check(mt.comprobar("MapTest_EventScript_Guia_1").contains("no es un script"), "y no valen como script")
	check(PksEtiquetas.identificador("mi vecino 2") == "miVecino2", "identificador de un nombre con espacios")

	var mensaje := "¡Hola! Soy \"nuevo\" aquí.\nEsta es la segunda línea.\n\nY esto, otro párrafo."
	var casos := [
		["MapTest_EventScript_Nuevo", PksEtiquetas.Plantilla.PNJ, mensaje],
		["MapTest_EventScript_CartelNuevo", PksEtiquetas.Plantilla.CARTEL, "Pueblo de prueba"],
		["MapTest_EventScript_PisaAqui", PksEtiquetas.Plantilla.DISPARADOR, ""],
		["MapTest_EventScript_ObjetoNuevo", PksEtiquetas.Plantilla.OBJETO, ""],
	]
	for caso: Array in casos:
		var err := mt.anadir(caso[0], caso[1], caso[2])
		check(err == OK, "añadir %s (%s): %s" % [caso[0], PksEtiquetas.NOMBRES_PLANTILLA[caso[1]], mt.error])
	var p := _compila(proy, MAP_TEST)
	check(p.error.is_empty(), "map_test.pks sigue compilando con PksProgram (%s)" % p.error)
	for caso: Array in casos:
		check(p.labels.has(caso[0]), "el programa tiene %s" % caso[0])
	var faltan := 0
	for e in PksEtiquetas.de_texto(antes, MAP_TEST).todas():
		if not p.labels.has(e):
			faltan += 1
	check(faltan == 0, "las etiquetas de antes siguen (%d faltan)" % faltan)
	check(_leer(proy, MAP_TEST).begins_with(antes), "lo de antes queda igual: solo se añade al final")
	var t := _texto_msgbox(p, "MapTest_EventScript_Nuevo")
	print("     texto: ", t.replace("\n", "⏎"))
	check(t.begins_with("¡Hola! Soy ”nuevo” aquí.\\n") and t.contains("segunda línea.\\p") and t.contains("otro párrafo."),
		"el mensaje sale con sus líneas y párrafo («%s»)" % t)
	check(_texto_msgbox(p, "MapTest_EventScript_PisaAqui") == PksEtiquetas.TEXTO_DEFECTO[PksEtiquetas.Plantilla.DISPARADOR], "sin mensaje: el de por defecto")
	var cuerpo := _leer(proy, MAP_TEST)
	check(cuerpo.contains("script MapTest_EventScript_Nuevo {\n    lock\n    faceplayer\n    msgbox("), "esqueleto de PNJ: lock, faceplayer, msgbox…")
	check(cuerpo.contains("msgbox(\"Pueblo de prueba\", MSGBOX_SIGN)"), "esqueleto de cartel: MSGBOX_SIGN")
	check(cuerpo.contains("    lockall\n") and cuerpo.contains("    releaseall\n"), "esqueleto de disparador: lockall / releaseall")
	check(mt.info.has("MapTest_EventScript_Nuevo"), "el PksEtiquetas se pone al día tras añadir")

	var despues := _leer(proy, MAP_TEST)
	check(mt.anadir("MapTest_EventScript_Nuevo", PksEtiquetas.Plantilla.PNJ) == ERR_ALREADY_EXISTS, "etiqueta repetida: ERR_ALREADY_EXISTS")
	check(mt.anadir("Con espacio", PksEtiquetas.Plantilla.PNJ) == ERR_INVALID_PARAMETER, "etiqueta no válida: ERR_INVALID_PARAMETER")
	check(mt.anadir("MapTest_EventScript_Guia_2", PksEtiquetas.Plantilla.PNJ) == ERR_ALREADY_EXISTS, "la de un trozo del compilador: ERR_ALREADY_EXISTS")
	check(not PksEtiquetas._etiquetas_repetidas("A::\n\tend\nB:\n\tend\n") and PksEtiquetas._etiquetas_repetidas("A::\n\tend\nA:\n\tend\n"), "detecta etiquetas repetidas en el ensamblador")
	check(_leer(proy, MAP_TEST) == despues, "tras los errores, el archivo no cambia")


func _probar_nuevo_sin_pks(proy: ProyectoMapas) -> void:
	print("-- nuevo script en un mapa sin script_file (route_1)")
	var mapa := MapaDoc.abrir("res://scenes/maps/route_1.tscn", proy)
	var pk := PksEtiquetas.de_mapa(mapa)
	var etq := pk.nuevo_script(mapa, "Cartel_Ruta1", "Ruta 1", PksEtiquetas.Plantilla.CARTEL)
	check(etq == "Route1_EventScript_Cartel_Ruta1", "nuevo_script devuelve la etiqueta («%s» %s)" % [etq, pk.error])
	check(str(mapa.cabecera.valor(&"script_file")) == "res://scripts/maps/route_1.pks", "pone script_file del mapa")
	check(proy.existe("res://scripts/maps/route_1.pks"), "crea scripts/maps/route_1.pks")
	var p := _compila(proy, "res://scripts/maps/route_1.pks")
	check(p.error.is_empty() and p.labels.has(etq), "el archivo nuevo compila y tiene la etiqueta (%s)" % p.error)
	check(pk.existe(etq), "y ya existe para el aviso")
	var etq2 := pk.nuevo_script(mapa, "", "", PksEtiquetas.Plantilla.MAPA)
	p = _compila(proy, "res://scripts/maps/route_1.pks")
	check(etq2 == "Route1_MapScripts" and p.error.is_empty() and p.mapscripts_labels == ["Route1_MapScripts"], "mapscripts nuevos compilan (%s)" % p.error)
	# El mapa se guarda con el script_file y Godot lo relee igual.
	check(mapa.guardar() == OK, "el mapa se guarda")
	check(proy.leer_texto("res://scenes/maps/route_1.tscn").contains("script_file = \"res://scripts/maps/route_1.pks\""), "la escena guardada lleva script_file")


func _probar_no_rompe(proy: ProyectoMapas) -> void:
	print("-- no romper el archivo")
	var ruta := "res://scripts/maps/roto.pks"
	_escribir(proy, ruta, "script Roto {\n    lock\n")
	var pk := PksEtiquetas.de_archivo(proy, ruta)
	check(not pk.error.is_empty(), "un .pks que no compila da error")
	var antes := _leer(proy, ruta)
	check(pk.anadir("Roto_EventScript_X", PksEtiquetas.Plantilla.PNJ) == ERR_PARSE_ERROR, "añadir a un archivo que no compila: ERR_PARSE_ERROR (%s)" % pk.error)
	check(_leer(proy, ruta) == antes, "y no se toca")
	DirAccess.remove_absolute(proy.a_abs(ruta))


# --- Interfaz -------------------------------------------------------------------------------

func _probar_selector(proy: ProyectoMapas) -> void:
	print("-- selector")
	var mapa := MapaDoc.abrir("res://scenes/maps/map_test.tscn", proy)
	var guia := mapa.evento_por_ruta("Objects/Guia")
	check(guia != null, "evento Objects/Guia")
	if guia == null:
		return
	var sel := SelectorScriptPks.new()
	var aplicados: Array = []
	sel.aplicar = func(o: Object, p: StringName, v: Variant) -> void:
		aplicados.append([o, p, v])
		o.call(&"poner", p, v)
	add_child(sel)
	sel.configurar_evento(proy, guia)
	await get_tree().process_frame
	check(sel.valor() == "MapTest_EventScript_Guia", "valor del evento")
	check(sel.opcion_archivo.get_item_text(0).contains("map_test.pks"), "archivo: «Del mapa (map_test.pks)»")
	check(sel.opcion_etiqueta.get_item_text(sel.opcion_etiqueta.selected) == "MapTest_EventScript_Guia", "etiqueta elegida en el desplegable")
	check(sel.opcion_etiqueta.item_count >= 16, "el desplegable tiene los scripts del archivo (%d)" % sel.opcion_etiqueta.item_count)
	check(sel.aviso_actual().is_empty(), "sin aviso")
	# Etiqueta que no existe (p. ej. escrita a mano en la escena)
	guia.poner(&"script_label", "MapTest_EventScript_Fantasma")
	check(sel.valor() == "MapTest_EventScript_Fantasma", "sigue los cambios del evento (deshacer)")
	check(sel.aviso_actual().contains("no está"), "aviso de etiqueta inexistente («%s»)" % sel.aviso_actual())
	check(sel.opcion_etiqueta.get_item_text(sel.opcion_etiqueta.selected).begins_with("⚠"), "y marcada en el desplegable")
	# Elegir otra del desplegable
	var i := -1
	for k in sel.opcion_etiqueta.item_count:
		if sel.opcion_etiqueta.get_item_text(k) == "MapTest_EventScript_Vecinos":
			i = k
	sel.opcion_etiqueta.select(i)
	sel.opcion_etiqueta.item_selected.emit(i)
	check(str(guia.valor(&"script_label")) == "MapTest_EventScript_Vecinos" and aplicados.size() == 1, "elegir en el desplegable aplica el valor")
	# De otro archivo
	var j := -1
	for k in sel.opcion_archivo.item_count:
		if sel.opcion_archivo.get_item_text(k) == "scripts/maps/emerald_town.pks":
			j = k
	sel.opcion_archivo.select(j)
	sel.opcion_archivo.item_selected.emit(j)
	var k2 := -1
	for k in sel.opcion_etiqueta.item_count:
		if sel.opcion_etiqueta.get_item_text(k) == "EmeraldTown_EventScript_Pescador":
			k2 = k
	sel.opcion_etiqueta.select(k2)
	sel.opcion_etiqueta.item_selected.emit(k2)
	check(str(guia.valor(&"script_label")) == EMERALD + ":EmeraldTown_EventScript_Pescador", "de otro .pks: «res://…:Etiqueta» (%s)" % guia.valor(&"script_label"))
	check(sel.aviso_actual().is_empty(), "sin aviso")
	# «Nuevo» (lo que hace el diálogo al aceptar) en el .pks del mapa
	sel.opcion_archivo.select(0)
	sel.opcion_archivo.item_selected.emit(0)
	sel.abrir_dialogo_nuevo()
	await get_tree().process_frame
	check(sel.dialogo.campo_etiqueta.text == "MapTest_EventScript_Guia2", "el diálogo propone la etiqueta («%s»)" % sel.dialogo.campo_etiqueta.text)
	check(sel.dialogo.vista.text.contains("faceplayer"), "y enseña el esqueleto")
	sel.dialogo.campo_texto.text = "Hola desde el selector."
	sel.dialogo.confirmed.emit()
	check(str(guia.valor(&"script_label")) == "MapTest_EventScript_Guia2", "«Nuevo» enlaza la etiqueta nueva")
	var p := _compila(proy, MAP_TEST)
	check(p.error.is_empty() and _texto_msgbox(p, "MapTest_EventScript_Guia2") == "Hola desde el selector.", "y el script nuevo compila con su texto")
	check(sel.aviso_actual().is_empty(), "sin aviso tras crear")
	sel.dialogo.hide()

	# Sin EventoDoc, en un mapa sin script_file: crea el .pks, pone script_file con aplicar y
	# da la etiqueta por la señal cambiado.
	var mapa2 := MapaDoc.abrir("res://scenes/maps/pokecenter.tscn", proy)
	var cambios: Array = []
	sel.cambiado.connect(func(v: String) -> void: cambios.append(v))
	sel.configurar(proy, mapa2, "", PksEtiquetas.Plantilla.DISPARADOR, "Entrada")
	aplicados.clear()
	check(sel.crear_script(PksEtiquetas.Plantilla.DISPARADOR, "", "¡Bienvenido!") == OK, "«Nuevo» en un mapa sin .pks (%s)" % sel.aviso_actual())
	check(str(mapa2.cabecera.valor(&"script_file")) == "res://scripts/maps/pokecenter.pks", "pone script_file con aplicar")
	check(aplicados.size() == 1 and aplicados[0][1] == &"script_file", "aplicar solo para script_file (%d)" % aplicados.size())
	check(cambios == ["Pokecenter_EventScript_Entrada"], "la etiqueta llega por cambiado (%s)" % [cambios])
	check(_compila(proy, "res://scripts/maps/pokecenter.pks").error.is_empty(), "pokecenter.pks compila")

	# Modo mapa: mapscripts
	var sel_mapa := SelectorScriptPks.new()
	add_child(sel_mapa)
	sel_mapa.configurar_mapa(proy, mapa)
	check(sel_mapa.opcion_etiqueta.item_count == 2 and sel_mapa.opcion_etiqueta.get_item_text(1) == "MapTest_MapScripts", "modo mapa: los mapscripts del archivo")
	check(sel_mapa.opcion_archivo.get_item_text(sel_mapa.opcion_archivo.selected) == "scripts/maps/map_test.pks", "modo mapa: archivo = script_file")
	sel_mapa.poner_valor("MapTest_EventScript_Guia")
	check(sel_mapa.aviso_actual().contains("mapscripts"), "modo mapa: aviso si no son mapscripts")
	sel.queue_free()
	sel_mapa.queue_free()


func _probar_panel(proy: ProyectoMapas) -> void:
	print("-- editor de texto (PanelPks)")
	var panel := PanelPks.abrir_ventana(self, proy, EMERALD, "EmeraldTown_EventScript_Enfermera")
	await get_tree().process_frame
	check(panel != null and panel.editor.text == _leer(proy, EMERALD), "abre el .pks con su texto")
	check(panel.editor.get_caret_line() == 50, "en la línea de la etiqueta (%d)" % (panel.editor.get_caret_line() + 1))
	check(panel.ultimo != null and panel.ultimo.error.is_empty() and panel.estado.text.begins_with("Compila"), "compila al abrir («%s»)" % panel.estado.text)
	check(PanelPks.abrir_ventana(self, proy, EMERALD) == panel, "abrir otra vez el mismo: la misma ventana")
	var bueno := panel.editor.text
	panel.editor.text = bueno + "\nscript Malo {\n    msgbox(\"x\"\n"
	panel.compilar()
	check(not panel.ultimo.error.is_empty() and panel.estado.text.begins_with("No compila"), "texto roto: enseña el error («%s»)" % panel.estado.text)
	check(panel.tiene_cambios(), "hay cambios sin guardar")
	panel.editor.text = bueno + "\nscript EmeraldTown_EventScript_DesdePanel {\n    msgbox(\"Escrito en Nova\")\n    end\n}\n"
	panel.compilar()
	check(panel.ultimo.error.is_empty(), "arreglado: compila")
	var guardados: Array = []
	panel.guardado.connect(func(r: String) -> void: guardados.append(r))
	check(panel.guardar() == OK and guardados == [EMERALD], "guardar escribe y avisa")
	check(not panel.tiene_cambios() and PksEtiquetas.de_archivo(proy, EMERALD).info.has("EmeraldTown_EventScript_DesdePanel"), "lo guardado se ve en las etiquetas")
	check(panel.ir_a("EmeraldTown_EventScript_DesdePanel"), "ir_a la etiqueta nueva")
	panel.cerrar()
	await get_tree().process_frame
	check(not is_instance_valid(panel), "cerrar sin cambios cierra la ventana")
