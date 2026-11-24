class_name EditorMapas3D
extends VBoxContainer
## La vista 3D de la pestaña «Mapas» (la casilla «Vista 3D» de la barra la enseña en lugar del
## editor 2D): edita los mapas 3D del proyecto (scenes/maps3d/<zona>.tscn) como el 2D
## (docs/EDITOR_MAPAS_3D.md y docs/EDITOR_MAPAS_3D_TILES.md):
##   - fila 1 (el mapa y la vista): Vista 3D, mapa, Nuevo…, Guardar (Ctrl+S), Deshacer / Rehacer
##     (Ctrl+Z / Ctrl+Y), Colisiones, Vista B2W2 (B), Centrar (F), Probar aquí (Ctrl+F5);
##   - fila 2 (todas las herramientas, por grupos): Tiles — Pincel (P), Goma (E), Relleno (L),
##     Rectángulo (Q), Cuentagotas (I o Alt + clic); Altura — Subir, Bajar, Aplanar, Rampa, Escalera;
##     Colisión — Bloquear, Liberar, Por tile; Eventos — Personajes (5); Modelos — Elegir (1), Colocar
##     (2), Pincel (3), Goma (4) y la rejilla; B2W2… (la capa de terreno de antes y recortar los trozos);
##   - a la izquierda la paleta de tiles (PaletaTiles3D: tileset, tiles con miniatura, «Nuevo tile…»,
##     tamaño del pincel y paso de altura), en el centro la VistaMapa3D y a la derecha el panel de la
##     herramienta (paleta de modelos e inspector, o los personajes; con las de tiles se esconde);
##   - teclado con la vista enfocada: Supr borra, Ctrl+D duplica, R / Mayús+R gira 90°, flechas
##     mueven un paso de rejilla, RePág / AvPág suben y bajan, G pone en el suelo, Esc suelta.
## Todo cambio es un Comando3D del Historial3D del mapa.

const Paleta := preload("res://main/Tool/editor_mapas/tres_d/ui/paleta_modelos_3d.gd")

## Quitar la casilla «Vista 3D» (la pestaña vuelve al editor 2D).
signal vista_2d_pedida

var raiz_abs: String = ""
var doc: Mapa3DDoc
var historial: Historial3D
var catalogo: CatalogoModelos3D

var barra: HBoxContainer
## Fila 2: las herramientas por grupos (Tiles, Altura, Colisión, Eventos, Modelos, B2W2).
var barra_herr: NovaBarraHerramientas
## Tiles 3D: la paleta (izquierda), las herramientas de la vista y el creador de tiles.
var paleta_tiles: PaletaTiles3D
var herr_tiles: HerrTiles3D
var dialogo_tile: DialogoNuevoTile3D
var dialogo_borrar_tile: DialogoBorrarTile3D
var botones_tiles: Dictionary = {}   # HerrTiles3D.Herr -> Button
var boton_b2w2: Button
## Panel de la derecha: la paleta de modelos y el inspector, o los personajes.
var derecha: VBoxContainer
var _grupo_eventos := 0
var zonas: OptionButton
var boton_guardar: Button
var boton_deshacer: Button
var boton_rehacer: Button
var boton_seleccionar: Button
var boton_colocar: Button
var boton_pincel: Button
var boton_goma: Button
var barra_pincel: BarraPincel3D
## Pinceles de terreno (segunda fila de la barra).
var herr_terreno: HerrTerreno3D
## Personajes (NPC) y warps: herramienta Personajes (5) y su panel a la derecha.
var herr_eventos: HerrEventos3D
## Warps (herramienta Warps, 6) y su panel a la derecha.
var herr_warps: HerrWarps3D
## Casillas disparadoras (herramienta Disparadores, 7) y su panel.
var herr_disparadores: HerrDisparadores3D
## «Mapa…»: la cabecera del mapa (nombre, cartel, música, clima, tipo, encuentros, cámara).
var boton_cabecera: Button
var dialogo_cabecera: DialogoCabecera3D
## «Nuevo mapa…»: crea un mapa 3D sin trozos (solo la capa de terreno) y lo abre.
var dialogo_nuevo: DialogoNuevoMapa3D
var boton_nuevo: Button
var rejilla: OptionButton
var check_colisiones: CheckBox
var check_3d: CheckBox
var vista: VistaMapa3D
var paleta: PaletaModelos3D
var inspector: VBoxContainer
var estado: Label
var _campos: Dictionary = {}   # x, y, z, giro: SpinBox
var _sin_mapa: Label
var _llenando := false

const REJILLAS := [[8.0, "Media casilla (8)"], [16.0, "Casilla (16)"], [0.0, "Libre"]]


