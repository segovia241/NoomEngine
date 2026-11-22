extends Node
## Inspector de eventos y capa de eventos del lienzo (paquete 2B; main/Tool/editor_mapas/ui/inspector/
## y ui/lienzo/capa_eventos.gd). En un proyecto nuevo abre emerald_town y map_test con una
## SesionEditor real y comprueba:
## - la capa de eventos dibuja cada PNJ con su sprite de overworld real (el RpgObjectGraphics de su
##   «graphics», leído del .tres del proyecto) en el fotograma de su dirección (la de su
##   movement_type), los warps, carteles y objetos sin sprite con icono y los disparadores con su
##   rectángulo; se ve en el modo Eventos (o con «eventos_en_mapa»); resalta los elegidos; lo
##   arrastrado con el Puntero (con un doble del CmdEventoMover de 2A) se mueve y se deshace;
##   doble clic en un warp pide abrir su destino;
## - el inspector: lista por tipo, formulario del elegido con un control por campo, ediciones con
##   comando y deshacer (número, texto, texto largo, desplegable, casilla, dirección, tamaño del
##   disparador), el texto de la escena vuelve a ser el del archivo tras deshacerlo todo;
## - el selector de sprite: ofrece todos los ProyectoMapas.graficos_personajes() (con los de B2W2
##   de data/characters/bw2/) con icono, filtra, y elegir uno cambia «graphics» (y el lienzo) con
##   deshacer.
## CmdPropiedad (2A) y PksEtiquetas (2C) se usan si existen; si no, los sustitutos del inspector.
##   timeout 900 godot --headless --path . res://tests/test_editor_mapas_ui_inspector.tscn
## Con ventana y capturas (PNG en la carpeta dada):
##   timeout 900 godot --path . res://tests/test_editor_mapas_ui_inspector.tscn -- --capturas=/tmp/inspector

var failures := 0
var base := ""
var capturas := ""

const TOWN := "res://scenes/maps/emerald_town.tscn"
const TEST := "res://scenes/maps/map_test.tscn"
const PC := "res://scenes/maps/emerald_pokecenter.tscn"
const Graficos := preload("res://main/Tool/editor_mapas/ui/inspector/graficos_overworld.gd")
const Datos := preload("res://main/Tool/editor_mapas/ui/inspector/datos_evento.gd")
## Los sprites de B2W2 que pide el diseño (fase 2).
const BW2: PackedStringArray = ["nate", "rosa", "youngster", "lass", "hiker", "nurse", "clerk_m",
	"clerk_f", "scientist_m", "rival", "bianca"]


