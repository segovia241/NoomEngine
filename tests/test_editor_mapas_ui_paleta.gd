extends Node
## Editor de mapas, fase 1B: la paleta (ui/paleta/) con una SesionEditor sobre un proyecto nuevo.
##   - emerald_town (tileset de metatiles pokeemerald_general_petalburg): cada metatile del
##     catálogo en su casilla (primario, separación, secundario) y su imagen = abajo + arriba del
##     catálogo; selección simple y rectangular (por API y con eventos de ratón), ids, colisión y
##     elevación sugeridas frente al catálogo; el rectángulo no cruza al secundario; búsqueda por
##     id, etiqueta y comportamiento; ratón encima; «pintar colisión sugerida»; selección que
##     llega de la sesión; zoom;
##   - pestaña Colisión: modo COLISION, permisos (clic, SpinBox, de fuera) con el TileSet de
##     permisos;
##   - modo capa: celdas de una capa (Middle en emerald_town; Buildings de 8 px en map_test) y
##     la opción «capa_activa».
##   timeout 900 godot --headless --path . res://tests/test_editor_mapas_ui_paleta.tscn
## Con ventana y `-- --captura=<archivo.png>` además guarda una captura de la paleta.

const TOWN := "res://scenes/maps/emerald_town.tscn"
const MAP_TEST := "res://scenes/maps/map_test.tscn"

var failures := 0
var _base := ""
var _captura := ""


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--captura="):
			_captura = a.trim_prefix("--captura=")
	_base = OS.get_temp_dir().path_join("nova_editor_mapas_ui_paleta_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(_base)
	var manager := NovaProjectManager.new()
	var creado := manager.create_project(_base, "Paleta")
	check(creado == OK, "proyecto creado")
	if creado != OK:
		_terminar()
		return
	var proyecto := ProyectoMapas.abrir(manager.project_path)
	check(proyecto.error.is_empty(), "ProyectoMapas abierto")
	LectorTileset.vaciar_cache()

	var fondo := ColorRect.new()
	fondo.color = NovaEstilo.FONDO
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)
	var marco := PanelContainer.new()
	marco.position = Vector2(8, 8)
	marco.size = Vector2(380, 1000)
	add_child(marco)
	var sesion := SesionEditor.new(proyecto)
	var paleta := PaletaMetatiles.new()
	marco.add_child(paleta)
	paleta.conectar(sesion)
	check(paleta.mapa == null and paleta.etiqueta_tileset.text != "", "sin mapa: paleta vacía")

	check(sesion.abrir_mapa(TOWN) == OK, "emerald_town abierto en la sesión")
	await get_tree().process_frame
	_metatiles(sesion, paleta)
	_colision(sesion, paleta)
	_modo_capa(sesion, paleta)
	await _capturar(sesion, paleta)
	_map_test(sesion, paleta)
	paleta.conectar(null)
	_terminar()


# ---------------------------------------------------------------------------------------------

