extends Node
## Editor de mapas, fase 1D (la pestaña «Mapas» y su lista): en un proyecto nuevo desde la
## plantilla, la pestaña (main/Tool/editor_mapas/editor_mapas.tscn) lista los 6 mapas (vistas
## Grupos / Secciones / Carpetas y buscador), abre uno, marca los cambios sin guardar, pregunta al
## cambiar de mapa con cambios (cancelar y guardar), guarda con Ctrl+S, recarga un mapa que cambió
## en disco, crea, duplica, renombra (actualizando warps y conexiones de los demás mapas) y borra
## mapas, copia los tiles de otro mapa (y se deshace), gestiona grupos, enseña la casilla en la
## barra de estado, cambia de pestaña interna y avisa al cerrar con cambios.
##   timeout 900 godot --headless --path . res://tests/test_editor_mapas_ui_pestana.tscn

const ESCENA := "res://main/Tool/editor_mapas/editor_mapas.tscn"
const MAPAS_PLANTILLA := ["emerald_mart", "emerald_pokecenter", "emerald_town", "map_test", "pokecenter", "route_1"]
const MAP_TEST := "res://scenes/maps/map_test.tscn"
const ROUTE_1 := "res://scenes/maps/route_1.tscn"
const POKECENTER := "res://scenes/maps/pokecenter.tscn"

