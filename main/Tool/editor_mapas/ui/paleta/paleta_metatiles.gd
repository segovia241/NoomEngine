class_name PaletaMetatiles
extends VBoxContainer
## Paleta de la pestaña Mapa del editor de mapas (docs/EDITOR_MAPAS_DISENO.md, 4.2; B1, B2 y C1
## de Porymap). Arriba, el tileset y la selección actual con su vista previa; debajo, dos
## pestañas:
##   - «Metatiles»: con un tileset de metatiles, todos sus metatiles compuestos (primario y, tras
##     la separación, secundario), y además un selector de capa para pintar celdas sueltas de una
##     capa (modo capa); con un tileset por capas, el selector de capa de destino y el atlas de
##     esa capa (con su fuente). Buscar por id o etiqueta, zoom, información al pasar el ratón y
##     «Pintar colisión sugerida».
##   - «Colisión»: el selector de permisos (pasable / bloqueado × elevación), dos SpinBox y la
##     opacidad de la colisión.
## Pulsar elige uno; arrastrar, un rectángulo (SeleccionMetatiles). La selección va a la sesión
## (SesionEditor.poner_seleccion) y la que llega de fuera (cuentagotas) se enseña aquí.
## La capa elegida es la opción «capa_activa» de la sesión ("" = modo metatile). Cambiar de
## pestaña cambia el modo (MAPA / COLISION) y al revés.
##
## Uso (1D): `var paleta := PaletaMetatiles.new(); panel.add_child(paleta); paleta.conectar(sesion)`.

const ImagenesTileset := preload("res://main/Tool/editor_mapas/ui/paleta/imagenes_tileset.gd")
const RejillaPaleta := preload("res://main/Tool/editor_mapas/ui/paleta/rejilla_paleta.gd")
const SelectorPermisos := preload("res://main/Tool/editor_mapas/ui/paleta/selector_permisos.gd")
const VistaSeleccion := preload("res://main/Tool/editor_mapas/ui/paleta/vista_seleccion.gd")

## Texto de lo que hay bajo el ratón (para la barra de estado); "" al salir.
signal elemento_senalado(texto: String)

const PESTANA_METATILES := 0
const PESTANA_COLISION := 1
const PERMISOS_DEFECTO := "res://data/tilesets/permissions.tres"
const ZOOM_DEFECTO := 2.0

var sesion: SesionEditor
var mapa: MapaDoc

# Nodos (públicos para las pruebas y para 1D).
var etiqueta_tileset: Label
var vista: VistaSeleccion
var etiqueta_seleccion: Label
var pestanas: TabBar
var pagina_metatiles: VBoxContainer
var pagina_colision: VBoxContainer
var selector_capa: OptionButton
var fila_fuente: NovaFilaCampo
var selector_fuente: OptionButton
var fila_busqueda: HBoxContainer
var buscador: LineEdit
var boton_primario: Button
var boton_secundario: Button
var etiqueta_busqueda: Label
var desplazamiento: ScrollContainer
var rejilla: RejillaPaleta
var etiqueta_senalado: Label
var deslizador_zoom: HSlider
var etiqueta_zoom: Label
var casilla_sugerida: CheckBox
var selector_permisos: SelectorPermisos
var spin_colision: SpinBox
var spin_elevacion: SpinBox
var deslizador_opacidad: HSlider
var etiqueta_permiso: Label

var _im_metatiles: ImagenesTileset
var _im_capa: ImagenesTileset
var _im_permisos: ImagenesTileset
var _capa: String = ""                 # capa que enseña la pestaña Metatiles ("" = metatiles)
var _fuente_por_capa: Dictionary = {}  # ruta de capa -> fuente elegida
var _sel_pintar: SeleccionMetatiles    # la última de la pestaña Metatiles (bloques o celdas)
var _sel_permiso: SeleccionMetatiles   # la última de la pestaña Colisión
var _poniendo: bool = false            # la selección que vuelve de la sesión es la nuestra
var _coincidencias: PackedInt32Array = PackedInt32Array()

static var _nombres_mb: Dictionary = {}


func _init() -> void:
	name = "PaletaMetatiles"
	add_theme_constant_override("separation", 8)
	_armar()
	_sel_permiso = SeleccionMetatiles.de_permiso(0, 3)
	mostrar_mapa(null)


# ---------------------------------------------------------------------------------------------
# API
# ---------------------------------------------------------------------------------------------