## Doble del CmdEventoMover de 2A: mueve los eventos `delta` casillas; se funde al arrastrar.
class CmdMoverDoble extends Comando:
	var eventos: Array[EventoDoc] = []
	var delta := Vector2i.ZERO
	func _init() -> void: id = Comando.Id.MOVER_EVENTOS
	func hacer(_m: MapaDoc) -> void:
		for e in eventos: e.poner_casilla(e.casilla() + delta)
	func deshacer(_m: MapaDoc) -> void:
		for e in eventos: e.poner_casilla(e.casilla() - delta)
	func nombre() -> String: return "Mover eventos"
	func fusionar(o: Comando) -> bool:
		if not o is CmdMoverDoble or (o as CmdMoverDoble).eventos != eventos:
			return false
		delta += (o as CmdMoverDoble).delta
		return true
	func vacio() -> bool: return delta == Vector2i.ZERO


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--capturas="):
			capturas = a.substr(11)
	if DisplayServer.get_name() == "headless":
		capturas = ""
	if not capturas.is_empty():
		DirAccess.make_dir_recursive_absolute(capturas)
		get_window().size = Vector2i(1440, 880)
	base = OS.get_temp_dir().path_join("nova_editor_mapas_ui_inspector_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	check(manager.create_project(base, "Inspector") == OK, "proyecto creado")
	var proyecto := ProyectoMapas.abrir(manager.project_path)
	check(proyecto.error.is_empty(), "ProyectoMapas abierto")

	var sesion := SesionEditor.new(proyecto)
	sesion.registrar_herramientas_base()
	var raiz := _montar()
	var lienzo: LienzoMapa = raiz["lienzo"]
	var insp: InspectorEventos = raiz["inspector"]
	lienzo.conectar_sesion(sesion)
	var capa := CapaEventos.new()
	capa.conectar(lienzo)
	insp.conectar(sesion, lienzo)
	check(capa.get_parent() == lienzo.get_node("Mundo"), "capa: va dentro del Mundo del lienzo (zoom y desplazamiento solos)")

	check(sesion.abrir_mapa(TOWN) == OK, "emerald_town abierto en la sesión")
	sesion.poner_modo(SesionEditor.Modo.EVENTOS)
	await _dibujar()
	var town: MapaDoc = sesion.mapa
	var original := FileAccess.get_file_as_string(proyecto.a_abs(TOWN))
	await _capa_town(sesion, lienzo, capa, town)
	await _arrastre_y_doble_clic(sesion, lienzo, capa, town)
	await _inspector_town(sesion, insp, capa, town)
	check(town.doc.texto() == original, "emerald_town: tras deshacerlo todo, el texto de la escena es el del archivo")
	await _selector_sprite(sesion, insp, capa, town, proyecto)
	await _warp(sesion, insp, town)
	if not capturas.is_empty():
		await _capturas_town(sesion, lienzo, insp, town)
	await _map_test(sesion, lienzo, insp, capa, proyecto)
	if not capturas.is_empty():
		await _captura("eventos_map_test_disparador")

	insp.conectar(null)
	capa.desconectar()
	lienzo.conectar_sesion(null)
	lienzo.mostrar_mapa(null)
	raiz["fondo"].queue_free()
	sesion.liberar()
	await _dibujar()
	_terminar()


## La disposición de la pestaña: lienzo (en un PanelHundido) a la izquierda, inspector a la derecha.
func _montar() -> Dictionary:
	var fondo := HBoxContainer.new()
	add_child(fondo)
	fondo.size = Vector2(get_viewport().get_visible_rect().size) if not capturas.is_empty() else Vector2(1400, 860)
	var hundido := PanelContainer.new()
	hundido.theme_type_variation = NovaEstilo.PANEL_HUNDIDO
	hundido.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fondo.add_child(hundido)
	var l := LienzoMapa.new()
	l.atajos_propios = false
	hundido.add_child(l)
	var derecha := PanelContainer.new()
	derecha.custom_minimum_size = Vector2(420, 0)
	fondo.add_child(derecha)
	var insp := InspectorEventos.new()
	derecha.add_child(insp)
	return {"fondo": fondo, "lienzo": l, "inspector": insp}


# --- Capa: sprites, iconos, visibilidad, selección --------------------------------------------------

func _capa_town(sesion: SesionEditor, lienzo: LienzoMapa, capa: CapaEventos, town: MapaDoc) -> void:
	check(capa.mapa == town, "capa: sigue el mapa del lienzo")
	check(capa.se_ve(), "capa: se ve en el modo Eventos")
	check(capa.dibujados.size() == town.eventos.size() + 1, "capa: dibuja todos los eventos y el jugador (%d)" % capa.dibujados.size())
	var vecina := town.evento_por_ruta("Objects/Vecina")
	var entrenadora := town.evento_por_ruta("Objects/Entrenadora")
	var pescador := town.evento_por_ruta("Objects/Pescador")
	var vecino := town.evento_por_ruta("Objects/Vecino")
	var ball := town.evento_por_ruta("Objects/SuperBall")
	var d := capa.dibujo_de(vecina)
	check(d.get("grafico") == "res://data/characters/pokedestiny_player_ow_b.tres", "capa: la Vecina con su sprite real (%s)" % d.get("grafico"))
	check(d.get("tipo") == &"objeto", "capa: la Vecina es un objeto")
	# Entrenadora: movement_type 10 (FACE_RIGHT) → este → fila «derecha» de la hoja (east_frame_map 2 → 9).
	var de := capa.dibujo_de(entrenadora)
	check(de.get("direccion") == Graficos.ESTE and de.get("region") == Rect2(0, 96, 32, 32) and de.get("volteado") == false,
		"capa: la Entrenadora mira al este con el fotograma 9 de su hoja (%s)" % [de.get("region")])
	var dp := capa.dibujo_de(pescador)
	check(dp.get("direccion") == Graficos.NORTE and dp.get("region") == Rect2(0, 0, 32, 32), "capa: el Pescador (FACE_UP) mira al norte (%s)" % [dp.get("region")])
	var dv := capa.dibujo_de(vecino)
	check(dv.get("direccion") == Graficos.SUR and dv.get("region") == Rect2(0, 32, 32, 32), "capa: el Vecino (LOOK_AROUND) empieza mirando al sur")
	check(dv.get("rect") == Rect2(Vector2(vecino.casilla() * 16) + Vector2(-8, -16), Vector2(32, 32)),
		"capa: el sprite de 32×32 va con los pies en su casilla, como ObjectEvent (%s)" % [dv.get("rect")])
	var db := capa.dibujo_de(ball)
	check(db.get("region") == Rect2(0, 0, 16, 16) and db.get("rect") == Rect2(Vector2(ball.casilla() * 16), Vector2(16, 16)),
		"capa: la Super Ball (inanimada, 16×16) con su fotograma 0")
	var dj := capa.dibujo_de(town.jugador)
	check(dj.get("grafico") == "res://data/characters/player_normal.tres", "capa: el jugador con su sprite")
	var warp := town.evento_por_ruta("Warps/Warp_pc_door")
	check(capa.dibujo_de(warp).get("tipo") == &"warp" and capa.dibujo_de(warp).get("grafico") == "", "capa: el warp con icono")
	check(capa.dibujo_de(town.evento_por_ruta("Objects/Cartel")).get("tipo") == &"cartel", "capa: el Cartel (invisible y sin sprite) con icono de cartel")
	check(capa.dibujo_de(town.evento_por_ruta("Objects/ObjetoOculto")).get("grafico") == "", "capa: el objeto oculto sin sprite, con icono")
	var r := capa.rect_de(vecina)
	check(capa.evento_en_pixel(r.get_center()) == vecina, "capa: evento_en_pixel encuentra la Vecina por su sprite")
	# Visibilidad por modo y opción.
	sesion.poner_modo(SesionEditor.Modo.MAPA)
	await _dibujar()
	check(not capa.se_ve() and capa.dibujados.is_empty(), "capa: no se ve en el modo Mapa")
	sesion.poner_opcion(&"eventos_en_mapa", true)
	await _dibujar()
	check(capa.se_ve() and not capa.dibujados.is_empty(), "capa: en el modo Mapa se ve con «eventos_en_mapa»")
	sesion.poner_opcion(&"eventos_en_mapa", false)
	sesion.poner_modo(SesionEditor.Modo.EVENTOS)
	# Selección resaltada.
	var elegidos: Array[EventoDoc] = [vecina]
	sesion.elegir_eventos(elegidos)
	await _dibujar()
	check(capa.dibujo_de(vecina).get("elegido") == true and capa.dibujo_de(pescador).get("elegido") == false,
		"capa: resalta solo el evento elegido")
	lienzo.poner_zoom(2.0)
	await _dibujar()
	check(capa.dibujo_de(vecina).get("elegido") == true, "capa: se redibuja con el zoom")


# --- Arrastre con el Puntero y doble clic en un warp ----------------------------------------------

func _arrastre_y_doble_clic(sesion: SesionEditor, lienzo: LienzoMapa, capa: CapaEventos, town: MapaDoc) -> void:
	var puntero := sesion.herramienta_por_id(&"puntero") as HerrPuntero
	puntero.fabrica_mover = func(ev: Array[EventoDoc], delta: Vector2i) -> Comando:
		var c := CmdMoverDoble.new()
		c.eventos = ev.duplicate()
		c.delta = delta
		return c
	sesion.poner_herramienta(&"puntero")
	var pescador := town.evento_por_ruta("Objects/Pescador")
	var antes := pescador.casilla()
	var h := sesion.historial()
	var entradas := h.indice()
	lienzo.centrar_en(antes)
	await _dibujar()
	var p := lienzo.casilla_a_pixel(antes) + Vector2(6, 6)
	lienzo._gui_input(_boton(MOUSE_BUTTON_LEFT, true, p))
	check(sesion.eventos_elegidos == [pescador], "arrastre: pulsar en el Pescador lo elige")
	var paso := lienzo.casilla_a_pixel(antes + Vector2i(1, 0)) + Vector2(6, 6)
	var fin := lienzo.casilla_a_pixel(antes + Vector2i(2, 1)) + Vector2(6, 6)
	lienzo._gui_input(_movimiento(paso, paso - p))
	lienzo._gui_input(_movimiento(fin, fin - paso))
	await _dibujar()
	check(pescador.casilla() == antes + Vector2i(2, 1), "arrastre: el Pescador se mueve con el ratón (%s)" % pescador.casilla())
	check((capa.dibujo_de(pescador).get("rect") as Rect2).position == Vector2((antes + Vector2i(2, 1)) * 16) + Vector2(-8, -16),
		"arrastre: la capa lo dibuja en su casilla nueva en vivo")
	lienzo._gui_input(_boton(MOUSE_BUTTON_LEFT, false, fin))
	check(h.indice() == entradas + 1, "arrastre: un arrastre es una sola entrada del historial")
	sesion.deshacer()
	await _dibujar()
	check(pescador.casilla() == antes and (capa.dibujo_de(pescador).get("rect") as Rect2).position == Vector2(antes * 16) + Vector2(-8, -16),
		"arrastre: deshacer lo devuelve (y la capa también)")
	# Doble clic en un warp → abrir_destino(mapa, warp).
	var pedidos: Array = []
	capa.abrir_destino.connect(func(r: String, w: StringName) -> void: pedidos.append([r, w]))
	var warp := town.evento_por_ruta("Warps/Warp_pc_door")
	lienzo.centrar_en(warp.casilla())
	await _dibujar()
	var pw := lienzo.casilla_a_pixel(warp.casilla()) + Vector2(5, 5)
	var doble := _boton(MOUSE_BUTTON_LEFT, true, pw)
	doble.double_click = true
	lienzo.gui_input.emit(doble)
	check(pedidos == [[PC, &"exit"]], "doble clic en el warp del Centro: pide abrir %s en su warp «exit» (%s)" % [PC.get_file(), pedidos])
	var simple := _boton(MOUSE_BUTTON_LEFT, true, lienzo.casilla_a_pixel(town.evento_por_ruta("Objects/Vecina").casilla()) + Vector2(5, 5))
	simple.double_click = true
	lienzo.gui_input.emit(simple)
	check(pedidos.size() == 1, "doble clic en un PNJ: no abre nada")
	sesion.poner_herramienta(&"lapiz")
	var ninguno: Array[EventoDoc] = []
	sesion.elegir_eventos(ninguno)


# --- Inspector: lista, formulario, ediciones con deshacer -----------------------------------------

func _inspector_town(sesion: SesionEditor, insp: InspectorEventos, capa: CapaEventos, town: MapaDoc) -> void:
	var grupos := {}
	var raiz := insp.arbol.get_root()
	for g in raiz.get_children():
		grupos[g.get_text(0)] = g.get_child_count()
	check(grupos.get("Jugador (1)") == 1 and grupos.get("Objetos (6)") == 6 and grupos.get("Warps (2)") == 2 and grupos.get("Carteles (1)") == 1,
		"inspector: lista por tipo (%s)" % [grupos])
	check(insp.evento == null and insp.sin_evento.visible, "inspector: sin elegido, el aviso")
	var vecina := town.evento_por_ruta("Objects/Vecina")
	insp.elegir(vecina)
	check(sesion.eventos_elegidos == [vecina] and insp.evento == vecina, "inspector: elegir en la lista elige en la sesión")
	check(insp.arbol.get_selected() != null and insp.arbol.get_selected().get_metadata(0) == vecina, "inspector: la fila de la Vecina queda marcada")
	check(insp.contador.text == "1 / 6", "inspector: contador «1 / 6» de los objetos (%s)" % insp.contador.text)
	insp.siguiente(1)
	check(insp.evento == town.evento_por_ruta("Objects/Pescador"), "inspector: › pasa al siguiente objeto")
	insp.siguiente(-1)
	check(insp.evento == vecina, "inspector: ‹ vuelve")
	for prop: StringName in [&"graphics", &"movement_type", &"range_x", &"range_y", &"elevation", &"local_id",
			&"script_label", &"message", &"event_flag", &"trainer_type", &"trainer_range", &"casilla", &"_direccion"]:
		check(insp.control_de(prop) != null, "inspector: la Vecina tiene control para %s" % prop)
	check(insp.control_de(&"graphics") == insp.selector_grafico and insp.selector_grafico != null, "inspector: «graphics» es el selector de sprite")
	var h := sesion.historial()

	# Número (SpinBox)
	var rx := insp.control_de(&"range_x") as SpinBox
	check(rx != null and rx.value == 2, "inspector: Rango X = 2")
	var n := h.indice()
	rx.value = 5
	check(int(vecina.valor(&"range_x")) == 5 and h.indice() == n + 1, "inspector: cambiar Rango X es un comando (5)")
	sesion.deshacer()
	check(int(vecina.valor(&"range_x")) == 2 and rx.value == 2, "inspector: deshacer vuelve a 2 y refresca el control")
	sesion.rehacer()
	check(rx.value == 5, "inspector: rehacer lo pone a 5")
	sesion.deshacer()

	# Texto de una línea (flag)
	var flag := insp.control_de(&"event_flag") as LineEdit
	flag.text = "FLAG_PRUEBA"
	flag.text_submitted.emit(flag.text)
	check(str(vecina.valor(&"event_flag")) == "FLAG_PRUEBA", "inspector: flag escrita y confirmada con Intro")
	sesion.deshacer()
	check(flag.text == "" and not vecina.seccion.tiene("event_flag"), "inspector: deshacer quita la línea event_flag")

	# Texto largo (mensaje)
	var msg := insp.control_de(&"message") as TextEdit
	msg.text = "Hola,\nsoy la vecina."
	msg.focus_exited.emit()
	check(str(vecina.valor(&"message")) == "Hola,\nsoy la vecina.", "inspector: mensaje de varias líneas al salir del campo")
	sesion.deshacer()

	# Desplegable (tipo de entrenador «Normal:1»)
	var tt := insp.control_de(&"trainer_type") as OptionButton
	var i := tt.get_item_index(1)
	tt.select(i)
	tt.item_selected.emit(i)
	check(int(vecina.valor(&"trainer_type")) == 1, "inspector: tipo de entrenador Normal (1)")
	sesion.deshacer()
	check(tt.get_selected_id() == 0, "inspector: deshacer vuelve a Ninguno")

	# Script (sin 2C: campo de texto)
	var sc := insp.control_de(&"script_label")
	var linea := sc.find_children("*", "LineEdit", true, false)
	if not linea.is_empty():
		(linea[0] as LineEdit).text = "EmeraldTown_EventScript_Otra"
		(linea[0] as LineEdit).text_submitted.emit("")
		check(str(vecina.valor(&"script_label")) == "EmeraldTown_EventScript_Otra", "inspector: etiqueta de script cambiada")
		sesion.deshacer()
	check(str(vecina.valor(&"script_label")) == "EmeraldTown_EventScript_Vecina", "inspector: script de la Vecina intacto tras deshacer")

	# Casilla
	var antes := vecina.casilla()
	var cx := (insp.control_de(&"casilla").get_child(1)) as SpinBox
	cx.value = antes.x + 3
	await _dibujar()
	check(vecina.casilla() == antes + Vector2i(3, 0), "inspector: casilla X + 3")
	check((capa.dibujo_de(vecina).get("rect") as Rect2).position.x == (antes.x + 3) * 16 - 8, "inspector: la capa la dibuja en la casilla nueva")
	sesion.deshacer()
	check(vecina.casilla() == antes and int(cx.value) == antes.x, "inspector: deshacer devuelve la casilla y el control")

	# Dirección (pone movement_type FACE_*): la capa la dibuja mirando al este
	var mov := int(vecina.valor(&"movement_type"))
	insp.poner_direccion(Graficos.ESTE)
	await _dibujar()
	check(int(vecina.valor(&"movement_type")) == 10, "inspector: dirección Este → movement_type FACE_RIGHT (10)")
	check(capa.dibujo_de(vecina).get("direccion") == Graficos.ESTE and capa.dibujo_de(vecina).get("region") == Rect2(0, 96, 32, 32),
		"inspector: el lienzo dibuja la Vecina mirando al este")
	var botones := insp.control_de(&"_direccion").get_children()
	check((botones[3] as Button).button_pressed, "inspector: el botón Este queda marcado")
	check((insp.control_de(&"movement_type") as OptionButton).get_selected_id() == 10, "inspector: el desplegable de movimiento se refresca")
	sesion.deshacer()
	await _dibujar()
	check(int(vecina.valor(&"movement_type")) == mov and capa.dibujo_de(vecina).get("direccion") == Graficos.direccion_de_movimiento(mov),
		"inspector: deshacer vuelve al movimiento y la dirección de antes")


# --- Selector de sprite de overworld --------------------------------------------------------------

func _selector_sprite(sesion: SesionEditor, insp: InspectorEventos, capa: CapaEventos, town: MapaDoc, proyecto: ProyectoMapas) -> void:
	var vecina := town.evento_por_ruta("Objects/Vecina")
	insp.elegir(vecina)
	var sel = insp.selector_grafico
	var todos := proyecto.graficos_personajes()
	var ops: PackedStringArray = sel.opciones()
	check(ops.size() == todos.size() + 1 and ops[0] == "", "selector: «sin sprite» y los %d RpgObjectGraphics del proyecto" % todos.size())
	var faltan := PackedStringArray()
	for b in BW2:
		if not ("res://data/characters/bw2/%s.tres" % b) in ops:
			faltan.append(b)
	check(faltan.is_empty(), "selector: están los de B2W2 de data/characters/bw2/ (faltan: %s)" % ", ".join(faltan))
	check(sel.boton.text == "pokedestiny_player_ow_b" and sel.vista.texture != null, "selector: enseña el sprite actual con vista previa")
	sel.abrir()
	await _dibujar()
	check(sel.lista.item_count == ops.size(), "selector: la rejilla tiene todos (%d)" % sel.lista.item_count)
	var con_icono := 0
	for k in sel.lista.item_count:
		if sel.lista.get_item_icon(k) != null:
			con_icono += 1
	check(con_icono == ops.size() - 1, "selector: cada sprite con su icono (%d)" % con_icono)
	var nate := "res://data/characters/bw2/nate.tres"
	var g := Graficos.leer(proyecto, nate)
	check(g != null and g.texture != null and g.frame_size == Vector2i(32, 32), "selector: el .tres de Nate se lee del proyecto (hoja %s)" % [g.texture.get_size() if g != null and g.texture != null else "—"])
	sel.buscador.text = "nate"
	sel.buscador.text_changed.emit("nate")
	check(sel.lista.item_count == 3, "selector: buscar «nate» deja nate, nate_bici y nate_surf (%d)" % sel.lista.item_count)
	var idx := -1
	for k in sel.lista.item_count:
		if sel.lista.get_item_metadata(k) == nate:
			idx = k
	var h := sesion.historial()
	var n := h.indice()
	sel.lista.item_clicked.emit(idx, Vector2.ZERO, MOUSE_BUTTON_LEFT)
	await _dibujar()
	check(not sel.popup.visible, "selector: elegir cierra la rejilla")
	check(Datos.ruta_recurso(vecina, &"graphics") == nate and h.indice() == n + 1, "selector: la Vecina pasa a Nate con un comando")
	check(town.doc.ext_por_ruta(nate) != "", "selector: la escena gana el ext_resource de Nate")
	check(capa.dibujo_de(vecina).get("grafico") == nate, "selector: el lienzo dibuja la Vecina con el sprite de Nate")
	check(sel.boton.text == "bw2/nate", "selector: el botón enseña «bw2/nate»")
	var item := insp.arbol.get_selected()
	check(item != null and item.get_icon(0) != null, "selector: la fila de la lista lleva el icono del sprite")
	sesion.deshacer()
	await _dibujar()
	check(Datos.ruta_recurso(vecina, &"graphics") == "res://data/characters/pokedestiny_player_ow_b.tres", "selector: deshacer vuelve al sprite de antes")
	check(capa.dibujo_de(vecina).get("grafico") == "res://data/characters/pokedestiny_player_ow_b.tres" and insp.selector_grafico.boton.text == "pokedestiny_player_ow_b",
		"selector: y el lienzo y el selector también")
	insp.selector_grafico.elegir("")
	await _dibujar()
	check(not vecina.seccion.tiene("graphics") and capa.dibujo_de(vecina).get("grafico") == "", "selector: «sin sprite» quita graphics y se dibuja con icono")
	sesion.deshacer()
	check(Datos.ruta_recurso(vecina, &"graphics") == "res://data/characters/pokedestiny_player_ow_b.tres", "selector: deshacer «sin sprite»")
	town.doc.limpiar_huerfanos()
	check(town.doc.ext_por_ruta(nate) == "", "selector: el ext_resource de Nate sobra tras deshacer y se limpia al guardar")


# --- Warp: destino, warps del destino, abrir ------------------------------------------------------

func _warp(_sesion: SesionEditor, insp: InspectorEventos, town: MapaDoc) -> void:
	var warp := town.evento_por_ruta("Warps/Warp_pc_door")
	insp.elegir(warp)
	for prop: StringName in [&"id", &"kind", &"target_map", &"target_warp", &"enter_direction", &"exit_direction",
			&"door_frames", &"door_size", &"sound_open", &"fade_time"]:
		check(insp.control_de(prop) != null, "warp: control para %s" % prop)
	var tm := insp.control_de(&"target_map") as OptionButton
	check(tm.get_item_metadata(tm.selected) == PC, "warp: el destino es emerald_pokecenter")
	var tw := insp.control_de(&"target_warp") as OptionButton
	var ids := PackedStringArray()
	for k in tw.item_count:
		ids.append(str(tw.get_item_metadata(k)))
	check("exit" in ids and "exit_2" in ids and tw.get_item_metadata(tw.selected) == "exit",
		"warp: el warp de destino se elige entre los del Centro (%s)" % ", ".join(ids))
	var puerta := insp.control_de(&"door_frames")
	var vistas := puerta.find_children("*", "TextureRect", true, false)
	check(not vistas.is_empty() and (vistas[0] as TextureRect).texture != null, "warp: vista previa de la hoja de la puerta")
	var pedidos: Array = []
	insp.abrir_destino.connect(func(r: String, w: StringName) -> void: pedidos.append([r, w]))
	(insp.control_de(&"_abrir_destino") as Button).pressed.emit()
	check(pedidos == [[PC, &"exit"]], "warp: «Abrir el mapa destino» lo pide a la pestaña")


# --- map_test: sprites, carteles y el disparador -------------------------------------------------

func _map_test(sesion: SesionEditor, lienzo: LienzoMapa, insp: InspectorEventos, capa: CapaEventos, proyecto: ProyectoMapas) -> void:
	var original := FileAccess.get_file_as_string(proyecto.a_abs(TEST))
	check(sesion.abrir_mapa(TEST) == OK, "map_test abierto")
	await _dibujar()
	var t: MapaDoc = sesion.mapa
	check(capa.mapa == t and insp.mapa == t, "map_test: la capa y el inspector siguen al mapa activo")
	check(capa.dibujados.size() == t.eventos.size() + 1, "map_test: dibuja sus %d eventos y el jugador" % t.eventos.size())
	var paseante := t.evento_por_ruta("Objects/Paseante")
	check(capa.dibujo_de(paseante).get("grafico") == "res://data/characters/pokedestiny_player_ow_b.tres", "map_test: el Paseante con su sprite")
	var con_sprite := 0
	for d: Dictionary in capa.dibujados:
		if not str(d["grafico"]).is_empty():
			con_sprite += 1
	check(con_sprite >= 8, "map_test: %d eventos con sprite real" % con_sprite)
	check(capa.dibujo_de(t.evento_por_ruta("Objects/Cartel_29_27")).get("tipo") == &"cartel", "map_test: los carteles con icono de cartel")
	var disp := t.evento_por_ruta("Eventos/DisparadorVigilante")
	var dd := capa.dibujo_de(disp)
	check(dd.get("tipo") == &"disparador" and dd.get("rect") == Rect2(Vector2(disp.casilla() * 16), Vector2(16, 96)),
		"map_test: el disparador se dibuja con su rectángulo de 1×6 (%s)" % [dd.get("rect")])
	insp.elegir(disp)
	lienzo.centrar_en(disp.casilla() + Vector2i(0, 3))
	for prop: StringName in [&"size", &"script_label", &"trigger_var", &"trigger_value", &"done_flag"]:
		check(insp.control_de(prop) != null, "disparador: control para %s" % prop)
	var tam := insp.control_de(&"size")
	(tam.get_child(0) as SpinBox).value = 3
	await _dibujar()
	check(disp.valor(&"size") == Vector2i(3, 6) and capa.dibujo_de(disp).get("rect") == Rect2(Vector2(disp.casilla() * 16), Vector2(48, 96)),
		"disparador: ancho 3 → el rectángulo del lienzo se estira")
	check(t.evento_en(disp.casilla() + Vector2i(2, 5)) == disp, "disparador: cubre sus casillas nuevas")
	if not capturas.is_empty():
		await _captura("eventos_map_test_disparador_3x6")
	sesion.deshacer()
	await _dibujar()
	check(disp.valor(&"size") == Vector2i(1, 6), "disparador: deshacer vuelve a 1×6")
	check(t.doc.texto() == original, "map_test: tras deshacer, el texto de la escena es el del archivo")


# --- Capturas (con ventana) ------------------------------------------------------------------------

func _capturas_town(sesion: SesionEditor, lienzo: LienzoMapa, insp: InspectorEventos, town: MapaDoc) -> void:
	var vecina := town.evento_por_ruta("Objects/Vecina")
	insp.elegir(vecina)
	lienzo.poner_zoom(3.0)
	lienzo.centrar_en(Vector2i(10, 13))
	await _captura("eventos_emerald_town_vecina")
	insp.selector_grafico.abrir()
	await _captura("selector_sprite_overworld")
	insp.selector_grafico.popup.hide()
	insp.elegir(town.evento_por_ruta("Warps/Warp_pc_door"))
	lienzo.centrar_en(Vector2i(5, 9))
	await _captura("eventos_emerald_town_warp")
	sesion.poner_modo(SesionEditor.Modo.EVENTOS)


func _captura(nombre: String) -> void:
	for k in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var ruta := capturas.path_join(nombre + ".png")
	check(img.save_png(ruta) == OK, "captura " + ruta)


# --- Utilidades ------------------------------------------------------------------------------------

func _dibujar() -> void:
	await get_tree().process_frame
	await get_tree().process_frame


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


func _terminar() -> void:
	LectorTileset.vaciar_cache()
	Graficos.vaciar_cache()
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
