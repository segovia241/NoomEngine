extends Node
## Lienzo del editor de mapas (paquete 1A; main/Tool/editor_mapas/ui/lienzo/): en un proyecto nuevo
## abre emerald_town y map_test con MapaDoc y los enseña en un LienzoMapa. Comprueba que dibuja las
## TileMapLayer reales del modelo (pintar se ve sin copiar), el zoom (rueda en el puntero, atajos,
## ajustar), el desplazamiento (botón central, Espacio + arrastrar), la conversión píxel ↔ casilla
## (también en la capa «Buildings» de 8 px), la rejilla limitada a lo visible, las superposiciones de
## colisión, elevación y comportamiento, capas ocultas, el borde atenuado, el cursor, la vista previa
## de la herramienta (con dobles de SesionEditor y Herramienta: las clases son de 1C) y el
## rendimiento con un mapa de 256×256 (tiempos impresos con «MEDIDA»).
##   timeout 900 godot --headless --path . res://tests/test_editor_mapas_ui_lienzo.tscn
## Con ventana y capturas (PNG en la carpeta dada, y medidas de dibujo real):
##   timeout 900 godot --path . res://tests/test_editor_mapas_ui_lienzo.tscn -- --capturas=/tmp/lienzo

var failures := 0
var base := ""
var capturas := ""

const TOWN := "res://scenes/maps/emerald_town.tscn"
const TEST := "res://scenes/maps/map_test.tscn"
const GRANDE := "res://scenes/maps/prueba_grande.tscn"
const LADO_GRANDE := 256
const Vista := preload("res://main/Tool/editor_mapas/ui/lienzo/controles_vista.gd")


# --- Dobles de SesionEditor y Herramienta (las reales, con lo justo cambiado para la prueba) --------

## Herramienta que apunta las llamadas y devuelve la vista previa y el contorno que se le pongan.
class HerrDoble extends Herramienta:
	var llamadas: Array = []
	var previa: Array[Dictionary] = []
	var caja := Rect2i()
	var ident: StringName = &"lapiz"
	func id() -> StringName: return ident
	func cursor() -> Herramienta.Cursor: return Herramienta.Cursor.LAPIZ
	func pulsar(c: Vector2i, boton: MouseButton, mods: int) -> void: llamadas.append(["pulsar", c, boton, mods])
	func arrastrar(c: Vector2i, mods: int) -> void: llamadas.append(["arrastrar", c, mods])
	func soltar(c: Vector2i, mods: int) -> void: llamadas.append(["soltar", c, mods])
	func mover_cursor(c: Vector2i, mods: int) -> void: llamadas.append(["mover", c, mods])
	func cancelar() -> void: llamadas.append(["cancelar"])
	func vista_previa() -> Array[Dictionary]: return previa
	func contorno() -> Rect2i: return caja