## Engancha la paleta a la sesión de la pestaña (y enseña su mapa activo).
func conectar(s: SesionEditor) -> void:
	if sesion != null:
		for par in _conexiones():
			if sesion.is_connected(par[0], par[1]):
				sesion.disconnect(par[0], par[1])
	sesion = s
	if sesion == null:
		mostrar_mapa(null)
		return
	for par in _conexiones():
		sesion.connect(par[0], par[1])
	casilla_sugerida.set_pressed_no_signal(bool(sesion.opcion(&"pintar_colision_sugerida")))
	deslizador_opacidad.set_value_no_signal(float(sesion.opcion(&"opacidad_colision")))
	mostrar_mapa(sesion.mapa)
	_al_modo_cambiado(sesion.modo)


## Enseña el tileset de un mapa (null = nada). Lo llama la sesión al activar un mapa.
func mostrar_mapa(m: MapaDoc) -> void:
	mapa = m
	_im_metatiles = null
	_im_capa = null
	_im_permisos = null
	_fuente_por_capa.clear()
	selector_capa.clear()
	if m == null:
		etiqueta_tileset.text = "Sin mapa abierto"
		_capa = ""
		rejilla.poner_metatiles(null)
		selector_permisos.poner_imagenes(null)
		selector_capa.disabled = true
		vista.poner(null, null)
		etiqueta_seleccion.text = ""
		_actualizar_controles()
		return
	selector_capa.disabled = false
	if m.es_de_metatiles():
		_im_metatiles = ImagenesTileset.de(m.tileset_metatiles)
		selector_capa.add_item("Metatiles (B · M · T)")
		selector_capa.set_item_metadata(selector_capa.item_count - 1, "")
	for capa in m.capas:
		if capa.tileset == null or capa.instanciada or not capa.tileset.error.is_empty():
			continue
		selector_capa.add_item("%s · %s" % [capa.nombre, capa.tileset.ruta_res.get_file().get_basename()])
		selector_capa.set_item_metadata(selector_capa.item_count - 1, capa.ruta)
	var lector_permisos: LectorTileset = null
	if m.permisos != null and m.permisos.tileset != null and m.permisos.tileset.error.is_empty():
		lector_permisos = m.permisos.tileset
	elif m.proyecto != null and m.proyecto.existe(PERMISOS_DEFECTO):
		var l := m.proyecto.tileset(PERMISOS_DEFECTO)
		if l.error.is_empty():
			lector_permisos = l
	_im_permisos = ImagenesTileset.de(lector_permisos) if lector_permisos != null else null
	selector_permisos.poner_imagenes(_im_permisos)
	_sel_pintar = null
	var capa_pedida: String = _capa
	if sesion != null:
		capa_pedida = String(sesion.opcion(&"capa_activa"))
	mostrar_capa(capa_pedida, false)
	# La selección de la sesión (si ya había una del mapa) manda; si no, el primero de la paleta.
	if sesion != null and sesion.seleccion != null and _encaja(sesion.seleccion):
		_marcar_desde(sesion.seleccion)
		_mostrar_seleccion(sesion.seleccion)
	else:
		_elegir_primero()
	_mostrar_seleccion(_sel_permiso if pestanas.current_tab == PESTANA_COLISION else _sel_pintar)


## Cambia la capa de la pestaña Metatiles ("" = metatiles compuestos). Si la capa no vale, la
## primera que valga. Pone la opción «capa_activa» de la sesión. `elegir`: si la capa cambia,
## elige lo primero de la paleta (y lo manda a la sesión).
func mostrar_capa(ruta: String, elegir: bool = true) -> void:
	var valida := _indice_capa(ruta) >= 0
	if not valida:
		ruta = String(selector_capa.get_item_metadata(0)) if selector_capa.item_count > 0 else ""
	var cambia := ruta != _capa
	_capa = ruta
	var i := _indice_capa(ruta)
	if i >= 0:
		selector_capa.select(i)
	if ruta.is_empty():
		rejilla.poner_metatiles(_im_metatiles)
		var lt := mapa.tileset_metatiles if mapa != null else null
		etiqueta_tileset.text = "Tileset: " + (lt.ruta_res.get_file().get_basename() if lt != null else "—")
		_im_capa = null
	elif mapa != null:
		var capa := mapa.capa(ruta)
		_im_capa = ImagenesTileset.de(capa.tileset)
		etiqueta_tileset.text = "Tileset: %s (capa %s)" % [capa.tileset.ruta_res.get_file().get_basename(), capa.nombre]
		selector_fuente.clear()
		for f in capa.tileset.fuentes():
			var nombre := capa.tileset.nombre_fuente(f)
			selector_fuente.add_item("%d · %s" % [f, nombre if not nombre.is_empty() else "fuente"], f)
		var fuente: int = _fuente_por_capa.get(ruta, capa.tileset.fuentes()[0] if not capa.tileset.fuentes().is_empty() else 0)
		_poner_fuente(fuente, false)
	buscador.text = ""
	_buscar("")
	_actualizar_controles()
	if sesion != null and String(sesion.opcion(&"capa_activa")) != ruta:
		sesion.poner_opcion(&"capa_activa", ruta)
	if elegir and cambia and mapa != null:
		_elegir_primero()