func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	# Fila 1: el mapa (abrir, nuevo, guardar, deshacer) y la vista (colisiones, cámara, probar).
	barra = HBoxContainer.new()
	barra.name = "BarraMapa"
	add_child(barra)
	check_3d = CheckBox.new()
	check_3d.text = "Vista 3D"
	check_3d.tooltip_text = "Quitarla vuelve al editor 2D"
	check_3d.button_pressed = true
	check_3d.focus_mode = Control.FOCUS_NONE
	check_3d.toggled.connect(func(v: bool) -> void:
		if not v:
			check_3d.set_pressed_no_signal(true)
			vista_2d_pedida.emit())
	barra.add_child(check_3d)
	zonas = OptionButton.new()
	zonas.tooltip_text = "Mapa 3D (data/mapas3d del proyecto)"
	zonas.item_selected.connect(func(i: int) -> void: abrir(zonas.get_item_text(i)))
	barra.add_child(zonas)
	boton_nuevo = _boton("Nuevo…", "Crear un mapa 3D nuevo: un suelo llano de tiles que se pinta como el 2D", func() -> void: nuevo_mapa())
	dialogo_nuevo = DialogoNuevoMapa3D.new()
	add_child(dialogo_nuevo)
	dialogo_nuevo.creado.connect(func(z: String) -> void:
		_listar_zonas()
		abrir(z)
		avisar("Mapa nuevo %s: elige un tile en la paleta y pinta." % z))
	boton_cabecera = _boton("Mapa…", "La cabecera del mapa: nombre y cartel del lugar, música, clima, tipo, encuentros, cámara y fondo", func() -> void:
		if doc != null:
			dialogo_cabecera.abrir())
	dialogo_cabecera = DialogoCabecera3D.new(self)
	add_child(dialogo_cabecera)
	boton_guardar = _boton("Guardar", "Guardar el mapa 3D (Ctrl+S)", func() -> void: guardar())
	boton_deshacer = _boton("Deshacer", "Deshacer (Ctrl+Z)", func() -> void: deshacer())
	boton_rehacer = _boton("Rehacer", "Rehacer (Ctrl+Y, Ctrl+Mayús+Z)", func() -> void: rehacer())
	barra.add_child(VSeparator.new())
	check_colisiones = CheckBox.new()
	check_colisiones.text = "Colisiones"
	check_colisiones.tooltip_text = "Ver en rojo las casillas que bloquean el paso y los desniveles que no se cruzan"
	check_colisiones.focus_mode = Control.FOCUS_NONE
	check_colisiones.toggled.connect(func(v: bool) -> void: vista.ver_colisiones(v))
	barra.add_child(check_colisiones)
	_boton("Vista B2W2", "La cámara del juego (B)", func() -> void: vista.vista_bw2())
	_boton("Centrar", "Centrar la cámara en la selección o el cursor (F)", func() -> void: vista.centrar())
	_boton("Probar aquí", "Guardar y jugar el mapa desde la casilla del cursor (Ctrl+F5)", func() -> void: probar_aqui())
	# Fila 2: TODAS las herramientas, por grupos (Tiles, Altura, Colisión, Eventos, Modelos, B2W2).
	barra_herr = NovaBarraHerramientas.new()
	barra_herr.name = "BarraHerramientas3D"
	add_child(barra_herr)
	var grupo := ButtonGroup.new()
	herr_tiles = HerrTiles3D.new()
	herr_tiles.name = "HerrTiles3D"
	add_child(herr_tiles)
	var grupo_actual := ""
	for d: Array in HerrTiles3D.HERRAMIENTAS:
		if d[3] != grupo_actual:
			if not grupo_actual.is_empty():
				barra_herr.separador()
			grupo_actual = d[3]
			_titulo_grupo(grupo_actual)
		var h: int = d[0]
		var b := barra_herr.boton(d[1], d[2], func() -> void: herramienta_tiles(h))
		b.toggle_mode = true
		b.button_group = grupo
		botones_tiles[h] = b
	barra_herr.separador()
	_titulo_grupo("Eventos")
	_grupo_eventos = barra_herr.fila.get_child_count()
	barra_herr.separador()
	_titulo_grupo("Modelos")
	boton_seleccionar = barra_herr.boton("Elegir", "Elegir y arrastrar modelos (props) (1)", func() -> void: herramienta(VistaMapa3D.Herramienta.SELECCIONAR))
	boton_colocar = barra_herr.boton("Colocar", "Poner el modelo de la paleta de modelos con un clic (2)", func() -> void: herramienta(VistaMapa3D.Herramienta.COLOCAR))
	boton_pincel = barra_herr.boton("Pincel", "Pintar el modelo de la paleta arrastrando, uno por celda (3)", func() -> void: herramienta(VistaMapa3D.Herramienta.PINCEL))
	boton_goma = barra_herr.boton("Goma", "Borrar arrastrando los modelos bajo el pincel (4)", func() -> void: herramienta(VistaMapa3D.Herramienta.GOMA))
	for b in [boton_seleccionar, boton_colocar, boton_pincel, boton_goma]:
		b.toggle_mode = true
		b.button_group = grupo
	rejilla = OptionButton.new()
	rejilla.tooltip_text = "Paso al mover y colocar modelos"
	for r in REJILLAS:
		rejilla.add_item(r[1])
	rejilla.focus_mode = Control.FOCUS_NONE
	rejilla.item_selected.connect(func(i: int) -> void: vista.rejilla = REJILLAS[i][0])
	barra_herr.fila.add_child(rejilla)
	barra_herr.separador()
	boton_b2w2 = barra_herr.boton("B2W2…", "Herramientas de los mapas de B2W2: la capa de terreno de antes y recortar o restaurar lo que viene en los trozos", func() -> void: _ver_b2w2(boton_b2w2.button_pressed))
	boton_b2w2.toggle_mode = true
	herr_terreno = HerrTerreno3D.new()
	herr_terreno.visible = false
	add_child(herr_terreno)
	# Centro: paleta de tiles | vista | panel de la herramienta.
	var division := HSplitContainer.new()
	division.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(division)
	paleta_tiles = PaletaTiles3D.new()
	paleta_tiles.custom_minimum_size = Vector2(230, 0)
	division.add_child(paleta_tiles)
	var division2 := HSplitContainer.new()
	division2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	division.add_child(division2)
	var centro := PanelContainer.new()
	centro.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	centro.theme_type_variation = NovaEstilo.PANEL_HUNDIDO
	division2.add_child(centro)
	vista = VistaMapa3D.new()
	vista.name = "Vista3D"
	vista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vista.size_flags_vertical = Control.SIZE_EXPAND_FILL
	centro.add_child(vista)
	# Las opciones del pincel de modelos, bajo la barra (el pincel lo crea la vista al entrar en el árbol).
	barra_pincel = BarraPincel3D.new(vista.pincel)
	barra_pincel.visible = false
	add_child(barra_pincel)
	move_child(barra_pincel, barra_herr.get_index() + 1)
	move_child(herr_terreno, barra_pincel.get_index() + 1)
	herr_terreno.conectar(self)
	herr_tiles.conectar(self)
	dialogo_tile = DialogoNuevoTile3D.new()
	add_child(dialogo_tile)
	dialogo_tile.creado.connect(_al_crear_tile)
	dialogo_tile.editado.connect(_al_editar_tile)
	dialogo_borrar_tile = DialogoBorrarTile3D.new()
	add_child(dialogo_borrar_tile)
	dialogo_borrar_tile.borrar_pedido.connect(borrar_tile)
	paleta_tiles.editar_tile_pedido.connect(func(id: int) -> void:
		var ts := herr_tiles.tileset()
		if ts != null and ts.tiene(id):
			dialogo_tile.preguntar_editar(raiz_abs, ts, id))
	paleta_tiles.borrar_tile_pedido.connect(func(id: int) -> void:
		var ts := herr_tiles.tileset()
		if ts != null and ts.tiene(id):
			dialogo_borrar_tile.preguntar(ts, id, Tiles3DDoc.usos(raiz_abs, ts.ruta, id)))
	paleta_tiles.tile_elegido.connect(func(id: int) -> void:
		herr_tiles.tile_sel = id
		if not herr_tiles.activo() or herr_tiles.herr not in [HerrTiles3D.Herr.PINCEL, HerrTiles3D.Herr.RELLENO, HerrTiles3D.Herr.RECTANGULO]:
			herramienta_tiles(HerrTiles3D.Herr.PINCEL)
		var ts := herr_tiles.tileset()
		avisar("Pintar %s: clic y arrastrar en el mapa." % (ts.tile(id).get("nombre", id) if ts != null else id)))
	paleta_tiles.tileset_elegido.connect(poner_tileset)
	paleta_tiles.nuevo_tile_pedido.connect(func() -> void: dialogo_tile.preguntar(raiz_abs, herr_tiles.tileset()))
	paleta_tiles.tamano_cambiado.connect(func(n: int) -> void:
		herr_tiles.tamano = n
		herr_tiles._dibujar_contorno())
	paleta_tiles.paso_cambiado.connect(func(n: int) -> void: herr_tiles.paso = n)
	herr_tiles.tile_elegido.connect(func(id: int) -> void: paleta_tiles.marcar(id))
	herr_tiles.herramienta_cambiada.connect(func(h: int) -> void: (botones_tiles[h] as Button).button_pressed = true)
	_sin_mapa = Label.new()
	_sin_mapa.text = "Este proyecto no tiene mapas 3D: «Nuevo…» crea uno (o tools/rpg/build_bw2_mapa3d.py trae los de B2W2)."
	_sin_mapa.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sin_mapa.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	centro.add_child(_sin_mapa)
	derecha = VBoxContainer.new()
	derecha.name = "PanelHerramienta"
	derecha.custom_minimum_size = Vector2(260, 0)
	division2.add_child(derecha)
	paleta = Paleta.new()
	paleta.size_flags_vertical = Control.SIZE_EXPAND_FILL
	paleta.modelo_elegido.connect(func(r: String) -> void:
		# Los de la biblioteca de Nova se copian al proyecto al elegirlos (con sus texturas).
		if catalogo != null and catalogo.traer(r) != OK:
			avisar(catalogo.error, true)
			return
		if vista.herramienta == VistaMapa3D.Herramienta.PINCEL or vista.herramienta == VistaMapa3D.Herramienta.GOMA:
			vista.poner_herramienta(vista.herramienta, r)
			barra_pincel.actualizar()
			return
		vista.poner_herramienta(VistaMapa3D.Herramienta.COLOCAR, r)
		boton_colocar.button_pressed = true
		_actualizar_barra_pincel()
		_panel_derecho()
		avisar("Colocar %s: clic en el mapa." % r.get_base_dir().get_file()))
	paleta.aviso.connect(avisar)
	derecha.add_child(paleta)
	inspector = _crear_inspector()
	derecha.add_child(inspector)
	herr_eventos = HerrEventos3D.new()
	derecha.add_child(herr_eventos)
	herr_eventos.conectar(self)
	# El botón Personajes, en su grupo «Eventos» de la barra.
	herr_eventos.boton.get_parent().remove_child(herr_eventos.boton)
	barra_herr.fila.add_child(herr_eventos.boton)
	barra_herr.fila.move_child(herr_eventos.boton, _grupo_eventos)
	herr_warps = HerrWarps3D.new()
	derecha.add_child(herr_warps)
	herr_warps.conectar(self)
	barra_herr.fila.add_child(herr_warps.boton)
	barra_herr.fila.move_child(herr_warps.boton, _grupo_eventos + 1)
	herr_disparadores = HerrDisparadores3D.new()
	derecha.add_child(herr_disparadores)
	herr_disparadores.conectar(self)
	barra_herr.fila.add_child(herr_disparadores.boton)
	barra_herr.fila.move_child(herr_disparadores.boton, _grupo_eventos + 2)
	estado = Label.new()
	estado.text = ""
	estado.clip_text = true
	add_child(estado)
	vista.seleccion_cambiada.connect(func(_s: PackedStringArray) -> void: _llenar_inspector())
	vista.cursor_cambiado.connect(func(c: Vector2i, p: Vector3, bloq: bool) -> void:
		estado.text = "Casilla (%d, %d)  altura %.1f  %s%s%s" % [c.x, c.y, p.y, "bloquea" if bloq else "libre",
			_texto_tile(c), "  ·  sin guardar" if historial != null and historial.sucio() else ""])
	vista.pedir_colocar.connect(func(modelo: String, t: Transform3D) -> void:
		var c := Comando3D.Crear.new(modelo, t)
		if ejecutar(c):
			vista.elegir(PackedStringArray([c.creado])))
	vista.pedir_mover.connect(func(cambios: Dictionary) -> void:
		ejecutar(Comando3D.Transformar.new(cambios, "Mover")))
	vista.pincel.trazo.connect(func(c: ComandoPincel3D) -> void: ejecutar(c))
	boton_seleccionar.button_pressed = true
	_panel_derecho()
	_actualizar()