func _metatiles(sesion: SesionEditor, paleta: PaletaMetatiles) -> void:
	print("— Metatiles (emerald_town)")
	var mapa := sesion.mapa
	var cat := mapa.tileset_metatiles.catalogo()
	var rej := paleta.rejilla
	check(paleta.mapa == mapa and rej.es_metatiles, "la paleta enseña los metatiles del mapa activo")
	check(paleta.etiqueta_tileset.text.contains("general_petalburg"), "título: %s" % paleta.etiqueta_tileset.text)
	var ids := cat.ids()
	var prim := 0
	var sec := 0
	for id in ids:
		if cat.es_primario(id):
			prim += 1
		else:
			sec += 1
	check(prim > 0 and sec > 0, "el catálogo tiene primario (%d) y secundario (%d)" % [prim, sec])

	# Cada id en su casilla y de vuelta.
	var bien := true
	for id in ids:
		var p := rej.posicion_de(id)
		if p.x < 0 or rej.elemento(p) != id or rej.id_en(p) != id:
			bien = false
			print("    id 0x%03X en %s -> %s" % [id, p, rej.elemento(p)])
			break
		if cat.es_primario(id) and p != Vector2i(id % 8, id / 8):
			bien = false
			break
		if not cat.es_primario(id) and p != Vector2i((id - 0x200) % 8, rej.fila_secundario + (id - 0x200) / 8):
			bien = false
			break
	check(bien, "los %d metatiles del catálogo, cada uno en su casilla (8 por fila, como Porymap)" % ids.size())
	var max_prim := 0
	for id in ids:
		if cat.es_primario(id):
			max_prim = maxi(max_prim, id)
	check(rej.fila_secundario == max_prim / 8 + 2, "el secundario empieza tras una fila de separación (fila %d)" % rej.fila_secundario)
	check(rej.id_en(Vector2i(0, rej.fila_secundario - 1)) == -1, "la fila de separación no tiene id")

	# Imagen de la rejilla = abajo + arriba del catálogo.
	var img: Image = rej._textura.get_image()
	var t := mapa.tileset_metatiles.tam_tile
	check(img.get_size() == rej.tam_rejilla * t, "la imagen de la rejilla mide %s" % img.get_size())
	var muestras: Array[int] = [ids[0], ids[ids.size() / 3], ids[ids.size() - 1]]
	for id in ids:
		if mapa.tileset_metatiles.animacion(cat.abajo(id).x, Vector2i(cat.abajo(id).y, cat.abajo(id).z)).size() > 0:
			muestras.append(id)
			break
	for id in ids:
		if cat.arriba(id) != CapaDoc.VACIA:
			muestras.append(id)
			break
	for id in muestras:
		var esperada := _componer(mapa.tileset_metatiles, cat, id)
		var trozo := img.get_region(Rect2i(rej.posicion_de(id) * t, t))
		check(trozo.get_data() == esperada.get_data(), "imagen de 0x%03X = abajo %s + arriba %s" % [id, cat.abajo(id), cat.arriba(id)])

	# Selección inicial.
	var s := sesion.seleccion
	check(s != null and s.tipo == SeleccionMetatiles.Tipo.BLOQUES and s.tam == Vector2i.ONE and s.bloques[0].metatile == ids[0],
		"al abrir, el primer metatile elegido en la sesión")

	# Selección simple.
	var id_hierba := -1
	for id in ids:
		if cat.comportamiento(id) == RpgConst.MB_TALL_GRASS:
			id_hierba = id
			break
	check(id_hierba >= 0, "hay hierba alta en el tileset (0x%03X)" % id_hierba)
	check(paleta.seleccionar_id(id_hierba), "seleccionar_id")
	s = sesion.seleccion
	check(s.tipo == SeleccionMetatiles.Tipo.BLOQUES and s.tam == Vector2i.ONE and s.bloques.size() == 1, "selección simple 1×1")
	var b := s.bloques[0]
	check(b.metatile == id_hierba and b.colision == cat.colision(id_hierba) and b.elevacion == cat.elevacion(id_hierba),
		"bloque 0x%03X con colisión %d y elevación %d del catálogo" % [b.metatile, b.colision, b.elevacion])
	check(s.con_permisos == true, "con «pintar colisión sugerida» la selección lleva permisos")
	check(paleta.etiqueta_seleccion.text.contains("MB_TALL_GRASS"), "la etiqueta de la selección: %s" % paleta.etiqueta_seleccion.text)
	check(rej.rect() == Rect2i(rej.posicion_de(id_hierba), Vector2i.ONE), "marcado en la rejilla")

	# Selección rectangular en el primario.
	paleta.seleccionar_rect(Rect2i(Vector2i(2, 3), Vector2i(3, 2)))
	s = sesion.seleccion
	check(s.tam == Vector2i(3, 2) and s.bloques.size() == 6, "rectángulo 3×2: 6 bloques")
	var ids_ok := true
	for y in 2:
		for x in 3:
			var esperado := (3 + y) * 8 + 2 + x
			var bl := s.bloques[y * 3 + x]
			if bl.metatile != esperado or not cat.existe(esperado) or bl.colision != cat.colision(esperado) or bl.elevacion != cat.elevacion(esperado):
				ids_ok = false
	check(ids_ok, "ids fila a fila (0x1A, 0x1B, 0x1C, 0x22…) con su colisión del catálogo")

	# Rectángulo en el secundario, y que no cruza la separación.
	var p0 := rej.posicion_de(0x200)
	if p0.x >= 0:
		paleta.seleccionar_rect(Rect2i(p0, Vector2i(2, 2)))
		s = sesion.seleccion
		check(s.bloques[0].metatile == 0x200 and s.bloques[1].metatile == 0x201 and s.bloques[2].metatile == 0x208,
			"rectángulo en el secundario: 0x200, 0x201, 0x208…")
	paleta.seleccionar_rect(Rect2i(Vector2i(0, rej.fila_secundario - 2), Vector2i(2, 4)))
	s = sesion.seleccion
	var todos_prim := true
	for bl in s.bloques:
		todos_prim = todos_prim and bl.metatile < 0x200
	check(s.tam == Vector2i(2, 1) and todos_prim, "un rectángulo del primario no cruza al secundario (%s)" % s.tam)

	# Con el ratón: pulsar, arrastrar, soltar.
	var tc := rej.tam_casilla()
	var senalado: Array[String] = []
	paleta.elemento_senalado.connect(func(tx: String) -> void: senalado.append(tx))
	_raton(rej, Vector2(1.5, 1.5) * tc, true)
	_mover(rej, Vector2(3.5, 2.5) * tc)
	_raton(rej, Vector2(3.5, 2.5) * tc, false)
	s = sesion.seleccion
	check(s.tam == Vector2i(3, 2) and s.bloques[0].metatile == 9 and s.bloques[5].metatile == 2 * 8 + 3,
		"arrastrar con el ratón de (1, 1) a (3, 2): 3×2 desde 0x009")
	check(not senalado.is_empty() and senalado[-1].begins_with("0x013"), "pasar el ratón señala el metatile: %s" % [senalado[-1] if not senalado.is_empty() else ""])
	check(paleta.etiqueta_senalado.text.contains("col ") and paleta.etiqueta_senalado.text.contains("MB_"), "texto de ratón: %s" % paleta.etiqueta_senalado.text)

	# «Pintar colisión sugerida».
	paleta.casilla_sugerida.button_pressed = false
	check(sesion.opcion(&"pintar_colision_sugerida") == false and sesion.seleccion.con_permisos == false,
		"desmarcar «pintar colisión sugerida»: opción y selección sin permisos")
	sesion.poner_opcion(&"pintar_colision_sugerida", true)
	check(paleta.casilla_sugerida.button_pressed and sesion.seleccion.con_permisos, "la opción de la sesión vuelve a la casilla")

	# Búsqueda.
	var hallados := paleta.buscar("0x%x" % id_hierba)
	check(id_hierba in hallados, "buscar «0x%x» encuentra el id" % id_hierba)
	var n_hierba := 0
	for id in ids:
		if cat.comportamiento(id) == RpgConst.MB_TALL_GRASS:
			n_hierba += 1
	hallados = paleta.buscar("tall_grass")
	var solo_hierba := true
	for id in hallados:
		solo_hierba = solo_hierba and (cat.comportamiento(id) == RpgConst.MB_TALL_GRASS or "tall_grass" in cat.etiqueta(id).to_lower())
	check(hallados.size() >= n_hierba and solo_hierba and rej.hay_busqueda(), "buscar «tall_grass»: %d (comportamiento MB_TALL_GRASS)" % hallados.size())
	var etiquetado := -1
	for id in ids:
		if not cat.etiqueta(id).is_empty():
			etiquetado = id
			break
	if etiquetado >= 0:
		hallados = paleta.buscar(cat.etiqueta(etiquetado).to_upper())
		check(etiquetado in hallados, "buscar por etiqueta «%s»" % cat.etiqueta(etiquetado))
	paleta.buscar("tall_grass")
	paleta.buscador.text_submitted.emit(paleta.buscador.text)
	check(sesion.seleccion.bloques[0].metatile == paleta.buscar("tall_grass")[0], "Intro elige la primera coincidencia")
	paleta.buscar("")
	check(not rej.hay_busqueda(), "buscar vacío quita el resaltado")

	# Selección que llega de fuera (cuentagotas del mapa).
	var fuera := SeleccionMetatiles.new()
	fuera.tam = Vector2i(2, 1)
	var bl_fuera: Array[Bloque] = [Bloque.crear(0x10, 1, 3), Bloque.crear(0x11, 0, 3)]
	fuera.bloques = bl_fuera
	sesion.poner_seleccion(fuera)
	check(rej.rect() == Rect2i(Vector2i(0, 2), Vector2i(2, 1)), "una selección de fuera seguida en la paleta se marca")
	check(paleta.vista.seleccion == fuera, "la vista previa enseña la selección de fuera")
	var suelta := SeleccionMetatiles.new()
	suelta.tam = Vector2i(2, 1)
	var bl_suelta: Array[Bloque] = [Bloque.crear(0x10), Bloque.crear(0x30)]
	suelta.bloques = bl_suelta
	sesion.poner_seleccion(suelta)
	check(rej.rect() == Rect2i(), "una selección de fuera no seguida no se marca")

	# Zoom.
	paleta.poner_zoom(3.0)
	check(is_equal_approx(rej.zoom, 3.0) and rej.custom_minimum_size == Vector2(rej.tam_rejilla * t) * 3.0, "zoom 300 %%: %s" % rej.custom_minimum_size)
	var ctrl_rueda := InputEventMouseButton.new()
	ctrl_rueda.button_index = MOUSE_BUTTON_WHEEL_DOWN
	ctrl_rueda.pressed = true
	ctrl_rueda.ctrl_pressed = true
	rej._gui_input(ctrl_rueda)
	check(is_equal_approx(rej.zoom, 2.5), "Ctrl + rueda aleja (%.1f)" % rej.zoom)
	paleta.poner_zoom(2.0)