## Elige un rectángulo de la rejilla (en casillas de la rejilla) como si se arrastrara.
func seleccionar_rect(r: Rect2i) -> void:
	rejilla.elegir(r)


## Elige un metatile por id (modo metatile). false si no está en la paleta.
func seleccionar_id(id: int) -> bool:
	var p := rejilla.posicion_de(id) if rejilla.es_metatiles else Vector2i(-1, -1)
	if p.x < 0:
		return false
	rejilla.elegir(Rect2i(p, Vector2i.ONE))
	ir_a(p)
	return true


## Busca por id (hexadecimal: «0x61», «61») o por etiqueta o comportamiento («hierba»,
## «TALL_GRASS»); resalta lo que coincide y devuelve los ids.
func buscar(texto: String) -> PackedInt32Array:
	buscador.text = texto
	_buscar(texto)
	return _coincidencias


func zoom() -> float:
	return rejilla.zoom


func poner_zoom(z: float) -> void:
	deslizador_zoom.value = z


func ir_a_pestana(i: int) -> void:
	pestanas.current_tab = i


## Desplaza la vista para que se vea la casilla de la rejilla.
func ir_a(p: Vector2i) -> void:
	var t := rejilla.tam_casilla()
	desplazamiento.scroll_vertical = maxi(0, int(p.y * t.y - desplazamiento.size.y * 0.4))


## Texto de un metatile: «0x061 · MB_TALL_GRASS · col 0 elev 3 · etiqueta».
func texto_metatile(id: int) -> String:
	if _im_metatiles == null or not _im_metatiles.catalogo.existe(id):
		return "0x%03X" % id if id >= 0 else ""
	var cat := _im_metatiles.catalogo
	var partes := PackedStringArray(["0x%03X" % id, "primario" if cat.es_primario(id) else "secundario",
		nombre_comportamiento(cat.comportamiento(id)),
		"col %d elev %d" % [cat.colision(id), cat.elevacion(id)]])
	var et := cat.etiqueta(id)
	if not et.is_empty():
		partes.append(et)
	return " · ".join(partes)


## Nombre MB_* de un comportamiento (de RpgConst) o su número.
static func nombre_comportamiento(mb: int) -> String:
	if _nombres_mb.is_empty():
		var consts: Dictionary = (RpgConst as Script).get_script_constant_map()
		for k: String in consts:
			if k.begins_with("MB_") and consts[k] is int and not _nombres_mb.has(consts[k]):
				_nombres_mb[consts[k]] = k
	return _nombres_mb.get(mb, "MB %d" % mb)


# ---------------------------------------------------------------------------------------------
# Interfaz
# ---------------------------------------------------------------------------------------------

func _armar() -> void:
	etiqueta_tileset = NovaEstilo.etiqueta("", NovaEstilo.ENCABEZADO)
	etiqueta_tileset.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	etiqueta_tileset.custom_minimum_size.x = 120
	add_child(etiqueta_tileset)

	# Selección actual
	var fila_sel := HBoxContainer.new()
	fila_sel.add_theme_constant_override("separation", 10)
	var marco := PanelContainer.new()
	marco.theme_type_variation = NovaEstilo.PANEL_HUNDIDO
	vista = VistaSeleccion.new()
	marco.add_child(vista)
	fila_sel.add_child(marco)
	var col_sel := VBoxContainer.new()
	col_sel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col_sel.add_child(NovaEstilo.etiqueta("Selección", NovaEstilo.TEXTO_SECUNDARIO))
	etiqueta_seleccion = NovaEstilo.etiqueta("", NovaEstilo.TEXTO_PEQUENO)
	etiqueta_seleccion.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	etiqueta_seleccion.custom_minimum_size.x = 120
	col_sel.add_child(etiqueta_seleccion)
	fila_sel.add_child(col_sel)
	add_child(fila_sel)

	pestanas = TabBar.new()
	pestanas.theme_type_variation = NovaEstilo.PESTANAS_SECCION
	pestanas.add_tab("Metatiles")
	pestanas.add_tab("Colisión")
	pestanas.tab_changed.connect(_al_cambiar_pestana)
	add_child(pestanas)

	_armar_metatiles()
	_armar_colision()
	pagina_colision.visible = false