func _titulo_grupo(texto: String) -> void:
	barra_herr.fila.add_child(NovaEstilo.etiqueta(texto + ":", NovaEstilo.TEXTO_SECUNDARIO))


## El tile de la casilla para la barra de estado.
func _texto_tile(c: Vector2i) -> String:
	if doc == null or not doc.terreno.tiles.tiene(c):
		return ""
	var r := doc.terreno.tiles
	var ts := r.tileset
	var texto := "  ·  "
	texto += str(ts.tile(r.suelo_en(c)).get("nombre", r.suelo_en(c))) if ts != null else str(r.suelo_en(c))
	if r.objeto_en(c) > 0 and ts != null:
		texto += " + " + str(ts.tile(r.objeto_en(c)).get("nombre", r.objeto_en(c)))
	return texto


## Pone una herramienta de tiles (HerrTiles3D.Herr).
func herramienta_tiles(h: int) -> void:
	if herr_tiles.tile_sel <= 0 and paleta_tiles.elegido() > 0:
		herr_tiles.tile_sel = paleta_tiles.elegido()
	herr_tiles.elegir(h)
	(botones_tiles[h] as Button).button_pressed = true
	_actualizar_barra_pincel()
	_panel_derecho()


## Enseña u oculta la fila de herramientas de B2W2 (la capa de terreno de antes, recortar los trozos).
func _ver_b2w2(si: bool) -> void:
	herr_terreno.visible = si
	if boton_b2w2.button_pressed != si:
		boton_b2w2.set_pressed_no_signal(si)