func _colision(sesion: SesionEditor, paleta: PaletaMetatiles) -> void:
	print("— Colisión")
	paleta.ir_a_pestana(PaletaMetatiles.PESTANA_COLISION)
	check(sesion.modo == SesionEditor.Modo.COLISION, "la pestaña Colisión pone el modo COLISION")
	check(paleta.pagina_colision.visible and not paleta.pagina_metatiles.visible, "se ve la página de colisión")
	var s := sesion.seleccion
	check(s.tipo == SeleccionMetatiles.Tipo.PERMISOS and s.permiso == Vector2i(0, 3), "selección de permiso por defecto (pasable, elevación 3)")
	check(paleta._im_permisos != null and paleta._im_permisos.lector.ruta_res == "res://data/tilesets/permissions.tres",
		"imagen del TileSet de permisos del mapa")
	paleta.selector_permisos.elegir(Vector2i(1, 4))
	check(sesion.seleccion.permiso == Vector2i(1, 4), "elegir (bloqueado, 4)")
	check(int(paleta.spin_colision.value) == 1 and int(paleta.spin_elevacion.value) == 4, "los SpinBox siguen al selector")
	# Clic en (pasable, 15).
	var sp := paleta.selector_permisos
	var t := sp.tam_casilla()
	var punto := Vector2(sp.ANCHO_NOMBRES + 0.5 * t, sp.ALTO_CABECERA + 15.5 * t)
	check(sp.permiso_en(punto) == Vector2i(0, 15), "píxel → permiso")
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.position = punto
	sp._gui_input(ev)
	check(sesion.seleccion.permiso == Vector2i(0, 15), "clic en (pasable, multinivel)")
	paleta.spin_colision.value = 1
	check(sesion.seleccion.permiso == Vector2i(1, 15), "SpinBox de colisión → (1, 15)")
	paleta.spin_elevacion.value = 1
	check(sesion.seleccion.permiso == Vector2i(1, 1) and paleta.etiqueta_permiso.text.contains("Agua"), "SpinBox de elevación → (1, 1): %s" % paleta.etiqueta_permiso.text)
	paleta.deslizador_opacidad.value = 0.8
	check(is_equal_approx(float(sesion.opcion(&"opacidad_colision")), 0.8), "opacidad de la colisión a la sesión")
	sesion.poner_seleccion(SeleccionMetatiles.de_permiso(0, 1))
	check(sp.permiso == Vector2i(0, 1) and int(paleta.spin_elevacion.value) == 1, "un permiso de fuera (cuentagotas) se marca")
	sesion.poner_modo(SesionEditor.Modo.MAPA)
	check(paleta.pestanas.current_tab == PaletaMetatiles.PESTANA_METATILES and sesion.seleccion.tipo == SeleccionMetatiles.Tipo.BLOQUES,
		"modo MAPA desde fuera: pestaña Metatiles y vuelve su selección de bloques")
	sesion.poner_modo(SesionEditor.Modo.COLISION)
	check(paleta.pestanas.current_tab == PaletaMetatiles.PESTANA_COLISION and sesion.seleccion.permiso == Vector2i(0, 1),
		"modo COLISION desde fuera: pestaña Colisión y su permiso")
	sesion.poner_modo(SesionEditor.Modo.MAPA)