func _armar_metatiles() -> void:
	pagina_metatiles = VBoxContainer.new()
	pagina_metatiles.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pagina_metatiles.add_theme_constant_override("separation", 6)
	add_child(pagina_metatiles)

	selector_capa = OptionButton.new()
	selector_capa.clip_text = true
	selector_capa.fit_to_longest_item = false
	selector_capa.custom_minimum_size.x = 120
	selector_capa.tooltip_text = "Capa de destino: metatiles enteros (Bottom, Middle y Top con su colisión) o las celdas de una capa"
	selector_capa.item_selected.connect(func(i: int) -> void: mostrar_capa(String(selector_capa.get_item_metadata(i))))
	pagina_metatiles.add_child(NovaFilaCampo.crear("Capa", selector_capa, 64))

	selector_fuente = OptionButton.new()
	selector_fuente.clip_text = true
	selector_fuente.fit_to_longest_item = false
	selector_fuente.custom_minimum_size.x = 120
	selector_fuente.item_selected.connect(func(i: int) -> void: _poner_fuente(selector_fuente.get_item_id(i)))
	fila_fuente = NovaFilaCampo.crear("Fuente", selector_fuente, 64)
	pagina_metatiles.add_child(fila_fuente)

	fila_busqueda = HBoxContainer.new()
	buscador = LineEdit.new()
	buscador.placeholder_text = "Buscar: id (0x61) o etiqueta"
	buscador.clear_button_enabled = true
	buscador.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buscador.custom_minimum_size.x = 120
	buscador.text_changed.connect(_buscar)
	buscador.text_submitted.connect(func(_t: String) -> void: _elegir_coincidencia())
	fila_busqueda.add_child(buscador)
	boton_primario = NovaEstilo.boton("Prim.", NovaEstilo.BOTON_PLANO)
	boton_primario.tooltip_text = "Ir al tileset primario"
	boton_primario.pressed.connect(func() -> void: ir_a(Vector2i.ZERO))
	fila_busqueda.add_child(boton_primario)
	boton_secundario = NovaEstilo.boton("Sec.", NovaEstilo.BOTON_PLANO)
	boton_secundario.tooltip_text = "Ir al tileset secundario"
	boton_secundario.pressed.connect(func() -> void: ir_a(Vector2i(0, maxi(0, rejilla.fila_secundario - 1))))
	fila_busqueda.add_child(boton_secundario)
	pagina_metatiles.add_child(fila_busqueda)
	etiqueta_busqueda = NovaEstilo.etiqueta("", NovaEstilo.TEXTO_PEQUENO)
	etiqueta_busqueda.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	etiqueta_busqueda.custom_minimum_size.x = 120
	pagina_metatiles.add_child(etiqueta_busqueda)

	var marco := PanelContainer.new()
	marco.theme_type_variation = NovaEstilo.PANEL_HUNDIDO
	marco.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desplazamiento = ScrollContainer.new()
	desplazamiento.custom_minimum_size = Vector2(0, 240)
	desplazamiento.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	rejilla = RejillaPaleta.new()
	rejilla.poner_zoom(ZOOM_DEFECTO)
	rejilla.rect_elegido.connect(_al_rect_elegido)
	rejilla.senalada.connect(_al_senalar)
	rejilla.zoom_pedido.connect(func(paso: int) -> void: deslizador_zoom.value += paso * deslizador_zoom.step)
	desplazamiento.add_child(rejilla)
	marco.add_child(desplazamiento)
	pagina_metatiles.add_child(marco)

	etiqueta_senalado = NovaEstilo.etiqueta("", NovaEstilo.TEXTO_PEQUENO)
	etiqueta_senalado.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	etiqueta_senalado.custom_minimum_size.x = 120
	pagina_metatiles.add_child(etiqueta_senalado)

	var fila_zoom := HBoxContainer.new()
	fila_zoom.add_child(NovaEstilo.etiqueta("Zoom", NovaEstilo.TEXTO_SECUNDARIO))
	deslizador_zoom = HSlider.new()
	deslizador_zoom.min_value = 1.0
	deslizador_zoom.max_value = 4.0
	deslizador_zoom.step = 0.5
	deslizador_zoom.value = ZOOM_DEFECTO
	deslizador_zoom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	deslizador_zoom.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	deslizador_zoom.value_changed.connect(_al_cambiar_zoom)
	fila_zoom.add_child(deslizador_zoom)
	etiqueta_zoom = NovaEstilo.etiqueta("%d %%" % int(ZOOM_DEFECTO * 100), NovaEstilo.TEXTO_PEQUENO)
	etiqueta_zoom.custom_minimum_size.x = 48
	fila_zoom.add_child(etiqueta_zoom)
	pagina_metatiles.add_child(fila_zoom)

	casilla_sugerida = CheckBox.new()
	casilla_sugerida.text = "Pintar colisión sugerida"
	casilla_sugerida.tooltip_text = "Los metatiles se pintan con la colisión y elevación sugeridas del tileset"
	casilla_sugerida.button_pressed = true
	casilla_sugerida.toggled.connect(_al_cambiar_sugerida)
	pagina_metatiles.add_child(casilla_sugerida)