## Cambia el tileset del mapa (un paso de deshacer si el mapa ya tiene tiles).
func poner_tileset(ruta: String) -> bool:
	if doc == null:
		return false
	var r := doc.terreno.tiles.duplicar()
	if r.tileset != null and r.tileset.ruta == ruta:
		return false
	var ts := Tiles3DDoc.tileset(raiz_abs, ruta)
	r.tileset = ts
	if r.vacia():
		# Sin casillas no hay nodo que guardar: basta con que la paleta lo enseñe.
		doc.terreno.tiles.tileset = ts
		_llenar_paleta_tiles()
		return true
	return ejecutar(ComandoTiles3D.new(r, "Tileset %s" % ts.nombre))


func _al_crear_tile(id: int) -> void:
	var ts := Tiles3DDoc.tileset(raiz_abs, dialogo_tile.tileset.ruta)
	if doc != null and (doc.terreno.tiles.tileset == null or doc.terreno.tiles.tileset.ruta == ts.ruta):
		doc.terreno.tiles.tileset = ts
	_llenar_paleta_tiles()
	paleta_tiles.marcar(id)
	herr_tiles.tile_sel = id
	herramienta_tiles(HerrTiles3D.Herr.PINCEL)
	herr_tiles.refrescar()
	avisar("Tile nuevo «%s»: píntalo en el mapa." % ts.tile(id).get("nombre", id))