func _modo_capa(sesion: SesionEditor, paleta: PaletaMetatiles) -> void:
	print("— Modo capa (emerald_town)")
	var capas: Array[String] = []
	for i in paleta.selector_capa.item_count:
		capas.append(String(paleta.selector_capa.get_item_metadata(i)))
	check(capas == ["", "Bottom", "Middle", "Top"], "capas de destino: metatiles + %s" % [capas.slice(1)])
	paleta.mostrar_capa("Middle")
	check(sesion.opcion(&"capa_activa") == "Middle" and not paleta.rejilla.es_metatiles, "capa Middle: opción capa_activa y atlas")
	var lector := sesion.mapa.capa("Middle").tileset
	var s := sesion.seleccion
	check(s.tipo == SeleccionMetatiles.Tipo.CELDAS and s.capa == "Middle" and s.celdas.size() == 1
		and Vector2i(s.celdas[0].y, s.celdas[0].z) in lector.tiles(s.celdas[0].x), "selección de una celda de Middle que existe: %s" % [s.celdas])
	var fuente := paleta.rejilla.fuente
	paleta.seleccionar_rect(Rect2i(Vector2i(1, 1), Vector2i(2, 2)))
	s = sesion.seleccion
	var esperadas: Array[Vector4i] = [Vector4i(fuente, 1, 1, 0), Vector4i(fuente, 2, 1, 0), Vector4i(fuente, 1, 2, 0), Vector4i(fuente, 2, 2, 0)]
	check(s.tam == Vector2i(2, 2) and s.celdas == esperadas,
		"rectángulo 2×2 de celdas de la fuente %d" % fuente)
	check(paleta.fila_fuente.visible and paleta.selector_fuente.item_count == lector.fuentes().size(), "selector de fuente (%d)" % paleta.selector_fuente.item_count)
	sesion.poner_opcion(&"capa_activa", "")
	check(paleta.rejilla.es_metatiles and sesion.seleccion.tipo == SeleccionMetatiles.Tipo.BLOQUES, "capa_activa «» desde fuera: vuelve a metatiles")