func _armar_colision() -> void:
	pagina_colision = VBoxContainer.new()
	pagina_colision.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pagina_colision.add_theme_constant_override("separation", 6)
	add_child(pagina_colision)

	var marco := PanelContainer.new()
	marco.theme_type_variation = NovaEstilo.PANEL_HUNDIDO
	marco.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 240)
	selector_permisos = SelectorPermisos.new()
	selector_permisos.poner_zoom(2.5)
	selector_permisos.marcar(Vector2i(0, 3))
	selector_permisos.permiso_elegido.connect(_al_elegir_permiso)
	selector_permisos.senalado.connect(_al_senalar_permiso)
	scroll.add_child(selector_permisos)
	marco.add_child(scroll)
	pagina_colision.add_child(marco)

	etiqueta_permiso = NovaEstilo.etiqueta(SelectorPermisos.texto_permiso(Vector2i(0, 3)), NovaEstilo.TEXTO_PEQUENO)
	pagina_colision.add_child(etiqueta_permiso)

	spin_colision = SpinBox.new()
	spin_colision.min_value = 0
	spin_colision.max_value = 1
	spin_colision.value = 0
	spin_colision.value_changed.connect(func(v: float) -> void: selector_permisos.elegir(Vector2i(int(v), int(spin_elevacion.value))))
	pagina_colision.add_child(NovaFilaCampo.crear("Colisión", spin_colision, 96))
	spin_elevacion = SpinBox.new()
	spin_elevacion.min_value = 0
	spin_elevacion.max_value = 15
	spin_elevacion.value = 3
	spin_elevacion.value_changed.connect(func(v: float) -> void: selector_permisos.elegir(Vector2i(int(spin_colision.value), int(v))))
	pagina_colision.add_child(NovaFilaCampo.crear("Elevación", spin_elevacion, 96))

	deslizador_opacidad = HSlider.new()
	deslizador_opacidad.min_value = 0.0
	deslizador_opacidad.max_value = 1.0
	deslizador_opacidad.step = 0.05
	deslizador_opacidad.value = 0.5
	deslizador_opacidad.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	deslizador_opacidad.tooltip_text = "Opacidad de la colisión sobre el mapa"
	deslizador_opacidad.value_changed.connect(func(v: float) -> void:
		if sesion != null:
			sesion.poner_opcion(&"opacidad_colision", v))
	pagina_colision.add_child(NovaFilaCampo.crear("Opacidad", deslizador_opacidad, 96))


func _actualizar_controles() -> void:
	var de_metatiles := _capa.is_empty() and _im_metatiles != null
	selector_capa.visible = selector_capa.item_count > 1 or (mapa != null and not de_metatiles)
	fila_fuente.visible = not de_metatiles and mapa != null and selector_fuente.item_count > 1
	fila_busqueda.visible = de_metatiles
	etiqueta_busqueda.visible = de_metatiles and not etiqueta_busqueda.text.is_empty()
	boton_secundario.visible = de_metatiles and rejilla.fila_secundario >= 0
	boton_primario.visible = boton_secundario.visible
	casilla_sugerida.visible = de_metatiles
	etiqueta_senalado.text = ""