## SesionEditor sin proyecto: el mapa activo se pone a mano (activar_doc) y cuenta los mover_cursor.
class SesionDoble extends SesionEditor:
	var movidas: int = 0
	func _init() -> void:
		super(null)
	func mover_cursor(c: Vector2i) -> void:
		movidas += 1
		super.mover_cursor(c)
	func poner_modo(m: int) -> void:
		modo = m
		modo_cambiado.emit(m)
	func activar_doc(m: MapaDoc) -> void:
		mapa = m
		mapa_activado.emit(m.ruta_res if m != null else "")


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func medida(texto: String) -> void:
	print("  MEDIDA " + texto)


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--capturas="):
			capturas = a.substr(11)
	if DisplayServer.get_name() == "headless":
		capturas = ""
	if not capturas.is_empty():
		DirAccess.make_dir_recursive_absolute(capturas)
		get_window().size = Vector2i(1280, 800)
	base = OS.get_temp_dir().path_join("nova_editor_mapas_ui_lienzo_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	check(manager.create_project(base, "Lienzo") == OK, "proyecto creado")
	var proyecto := ProyectoMapas.abrir(manager.project_path)
	check(proyecto.error.is_empty(), "ProyectoMapas abierto")

	_vista_sola()
	await _capas_reales(proyecto)
	await _zoom_y_desplazamiento(proyecto)
	await _conversion(proyecto)
	await _superposiciones(proyecto)
	await _herramienta_y_cursor(proyecto)
	await _rendimiento(proyecto)
	if not capturas.is_empty():
		await _capturas(proyecto)
	_terminar()


func _lienzo(tam := Vector2(800, 600)) -> LienzoMapa:
	var l := LienzoMapa.new()
	l.atajos_propios = false
	add_child(l)
	l.size = tam
	return l


func _abrir(proyecto: ProyectoMapas, ruta: String) -> MapaDoc:
	var m := MapaDoc.abrir(ruta, proyecto)
	check(m.error.is_empty(), "%s abierto %s" % [ruta.get_file(), m.error])
	return m


func _cerrar(l: LienzoMapa) -> void:
	remove_child(l)
	l.free()


# --- ControlesVista sin nodos ---------------------------------------------------------------------

func _vista_sola() -> void:
	var v := Vista.new()
	v.desplazamiento = Vector2(10, 20)
	v.zoom = 2.0
	check(v.mundo_a_pantalla(Vector2(16, 16)) == Vector2(42, 52), "vista: mundo → pantalla")
	check(v.pantalla_a_mundo(Vector2(42, 52)) == Vector2(16, 16), "vista: pantalla → mundo")
	var punto := Vector2(300, 200)
	var fijo := v.pantalla_a_mundo(punto)
	v.poner_zoom(4.0, punto)
	check(v.pantalla_a_mundo(punto).distance_to(fijo) < 0.5, "vista: el zoom deja quieto el punto del puntero")
	check(v.nivel(1) == 6.0 and v.nivel(-1) == 3.0 and v.nivel(2) == 8.0, "vista: niveles de zoom")
	v.zoom = 16.0
	check(v.nivel(1) == 16.0, "vista: no pasa del máximo")
	v.ajustar(Rect2(0, 0, 480, 416), Vector2(800, 600))
	check(v.zoom == 1.0, "vista: ajustar 30×26 casillas en 800×600 da 100 %% (%s)" % v.zoom)
	var r := v.rect_visible(Vector2(800, 600))
	check(r.encloses(Rect2(0, 0, 480, 416)), "vista: tras ajustar se ve el mapa entero")


# --- Capas reales, capas visibles, borde atenuado --------------------------------------------------

func _capas_reales(proyecto: ProyectoMapas) -> void:
	var m := _abrir(proyecto, TOWN)
	var l := _lienzo()
	l.mostrar_mapa(m)
	await get_tree().process_frame
	var mid := m.capa("Middle")
	check(mid.capa.is_inside_tree() and mid.capa.get_parent().name == "Capas", "la TileMapLayer viva de Middle está en el lienzo")
	var nombres: Array = []
	for k: CapaDoc in m.capas:
		nombres.append(k.capa.get_index())
	check(nombres == [0, 1, 2], "capas en el orden de la escena")
	var bmid := m.capa("Border/Middle")
	check(bmid.capa.get_parent().name == "Borde" and bmid.capa.z_index == 0, "capas de Border debajo, sin su z de la escena")
	var nodo_borde: Node2D = bmid.capa.get_parent()
	check(nodo_borde.modulate.r < 0.7 and nodo_borde.visible, "borde atenuado y visible")
	l.poner_opcion(&"borde", false)
	check(not nodo_borde.visible, "opción borde = false lo oculta")
	l.poner_opcion(&"borde", true)
	check(m.permisos.capa.is_inside_tree() and not m.permisos.capa.get_parent().visible, "Permissions montada pero oculta sin superposición de colisión")
	# Pintar en el modelo se ve en el lienzo: es la misma capa.
	var c := Vector2i(3, 3)
	var nueva := Vector4i(0, 1, 0, 0)
	m.poner_celdas("Middle", {c: nueva})
	check(mid.capa.get_cell_atlas_coords(c) == Vector2i(1, 0), "poner_celdas cambia la capa que se ve")
	# Capas ocultas
	l.poner_capa_visible("Top", false)
	check(not m.capa("Top").capa.visible and not l.capa_visible("Top"), "ocultar Top")
	l.poner_capa_visible("Top", true)
	check(m.capa("Top").capa.visible, "volver a mostrar Top")
	# Foco en la capa activa
	l.poner_opcion(&"capa_activa", "Middle")
	l.poner_opcion(&"foco_capa", true)
	check(m.capa("Top").capa.modulate.a < 0.5 and mid.capa.modulate.a == 1.0, "foco_capa atenúa las demás capas")
	l.poner_opcion(&"foco_capa", false)
	l.poner_opcion(&"capa_activa", "")
	check(m.capa("Top").capa.modulate.a == 1.0, "sin foco, todas enteras")
	# map_test: capa Buildings de 8 px y Permissions con modulate de la escena
	var t := _abrir(proyecto, TEST)
	l.mostrar_mapa(t)
	check(not mid.capa.is_inside_tree(), "al cambiar de mapa las capas del anterior salen del árbol")
	check(is_instance_valid(mid.capa), "… y no se liberan (son del MapaDoc)")
	check(t.capa("Buildings").capa.is_inside_tree() and t.capa("Buildings").tileset.tam_tile == Vector2i(8, 8),
		"map_test: Buildings (8 px) en el lienzo")
	l.mostrar_mapa(null)
	check(not t.capa("Buildings").capa.is_inside_tree(), "mostrar_mapa(null) suelta las capas")
	# Liberar el lienzo no libera las capas del modelo
	l.mostrar_mapa(m)
	_cerrar(l)
	check(is_instance_valid(mid.capa) and not mid.capa.is_inside_tree(), "liberar el lienzo deja las capas del MapaDoc vivas")
	check(m.celda("Middle", c) == nueva, "y el modelo sigue leyendo sus celdas")


# --- Zoom y desplazamiento -------------------------------------------------------------------------

func _zoom_y_desplazamiento(proyecto: ProyectoMapas) -> void:
	var m := _abrir(proyecto, TOWN)
	var l := _lienzo()
	l.mostrar_mapa(m)
	await get_tree().process_frame
	check(l.zoom() == 1.0, "al abrir, ajusta (30×26 en 800×600 → 100 %%: %s)" % l.zoom())
	check(l.rect_casillas_visible().encloses(Rect2i(0, 0, 30, 26)), "se ve el mapa entero")
	var mundo: Node2D = l.get_node("Mundo")
	# Rueda: zoom en el puntero
	var p := Vector2(250, 180)
	var antes := l.vista.pantalla_a_mundo(p)
	l._gui_input(_rueda(MOUSE_BUTTON_WHEEL_UP, p))
	check(l.zoom() == 1.5, "rueda arriba: siguiente nivel (%s)" % l.zoom())
	check(l.vista.pantalla_a_mundo(p).distance_to(antes) < 1.0, "rueda: el punto bajo el puntero no se mueve")
	check(mundo.scale == Vector2(1.5, 1.5) and mundo.position == l.vista.desplazamiento, "el zoom es la escala del Node2D y el pan su posición")
	l._gui_input(_rueda(MOUSE_BUTTON_WHEEL_DOWN, p))
	l._gui_input(_rueda(MOUSE_BUTTON_WHEEL_DOWN, p))
	check(l.zoom() == 0.75, "rueda abajo dos veces: 75 %% (%s)" % l.zoom())
	# Atajos
	l.manejar_atajo(_tecla(KEY_EQUAL, true))
	check(l.zoom() == 1.0, "Ctrl+= acerca")
	l.manejar_atajo(_tecla(KEY_PLUS, true))
	l.manejar_atajo(_tecla(KEY_KP_ADD, true))
	check(l.zoom() == 2.0, "Ctrl++ y Ctrl+(teclado numérico) acercan")
	l.manejar_atajo(_tecla(KEY_MINUS, true))
	check(l.zoom() == 1.5, "Ctrl+− aleja")
	l.manejar_atajo(_tecla(KEY_0, true))
	check(l.zoom() == 1.0, "Ctrl+0: 100 %")
	l.poner_zoom(8.0)
	l.manejar_atajo(_tecla(KEY_9, true))
	check(l.zoom() == 1.0 and l.rect_casillas_visible().encloses(Rect2i(0, 0, 30, 26)), "Ctrl+9 ajusta")
	check(not l.manejar_atajo(_tecla(KEY_EQUAL, false)), "= sin Ctrl no es un atajo del lienzo")
	l.manejar_atajo(_tecla(KEY_G, true))
	check(l.opcion(&"rejilla") == false, "Ctrl+G apaga la rejilla")
	l.manejar_atajo(_tecla(KEY_G, true))
	l.manejar_atajo(_tecla(KEY_C, false))
	check(l.opcion(&"cursor") == false, "C apaga el cursor")
	l.manejar_atajo(_tecla(KEY_C, false))
	# Botón central: desplazar
	var d0 := l.vista.desplazamiento
	l._gui_input(_boton(MOUSE_BUTTON_MIDDLE, true, Vector2(100, 100)))
	l._gui_input(_movimiento(Vector2(140, 90), Vector2(40, -10)))
	l._gui_input(_boton(MOUSE_BUTTON_MIDDLE, false, Vector2(140, 90)))
	check(l.vista.desplazamiento == d0 + Vector2(40, -10), "botón central + arrastrar desplaza")
	check(mundo.position == d0 + Vector2(40, -10), "… y mueve el Node2D")
	# Espacio + botón izquierdo
	l._input(_tecla(KEY_SPACE, false))
	l._gui_input(_boton(MOUSE_BUTTON_LEFT, true, Vector2(100, 100)))
	l._gui_input(_movimiento(Vector2(90, 130), Vector2(-10, 30)))
	l._gui_input(_boton(MOUSE_BUTTON_LEFT, false, Vector2(90, 130)))
	var suelta := _tecla(KEY_SPACE, false)
	suelta.pressed = false
	l._input(suelta)
	check(l.vista.desplazamiento == d0 + Vector2(30, 20), "Espacio + arrastrar desplaza")
	# Mayús + rueda: horizontal
	var d1 := l.vista.desplazamiento
	var r := _rueda(MOUSE_BUTTON_WHEEL_UP, p)
	r.shift_pressed = true
	l._gui_input(r)
	check(l.vista.desplazamiento.y == d1.y and l.vista.desplazamiento.x != d1.x and l.zoom() == 1.0, "Mayús + rueda desplaza en horizontal")
	# El zoom de cada mapa se recuerda
	l.poner_zoom(3.0)
	var t := _abrir(proyecto, TEST)
	l.mostrar_mapa(t)
	l.mostrar_mapa(m)
	check(l.zoom() == 3.0, "al volver a un mapa recupera su zoom")
	# Señal
	var vistas: Array = []
	l.vista_cambiada.connect(func(z: float, _d: Vector2) -> void: vistas.append(z))
	l.acercar()
	check(vistas == [4.0], "vista_cambiada al hacer zoom")
	_cerrar(l)


# --- Conversión píxel ↔ casilla --------------------------------------------------------------------

func _conversion(proyecto: ProyectoMapas) -> void:
	var m := _abrir(proyecto, TOWN)
	var l := _lienzo()
	l.mostrar_mapa(m)
	var ok := true
	for z: float in [0.25, 0.75, 1.0, 1.5, 4.0, 16.0]:
		l.poner_zoom(z)
		l.desplazar(Vector2(13, -7))
		for c: Vector2i in [Vector2i(0, 0), Vector2i(29, 25), Vector2i(-3, -2), Vector2i(31, 27), Vector2i(12, 8)]:
			var px := l.casilla_a_pixel(c)
			var lado := MapaDoc.TILE * z
			if l.pixel_a_casilla(px + Vector2(0.01, 0.01)) != c or l.pixel_a_casilla(px + Vector2(lado - 0.01, lado - 0.01)) != c:
				ok = false
				print("    conversión mal: zoom %s casilla %s" % [z, c])
			if l.pixel_a_casilla(px - Vector2(0.01, 0.01)) != c - Vector2i.ONE:
				ok = false
	check(ok, "pixel_a_casilla(casilla_a_pixel(c)) = c con 6 zooms, desplazado y fuera del mapa")
	l.vista.zoom = 2.0
	l.vista.desplazamiento = Vector2(100, 50)
	check(l.pixel_a_casilla(Vector2(100, 50)) == Vector2i(0, 0) and l.pixel_a_casilla(Vector2(131.9, 81.9)) == Vector2i(0, 0)
		and l.pixel_a_casilla(Vector2(132, 82)) == Vector2i(1, 1) and l.pixel_a_casilla(Vector2(99, 49)) == Vector2i(-1, -1),
		"zoom 200 %: los bordes de la casilla (0,0) caen donde deben")
	var t := _abrir(proyecto, TEST)
	l.mostrar_mapa(t)
	l.vista.zoom = 2.0
	l.vista.desplazamiento = Vector2.ZERO
	check(l.pixel_a_celda(Vector2(40, 40), "Buildings") == Vector2i(2, 2) and l.pixel_a_celda(Vector2(40, 40), "Middle") == Vector2i(1, 1),
		"pixel_a_celda en la rejilla de cada capa (Buildings 8 px, Middle 16 px)")
	check(l.tam_rejilla() == Vector2i(16, 16), "rejilla de casillas sin capa activa")
	l.poner_opcion(&"capa_activa", "Buildings")
	check(l.tam_rejilla() == Vector2i(8, 8), "con Buildings activa, la rejilla y el cursor van de 8 en 8")
	l.poner_opcion(&"capa_activa", "")
	_cerrar(l)


# --- Superposiciones -------------------------------------------------------------------------------

func _superposiciones(proyecto: ProyectoMapas) -> void:
	var m := _abrir(proyecto, TOWN)
	var s := SesionDoble.new()
	s.activar_doc(m)
	var l := _lienzo()
	l.conectar_sesion(s)
	check(l.mapa == m, "con sesión, enseña su mapa activo")
	await get_tree().process_frame
	var nodo_perm: Node2D = m.permisos.capa.get_parent()
	check(not nodo_perm.visible, "colisión oculta en modo MAPA")
	s.poner_modo(1)   # SesionEditor.Modo.COLISION
	check(nodo_perm.visible, "en modo COLISION se ve la capa de permisos")
	s.poner_opcion(&"opacidad_colision", 0.8)
	check(is_equal_approx(m.permisos.capa.modulate.a, 0.8), "opacidad de la colisión = opción opacidad_colision")
	s.poner_modo(0)
	l.ver_colision = true
	check(nodo_perm.visible, "ver_colision la enseña en cualquier modo")
	l.poner_capa_visible(MapaDoc.PERMISOS, false)
	check(not nodo_perm.visible, "… salvo si se oculta la capa Permissions")
	l.poner_capa_visible(MapaDoc.PERMISOS, true)
	l.ver_colision = false
	# Elevación: una textura de 1 px por casilla con el color de su elevación
	l.ver_elevacion = true
	var spr_e: Sprite2D = l.get_node("Mundo/Datos/Elevacion")
	check(spr_e.visible and spr_e.texture != null and spr_e.texture.get_size() == Vector2(30, 26), "elevación: textura 30×26")
	var c := Vector2i(10, 10)
	check(_casi(l._img_elevacion.get_pixelv(c), LienzoMapa.color_elevacion(m.elevacion(c))), "elevación: color de la casilla (10,10) = su elevación %d" % m.elevacion(c))
	m.poner_celdas(MapaDoc.PERMISOS, {c: Vector4i(0, 0, 7, 0)})
	check(_casi(l._img_elevacion.get_pixelv(c), LienzoMapa.color_elevacion(7)), "elevación: se actualiza al pintar permisos")
	# Comportamiento
	l.ver_comportamientos = true
	var spr_c: Sprite2D = l.get_node("Mundo/Datos/Comportamiento")
	check(spr_c.visible and spr_c.texture != null, "comportamiento: textura")
	var con_comp := Vector2i(-1, -1)
	for y in m.tamano.y:
		for x in m.tamano.x:
			if con_comp.x < 0 and l.comportamiento_en(Vector2i(x, y)) > 0:
				con_comp = Vector2i(x, y)
	check(con_comp.x >= 0, "emerald_town tiene casillas con comportamiento (primera %s = 0x%02X)" % [con_comp, l.comportamiento_en(con_comp) if con_comp.x >= 0 else 0])
	if con_comp.x >= 0:
		var cat := m.tileset_metatiles.catalogo()
		check(l.comportamiento_en(con_comp) == cat.comportamiento(m.bloque(con_comp).metatile), "comportamiento = el del catálogo para su metatile")
		check(l._img_comportamiento.get_pixelv(con_comp).a > 0.0, "comportamiento: la casilla tiene color")
		# Pintar un metatile sin comportamiento lo borra de la superposición
		var normal := -1
		for id in cat.ids():
			if cat.comportamiento(id) == 0:
				normal = id
				break
		m.poner_bloques({con_comp: Bloque.crear(normal)}, false)
		check(l.comportamiento_en(con_comp) == 0 and l._img_comportamiento.get_pixelv(con_comp).a == 0.0, "comportamiento: se actualiza al pintar un bloque")
	# Números con zoom alto
	l.poner_zoom(4.0)
	l.centrar_en(Vector2i(10, 10))
	await _dibujar()
	check(l.estadisticas()["numeros"] > 0, "con zoom 400 %% salen números de elevación y comportamiento (%d)" % l.estadisticas()["numeros"])
	l.poner_zoom(1.0)
	await _dibujar()
	check(l.estadisticas()["numeros"] == 0, "con zoom 100 % no salen números")
	l.ver_elevacion = false
	l.ver_comportamientos = false
	check(not spr_e.visible and not spr_c.visible, "apagar las superposiciones de datos")
	# Rejilla: solo lo visible
	l.poner_zoom(4.0)
	l.centrar_en(Vector2i(15, 13))
	await _dibujar()
	var est := l.estadisticas()
	check(est["salto_rejilla"] == 1 and est["lineas_rejilla"] > 0 and est["lineas_rejilla"] <= 800 / 64 + 600 / 64 + 6,
		"rejilla a 400 %%: solo las líneas visibles (%d)" % est["lineas_rejilla"])
	l.poner_zoom(0.25)
	await _dibujar()
	est = l.estadisticas()
	check(est["salto_rejilla"] == 2, "rejilla a 25 %%: una línea cada 2 casillas (salto %d)" % est["salto_rejilla"])
	l.poner_opcion(&"rejilla", false)
	await _dibujar()
	check(l.estadisticas()["lineas_rejilla"] == 0, "rejilla apagada: ninguna línea")
	l.poner_opcion(&"rejilla", true)
	_cerrar(l)


# --- Herramienta, cursor y vista previa ------------------------------------------------------------

func _herramienta_y_cursor(proyecto: ProyectoMapas) -> void:
	var m := _abrir(proyecto, TOWN)
	var s := SesionDoble.new()
	var h := HerrDoble.new()
	s.herramienta = h
	s.seleccion = SeleccionMetatiles.new()
	s.activar_doc(m)
	var l := _lienzo()
	l.conectar_sesion(s)
	l.vista.zoom = 2.0
	l.vista.desplazamiento = Vector2.ZERO
	l._aplicar_vista()
	check(l.mouse_default_cursor_shape == Control.CURSOR_CROSS, "forma del ratón según Herramienta.cursor()")
	l._notification(Control.NOTIFICATION_MOUSE_ENTER)
	s.movidas = 0
	l._gui_input(_movimiento(Vector2(70, 40), Vector2(1, 0)))     # casilla (2, 1)
	check(s.cursor == Vector2i(2, 1) and s.movidas == 1, "mover el ratón llama a SesionEditor.mover_cursor con la casilla (%s, %d)" % [s.cursor, s.movidas])
	check(h.llamadas.back() == ["mover", Vector2i(2, 1), 0], "… y a Herramienta.mover_cursor")
	l._gui_input(_movimiento(Vector2(75, 45), Vector2(5, 5)))
	check(s.movidas == 1, "dentro de la misma casilla no se repite")
	h.llamadas.clear()
	var ev := _boton(MOUSE_BUTTON_LEFT, true, Vector2(70, 40))
	ev.shift_pressed = true
	l._gui_input(ev)
	l._gui_input(_movimiento(Vector2(102, 40), Vector2(32, 0)))   # casilla (3, 1)
	l._gui_input(_movimiento(Vector2(134, 72), Vector2(32, 32)))  # casilla (4, 2)
	l._gui_input(_boton(MOUSE_BUTTON_LEFT, false, Vector2(134, 72)))
	check(h.llamadas.size() == 4 and h.llamadas[0] == ["pulsar", Vector2i(2, 1), MOUSE_BUTTON_LEFT, KEY_MASK_SHIFT],
		"pulsar con Mayús llega a la herramienta con su casilla y modificador")
	check(h.llamadas.size() == 4 and h.llamadas[1][0] == "arrastrar" and h.llamadas[1][1] == Vector2i(3, 1)
		and h.llamadas[2][1] == Vector2i(4, 2) and h.llamadas[3] == ["soltar", Vector2i(4, 2), 0], "arrastrar y soltar")
	h.llamadas.clear()
	l._gui_input(_boton(MOUSE_BUTTON_RIGHT, true, Vector2(10, 10)))
	l.manejar_atajo(_tecla(KEY_ESCAPE, false))
	l._gui_input(_boton(MOUSE_BUTTON_RIGHT, false, Vector2(10, 10)))
	check(h.llamadas.size() == 2 and h.llamadas[0][2] == MOUSE_BUTTON_RIGHT and h.llamadas[1] == ["cancelar"],
		"clic derecho a la herramienta; Esc en mitad del trazo cancela (y no se suelta después)")
	# Cursor de casilla y de pincel
	check(l.cursor_visible() and l.rect_cursor() == Rect2i(0, 0, 1, 1), "cursor de casilla bajo el ratón")
	s.seleccion.tam = Vector2i(3, 2)
	check(l.rect_cursor().size == Vector2i(3, 2), "con el lápiz, el cursor es del tamaño del pincel")
	h.ident = &"cubo"
	check(l.rect_cursor().size == Vector2i.ONE, "con otra herramienta, una casilla")
	s.poner_opcion(&"cursor", false)
	check(not l.cursor_visible(), "opción cursor = false lo oculta")
	s.poner_opcion(&"cursor", true)
	l._notification(Control.NOTIFICATION_MOUSE_EXIT)
	check(not l.cursor_visible(), "sin ratón encima, sin cursor")
	# Vista previa: metatile, celda de capa y color; solo lo visible
	var cat := m.tileset_metatiles.catalogo()
	var id: int = cat.ids()[5]
	h.previa = [{"casilla": Vector2i(1, 1), "metatile": id}, {"casilla": Vector2i(2, 1), "capa": "Middle", "celda": cat.abajo(id)},
		{"casilla": Vector2i(3, 1), "color": Color(1, 0, 0, 0.4)}, {"casilla": Vector2i(500, 500), "metatile": id}]
	h.caja = Rect2i(1, 1, 3, 1)
	h.vista_previa_cambiada.emit()
	await _dibujar()
	check(l.vista_previa_actual().size() == 4 and l.estadisticas()["vista_previa"] == 3,
		"vista previa: 3 elementos dibujados, el de fuera de la vista no (%d)" % l.estadisticas()["vista_previa"])
	check(l.contorno_actual() == Rect2i(1, 1, 3, 1), "contorno de la herramienta")
	# Cambiar de herramienta vuelve a leer su vista previa
	var h2 := HerrDoble.new()
	s.herramienta = h2
	s.herramienta_cambiada.emit(&"cubo")
	h.previa = []
	h.vista_previa_cambiada.emit()      # la antigua ya no está conectada
	check(l.vista_previa_actual().is_empty(), "al cambiar de herramienta se desconecta la anterior")
	# Cambiar de mapa activo desde la sesión
	var t := _abrir(proyecto, TEST)
	s.activar_doc(t)
	check(l.mapa == t and t.capa("Buildings").capa.is_inside_tree(), "mapa_activado de la sesión cambia el mapa del lienzo")
	_cerrar(l)


# --- Rendimiento con un mapa de 256×256 ------------------------------------------------------------

func _rendimiento(proyecto: ProyectoMapas) -> void:
	var t0 := Time.get_ticks_usec()
	_crear_mapa_grande(proyecto)
	medida("generar la escena de %d×%d: %.0f ms" % [LADO_GRANDE, LADO_GRANDE, (Time.get_ticks_usec() - t0) / 1000.0])
	t0 = Time.get_ticks_usec()
	var m := _abrir(proyecto, GRANDE)
	var abrir_ms := (Time.get_ticks_usec() - t0) / 1000.0
	medida("MapaDoc.abrir del mapa grande: %.0f ms" % abrir_ms)
	check(m.tamano == Vector2i(LADO_GRANDE, LADO_GRANDE) and m.capa("Middle").usadas().size() > 60000,
		"mapa grande: %s, %d celdas en Middle" % [m.tamano, m.capa("Middle").usadas().size()])
	var tam := Vector2(1280, 800)
	var l := _lienzo(tam)
	t0 = Time.get_ticks_usec()
	l.mostrar_mapa(m)
	await get_tree().process_frame
	await get_tree().process_frame
	var montar_ms := (Time.get_ticks_usec() - t0) / 1000.0
	medida("mostrar_mapa + 2 fotogramas (cuadrantes de 4 capas de 65536 celdas): %.0f ms" % montar_ms)
	check(montar_ms < 3000.0, "montar el mapa grande en menos de 3 s (%.0f ms)" % montar_ms)
	# Superposición con el mapa entero a la vista (zoom mínimo) y con zoom 400 %.
	for z: float in [l.zoom(), 1.0, 4.0]:
		l.poner_zoom(z)
		l.centrar_en(Vector2i(128, 128))
		l.ver_colision = true
		await _dibujar()
		var est := l.estadisticas()
		medida("superposición a %d %%: %d µs, %d líneas (una cada %d casillas)" % [z * 100, est["dibujo_us"], est["lineas_rejilla"], est["salto_rejilla"]])
		check(est["lineas_rejilla"] <= int(tam.x / 6) + int(tam.y / 6) + 4, "zoom %d %%: rejilla acotada a lo visible (%d líneas)" % [z * 100, est["lineas_rejilla"]])
		check(est["dibujo_us"] < 8000, "zoom %d %%: dibujar la superposición < 8 ms (%d µs)" % [z * 100, est["dibujo_us"]])
	# Referencia: 120 fotogramas sin tocar nada (lo que cuesta el bucle de Godot aquí)
	t0 = Time.get_ticks_usec()
	for i in 120:
		await get_tree().process_frame
	medida("referencia, fotograma sin cambios: %.2f ms" % ((Time.get_ticks_usec() - t0) / 1000.0 / 120.0))
	# Desplazar y hacer zoom: 120 fotogramas
	l.poner_zoom(1.0)
	t0 = Time.get_ticks_usec()
	for i in 120:
		l.desplazar(Vector2(-7, -4))
		if i % 30 == 29:
			l.acercar()
		await get_tree().process_frame
	var pan_ms := (Time.get_ticks_usec() - t0) / 1000.0 / 120.0
	medida("desplazar / zoom: %.2f ms por fotograma (120 fotogramas)" % pan_ms)
	check(pan_ms < 16.6, "desplazar el mapa grande va a más de 60 fps de CPU (%.2f ms)" % pan_ms)
	# Un trazo de lápiz a 400 %: una celda por fotograma en 4 capas + permisos, con cursor y vista previa
	var s := SesionDoble.new()
	var h := HerrDoble.new()
	s.herramienta = h
	s.seleccion = SeleccionMetatiles.new()
	s.activar_doc(m)
	l.conectar_sesion(s)
	l.poner_zoom(4.0)
	l.centrar_en(Vector2i(128, 128))
	l._notification(Control.NOTIFICATION_MOUSE_ENTER)
	var cat := m.tileset_metatiles.catalogo()
	var ids := cat.ids()
	t0 = Time.get_ticks_usec()
	for i in 120:
		var p := Vector2(300 + i * 5, 300 + (i % 20) * 3)
		l._gui_input(_movimiento(p, Vector2(5, 3)))
		var c := l.pixel_a_casilla(p)
		m.poner_bloques({c: Bloque.crear(ids[i % ids.size()], 0, 3)}, true)
		h.previa = [{"casilla": c, "metatile": ids[(i + 1) % ids.size()]}]
		h.vista_previa_cambiada.emit()
		await get_tree().process_frame
	var trazo_ms := (Time.get_ticks_usec() - t0) / 1000.0 / 120.0
	medida("trazo de lápiz a 400 %%: %.2f ms por fotograma (120 fotogramas)" % trazo_ms)
	check(trazo_ms < 16.6, "pintar en el mapa grande va a más de 60 fps de CPU (%.2f ms)" % trazo_ms)
	# Superposiciones de datos en el mapa entero
	t0 = Time.get_ticks_usec()
	l.ver_elevacion = true
	medida("superposición de elevación (65536 casillas): %.0f ms" % ((Time.get_ticks_usec() - t0) / 1000.0))
	t0 = Time.get_ticks_usec()
	l.ver_comportamientos = true
	var comp_ms := (Time.get_ticks_usec() - t0) / 1000.0
	medida("superposición de comportamiento (65536 casillas): %.0f ms" % comp_ms)
	check(comp_ms < 3000.0, "comportamientos del mapa grande en menos de 3 s (%.0f ms)" % comp_ms)
	t0 = Time.get_ticks_usec()
	for i in 60:
		m.poner_bloques({Vector2i(100 + i, 100): Bloque.crear(ids[i % ids.size()], 0, 3)}, true)
		await get_tree().process_frame
	var datos_ms := (Time.get_ticks_usec() - t0) / 1000.0 / 60.0
	medida("pintar con elevación y comportamiento a la vista: %.2f ms por fotograma" % datos_ms)
	check(datos_ms < 16.6, "pintar con las superposiciones de datos sigue a 60 fps de CPU (%.2f ms)" % datos_ms)
	if not capturas.is_empty():
		await _medir_con_ventana(l)
	l.ver_elevacion = false
	l.ver_comportamientos = false
	_cerrar(l)


## Con ventana: tiempo real de dibujo (RenderingServer.force_draw) del mapa grande.
func _medir_con_ventana(l: LienzoMapa) -> void:
	for z: float in [0.25, 1.0, 4.0]:
		l.poner_zoom(z)
		l.centrar_en(Vector2i(128, 128))
		await get_tree().process_frame
		RenderingServer.force_draw(false)
		var t0 := Time.get_ticks_usec()
		for i in 30:
			l.desplazar(Vector2(-3, -2))
			RenderingServer.force_draw(false)
		medida("ventana, zoom %d %%: %.2f ms por fotograma dibujado (force_draw)" % [z * 100, (Time.get_ticks_usec() - t0) / 1000.0 / 30.0])


## prueba_grande.tscn: emerald_town con map_size 256×256 y sus capas repetidas en mosaico (sin Border).
func _crear_mapa_grande(proyecto: ProyectoMapas) -> void:
	var doc := TscnDocumento.leer(proyecto.a_abs(TOWN))
	doc.raiz().poner("map_size", Vector2i(LADO_GRANDE, LADO_GRANDE))
	doc.quitar_nodo("Border")
	doc.raiz().quitar("metadata/nova_borde")
	for n: String in ["Bottom", "Middle", "Top", "Permissions"]:
		var sec := doc.nodo(n)
		var celdas := CapaDoc.leer_datos(CapaDoc.datos_de_crudo(sec.crudo("tile_map_data")))
		var bytes := PackedByteArray()
		bytes.resize(2 + LADO_GRANDE * LADO_GRANDE * 12)
		var i := 2
		for y in LADO_GRANDE:
			for x in LADO_GRANDE:
				var v: Variant = celdas.get(Vector2i(x % 30, y % 26))
				if v == null:
					continue
				bytes.encode_s16(i, x)
				bytes.encode_s16(i + 2, y)
				bytes.encode_u16(i + 4, v.x)
				bytes.encode_u16(i + 6, v.y)
				bytes.encode_u16(i + 8, v.z)
				bytes.encode_u16(i + 10, v.w)
				i += 12
		bytes.resize(i)
		sec.poner_crudo("tile_map_data", CapaDoc.texto_datos(bytes))
	check(doc.guardar(proyecto.a_abs(GRANDE)) == OK, "escena de %d×%d guardada %s" % [LADO_GRANDE, LADO_GRANDE, doc.error])


# --- Capturas (solo con ventana y --capturas=) -----------------------------------------------------

func _capturas(proyecto: ProyectoMapas) -> void:
	var fondo := PanelContainer.new()
	fondo.theme_type_variation = NovaEstilo.PANEL_HUNDIDO
	add_child(fondo)
	fondo.size = get_viewport().get_visible_rect().size
	var l := LienzoMapa.new()
	fondo.add_child(l)
	await get_tree().process_frame
	var town := _abrir(proyecto, TOWN)
	var s := SesionDoble.new()
	var h := HerrDoble.new()
	s.herramienta = h
	s.seleccion = SeleccionMetatiles.new()
	s.activar_doc(town)
	l.conectar_sesion(s)
	l.ajustar()
	await _captura("emerald_town_ajustado")
	l.poner_zoom(3.0)
	l.centrar_en(Vector2i(10, 9))
	l._notification(Control.NOTIFICATION_MOUSE_ENTER)
	s.seleccion.tam = Vector2i(2, 2)
	l._gui_input(_movimiento(l.casilla_a_pixel(Vector2i(8, 10)) + Vector2(4, 4), Vector2.ONE))
	h.previa = []
	for dy in 2:
		for dx in 2:
			h.previa.append({"casilla": Vector2i(8 + dx, 10 + dy), "metatile": town.bloque(Vector2i(4 + dx, 6 + dy)).metatile})
	h.caja = Rect2i(12, 4, 4, 3)
	h.vista_previa_cambiada.emit()
	await _captura("emerald_town_300_cursor_vista_previa")
	h.previa = []
	h.caja = Rect2i()
	h.vista_previa_cambiada.emit()
	s.poner_modo(1)
	await _captura("emerald_town_300_colision")
	s.poner_modo(0)
	l.ver_elevacion = true
	await _captura("emerald_town_300_elevacion")
	l.ver_elevacion = false
	l.ver_comportamientos = true
	await _captura("emerald_town_300_comportamiento")
	l.ver_comportamientos = false
	var t := _abrir(proyecto, TEST)
	s.activar_doc(t)
	l.ajustar()
	await _captura("map_test_ajustado")
	s.poner_opcion(&"capa_activa", "Buildings")
	l.poner_zoom(4.0)
	l.centrar_en(Vector2i(30, 20))
	await _captura("map_test_400_buildings_8px")
	s.poner_opcion(&"capa_activa", "")
	s.activar_doc(MapaDoc.abrir(GRANDE, proyecto))
	l.ajustar()
	await _captura("prueba_grande_256_ajustado")
	l.conectar_sesion(null)
	l.mostrar_mapa(null)
	fondo.queue_free()
	await get_tree().process_frame


func _captura(nombre: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	RenderingServer.force_draw()
	var img := get_viewport().get_texture().get_image()
	var ruta := capturas.path_join(nombre + ".png")
	check(img.save_png(ruta) == OK, "captura " + ruta)


# --- Utilidades ------------------------------------------------------------------------------------

func _casi(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) < 0.01 and absf(a.g - b.g) < 0.01 and absf(a.b - b.b) < 0.01 and absf(a.a - b.a) < 0.01


func _dibujar() -> void:
	await get_tree().process_frame
	await get_tree().process_frame


func _rueda(boton: MouseButton, p: Vector2) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = boton
	e.pressed = true
	e.position = p
	return e


func _boton(boton: MouseButton, pulsado: bool, p: Vector2) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = boton
	e.pressed = pulsado
	e.position = p
	return e


func _movimiento(p: Vector2, rel: Vector2) -> InputEventMouseMotion:
	var e := InputEventMouseMotion.new()
	e.position = p
	e.relative = rel
	return e


func _tecla(k: Key, ctrl: bool) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	e.ctrl_pressed = ctrl
	return e


func _terminar() -> void:
	LectorTileset.vaciar_cache()
	_borrar_carpeta(base)
	check(not DirAccess.dir_exists_absolute(base), "carpeta temporal borrada")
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