func _map_test(sesion: SesionEditor, paleta: PaletaMetatiles) -> void:
	print("— Por capas (map_test)")
	check(sesion.abrir_mapa(MAP_TEST) == OK, "map_test abierto")
	var mapa := sesion.mapa
	check(paleta.mapa == mapa and not paleta.rejilla.es_metatiles, "map_test: paleta de atlas")
	var capas: Array[String] = []
	for i in paleta.selector_capa.item_count:
		capas.append(String(paleta.selector_capa.get_item_metadata(i)))
	check(capas == ["Bottom", "Middle", "Buildings", "Top"], "sin metatiles: solo capas %s" % [capas])
	check(sesion.opcion(&"capa_activa") == "Bottom", "capa de destino por defecto: la primera")
	paleta.selector_capa.select(2)
	paleta.selector_capa.item_selected.emit(2)
	var lector := mapa.capa("Buildings").tileset
	check(sesion.opcion(&"capa_activa") == "Buildings" and paleta.rejilla.imagenes.tam() == lector.tam_tile,
		"Buildings elegida desde el desplegable (tiles de %s)" % lector.tam_tile)
	var s := sesion.seleccion
	check(s.tipo == SeleccionMetatiles.Tipo.CELDAS and s.capa == "Buildings", "selección de celdas de Buildings")
	var tiles := lector.tiles(paleta.rejilla.fuente)
	var ultimo: Vector2i = tiles[-1]
	paleta.seleccionar_rect(Rect2i(ultimo, Vector2i.ONE))
	check(sesion.seleccion.celdas[0] == Vector4i(paleta.rejilla.fuente, ultimo.x, ultimo.y, 0), "el último tile del atlas: %s" % ultimo)
	check(paleta.etiqueta_tileset.text.contains("Buildings"), "título: %s" % paleta.etiqueta_tileset.text)
	sesion.activar(TOWN)
	check(paleta.mapa == sesion.mapa and paleta.rejilla.es_metatiles and sesion.opcion(&"capa_activa") == "",
		"volver a emerald_town: «Buildings» no existe, vuelve a metatiles")