## Tras «Editar tile…»: el tileset se vuelve a leer y los tiles del mapa se redibujan con el cambio.
func _al_editar_tile(id: int) -> void:
	if doc == null:
		return
	var ts := Tiles3DDoc.tileset(raiz_abs, dialogo_tile.tileset.ruta)
	if doc.terreno.tiles.tileset != null and doc.terreno.tiles.tileset.ruta == ts.ruta:
		doc.terreno.tiles.tileset = ts
	Tileset3D.vaciar_cache()
	MaterialTiles3D.vaciar_cache()
	_llenar_paleta_tiles()
	paleta_tiles.marcar(id)
	herr_tiles.refrescar()
	avisar("Tile «%s» cambiado: los mapas que lo usan se ven con el cambio." % ts.tile(id).get("nombre", id))


## Quita el tile `id` del tileset del mapa; en los mapas que lo usan lo cambia por `nuevo` (0: lo quita):
## en el abierto con un paso de deshacer, en los demás guardando su escena. Devuelve cuántos mapas cambió.
func borrar_tile(id: int, nuevo: int) -> int:
	if doc == null:
		return 0
	var ts := herr_tiles.tileset()
	if ts == null or not ts.tiene(id):
		return 0
	var n := 0
	if Tiles3DDoc.usa(doc.terreno.tiles, id):
		if ejecutar(ComandoTiles3D.new(Tiles3DDoc.reemplazar(doc.terreno.tiles, id, nuevo), "Borrar tile")):
			n += 1
	n += Tiles3DDoc.reemplazar_en_disco(raiz_abs, ts.ruta, id, nuevo, doc.zona)
	ts.quitar(id)
	if ts.guardar() != OK:
		avisar(ts.error, true)
		return n
	Tiles3DDoc.olvidar_tilesets()
	doc.terreno.tiles.tileset = Tiles3DDoc.tileset(raiz_abs, ts.ruta)
	if herr_tiles.tile_sel == id:
		herr_tiles.tile_sel = 0
	_llenar_paleta_tiles()
	herr_tiles.refrescar()
	avisar("Tile borrado (%d mapas cambiados)." % n)
	return n


func _llenar_paleta_tiles() -> void:
	paleta_tiles.poner(raiz_abs, doc.terreno.tiles.tileset if doc != null else null)


func _exit_tree() -> void:
	# Las mallas cacheadas de los modelos no deben quedar vivas hasta que se cierre Nova.
	ModeloGlb.vaciar_cache()


## Abre el proyecto (la carpeta de project.godot): busca sus mapas 3D y abre el primero.
func abrir_proyecto(raiz: String) -> void:
	raiz_abs = raiz
	catalogo = CatalogoModelos3D.de(raiz)
	paleta.poner_catalogo(catalogo)
	_listar_zonas()
	if zonas.item_count > 0:
		zonas.select(0)
		abrir(zonas.get_item_text(0))
	else:
		doc = null
		historial = null
		_actualizar()


func _listar_zonas() -> void:
	zonas.clear()
	for z in Mapa3DDoc.zonas(raiz_abs):
		zonas.add_item(z)


## Abre el diálogo «Nuevo mapa 3D».
func nuevo_mapa() -> void:
	if raiz_abs.is_empty():
		return
	dialogo_nuevo.preguntar(raiz_abs)


func abrir(zona: String) -> Error:
	if historial != null and historial.sucio():
		guardar()
	var d := Mapa3DDoc.abrir(raiz_abs, zona)
	if not d.error.is_empty():
		avisar(d.error, true)
		return ERR_CANT_OPEN
	doc = d
	historial = Historial3D.new(doc)
	historial.cambiado.connect(_al_cambiar)
	vista.cargar(doc)
	herr_terreno.refrescar()
	_llenar_paleta_tiles()
	var ts := doc.terreno.tiles.tileset
	if ts != null and (herr_tiles.tile_sel <= 0 or not ts.tiene(herr_tiles.tile_sel)):
		var suelos := ts.ids(Tileset3D.CLASE_SUELO)
		herr_tiles.tile_sel = suelos[0] if not suelos.is_empty() else 0
	paleta_tiles.marcar(herr_tiles.tile_sel)
	herr_tiles.refrescar()
	# Un mapa sin trozos de B2W2 se hace con tiles: empieza con el Pincel de tiles.
	if doc.trozos().is_empty() and not herr_tiles.activo():
		herramienta_tiles(HerrTiles3D.Herr.PINCEL)
	herr_eventos.elegido = ""
	herr_warps.elegido = -1
	herr_disparadores.elegido = ""
	herr_eventos.refrescar()
	herr_eventos.llenar()
	for i in zonas.item_count:
		if zonas.get_item_text(i) == zona:
			zonas.select(i)
	avisar("%s: %d casillas de tiles, %d trozos, %d props." % [zona, doc.terreno.tiles.celdas.size(), doc.trozos().size(), doc.props().size()])
	_actualizar()
	return OK