# ---------------------------------------------------------------------------------------------
# Selección
# ---------------------------------------------------------------------------------------------

func _al_rect_elegido(r: Rect2i, _terminado: bool) -> void:
	if r.size == Vector2i.ZERO:
		return
	_sel_pintar = _seleccion_de_rect(r)
	if pestanas.current_tab == PESTANA_METATILES:
		_empujar(_sel_pintar)


## La SeleccionMetatiles de un rectángulo de la rejilla.
func _seleccion_de_rect(r: Rect2i) -> SeleccionMetatiles:
	var s := SeleccionMetatiles.new()
	s.tam = r.size
	if rejilla.es_metatiles:
		var cat := _im_metatiles.catalogo
		s.tipo = SeleccionMetatiles.Tipo.BLOQUES
		s.con_permisos = casilla_sugerida.button_pressed
		var bloques: Array[Bloque] = []
		for y in r.size.y:
			for x in r.size.x:
				var id := rejilla.id_en(r.position + Vector2i(x, y))
				if id >= 0 and cat.existe(id):
					bloques.append(Bloque.crear(id, cat.colision(id), cat.elevacion(id)))
				else:
					bloques.append(Bloque.crear(-1))
		s.bloques = bloques
	else:
		s.tipo = SeleccionMetatiles.Tipo.CELDAS
		s.capa = _capa
		var celdas: Array[Vector4i] = []
		for y in r.size.y:
			for x in r.size.x:
				var e: Variant = rejilla.elemento(r.position + Vector2i(x, y))
				celdas.append(e if e is Vector4i else CapaDoc.VACIA)
		s.celdas = celdas
	return s


## Manda una selección a la sesión (o solo la enseña si no hay sesión).
func _empujar(s: SeleccionMetatiles) -> void:
	if s == null:
		return
	if sesion == null:
		_mostrar_seleccion(s)
		return
	_poniendo = true
	sesion.poner_seleccion(s)
	_poniendo = false


func _al_seleccion_cambiada(s: SeleccionMetatiles) -> void:
	if not _poniendo and s != null:
		_marcar_desde(s)
	_mostrar_seleccion(s)


## Una selección de fuera (cuentagotas, prefab): se recuerda y se marca en la paleta si está en
## ella como un rectángulo.
func _marcar_desde(s: SeleccionMetatiles) -> void:
	match s.tipo:
		SeleccionMetatiles.Tipo.PERMISOS:
			_sel_permiso = s
			_marcar_permiso(s.permiso)
			return
		SeleccionMetatiles.Tipo.BLOQUES:
			if _im_metatiles == null:
				return
			if not _capa.is_empty():
				mostrar_capa("", false)
			_sel_pintar = s
			var ids: Array = []
			for b in s.bloques:
				ids.append(b.metatile if b != null else -1)
			_marcar_rect(ids, s.tam)
		SeleccionMetatiles.Tipo.CELDAS:
			if s.capa != _capa:
				if _indice_capa(s.capa) < 0:
					return
				mostrar_capa(s.capa, false)
			_sel_pintar = s
			if not s.celdas.is_empty() and s.celdas[0].x >= 0 and s.celdas[0].x != rejilla.fuente:
				_poner_fuente(s.celdas[0].x, false)
			_marcar_rect(Array(s.celdas), s.tam)


## Marca el rectángulo si los elementos están seguidos en la rejilla como en la selección.
func _marcar_rect(elementos: Array, tam: Vector2i) -> void:
	if elementos.is_empty():
		rejilla.marcar(Rect2i())
		return
	var origen := rejilla.posicion_de(elementos[0])
	var bien := origen.x >= 0
	for i in elementos.size():
		if not bien:
			break
		var p := origen + Vector2i(i % tam.x, i / tam.x)
		var e: Variant = rejilla.id_en(p) if rejilla.es_metatiles else rejilla.elemento(p)
		bien = e == elementos[i]
	if bien:
		rejilla.marcar(Rect2i(origen, tam))
		ir_a(origen)
	else:
		rejilla.marcar(Rect2i())