# ---------------------------------------------------------------------------------------------

func _componer(lector: LectorTileset, cat: CatalogoMetatiles, id: int) -> Image:
	var t := lector.tam_tile
	var img := Image.create_empty(t.x, t.y, false, Image.FORMAT_RGBA8)
	for celda: Vector4i in [cat.abajo(id), cat.arriba(id)]:
		if celda == CapaDoc.VACIA:
			continue
		var fuente := lector.textura(celda.x).get_image()
		fuente.convert(Image.FORMAT_RGBA8)
		var r := lector.region(celda.x, Vector2i(celda.y, celda.z))
		img.blend_rect(fuente, Rect2i(r.position, t), Vector2i.ZERO)
	return img


func _raton(c: Control, pos: Vector2, pulsado: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = pulsado
	ev.position = pos
	c._gui_input(ev)


func _mover(c: Control, pos: Vector2) -> void:
	var ev := InputEventMouseMotion.new()
	ev.position = pos
	c._gui_input(ev)


## Con ventana y --captura=<png>: la paleta de general_petalburg con una selección 3×2.
func _capturar(sesion: SesionEditor, paleta: PaletaMetatiles) -> void:
	if _captura.is_empty() or DisplayServer.get_name() == "headless":
		return
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	get_window().size = Vector2i(400, 1020)
	paleta.ir_a_pestana(PaletaMetatiles.PESTANA_METATILES)
	paleta.seleccionar_rect(Rect2i(Vector2i(0, 1), Vector2i(3, 2)))
	paleta.desplazamiento.scroll_vertical = 0
	(paleta.get_parent() as Control).size = Vector2(384, 1004)   # un PanelContainer no encoge solo
	for i in 6:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	check(img.save_png(_captura) == OK, "captura guardada en " + _captura)
	paleta.ir_a_pestana(PaletaMetatiles.PESTANA_COLISION)
	for i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var ruta2 := _captura.get_basename() + "_colision.png"
	check(get_viewport().get_texture().get_image().save_png(ruta2) == OK, "captura guardada en " + ruta2)
	paleta.ir_a_pestana(PaletaMetatiles.PESTANA_METATILES)


func _terminar() -> void:
	LectorTileset.vaciar_cache()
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