# --- Acciones ---------------------------------------------------------------------------------------

func ejecutar(c: Comando3D) -> bool:
	if historial == null:
		return false
	var hecho := historial.ejecutar(c)
	if hecho:
		avisar(c.nombre())
	return hecho


func guardar() -> Error:
	if doc == null:
		return ERR_UNCONFIGURED
	var err := doc.guardar()
	if err == OK:
		historial.marcar_guardado()
		avisar("Guardado %s." % doc.ruta_escena_res())
	else:
		avisar(doc.error, true)
	return err


func deshacer() -> void:
	if historial != null and historial.deshacer():
		avisar("Deshecho.")


func rehacer() -> void:
	if historial != null and historial.rehacer():
		avisar("Rehecho.")


func herramienta(h: int) -> void:
	vista.poner_herramienta(h)
	var botones := {VistaMapa3D.Herramienta.COLOCAR: boton_colocar, VistaMapa3D.Herramienta.PINCEL: boton_pincel,
			VistaMapa3D.Herramienta.GOMA: boton_goma, VistaMapa3D.Herramienta.EVENTOS: herr_eventos.boton,
		VistaMapa3D.Herramienta.WARPS: herr_warps.boton, VistaMapa3D.Herramienta.DISPARADORES: herr_disparadores.boton}
	(botones.get(h, boton_seleccionar) as Button).button_pressed = true
	_actualizar_barra_pincel()
	_panel_derecho()


## A la derecha, el panel de la herramienta: la paleta de modelos y el inspector del prop con las de
## Modelos, el panel de personajes con Personajes; con las de tiles, nada (la paleta de tiles está a la
## izquierda), así la vista es más ancha.
func _panel_derecho() -> void:
	var h := vista.herramienta
	var ev := h == VistaMapa3D.Herramienta.EVENTOS
	var modelos := h in [VistaMapa3D.Herramienta.SELECCIONAR, VistaMapa3D.Herramienta.COLOCAR,
			VistaMapa3D.Herramienta.PINCEL, VistaMapa3D.Herramienta.GOMA]
	var wa := h == VistaMapa3D.Herramienta.WARPS
	var di := h == VistaMapa3D.Herramienta.DISPARADORES
	herr_eventos.visible = ev
	herr_warps.visible = wa
	herr_disparadores.visible = di
	if di:
		herr_disparadores.llenar()
	paleta.visible = modelos
	inspector.visible = modelos
	derecha.visible = ev or modelos or wa or di
	if wa:
		herr_warps.llenar()
	if ev:
		vista.elegir(PackedStringArray())
		herr_eventos.llenar()


func _actualizar_barra_pincel() -> void:
	var h := vista.herramienta
	barra_pincel.visible = h == VistaMapa3D.Herramienta.PINCEL or h == VistaMapa3D.Herramienta.GOMA
	barra_pincel.actualizar()


func borrar() -> bool:
	if vista.seleccion.is_empty():
		return false
	return ejecutar(Comando3D.Borrar.new(vista.seleccion))


func duplicar() -> bool:
	if vista.seleccion.is_empty():
		return false
	var paso := vista.rejilla if vista.rejilla > 0.0 else 16.0
	var c := Comando3D.Duplicar.new(vista.seleccion, Vector3(paso, 0, 0))
	if ejecutar(c):
		vista.elegir(c.creados)
		return true
	return false


## Gira la selección `grados` alrededor de Y (cada prop sobre sí mismo).
func girar(grados: float) -> bool:
	return _transformar(func(t: Transform3D) -> Transform3D:
		return Transform3D(t.basis.rotated(Vector3.UP, deg_to_rad(grados)), t.origin), "Girar")


func mover(d: Vector3) -> bool:
	return _transformar(func(t: Transform3D) -> Transform3D:
		return Transform3D(t.basis, t.origin + d), "Mover")


## Pone el punto de apoyo de cada prop elegido (Apoyo3D: el origen, o la base de su caja si baja
## del origen) a la altura del terreno bajo él.
func al_suelo() -> bool:
	var cajas := {}
	for s in vista.seleccion:
		cajas[s] = ModeloGlb.caja(vista.nodos[s]) if vista.nodos.has(s) else AABB()
	var cambios := {}
	for s in vista.seleccion:
		var p := doc.prop(s)
		if not p.is_empty():
			cambios[s] = Apoyo3D.al_suelo(doc.terreno, p["transform"], cajas[s])
	return ejecutar(Comando3D.Transformar.new(cambios, "Al suelo")) if not cambios.is_empty() else false


func _transformar(f: Callable, nombre: String) -> bool:
	if vista.seleccion.is_empty():
		return false
	var cambios := {}
	for s in vista.seleccion:
		var p := doc.prop(s)
		if not p.is_empty():
			cambios[s] = f.call(p["transform"])
	return ejecutar(Comando3D.Transformar.new(cambios, nombre))