func _mostrar_seleccion(s: SeleccionMetatiles) -> void:
	if s == null:
		vista.poner(null, null)
		etiqueta_seleccion.text = ""
		return
	var im: ImagenesTileset = null
	var texto := "%d×%d" % [s.tam.x, s.tam.y]
	match s.tipo:
		SeleccionMetatiles.Tipo.BLOQUES:
			im = _im_metatiles
			if s.tam == Vector2i.ONE and not s.bloques.is_empty():
				texto = texto_metatile(s.bloques[0].metatile)
			elif s.es_smart_path():
				texto += " · smart path"
			if s.con_permisos:
				texto += " · con colisión"
		SeleccionMetatiles.Tipo.CELDAS:
			if s.capa == _capa:
				im = _im_capa
			elif mapa != null and mapa.capa(s.capa) != null and mapa.capa(s.capa).tileset != null:
				im = ImagenesTileset.de(mapa.capa(s.capa).tileset)
			texto += " · capa " + s.capa
			if s.tam == Vector2i.ONE and not s.celdas.is_empty():
				var c := s.celdas[0]
				texto += " · fuente %d (%d, %d)" % [c.x, c.y, c.z]
		SeleccionMetatiles.Tipo.PERMISOS:
			im = _im_permisos
			texto = SelectorPermisos.texto_permiso(s.permiso)
	vista.poner(s, im)
	etiqueta_seleccion.text = texto


func _elegir_primero() -> void:
	if rejilla.tam_rejilla == Vector2i.ZERO:
		_sel_pintar = null
		return
	var p := Vector2i.ZERO
	if rejilla.es_metatiles and _im_metatiles != null and not _im_metatiles.catalogo.ids().is_empty():
		p = rejilla.posicion_de(_im_metatiles.catalogo.ids()[0])
	elif not rejilla.es_metatiles and _im_capa != null:
		var tiles := _im_capa.lector.tiles(rejilla.fuente)
		if not tiles.is_empty():
			p = tiles[0]
	rejilla.elegir(Rect2i(p, Vector2i.ONE))


## La selección vale para el mapa que se enseña.
func _encaja(s: SeleccionMetatiles) -> bool:
	match s.tipo:
		SeleccionMetatiles.Tipo.BLOQUES:
			return _im_metatiles != null and _capa.is_empty()
		SeleccionMetatiles.Tipo.CELDAS:
			return s.capa == _capa and not _capa.is_empty()
	return false


func _poner_fuente(fuente: int, elegir_primero: bool = true) -> void:
	if _capa.is_empty() or _im_capa == null:
		return
	_fuente_por_capa[_capa] = fuente
	var i := selector_fuente.get_item_index(fuente)
	if i >= 0:
		selector_fuente.select(i)
	if rejilla.fuente == fuente and not rejilla.es_metatiles and rejilla.imagenes == _im_capa:
		return
	rejilla.poner_atlas(_im_capa, fuente)
	if elegir_primero:
		_elegir_primero()


func _indice_capa(ruta: String) -> int:
	for i in selector_capa.item_count:
		if String(selector_capa.get_item_metadata(i)) == ruta:
			return i
	return -1


# ---------------------------------------------------------------------------------------------
# Colisión
# ---------------------------------------------------------------------------------------------

func _al_elegir_permiso(colision: int, elevacion: int) -> void:
	_sel_permiso = SeleccionMetatiles.de_permiso(colision, elevacion)
	_marcar_permiso(Vector2i(colision, elevacion))
	if pestanas.current_tab == PESTANA_COLISION:
		_empujar(_sel_permiso)


func _marcar_permiso(p: Vector2i) -> void:
	selector_permisos.marcar(p)
	spin_colision.set_value_no_signal(p.x)
	spin_elevacion.set_value_no_signal(p.y)
	etiqueta_permiso.text = SelectorPermisos.texto_permiso(p)


func _al_senalar_permiso(p: Vector2i) -> void:
	var texto := SelectorPermisos.texto_permiso(p) if p.x >= 0 else ""
	etiqueta_permiso.text = texto if not texto.is_empty() else SelectorPermisos.texto_permiso(selector_permisos.permiso)
	elemento_senalado.emit(texto)


# ---------------------------------------------------------------------------------------------
# Pestañas, opciones, ratón, búsqueda y zoom
# ---------------------------------------------------------------------------------------------

func _al_cambiar_pestana(i: int) -> void:
	pagina_metatiles.visible = i == PESTANA_METATILES
	pagina_colision.visible = i == PESTANA_COLISION
	if sesion != null:
		sesion.poner_modo(SesionEditor.Modo.COLISION if i == PESTANA_COLISION else SesionEditor.Modo.MAPA)
	_empujar(_sel_permiso if i == PESTANA_COLISION else _sel_pintar)