var failures := 0
var _base := ""
var _proj := ""
var editor: EditorMapas


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	_base = OS.get_temp_dir().path_join("nova_editor_mapas_ui_pestana_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(_base)
	var manager := NovaProjectManager.new()
	var ok := manager.create_project(_base, "PestanaMapas") == OK
	check(ok, "proyecto creado desde la plantilla")
	if ok:
		_proj = manager.project_path
		await _probar()
	_terminar()


func _terminar() -> void:
	if editor != null:
		editor.free()
		editor = null
	LectorTileset.vaciar_cache()
	get_tree().set_auto_accept_quit(true)
	_borrar_carpeta(_base)
	check(not DirAccess.dir_exists_absolute(_base), "carpeta temporal borrada")
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _probar() -> void:
	editor = (load(ESCENA) as PackedScene).instantiate() as EditorMapas
	add_child(editor)
	await get_tree().process_frame
	editor.abrir_proyecto(_proj)
	editor.ops.usar_papelera = false
	var sesion: SesionEditor = editor.sesion
	check(sesion != null and sesion.herramientas().size() == 8 and sesion.herramienta.id() == &"lapiz"
		and sesion.herramienta_por_id(&"puntero") is HerrEventoPuntero and sesion.herramienta_por_id(&"evento_lapiz") != null,
		"la pestaña crea la sesión con las 7 herramientas de pintar, el lápiz de eventos y el lápiz puesto")
	check(editor.lienzo != null and editor.lienzo.get_parent() == editor.zona_lienzo and not editor.lienzo.atajos_propios
		and editor.lienzo.sesion == sesion, "lienzo montado en la zona central (PanelHundido), con la sesión y sin atajos propios")
	check(editor.paleta != null and editor.paleta.get_parent() == editor.columna_derecha and editor.paleta.sesion == sesion,
		"paleta montada en la columna derecha, con la sesión")

	# --- Lista ---
	var lista := editor.lista
	var archivos := _archivos(lista.rutas_visibles())
	check(archivos == PackedStringArray(MAPAS_PLANTILLA), "lista: los 6 mapas de la plantilla (%s)" % ", ".join(archivos))
	check(lista.carpetas_visibles() == PackedStringArray(["Sin grupo"]), "lista: sin índice, todos en «Sin grupo»")
	lista.buscador.text = "emerald"
	lista.refrescar()
	check(lista.rutas_visibles().size() == 3, "buscador «emerald»: 3 mapas")
	lista.buscador.text = "nada_de_nada"
	lista.refrescar()
	check(lista.rutas_visibles().is_empty() and lista.carpetas_visibles().is_empty(), "buscador sin resultados: lista vacía")
	lista.buscador.text = ""
	lista.poner_vista(2)
	check(lista.carpetas_visibles() == PackedStringArray(["scenes/maps"]), "vista Carpetas: scenes/maps")
	lista.poner_vista(1)
	check(lista.carpetas_visibles() == PackedStringArray(["Sin sección"]), "vista Secciones: «Sin sección»")
	lista.poner_vista(0)
	check(lista.texto_de(MAP_TEST) == "◌ map_test", "mapa sin abrir: marca ◌")

	# --- Abrir y cambios sin guardar ---
	lista.elegir(MAP_TEST)
	check(_activo() == MAP_TEST, "clic en la lista abre map_test")
	check(lista.texto_de(MAP_TEST) == "● map_test", "mapa activo: «● map_test»")
	check(not editor.sin_mapa.visible, "con mapa abierto no se ve el aviso de «elige un mapa»")
	var m: MapaDoc = sesion.mapa
	var c := Vector2i(1, 1)
	var antes: Vector4i = m.celda(MapaDoc.PERMISOS, c)
	var despues := Vector4i(0, 1 - maxi(antes.y, 0), 3, 0)
	sesion.ejecutar(CmdPintar.desde_mapa(m, MapaDoc.PERMISOS, {c: despues}))
	check(m.sucio() and lista.texto_de(MAP_TEST) == "● map_test *", "tras pintar: «*» de sin guardar")
	check(not editor.boton_guardar.disabled and not editor.boton_deshacer.disabled, "barra: Guardar y Deshacer activos")

	var err: Error = editor.abrir_mapa(ROUTE_1)
	check(err == ERR_BUSY and editor.dialogo_cambio.visible, "cambiar de mapa con cambios pregunta")
	editor.resolver_cambio_mapa(&"cancelar")
	check(_activo() == MAP_TEST and m.sucio(), "cancelar: sigue en map_test con sus cambios")
	editor.abrir_mapa(ROUTE_1)
	editor.resolver_cambio_mapa(&"guardar")
	check(_activo() == ROUTE_1, "guardar y cambiar: route_1 activo")
	check(not sesion.abiertos[MAP_TEST].sucio() and lista.texto_de(MAP_TEST) == "○ map_test", "map_test guardado y abierto (○)")
	var relectura := MapaDoc.abrir(MAP_TEST, editor.proyecto)
	check(relectura.celda(MapaDoc.PERMISOS, c) == despues, "el cambio está en el archivo")

	# --- Ctrl+S ---
	var r1: MapaDoc = sesion.mapa
	var antes_r1: Vector4i = r1.celda(MapaDoc.PERMISOS, c)
	sesion.ejecutar(CmdPintar.desde_mapa(r1, MapaDoc.PERMISOS, {c: Vector4i(0, 1 - maxi(antes_r1.y, 0), 3, 0)}))
	check(r1.sucio(), "route_1 con cambios")
	get_viewport().gui_release_focus()
	editor._unhandled_key_input(_tecla(KEY_S, true))
	check(not r1.sucio(), "Ctrl+S guarda el mapa activo")
	sesion.deshacer()
	check(r1.sucio(), "deshacer tras guardar: vuelve a estar sucio")
	editor.atajo(_tecla(KEY_S, true, true))
	check(sesion.sucios().is_empty(), "Ctrl+Shift+S guarda todo")

	# --- Cambios en disco ---
	await get_tree().create_timer(1.1).timeout   # la fecha del archivo va en segundos
	var doc := TscnDocumento.leer(editor.proyecto.a_abs(ROUTE_1))
	var tam_nuevo: Vector2i = (doc.raiz().valor("map_size") as Vector2i) + Vector2i(1, 0)
	doc.raiz().poner("map_size", tam_nuevo)
	check(doc.guardar() == OK, "otro programa cambia route_1 en disco")
	editor.comprobar_disco(false)
	check((sesion.mapa as MapaDoc).ruta_res == ROUTE_1 and (sesion.mapa as MapaDoc).tamano == tam_nuevo,
		"route_1 sin cambios: se recarga sola (tamaño nuevo)")
	await get_tree().create_timer(1.1).timeout
	r1 = sesion.mapa
	sesion.ejecutar(CmdPintar.desde_mapa(r1, MapaDoc.PERMISOS, {c: Vector4i(0, 1 - maxi(r1.celda(MapaDoc.PERMISOS, c).y, 0), 3, 0)}))
	doc = TscnDocumento.leer(editor.proyecto.a_abs(ROUTE_1))
	doc.raiz().poner("map_size", tam_nuevo + Vector2i(1, 0))
	doc.guardar()
	editor.comprobar_disco(false)
	check(editor.dialogo_disco.visible, "con cambios en Nova y en disco: pregunta")
	editor.resolver_disco(&"recargar")
	check(not (sesion.mapa as MapaDoc).sucio() and (sesion.mapa as MapaDoc).tamano == tam_nuevo + Vector2i(1, 0),
		"recargar del disco: sin cambios y con lo del disco")

	# --- Crear ---
	var tileset_r1: String = (sesion.mapa as MapaDoc).capa("Bottom").tileset_ruta
	var nueva := editor.crear_mapa({"nombre": "Ruta Nueva", "carpeta": "res://scenes/maps", "grupo": "Rutas",
		"tileset": tileset_r1, "tamano": Vector2i(12, 9)})
	check(nueva == "res://scenes/maps/ruta_nueva.tscn" and FileAccess.file_exists(editor.proyecto.a_abs(nueva)), "crear: ruta_nueva.tscn")
	check(_activo() == nueva, "crear: el mapa nuevo queda abierto")
	var mn: MapaDoc = sesion.mapa
	check(mn != null and mn.error.is_empty() and mn.tamano == Vector2i(12, 9) and mn.capas.size() == 3,
		"crear: 12×9, capas Bottom/Middle/Top")
	check(mn != null and mn.permisos != null and mn.colision(Vector2i(11, 8)) == 0 and mn.elevacion(Vector2i(0, 0)) == 3,
		"crear: colisión pasable a elevación 3")
	check(editor.proyecto.es_mapa(nueva) and lista.rutas_visibles().size() == 7, "crear: la lista tiene 7 mapas")
	check(lista.carpetas_visibles() == PackedStringArray(["Rutas", "Sin grupo"]), "crear: grupo «Rutas» en la lista")
	var indice_txt := FileAccess.get_file_as_string(editor.proyecto.a_abs(ProyectoMapas.RUTA_INDICE))
	check(indice_txt.contains("\"Rutas\"") and indice_txt.contains(nueva), "crear: el índice lo guarda en «Rutas»")
	check(editor.crear_mapa({"nombre": "ruta_nueva", "tileset": tileset_r1}).is_empty(), "crear: nombre repetido, no")
	check(editor.ops.archivo_de("  Ruta-2 ¡x!") == "ruta_2_x", "crear: nombre de archivo limpio")

	# --- Copiar tiles ---
	check(editor.copiar_tiles_de(ROUTE_1) == OK, "copiar tiles de route_1 al mapa nuevo")
	var r1_disco := MapaDoc.abrir(ROUTE_1, editor.proyecto)
	var iguales := true
	for y in 9:
		for x in 12:
			var p := Vector2i(x, y)
			for capa in ["Bottom", "Middle", "Top", MapaDoc.PERMISOS]:
				if r1_disco.capa(capa) != null and mn.celda(capa, p) != r1_disco.celda(capa, p):
					iguales = false
	check(iguales and mn.sucio(), "copiar tiles: las celdas en común son las de route_1")
	sesion.deshacer()
	check(not mn.sucio() and mn.celda("Middle", Vector2i(0, 0)) == CapaDoc.VACIA, "copiar tiles se deshace")

	# --- Duplicar ---
	var copia := editor.duplicar_mapa(MAP_TEST, "map_test_copia")
	check(copia == "res://scenes/maps/map_test_copia.tscn", "duplicar: map_test_copia.tscn")
	var doc_copia := TscnDocumento.leer(editor.proyecto.a_abs(copia))
	var doc_orig := TscnDocumento.leer(editor.proyecto.a_abs(MAP_TEST))
	check(doc_copia.secciones[0].atributo("uid").is_empty(), "duplicar: sin el uid del original")
	check(doc_copia.raiz().nombre() == "MapTestCopia", "duplicar: raíz «MapTestCopia»")
	check(doc_copia.nodo("Middle").crudo("tile_map_data") == doc_orig.nodo("Middle").crudo("tile_map_data"), "duplicar: mismos tiles")
	check(_activo() == copia and lista.rutas_visibles().size() == 8, "duplicar: abierto y en la lista (8)")

	# --- Renombrar ---
	check(editor.renombrar_mapa(MAP_TEST, "pueblo_prueba") == OK, "renombrar map_test → pueblo_prueba")
	var pueblo := "res://scenes/maps/pueblo_prueba.tscn"
	check(not FileAccess.file_exists(editor.proyecto.a_abs(MAP_TEST)) and FileAccess.file_exists(editor.proyecto.a_abs(pueblo)),
		"renombrar: el archivo cambia de nombre")
	var txt_pc := editor.proyecto.leer_texto(POKECENTER)
	check(txt_pc.contains("target_map = \"%s\"" % pueblo) and not txt_pc.contains(MAP_TEST), "renombrar: warps de pokecenter apuntan al nuevo")
	var txt_r1 := editor.proyecto.leer_texto(ROUTE_1)
	check(txt_r1.contains("map = \"%s\"" % pueblo) and not txt_r1.contains(MAP_TEST), "renombrar: conexión de route_1 apunta al nuevo")
	check(not sesion.abiertos.has(MAP_TEST) and (sesion.mapa as MapaDoc).ruta_res == copia, "renombrar: el abierto con el nombre viejo se cierra")
	check(sesion.abiertos.has(ROUTE_1) and (sesion.abiertos[ROUTE_1] as MapaDoc).conexiones.size() > 0
		and (sesion.abiertos[ROUTE_1] as MapaDoc).conexiones[0].mapa == pueblo, "renombrar: route_1 abierto se recarga con la conexión nueva")
	check(_archivos(lista.rutas_visibles()).has("pueblo_prueba") and not _archivos(lista.rutas_visibles()).has("map_test"),
		"renombrar: la lista lo enseña con el nombre nuevo")
	var refs := editor.ops.referencias(pueblo)
	check(refs.has(POKECENTER) and refs.has(ROUTE_1), "referencias: pokecenter y route_1 nombran a pueblo_prueba")

	# --- Grupos ---
	editor._al_accion_lista(&"mover_grupo", pueblo, "Pueblos")
	check(lista.carpetas_visibles() == PackedStringArray(["Rutas", "Pueblos", "Sin grupo"]), "mover a grupo nuevo «Pueblos»")
	editor._al_accion_lista(&"borrar_grupo", "", "Pueblos")
	check(editor.proyecto.indice.nombres_grupos().has("Pueblos"), "un grupo con mapas no se borra")

	# --- Borrar ---
	editor.pedir_borrar(copia)
	check(editor.dialogo_borrar.visible, "borrar pide confirmación")
	editor.dialogo_borrar.hide()
	editor._confirmar_borrar()
	check(not FileAccess.file_exists(editor.proyecto.a_abs(copia)), "borrar: el archivo ya no está")
	check(not sesion.abiertos.has(copia) and lista.rutas_visibles().size() == 7, "borrar: cerrado y fuera de la lista (7)")
	check(not FileAccess.get_file_as_string(editor.proyecto.a_abs(ProyectoMapas.RUTA_INDICE)).contains(copia), "borrar: fuera del índice")

	# --- Barra de estado y pestañas ---
	editor.abrir_mapa(ROUTE_1)
	sesion.mover_cursor(Vector2i(2, 3))
	check(editor.estado_casilla.text.begins_with("Casilla 2, 3") and editor.estado_casilla.text.contains("col "),
		"barra de estado: casilla y colisión («%s»)" % editor.estado_casilla.text)
	editor.abrir_mapa("res://scenes/maps/emerald_town.tscn")
	sesion.mover_cursor(Vector2i(5, 5))
	check(editor.estado_casilla.text.contains("metatile 0x") and editor.estado_casilla.text.contains("MB_"),
		"barra de estado en emerald_town: metatile y comportamiento («%s»)" % editor.estado_casilla.text)
	check(editor.pestanas.tab_count == 7, "7 pestañas internas")
	editor.atajo(_tecla(KEY_2, true))
	check(editor.pestanas.current_tab == 1 and sesion.modo == 2 and editor.zona_lienzo.visible
		and editor.inspector.visible and not editor.paleta.visible, "Ctrl+2: pestaña Eventos (lienzo e inspector) y modo EVENTOS")
	editor.poner_pestana(0)
	check(sesion.modo == 0 and editor.zona_lienzo.visible, "vuelta a Mapa")
	check(editor.estado_mensaje.text != "", "barra de estado: mensaje de la sesión («%s»)" % editor.estado_mensaje.text)

	# --- Cerrar con cambios ---
	var et: MapaDoc = sesion.mapa
	sesion.ejecutar(CmdPintar.desde_mapa(et, MapaDoc.PERMISOS, {c: Vector4i(0, 1 - maxi(et.celda(MapaDoc.PERMISOS, c).y, 0), 3, 0)}))
	editor._notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	check(editor.dialogo_cierre.visible, "cerrar Nova con cambios pregunta")
	editor.resolver_cierre(&"cancelar")
	check(not editor.dialogo_cierre.visible and et.sucio(), "cancelar el cierre: los cambios siguen")


func _activo() -> String:
	var m := editor.sesion.mapa
	return m.ruta_res if m != null else ""


func _archivos(rutas: PackedStringArray) -> PackedStringArray:
	var res := PackedStringArray()
	for r in rutas:
		res.append(r.get_file().get_basename())
	res.sort()
	return res


func _tecla(codigo: Key, ctrl: bool, shift: bool = false) -> InputEventKey:
	var k := InputEventKey.new()
	k.keycode = codigo
	k.pressed = true
	k.ctrl_pressed = ctrl
	k.shift_pressed = shift
	return k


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