## Guarda y lanza el mapa en la pestaña Jugar con el jugador en la casilla del cursor.
func probar_aqui(ventana_aparte := false) -> Error:
	if doc == null:
		return ERR_UNCONFIGURED
	if guardar() != OK:
		return FAILED
	var c := vista.cursor if vista.hay_cursor else Vector2i(-1, -1)
	if c.x >= 0 and doc.terreno.bloquea(c):
		avisar("La casilla (%d, %d) bloquea el paso: se empieza en la llegada del mapa." % [c.x, c.y], true)
		c = Vector2i(-1, -1)
	return PlayTool.probar_mapa_3d(self, doc.ruta_escena_res(), c, RpgConst.DIR_SOUTH, ventana_aparte)


## Enciende o apaga la capa «Colisiones» (con su casilla de la barra).
func ver_colisiones(si: bool) -> void:
	if check_colisiones.button_pressed != si:
		check_colisiones.button_pressed = si
	else:
		vista.ver_colisiones(si)


func avisar(texto: String, es_error: bool = false) -> void:
	if estado == null:
		return
	estado.text = texto
	estado.theme_type_variation = NovaEstilo.TEXTO_ERROR if es_error else NovaEstilo.TEXTO_ESTADO


# --- Teclado ----------------------------------------------------------------------------------------

func _unhandled_key_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or doc == null:
		return
	var k := event as InputEventKey
	if k == null or not k.pressed:
		return
	if atajo(k):
		get_viewport().set_input_as_handled()


## Aplica el atajo de la tecla (true si era uno). Los de edición, solo con la vista enfocada.
func atajo(k: InputEventKey) -> bool:
	var ctrl := k.ctrl_pressed or k.meta_pressed
	match k.keycode:
		KEY_S:
			if ctrl:
				guardar()
				return true
		KEY_Z:
			if ctrl:
				if k.shift_pressed:
					rehacer()
				else:
					deshacer()
				return true
		KEY_Y:
			if ctrl:
				rehacer()
				return true
		KEY_F5:
			if ctrl:
				probar_aqui(k.shift_pressed)
				return true
	if not vista.has_focus():
		return false
	var paso := vista.rejilla if vista.rejilla > 0.0 else 1.0
	match k.keycode:
		KEY_DELETE, KEY_BACKSPACE:
			if herr_eventos.activo():
				return herr_eventos.borrar()
			if herr_warps.activo():
				return herr_warps.borrar()
			if herr_disparadores.activo():
				return herr_disparadores.borrar()
			return borrar()
		KEY_D:
			if ctrl:
				return duplicar()
		KEY_R:
			return girar(-90.0 if k.shift_pressed else 90.0)
		KEY_LEFT:
			return mover(Vector3(-paso, 0, 0))
		KEY_RIGHT:
			return mover(Vector3(paso, 0, 0))
		KEY_UP:
			return mover(Vector3(0, 0, -paso))
		KEY_DOWN:
			return mover(Vector3(0, 0, paso))
		KEY_PAGEUP:
			return mover(Vector3(0, paso, 0))
		KEY_PAGEDOWN:
			return mover(Vector3(0, -paso, 0))
		KEY_G:
			return al_suelo()
		KEY_B:
			vista.vista_bw2()
			return true
		KEY_F:
			vista.centrar()
			return true
		KEY_1:
			herramienta(VistaMapa3D.Herramienta.SELECCIONAR)
			return true
		KEY_2:
			herramienta(VistaMapa3D.Herramienta.COLOCAR)
			return true
		KEY_3:
			herramienta(VistaMapa3D.Herramienta.PINCEL)
			return true
		KEY_4:
			herramienta(VistaMapa3D.Herramienta.GOMA)
			return true
		KEY_5:
			herramienta(VistaMapa3D.Herramienta.EVENTOS)
			return true
		KEY_6:
			herramienta(VistaMapa3D.Herramienta.WARPS)
			return true
		KEY_7:
			herramienta(VistaMapa3D.Herramienta.DISPARADORES)
			return true
		KEY_P:
			herramienta_tiles(HerrTiles3D.Herr.PINCEL)
			return true
		KEY_E:
			herramienta_tiles(HerrTiles3D.Herr.GOMA)
			return true
		KEY_L:
			herramienta_tiles(HerrTiles3D.Herr.RELLENO)
			return true
		KEY_Q:
			herramienta_tiles(HerrTiles3D.Herr.RECTANGULO)
			return true
		KEY_I:
			herramienta_tiles(HerrTiles3D.Herr.CUENTAGOTAS)
			return true
		KEY_ESCAPE:
			herramienta(VistaMapa3D.Herramienta.SELECCIONAR)
			vista.elegir(PackedStringArray())
			herr_eventos.elegir("")
			return true
	return false


# --- Interfaz -----------------------------------------------------------------------------------------

func _al_cambiar() -> void:
	vista.refrescar_props()
	herr_terreno.refrescar()
	if doc != null and paleta_tiles.tileset != doc.terreno.tiles.tileset:
		_llenar_paleta_tiles()
	herr_tiles.refrescar()
	herr_eventos.refrescar()
	herr_eventos.llenar()
	herr_warps.llenar()
	herr_disparadores.llenar()
	_llenar_inspector()
	_actualizar()