func _al_modo_cambiado(m: int) -> void:
	var i := -1
	if m == SesionEditor.Modo.MAPA:
		i = PESTANA_METATILES
	elif m == SesionEditor.Modo.COLISION:
		i = PESTANA_COLISION
	if i < 0 or i == pestanas.current_tab:
		return
	pestanas.current_tab = i      # emite tab_changed: cambia la página y empuja su selección


func _al_opcion_cambiada(clave: StringName, valor: Variant) -> void:
	match clave:
		&"capa_activa":
			if String(valor) != _capa and mapa != null:
				mostrar_capa(String(valor))
		&"pintar_colision_sugerida":
			if bool(valor) != casilla_sugerida.button_pressed:
				casilla_sugerida.button_pressed = bool(valor)
		&"opacidad_colision":
			deslizador_opacidad.set_value_no_signal(float(valor))


func _al_cambiar_sugerida(activa: bool) -> void:
	if sesion != null:
		sesion.poner_opcion(&"pintar_colision_sugerida", activa)
	if _sel_pintar != null and _sel_pintar.tipo == SeleccionMetatiles.Tipo.BLOQUES and _sel_pintar.con_permisos != activa:
		var s := SeleccionMetatiles.new()
		s.tipo = _sel_pintar.tipo
		s.tam = _sel_pintar.tam
		s.bloques = _sel_pintar.bloques
		s.con_permisos = activa
		_sel_pintar = s
		if pestanas.current_tab == PESTANA_METATILES:
			_empujar(s)


func _al_senalar(c: Vector2i) -> void:
	var texto := ""
	if c.x >= 0:
		var e: Variant = rejilla.elemento(c)
		if e is int:
			texto = texto_metatile(e)
		elif e is Vector4i and _im_capa != null:
			var celda: Vector4i = e
			texto = "Fuente %d %s · (%d, %d)" % [celda.x, _im_capa.lector.nombre_fuente(celda.x), celda.y, celda.z]
	etiqueta_senalado.text = texto
	elemento_senalado.emit(texto)


func _buscar(texto: String) -> void:
	_coincidencias = PackedInt32Array()
	var t := texto.strip_edges().to_lower()
	if t.is_empty() or _im_metatiles == null or not rejilla.es_metatiles:
		var nada: Array[Vector2i] = []
		rejilla.resaltar(nada)
		etiqueta_busqueda.text = ""
		etiqueta_busqueda.visible = false
		return
	var cat := _im_metatiles.catalogo
	var hex := t.trim_prefix("0x")
	var id_buscado := hex.hex_to_int() if not hex.is_empty() and hex.is_valid_hex_number(false) else -1
	var casillas: Array[Vector2i] = []
	for id in cat.ids():
		var coincide := id == id_buscado
		if not coincide:
			coincide = cat.etiqueta(id).to_lower().contains(t)
		if not coincide and t.length() >= 3:
			coincide = nombre_comportamiento(cat.comportamiento(id)).to_lower().contains(t)
		if coincide:
			_coincidencias.append(id)
			casillas.append(rejilla.posicion_de(id))
	if casillas.is_empty():
		casillas.append(Vector2i(-1, -1))     # nada coincide: todo atenuado
	rejilla.resaltar(casillas)
	etiqueta_busqueda.text = "%d coincidencias (Intro elige la primera)" % _coincidencias.size() \
		if _coincidencias.size() != 1 else "1 coincidencia (Intro la elige)"
	etiqueta_busqueda.visible = true


func _elegir_coincidencia() -> void:
	if not _coincidencias.is_empty():
		seleccionar_id(_coincidencias[0])


func _al_cambiar_zoom(z: float) -> void:
	rejilla.poner_zoom(z)
	etiqueta_zoom.text = "%d %%" % int(round(z * 100))


func _conexiones() -> Array:
	return [
		[&"mapa_activado", _al_activar_mapa],
		[&"mapa_cerrado", _al_cerrar_mapa],
		[&"seleccion_cambiada", _al_seleccion_cambiada],
		[&"modo_cambiado", _al_modo_cambiado],
		[&"opcion_cambiada", _al_opcion_cambiada],
	]


func _al_activar_mapa(_ruta: String) -> void:
	if sesion.mapa != mapa:
		mostrar_mapa(sesion.mapa)


func _al_cerrar_mapa(ruta: String) -> void:
	if mapa != null and mapa.ruta_res == ruta and sesion.mapa != mapa:
		mostrar_mapa(sesion.mapa)