func _actualizar() -> void:
	var hay := doc != null
	vista.visible = hay
	_sin_mapa.visible = not hay
	boton_guardar.disabled = not hay
	boton_cabecera.disabled = not hay
	boton_nuevo.disabled = raiz_abs.is_empty()
	boton_deshacer.disabled = historial == null or not historial.puede_deshacer()
	boton_rehacer.disabled = historial == null or not historial.puede_rehacer()
	boton_guardar.text = "Guardar*" if historial != null and historial.sucio() else "Guardar"


func _boton(texto: String, tip: String, f: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.tooltip_text = tip
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(f)
	barra.add_child(b)
	return b


func _crear_inspector() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.name = "Inspector3D"
	var titulo := Label.new()
	titulo.name = "Titulo"
	titulo.text = "Nada elegido"
	box.add_child(titulo)
	var modelo := Label.new()
	modelo.name = "Modelo"
	modelo.clip_text = true
	box.add_child(modelo)
	var suelo := Label.new()
	suelo.name = "Suelo"
	suelo.tooltip_text = "Si la base del prop toca el terreno (verde en la vista); G lo pone en el suelo"
	box.add_child(suelo)
	var grid := GridContainer.new()
	grid.name = "Campos"
	grid.columns = 2
	box.add_child(grid)
	for d in [["x", "X"], ["y", "Altura (Y)"], ["z", "Z"], ["giro", "Giro (°)"]]:
		var l := Label.new()
		l.text = d[1]
		grid.add_child(l)
		var s := SpinBox.new()
		s.min_value = -100000
		s.max_value = 100000
		s.step = 1.0
		s.allow_greater = true
		s.allow_lesser = true
		s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		s.value_changed.connect(func(_v: float) -> void: _al_editar_campo())
		grid.add_child(s)
		_campos[d[0]] = s
	var fila := HBoxContainer.new()
	fila.name = "Acciones"
	box.add_child(fila)
	for d in [["Girar 90°", func() -> void: girar(90.0)], ["Al suelo", func() -> void: al_suelo()],
			["Duplicar", func() -> void: duplicar()], ["Borrar", func() -> void: borrar()]]:
		var b := Button.new()
		b.text = d[0]
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(d[1])
		fila.add_child(b)
	return box


func _llenar_inspector() -> void:
	var titulo := inspector.get_node("Titulo") as Label
	var modelo := inspector.get_node("Modelo") as Label
	var sel := vista.seleccion
	var uno := sel.size() == 1 and doc != null and doc.tiene(sel[0])
	var suelo := inspector.get_node("Suelo") as Label
	for s: SpinBox in _campos.values():
		s.editable = uno
	# Sin un prop elegido no se enseñan los valores del último (los campos se vacían y se esconden).
	inspector.get_node("Campos").visible = uno
	for b: Button in inspector.get_node("Acciones").get_children():
		b.disabled = sel.is_empty() or doc == null
	if not uno:
		_llenando = true
		for s: SpinBox in _campos.values():
			s.value = 0.0
		_llenando = false
		modelo.text = ""
		modelo.tooltip_text = ""
		suelo.text = ""
		titulo.text = "Nada elegido" if sel.is_empty() or doc == null else "%d props elegidos" % sel.size()
		return
	var p := doc.prop(sel[0])
	var t: Transform3D = p["transform"]
	titulo.text = sel[0]
	modelo.text = p["modelo"]
	modelo.tooltip_text = p["modelo"]
	_llenando = true
	_campos["x"].value = t.origin.x
	_campos["y"].value = t.origin.y
	_campos["z"].value = t.origin.z
	var f := t.basis.z
	_campos["giro"].value = roundf(rad_to_deg(atan2(f.x, f.z)) * 100.0) / 100.0
	_llenando = false
	suelo.text = "Sobre el suelo: " + texto_suelo(sel[0])
	suelo.theme_type_variation = NovaEstilo.TEXTO_EXITO if suelo.text.ends_with("apoyado") \
			else NovaEstilo.TEXTO_ERROR if suelo.text.contains("enterrado") else NovaEstilo.TEXTO_AVISO
	paleta.marcar(p["modelo"])


## «apoyado», «flotando +N» o «enterrado −N» del prop `nombre` (Apoyo3D).
func texto_suelo(nombre: String) -> String:
	var p := doc.prop(nombre)
	if p.is_empty():
		return ""
	var caja := ModeloGlb.caja(vista.nodos[nombre]) if vista.nodos.has(nombre) else AABB()
	return Apoyo3D.texto(Apoyo3D.medir(doc.terreno, p["transform"], caja))


func _al_editar_campo() -> void:
	if _llenando or vista.seleccion.size() != 1 or doc == null:
		return
	var nombre := vista.seleccion[0]
	var giro := deg_to_rad(float(_campos["giro"].value))
	var t := Transform3D(Basis(Vector3.UP, giro), Vector3(_campos["x"].value, _campos["y"].value, _campos["z"].value))
	ejecutar(Comando3D.Transformar.new({nombre: t}, "Editar %s" % nombre))
