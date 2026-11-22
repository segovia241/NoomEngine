class_name EditorMapas
extends Control
## La pestaña «Mapas» (paquete 1D; docs/EDITOR_MAPAS_DISENO.md 4.1 y fases 1 y 2): lista de mapas
## a la izquierda (ui/lista/lista_mapas.gd), pestañas internas en el centro (Mapa y Eventos;
## Cabecera, de momento solo con los scripts del mapa; Conexiones, Encuentros, Tileset y Región son
## huecos de fases futuras), barra de herramientas, lienzo (1A) con la capa de eventos (2B), a la
## derecha la paleta (1B) o, en Eventos, el inspector (2B), y barra de estado (casilla, metatile,
## comportamiento, colisión, zoom y avisos de la sesión).
##
## Crea la SesionEditor (1C), registra las herramientas y conecta la interfaz. Guarda (Ctrl+S) y
## guarda todo (Ctrl+Shift+S), pregunta al cambiar de mapa o cerrar Nova con cambios sin guardar
## y recarga los mapas que cambian en disco (al volver a la ventana, al enseñar la pestaña y cada
## pocos segundos). Crear, duplicar, renombrar y borrar mapas y copiar tiles de otro mapa: con
## ui/lista/operaciones_mapas.gd (las firmas de ProyectoMapas de la fase 4, CONTRATOS.md 8.5).
##
## Para otros paquetes solo cuenta «sesion» (CONTRATOS.md 6.3). Lo público de aquí es para la
## propia interfaz y para sus pruebas (tests/test_editor_mapas_ui_pestana.gd y
## tests/test_editor_mapas_fase1.gd).
##
## Montaje (INT): el LienzoMapa (ui/lienzo/) va dentro de %ZonaLienzo (un PanelHundido) con
## atajos_propios = false (los atajos los reparte atajo(): primero los de la pestaña, luego los de
## vista del lienzo y por último los de las herramientas); la PaletaMetatiles (ui/paleta/), en
## %ColumnaDerecha. Los dos se enganchan a la sesión con conectar_sesion / conectar.
##
## Fase 2 (INT): la CapaEventos va dentro del lienzo y el InspectorEventos en %ColumnaDerecha (se ve
## en la pestaña Eventos, que enseña el mismo lienzo); sus fábricas son los comandos de 2A y el
## selector de scripts de 2C (SelectorScriptPks). En Eventos: Supr, Ctrl+D, Ctrl+C y Ctrl+V borran,
## duplican, copian y pegan los eventos elegidos. Ctrl+F5 (y el botón «Probar aquí») guarda el mapa
## y lo lanza en la pestaña Jugar con el jugador en la casilla del cursor (PlayTool.probar_mapa, 2D);
## Mayús+Ctrl+F5, en ventana aparte.
const OperacionesMapas := preload("res://main/Tool/editor_mapas/ui/lista/operaciones_mapas.gd")
const ListaMapas := preload("res://main/Tool/editor_mapas/ui/lista/lista_mapas.gd")

## Ids de las herramientas (CONTRATOS.md 6.1 y 8.1), en el orden de la barra. Las que no valen en
## el modo se ven desactivadas.
const HERRAMIENTAS: Array[StringName] = [&"puntero", &"lapiz", &"evento_lapiz", &"cubo", &"rectangulo",
	&"borrador", &"cuentagotas", &"mover"]

## Pestañas internas: título, modo de SesionEditor.Modo y fase en la que llegan (0 = ya está).
const PESTANAS: Array[Dictionary] = [
	{"titulo": "Mapa", "modo": 0, "fase": 0},
	{"titulo": "Eventos", "modo": 2, "fase": 2},
	{"titulo": "Cabecera", "modo": 3, "fase": 3},
	{"titulo": "Conexiones", "modo": 4, "fase": 3},
	{"titulo": "Encuentros", "modo": 5, "fase": 4},
	{"titulo": "Tileset", "modo": 6, "fase": 6},
	{"titulo": "Región", "modo": 7, "fase": 7},
]
const MODO_MAPA := SesionEditor.Modo.MAPA
const MODO_COLISION := SesionEditor.Modo.COLISION
const MODO_EVENTOS := SesionEditor.Modo.EVENTOS
## Pestañas internas que enseñan el lienzo (Mapa y Eventos).
const PESTANA_MAPA := 0
const PESTANA_EVENTOS := 1
const PESTANA_CABECERA := 2## TipoEstado de la sesión → variante de la etiqueta.
const VARIANTES_ESTADO: Array[StringName] = [NovaEstilo.TEXTO_ESTADO, NovaEstilo.TEXTO_EXITO,
	NovaEstilo.TEXTO_AVISO, NovaEstilo.TEXTO_ERROR]
const AVISO := SesionEditor.TipoEstado.AVISO
const ERROR_ESTADO := SesionEditor.TipoEstado.ERROR
const EXITO := SesionEditor.TipoEstado.EXITO
const INFO := SesionEditor.TipoEstado.INFO
## Cada cuántos segundos se mira si los mapas abiertos cambiaron en disco (con la pestaña visible).
const PERIODO_DISCO := 2.0

## La sesión de la pestaña (CONTRATOS.md 6.3).
var sesion: SesionEditor
var proyecto: ProyectoMapas
var ops: OperacionesMapas

@onready var lista: ListaMapas = %Lista
@onready var pestanas: TabBar = %Pestanas
@onready var zona_barra: VBoxContainer = %ZonaBarra
@onready var paginas: PanelContainer = %Paginas
@onready var zona_lienzo: PanelContainer = %ZonaLienzo
@onready var sin_mapa: Label = %SinMapa
@onready var columna_derecha: PanelContainer = %ColumnaDerecha
@onready var hueco_paleta: Label = %HuecoPaleta
@onready var estado_casilla: Label = %EstadoCasilla
@onready var estado_zoom: Label = %EstadoZoom
@onready var estado_mensaje: Label = %EstadoMensaje

var barra: NovaBarraHerramientas
var boton_guardar: Button
var boton_guardar_todo: Button
var boton_deshacer: Button
var boton_rehacer: Button
var check_colision: CheckBox
var botones_herramientas: Dictionary = {}   # {id: Button}
var lienzo: LienzoMapa
var paleta: PaletaMetatiles
var capa_eventos: CapaEventos
var inspector: InspectorEventos
## Cabecera (hasta la fase 3, solo los scripts del mapa: script_file + map_scripts_label).
var selector_mapscripts: SelectorScriptPks
var boton_probar: Button
var paginas_hueco: Array[Control] = []      # una por pestaña (la 0 y la 1 son zona_lienzo)
## Lo copiado con Ctrl+C en Eventos (EventosMapa.copiar; vale para pegar en otro mapa).
var portapapeles_eventos: Dictionary = {}

var dialogo_cambio: ConfirmationDialog      # cambiar de mapa con cambios
var dialogo_cierre: ConfirmationDialog      # cerrar Nova con cambios
var dialogo_disco: ConfirmationDialog       # el mapa cambió en disco y hay cambios
var dialogo_borrar: ConfirmationDialog
var dialogo_form: ConfirmationDialog        # formularios (nuevo, duplicar, renombrar, grupos, copiar)

var _pendiente_ruta: String = ""            # mapa a abrir tras resolver dialogo_cambio
var _pendiente_disco: String = ""           # mapa de dialogo_disco
var _pendiente_borrar: String = ""
var _al_aceptar_form: Callable
var _campos: Dictionary = {}                # controles del formulario abierto
var _ignorar_disco: Dictionary = {}         # {ruta: fecha del archivo que el usuario decidió no recargar}
var _reloj_disco: float = 0.0
var _zoom: float = -1.0
var _nombres_mb: Dictionary = {}            # {valor: «MB_…»}
var _pendiente_warp: StringName = &""       # warp a elegir al abrir el destino (abrir_destino)
var _pagina_cabecera: VBoxContainer
## La vista 3D (tres_d/ui/editor_mapas_3d.gd): la casilla «Vista 3D» de la barra la enseña en vez
## del editor 2D (docs/EDITOR_MAPAS_3D.md).
var editor_3d: EditorMapas3D
var check_3d: CheckBox


func _ready() -> void:
	pestanas.tab_changed.connect(poner_pestana)
	for i in PESTANAS.size():
		if i == PESTANA_MAPA or i == PESTANA_EVENTOS:
			paginas_hueco.append(zona_lienzo)
			continue
		if i == PESTANA_CABECERA:
			paginas_hueco.append(_crear_pagina_cabecera())
			continue
		var p := PanelContainer.new()
		p.theme_type_variation = NovaEstilo.PANEL_TARJETA
		var l := NovaEstilo.etiqueta("%s: llega en la fase %d del editor de mapas." % [PESTANAS[i]["titulo"],
			PESTANAS[i]["fase"]], NovaEstilo.TEXTO_SECUNDARIO)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		p.add_child(l)
		p.visible = false
		paginas.add_child(p)
		paginas_hueco.append(p)
	lista.mapa_elegido.connect(abrir_mapa)
	lista.accion.connect(_al_accion_lista)
	_crear_dialogos()
	_construir_barra()
	_actualizar_todo()
	visibility_changed.connect(func() -> void:
		if is_visible_in_tree():
			comprobar_disco(true))
	if NovaProject.path_project != "":
		abrir_proyecto(NovaProject.path_project)


func _exit_tree() -> void:
	if is_inside_tree():
		get_tree().set_auto_accept_quit(true)


func _process(delta: float) -> void:
	if not is_visible_in_tree() or sesion == null:
		return
	_reloj_disco += delta
	if _reloj_disco >= PERIODO_DISCO:
		_reloj_disco = 0.0
		comprobar_disco(false)
	_actualizar_zoom()


## Barra de estado: el zoom del lienzo (LienzoMapa.zoom(), 1.0 = 100 %).
func _actualizar_zoom() -> void:
	var zf := lienzo.zoom() if lienzo != null and sesion != null and sesion.mapa != null else -1.0
	if zf != _zoom:
		_zoom = zf
		estado_zoom.text = "Zoom %d%%" % roundi(zf * 100.0) if zf > 0.0 else "Zoom —"


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_PREDELETE:
			# Rompe el ciclo sesión ↔ herramientas (RefCounted) para que la sesión y sus mapas se liberen.
			if sesion != null:
				sesion.liberar()
		NOTIFICATION_WM_CLOSE_REQUEST:
			if sesion != null and not sesion.sucios().is_empty():
				dialogo_cierre.dialog_text = "Hay mapas con cambios sin guardar:\n%s" % _lista_archivos(sesion.sucios())
				dialogo_cierre.popup_centered()
		NOTIFICATION_APPLICATION_FOCUS_IN:
			if is_visible_in_tree():
				comprobar_disco(true)


# --- Proyecto y sesión ------------------------------------------------------------------------

## Abre el proyecto (carpeta de project.godot): descubre los mapas, crea la sesión y la conecta.
func abrir_proyecto(raiz_abs: String) -> void:
	_desmontar()
	proyecto = ProyectoMapas.abrir(raiz_abs)
	ops = OperacionesMapas.new(proyecto)
	sesion = _crear_sesion()
	sesion.mapa_abierto.connect(func(_r: String) -> void: _actualizar_todo())
	sesion.mapa_cerrado.connect(func(_r: String) -> void: _actualizar_todo())
	sesion.mapa_activado.connect(func(_r: String) -> void: _actualizar_todo())
	sesion.mapa_sucio_cambiado.connect(func(_r: String, _s: bool) -> void: _actualizar_todo())
	sesion.historial_cambiado.connect(func(_r: String) -> void: _actualizar_botones())
	sesion.estado.connect(_al_estado)
	sesion.cursor_movido.connect(_al_cursor)
	sesion.modo_cambiado.connect(_al_modo)
	sesion.herramienta_cambiada.connect(_al_herramienta)
	proyecto.mapas_cambiados.connect(lista.refrescar)
	proyecto.indice_cambiado.connect(lista.refrescar)
	lista.proyecto = proyecto
	lista.sesion = sesion
	lista.refrescar()
	_montar()
	_construir_barra()
	_actualizar_todo()
	if editor_3d != null:
		editor_3d.abrir_proyecto(raiz_abs)
		check_3d.set_pressed_no_signal(editor_3d.visible)
	if not proyecto.error.is_empty():
		sesion.avisar(proyecto.error, ERROR_ESTADO)
	else:
		sesion.avisar("%d mapas en el proyecto." % proyecto.mapas.size(), INFO)


## La SesionEditor con las herramientas de la fase 1 y el lápiz puesto.
func _crear_sesion() -> SesionEditor:
	var s := SesionEditor.new(proyecto)
	s.registrar_herramientas_base()
	return s


## Monta el lienzo (1A) en la zona central (el PanelHundido %ZonaLienzo) y la paleta (1B) en la
## columna derecha, enganchados a la sesión.
func _montar() -> void:
	lienzo = LienzoMapa.new()
	lienzo.name = "Lienzo"
	lienzo.atajos_propios = false
	lienzo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lienzo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	zona_lienzo.add_child(lienzo)
	zona_lienzo.move_child(sin_mapa, -1)
	lienzo.conectar_sesion(sesion)
	lienzo.vista_cambiada.connect(func(_z: float, _d: Vector2) -> void: _actualizar_zoom())
	paleta = PaletaMetatiles.new()
	paleta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	paleta.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columna_derecha.add_child(paleta)
	paleta.conectar(sesion)
	capa_eventos = CapaEventos.new()
	capa_eventos.conectar(lienzo)
	capa_eventos.abrir_destino.connect(abrir_destino)
	inspector = InspectorEventos.new()
	inspector.name = "Inspector"
	inspector.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inspector.visible = false
	columna_derecha.add_child(inspector)
	_enganchar_inspector(inspector)
	inspector.conectar(sesion, lienzo)
	inspector.abrir_destino.connect(abrir_destino)
	inspector.crear_pedido.connect(crear_pedido)
	sesion.mapa_activado.connect(_al_activar_mapa_cabecera)
	_al_activar_mapa_cabecera("")
	hueco_paleta.visible = false
	_zoom = -1.0
	_actualizar_zoom()
	poner_pestana(pestanas.current_tab)


## Suelta el lienzo, la paleta y la sesión anterior (al abrir otro proyecto).
func _desmontar() -> void:
	if capa_eventos != null and is_instance_valid(capa_eventos):
		capa_eventos.desconectar()
		capa_eventos.queue_free()
	if inspector != null and is_instance_valid(inspector):
		inspector.conectar(null)
		inspector.queue_free()
	capa_eventos = null
	inspector = null
	if selector_mapscripts != null and is_instance_valid(selector_mapscripts):
		selector_mapscripts.queue_free()
	selector_mapscripts = null
	if lienzo != null and is_instance_valid(lienzo):
		lienzo.conectar_sesion(null)
		lienzo.mostrar_mapa(null)
		lienzo.queue_free()
	if paleta != null and is_instance_valid(paleta):
		paleta.conectar(null)
		paleta.queue_free()
	lienzo = null
	paleta = null
	hueco_paleta.visible = true
	if sesion != null:
		sesion.liberar()
	if proyecto != null:
		if proyecto.mapas_cambiados.is_connected(lista.refrescar):
			proyecto.mapas_cambiados.disconnect(lista.refrescar)
		if proyecto.indice_cambiado.is_connected(lista.refrescar):
			proyecto.indice_cambiado.disconnect(lista.refrescar)


# --- Barra de herramientas --------------------------------------------------------------------

func _construir_barra() -> void:
	if barra != null:
		barra.queue_free()
	botones_herramientas.clear()
	barra = NovaBarraHerramientas.new()
	boton_guardar = barra.boton("Guardar", "Guardar el mapa (Ctrl+S)", func() -> void: guardar(), NovaEstilo.BOTON_PRIMARIO)
	boton_guardar_todo = barra.boton("Guardar todo", "Guardar todos los mapas con cambios (Ctrl+Shift+S)", func() -> void: guardar_todo())
	barra.separador()
	boton_deshacer = barra.boton("Deshacer", "Deshacer (Ctrl+Z)", func() -> void: _deshacer())
	boton_rehacer = barra.boton("Rehacer", "Rehacer (Ctrl+Y, Ctrl+Shift+Z)", func() -> void: _rehacer())
	if sesion != null and not sesion.herramientas().is_empty():
		barra.separador()
		var grupo := ButtonGroup.new()
		for id in HERRAMIENTAS:
			var h := sesion.herramienta_por_id(id)
			if h == null:
				continue
			var b := barra.boton(h.nombre(), "%s (%s)" % [h.nombre(), OS.get_keycode_string(h.atajo())],
				func() -> void: sesion.poner_herramienta(id))
			b.toggle_mode = true
			b.button_group = grupo
			b.button_pressed = sesion.herramienta != null and sesion.herramienta.id() == id
			botones_herramientas[id] = b
	barra.separador()
	for d in [[&"rejilla", "Rejilla", "Rejilla (Ctrl+G)"], [&"borde", "Borde", "Ver el borde alrededor del mapa"]]:
		var c := CheckBox.new()
		c.text = d[1]
		c.tooltip_text = d[2]
		c.focus_mode = Control.FOCUS_NONE
		c.button_pressed = bool(sesion.opcion(d[0])) if sesion != null else true
		var clave: StringName = d[0]
		c.toggled.connect(func(v: bool) -> void:
			if sesion != null:
				sesion.poner_opcion(clave, v))
		barra.fila.add_child(c)
	check_colision = CheckBox.new()
	check_colision.text = "Colisión"
	check_colision.tooltip_text = "Pintar colisión y elevación en vez de metatiles"
	check_colision.focus_mode = Control.FOCUS_NONE
	check_colision.toggled.connect(func(v: bool) -> void:
		if sesion != null and pestanas.current_tab == 0:
			sesion.poner_modo(MODO_COLISION if v else MODO_MAPA))
	barra.fila.add_child(check_colision)
	barra.separador()
	barra.boton("Copiar tiles de…", "Copiar en este mapa los tiles de otro (se puede deshacer)", func() -> void: pedir_copiar_tiles())
	barra.separador()
	check_3d = CheckBox.new()
	check_3d.text = "Vista 3D"
	check_3d.tooltip_text = "Editar los mapas 3D de B2W2 del proyecto (scenes/maps3d)"
	check_3d.focus_mode = Control.FOCUS_NONE
	check_3d.toggled.connect(func(v: bool) -> void: poner_vista_3d(v))
	barra.fila.add_child(check_3d)
	barra.separador()
	boton_probar = barra.boton("Probar aquí", "Guardar y jugar el mapa con el jugador en la casilla del cursor (Ctrl+F5; Mayús+Ctrl+F5 en ventana aparte)",
		func() -> void: probar_aqui())
	zona_barra.add_child(barra)
	_actualizar_botones()
	_actualizar_herramientas()


## Enseña la vista 3D (en lugar de todo el editor 2D) o vuelve al 2D. La crea la primera vez.
func poner_vista_3d(si: bool) -> void:
	if si and editor_3d == null:
		editor_3d = EditorMapas3D.new()
		editor_3d.name = "Editor3D"
		editor_3d.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(editor_3d)
		editor_3d.vista_2d_pedida.connect(func() -> void: poner_vista_3d(false))
		if proyecto != null:
			editor_3d.abrir_proyecto(proyecto.raiz_abs)
	if editor_3d != null:
		editor_3d.visible = si
	$Division.visible = not si
	if check_3d != null:
		check_3d.set_pressed_no_signal(si)


func vista_3d() -> bool:
	return editor_3d != null and editor_3d.visible


func _actualizar_botones() -> void:
	if barra == null:
		return
	var m: MapaDoc = sesion.mapa if sesion != null else null
	var h: Historial = sesion.historial() if m != null else null
	boton_guardar.disabled = m == null or not m.sucio()
	boton_guardar_todo.disabled = sesion == null or sesion.sucios().is_empty()
	boton_deshacer.disabled = h == null or not h.puede_deshacer()
	boton_rehacer.disabled = h == null or not h.puede_rehacer()
	if boton_probar != null:
		boton_probar.disabled = m == null
	if h != null and h.puede_deshacer():
		boton_deshacer.tooltip_text = "Deshacer «%s» (Ctrl+Z)" % h.entradas()[h.indice() - 1]
	if h != null and h.puede_rehacer():
		boton_rehacer.tooltip_text = "Rehacer «%s» (Ctrl+Y)" % h.entradas()[h.indice()]


func _actualizar_todo() -> void:
	if not is_node_ready():
		return
	var m: MapaDoc = sesion.mapa if sesion != null else null
	sin_mapa.visible = m == null
	lista.actualizar_estados()
	_actualizar_botones()
	if sesion != null:
		get_tree().set_auto_accept_quit(sesion.sucios().is_empty())
	if m == null:
		estado_casilla.text = "Casilla —"


# --- Pestañas internas y modo -----------------------------------------------------------------

func poner_pestana(i: int) -> void:
	if i < 0 or i >= PESTANAS.size():
		return
	if pestanas.current_tab != i:
		pestanas.current_tab = i   # vuelve a entrar por tab_changed
		return
	for j in paginas_hueco.size():
		if paginas_hueco[j] != paginas_hueco[i]:
			paginas_hueco[j].visible = false
	paginas_hueco[i].visible = true
	columna_derecha.visible = i == PESTANA_MAPA or i == PESTANA_EVENTOS
	if paleta != null:
		paleta.visible = i == PESTANA_MAPA
	if inspector != null:
		inspector.visible = i == PESTANA_EVENTOS
	if check_colision != null:
		check_colision.disabled = i != PESTANA_MAPA
	if sesion != null:
		var modo: int = PESTANAS[i]["modo"]
		if i == PESTANA_MAPA and check_colision != null and check_colision.button_pressed:
			modo = MODO_COLISION
		sesion.poner_modo(modo)


func _al_modo(modo: int) -> void:
	_actualizar_herramientas()
	if modo == MODO_MAPA or modo == MODO_COLISION:
		if check_colision != null:
			check_colision.set_pressed_no_signal(modo == MODO_COLISION)
		if pestanas.current_tab != 0:
			poner_pestana(0)
		return
	for i in PESTANAS.size():
		if PESTANAS[i]["modo"] == modo and pestanas.current_tab != i:
			poner_pestana(i)


func _al_herramienta(id: StringName) -> void:
	if botones_herramientas.has(id):
		(botones_herramientas[id] as Button).set_pressed_no_signal(true)


## Desactiva los botones de las herramientas que no valen en el modo.
func _actualizar_herramientas() -> void:
	if sesion == null:
		return
	for id: StringName in botones_herramientas:
		var h := sesion.herramienta_por_id(id)
		(botones_herramientas[id] as Button).disabled = h == null or not h.vale_en(sesion.modo)


# --- Eventos (fase 2) -------------------------------------------------------------------------

## Fábricas del inspector: los comandos de 2A y el selector de scripts de 2C.
func _enganchar_inspector(insp: InspectorEventos) -> void:
	insp.fabrica_crear = func(m: MapaDoc, tipo: StringName, c: Vector2i) -> Comando:
		return CmdEventoCrear.de(m, tipo, c, _lapiz_eventos().props if _lapiz_eventos() != null else {})
	insp.fabrica_duplicar = func(m: MapaDoc, evs: Array[EventoDoc]) -> Comando:
		return CmdEventoDuplicar.de_eventos(m, evs)
	insp.fabrica_borrar = func(m: MapaDoc, evs: Array[EventoDoc]) -> Comando:
		return CmdEventoBorrar.de(m, evs)
	insp.fabrica_renombrar = func(e: EventoDoc, nombre: String) -> Comando:
		var cmd := CmdEventoRenombrar.de(e.mapa, e, nombre)
		if cmd == null and sesion != null:
			sesion.avisar("No se puede llamar «%s» a %s (vacío, no válido o ya lo tiene otro)." % [nombre, e.nombre], AVISO)
		return cmd
	insp.fabrica_selector_script = func(_i: InspectorEventos, e: EventoDoc, campo: CampoEvento, _al_cambiar: Callable) -> Control:
		var sel := SelectorScriptPks.new()
		_enganchar_selector(sel)
		sel.configurar_evento(proyecto, e, campo.prop)
		return sel


## aplicar / aplicar_grupo de un SelectorScriptPks: con CmdPropiedad en el historial («Nuevo…» en
## un mapa sin .pks pone script_file y la etiqueta en una sola entrada, un CmdGrupo).
func _enganchar_selector(sel: SelectorScriptPks) -> void:
	sel.aplicar = func(obj: Object, p: StringName, v: Variant) -> void:
		var cmd := CmdPropiedad.de(obj, p, v)
		if cmd != null and sesion != null:
			sesion.ejecutar(cmd)
	sel.aplicar_grupo = func(cambios: Array) -> void:
		var lista: Array[Comando] = []
		for c: Array in cambios:
			var cmd := CmdPropiedad.de(c[0], c[1], c[2])
			if cmd != null:
				lista.append(cmd)
		if not lista.is_empty() and sesion != null:
			sesion.ejecutar(CmdGrupo.de(lista, "Nuevo script") if lista.size() > 1 else lista[0])


func _lapiz_eventos() -> HerrEventoLapiz:
	return sesion.herramienta_por_id(&"evento_lapiz") as HerrEventoLapiz if sesion != null else null


## Doble clic en un warp (lienzo) o «Abrir el mapa destino» (inspector): abre el mapa y elige el warp
## con ese id. Si el activo tiene cambios, primero pregunta (el warp se elige al resolverlo).
func abrir_destino(ruta: String, warp: StringName) -> void:
	if sesion == null or ruta.is_empty():
		return
	if not proyecto.existe(ruta):
		sesion.avisar("El mapa destino %s no existe." % ruta, AVISO)
		return
	if sesion.mapa != null and sesion.mapa.ruta_res == ruta:
		elegir_warp(warp)
		return
	_pendiente_warp = warp
	if abrir_mapa(ruta) != ERR_BUSY:
		_pendiente_warp = &""


## Elige en el mapa activo el RpgWarp con ese id (y lo centra). false si no hay.
func elegir_warp(warp: StringName) -> bool:
	var m: MapaDoc = sesion.mapa if sesion != null else null
	if m == null or warp == &"":
		return false
	for e: EventoDoc in m.eventos:
		if e.clase == &"RpgWarp" and StringName(str(e.valor(&"id"))) == warp:
			var lista: Array[EventoDoc] = [e]
			sesion.elegir_eventos(lista)
			if lienzo != null:
				lienzo.centrar_en(e.casilla())
			return true
	sesion.avisar("%s no tiene un warp «%s»." % [m.ruta_res.get_file(), warp], AVISO)
	return false


## Botón + del inspector (o cambio de tipo): el lápiz de eventos pasa a crear ese tipo y se pone.
func crear_pedido(tipo: StringName) -> void:
	var lapiz := _lapiz_eventos()
	if lapiz == null or not EventosMapa.TIPOS.has(tipo):
		return
	lapiz.tipo = tipo
	if inspector != null:
		inspector.poner_tipo(tipo)
	if sesion.modo != MODO_EVENTOS:
		poner_pestana(PESTANA_EVENTOS)
	sesion.poner_herramienta(&"evento_lapiz")
	sesion.avisar("Lápiz de eventos: pulsa en el mapa para crear un %s." % str(EventosMapa.TIPOS[tipo]["nombre"]).to_lower(), INFO)


## Supr: borra los eventos elegidos (el jugador no).
func borrar_eventos() -> bool:
	var m: MapaDoc = sesion.mapa
	if m == null or sesion.eventos_elegidos.is_empty():
		return false
	var cmd := CmdEventoBorrar.de(m, sesion.eventos_elegidos)
	if cmd == null:
		sesion.avisar("El jugador no se borra.", AVISO)
		return false
	var ids := cmd.local_ids(m)
	sesion.ejecutar(cmd)
	var ninguno: Array[EventoDoc] = []
	sesion.elegir_eventos(ninguno)
	if not ids.is_empty():
		sesion.avisar("Borrado. Ojo: los scripts pueden nombrar el local_id %s." % ", ".join(Array(ids).map(func(i: int) -> String: return str(i))), AVISO)
	return true


## Ctrl+D: duplica los elegidos (al lado) y elige las copias.
func duplicar_eventos() -> bool:
	var m: MapaDoc = sesion.mapa
	if m == null or sesion.eventos_elegidos.is_empty():
		return false
	var cmd := CmdEventoDuplicar.de_eventos(m, sesion.eventos_elegidos)
	if cmd == null:
		return false
	sesion.ejecutar(cmd)
	sesion.elegir_eventos(cmd.creados(m))
	return true


## Ctrl+C: copia los elegidos (el jugador no) al portapapeles de la pestaña.
func copiar_eventos() -> bool:
	var m: MapaDoc = sesion.mapa
	if m == null or sesion.eventos_elegidos.is_empty():
		return false
	var datos := EventosMapa.copiar(m, sesion.eventos_elegidos)
	if (datos.get("eventos", []) as Array).is_empty():
		return false
	portapapeles_eventos = datos
	sesion.avisar("Copiados %d eventos." % (datos["eventos"] as Array).size(), INFO)
	return true


## Ctrl+V: pega lo copiado (también de otro mapa) en la casilla del cursor (o en su sitio) y lo elige.
func pegar_eventos() -> bool:
	var m: MapaDoc = sesion.mapa
	if m == null or portapapeles_eventos.is_empty():
		return false
	var destino := sesion.cursor if sesion.cursor_valido else Vector2i(-1, -1)
	var cmd := CmdEventoPegar.de(m, portapapeles_eventos, destino)
	if cmd == null:
		return false
	sesion.ejecutar(cmd)
	sesion.elegir_eventos(cmd.creados(m))
	return true


# --- Cabecera (hasta la fase 3: los scripts del mapa) -----------------------------------------

func _crear_pagina_cabecera() -> Control:
	var p := PanelContainer.new()
	p.theme_type_variation = NovaEstilo.PANEL_TARJETA
	p.visible = false
	_pagina_cabecera = VBoxContainer.new()
	_pagina_cabecera.add_theme_constant_override("separation", 8)
	p.add_child(_pagina_cabecera)
	_pagina_cabecera.add_child(NovaEstilo.etiqueta("Scripts del mapa", NovaEstilo.SUBTITULO))
	var ayuda := NovaEstilo.etiqueta("El .pks del mapa (script_file) y sus mapscripts (map_scripts_label). El resto de la cabecera llega en la fase 3 del editor de mapas.",
		NovaEstilo.TEXTO_SECUNDARIO)
	ayuda.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_pagina_cabecera.add_child(ayuda)
	paginas.add_child(p)
	return p


func _al_activar_mapa_cabecera(_r: String) -> void:
	if selector_mapscripts != null and is_instance_valid(selector_mapscripts):
		selector_mapscripts.queue_free()
		selector_mapscripts = null
	if sesion == null or sesion.mapa == null or _pagina_cabecera == null:
		return
	selector_mapscripts = SelectorScriptPks.new()
	_enganchar_selector(selector_mapscripts)
	_pagina_cabecera.add_child(selector_mapscripts)
	selector_mapscripts.configurar_mapa(proyecto, sesion.mapa)


# --- Probar desde aquí (2D) -------------------------------------------------------------------

## La casilla en la que empieza el jugador al probar: la del cursor si está en el mapa; si no, la
## del jugador del mapa; si no, el centro.
func casilla_para_probar() -> Vector2i:
	var m: MapaDoc = sesion.mapa
	if sesion.cursor_valido and m.dentro(sesion.cursor):
		return sesion.cursor
	if m.jugador != null and m.dentro(m.jugador.casilla()):
		return m.jugador.casilla()
	return m.tamano / 2


## Ctrl+F5 / «Probar aquí»: guarda el mapa si tiene cambios y lo lanza en la pestaña Jugar (o, con
## ventana_aparte, con el Run global) con el jugador en `casilla` (por defecto la del cursor)
## mirando a `direccion` (RpgConst.DIR_*).
func probar_aqui(ventana_aparte: bool = false, casilla: Vector2i = Vector2i(-1, -1), direccion: int = RpgConst.DIR_SOUTH) -> Error:
	if sesion == null or sesion.mapa == null:
		if sesion != null:
			sesion.avisar("Abre antes un mapa para probarlo.", AVISO)
		return ERR_DOES_NOT_EXIST
	var m: MapaDoc = sesion.mapa
	if m.sucio():
		var err := guardar()
		if err != OK:
			sesion.avisar("Guarda el mapa antes de probarlo (%s)." % error_string(err), AVISO)
			return err
	var c := casilla if casilla.x >= 0 else casilla_para_probar()
	sesion.avisar("Probando %s desde (%d, %d)…" % [m.ruta_res.get_file(), c.x, c.y], INFO)
	return PlayTool.probar_mapa(self, m.ruta_res, c, direccion, ventana_aparte)


# --- Abrir, guardar, cambios en disco ---------------------------------------------------------

## Abre (o activa) un mapa. Si el activo tiene cambios sin guardar, pregunta (y devuelve ERR_BUSY:
## lo resuelve resolver_cambio_mapa).
func abrir_mapa(ruta: String) -> Error:
	if sesion == null or ruta.is_empty():
		return ERR_UNCONFIGURED
	var actual: MapaDoc = sesion.mapa
	if actual != null and actual.ruta_res == ruta:
		return OK
	if actual != null and actual.sucio():
		_pendiente_ruta = ruta
		dialogo_cambio.dialog_text = "«%s» tiene cambios sin guardar." % actual.ruta_res.get_file()
		dialogo_cambio.popup_centered()
		return ERR_BUSY
	return _abrir(ruta)


## accion: &"guardar" (guarda el actual y cambia), &"descartar" (lo cierra sin guardar y cambia),
## &"mantener" (cambia y lo deja abierto con sus cambios, marcado con «*»), &"cancelar".
func resolver_cambio_mapa(accion: StringName) -> void:
	dialogo_cambio.hide()
	var ruta := _pendiente_ruta
	_pendiente_ruta = ""
	var actual: MapaDoc = sesion.mapa
	match accion:
		&"guardar":
			if guardar() == OK:
				_abrir(ruta)
		&"descartar":
			if actual != null:
				sesion.cerrar_mapa(actual.ruta_res, true)
			_abrir(ruta)
		&"mantener":
			_abrir(ruta)
		_:
			lista.actualizar_estados()


func _abrir(ruta: String) -> Error:
	var err: Error = sesion.abrir_mapa(ruta)
	_actualizar_todo()
	if err == OK and _pendiente_warp != &"":
		elegir_warp(_pendiente_warp)
	_pendiente_warp = &""
	return err


## Guarda el mapa activo. Si cambió en disco, pregunta (ERR_BUSY; lo resuelve resolver_disco).
func guardar() -> Error:
	if sesion == null or sesion.mapa == null:
		return ERR_DOES_NOT_EXIST
	var ruta: String = (sesion.mapa as MapaDoc).ruta_res
	var err: Error = sesion.guardar(ruta)
	if err == ERR_BUSY:
		_preguntar_disco(ruta)
	_actualizar_todo()
	return err


func guardar_todo() -> Error:
	if sesion == null:
		return ERR_DOES_NOT_EXIST
	var err: Error = sesion.guardar_todo()
	if err != OK and not sesion.sucios().is_empty():
		sesion.avisar("Sin guardar: %s" % _lista_archivos(sesion.sucios(), ", "), AVISO)
	_actualizar_todo()
	return err


## Mira si los mapas abiertos cambiaron en disco: los que no tienen cambios se recargan; si alguno
## los tiene, pregunta (dialogo_disco). con_lista: vuelve a descubrir los mapas (mapas nuevos o
## borrados fuera de Nova).
func comprobar_disco(con_lista: bool) -> void:
	if sesion == null or proyecto == null:
		return
	if con_lista:
		proyecto.descubrir()
	for r: String in sesion.abiertos.keys():
		var m: MapaDoc = sesion.abiertos[r]
		var ruta_abs := proyecto.a_abs(r)
		if not FileAccess.file_exists(ruta_abs):
			if not m.sucio():
				sesion.cerrar_mapa(r, true)
				sesion.avisar("%s ya no existe: se cerró." % r.get_file(), AVISO)
			continue
		if m.doc == null or not m.doc.cambio_en_disco():
			continue
		if _ignorar_disco.get(r, -1) == FileAccess.get_modified_time(ruta_abs):
			continue
		if m.sucio():
			if not dialogo_disco.visible:
				_preguntar_disco(r)
			continue
		_recargar(r)
		sesion.avisar("%s cambió en disco: recargado." % r.get_file(), INFO)


## accion: &"recargar" (pierde lo no guardado), &"sobrescribir" (guarda lo de Nova encima),
## &"cancelar" (no hace nada y no vuelve a preguntar hasta el próximo cambio en disco).
func resolver_disco(accion: StringName) -> void:
	dialogo_disco.hide()
	var r := _pendiente_disco
	_pendiente_disco = ""
	if r.is_empty() or not sesion.abiertos.has(r):
		return
	match accion:
		&"recargar":
			_recargar(r)
			sesion.avisar("%s recargado del disco." % r.get_file(), INFO)
		&"sobrescribir":
			sesion.guardar(r, true)
		_:
			_ignorar_disco[r] = FileAccess.get_modified_time(proyecto.a_abs(r))
	_actualizar_todo()


func _preguntar_disco(r: String) -> void:
	_pendiente_disco = r
	dialogo_disco.dialog_text = "«%s» cambió en disco desde que se abrió y tiene cambios sin guardar en Nova." % r.get_file()
	dialogo_disco.popup_centered()


## Vuelve a abrir un mapa desde el disco (lo cierra descartando y lo abre), sin cambiar el activo.
func _recargar(r: String) -> void:
	var activo := _ruta_activa()
	_ignorar_disco.erase(r)
	sesion.cerrar_mapa(r, true)
	sesion.abrir_mapa(r)
	if activo != r and sesion.abiertos.has(activo):
		sesion.activar(activo)
	_actualizar_todo()


## accion: &"guardar" (guarda todo y sale si quedó todo guardado), &"salir" (sin guardar), &"cancelar".
func resolver_cierre(accion: StringName) -> void:
	dialogo_cierre.hide()
	match accion:
		&"guardar":
			guardar_todo()
			if sesion.sucios().is_empty():
				get_tree().quit()
		&"salir":
			get_tree().quit()


func _deshacer() -> void:
	if sesion != null:
		sesion.deshacer()
		_actualizar_botones()


func _rehacer() -> void:
	if sesion != null:
		sesion.rehacer()
		_actualizar_botones()


# --- Operaciones de la lista ------------------------------------------------------------------

## Crea un mapa (opciones de OperacionesMapas.crear_mapa) y lo abre. Devuelve su ruta o «».
func crear_mapa(opciones: Dictionary) -> String:
	var ruta := ops.crear_mapa(opciones)
	if ruta.is_empty():
		sesion.avisar(ops.error, ERROR_ESTADO)
		return ""
	sesion.avisar("Creado %s." % ruta.get_file(), AVISO if not ops.error.is_empty() else EXITO)
	abrir_mapa(ruta)
	return ruta


func duplicar_mapa(ruta: String, nombre: String) -> String:
	var nueva := ops.duplicar_mapa(ruta, nombre)
	if nueva.is_empty():
		sesion.avisar(ops.error, ERROR_ESTADO)
		return ""
	sesion.avisar("%s duplicado como %s%s." % [ruta.get_file(), nueva.get_file(),
		" (con los cambios sin guardar fuera: se copió lo del disco)" if sesion.sucios().has(ruta) else ""], EXITO)
	abrir_mapa(nueva)
	return nueva


## Renombra el archivo y lo que lo nombra. Con mapas sin guardar no se hace (se reescriben en disco
## otros mapas): ERR_BUSY y aviso.
func renombrar_mapa(ruta: String, nombre: String) -> Error:
	if not sesion.sucios().is_empty():
		sesion.avisar("Guarda o descarta los cambios de %s antes de renombrar." % _lista_archivos(sesion.sucios(), ", "), AVISO)
		return ERR_BUSY
	var era_activo := _ruta_activa() == ruta
	var err := ops.renombrar_mapa(ruta, nombre)
	if err != OK:
		sesion.avisar(ops.error, ERROR_ESTADO)
		return err
	var nueva := ruta.get_base_dir().path_join(OperacionesMapas.archivo_de(nombre) + ".tscn")
	if sesion.abiertos.has(ruta):
		sesion.cerrar_mapa(ruta, true)
	for r in ops.tocados:
		if sesion.abiertos.has(r):
			_recargar(r)
	if era_activo:
		_abrir(nueva)
	lista.refrescar()
	var cuantos := ops.tocados.size() - (1 if ops.tocados.has(nueva) else 0)
	sesion.avisar("Renombrado a %s%s." % [nueva.get_file(),
		(" (actualizadas las referencias de %d mapas)" % cuantos) if cuantos > 0 else ""],
		AVISO if not ops.error.is_empty() else EXITO)
	_actualizar_todo()
	return OK


## Borra sin preguntar (la pregunta la hace pedir_borrar). Si estaba abierto, se cierra sin guardar.
func borrar_mapa(ruta: String) -> Error:
	if sesion.abiertos.has(ruta):
		sesion.cerrar_mapa(ruta, true)
	var err := ops.borrar_mapa(ruta)
	if err != OK:
		sesion.avisar(ops.error, ERROR_ESTADO)
	else:
		sesion.avisar("Borrado %s%s." % [ruta.get_file(), " (está en la papelera)" if ops.usar_papelera else ""], EXITO)
	lista.refrescar()
	_actualizar_todo()
	return err


## Copia en el mapa activo los tiles de otro (con historial: se deshace con Ctrl+Z).
func copiar_tiles_de(ruta: String) -> Error:
	var destino: MapaDoc = sesion.mapa
	if destino == null:
		sesion.avisar("Abre antes el mapa en el que copiar.", AVISO)
		return ERR_DOES_NOT_EXIST
	var cmd := ops.copiar_tiles(destino, ruta, sesion.abiertos.get(ruta, null))
	if cmd == null:
		sesion.avisar(ops.error, AVISO)
		return ERR_DOES_NOT_EXIST
	sesion.ejecutar(cmd)
	sesion.avisar("Copiados los tiles de %s%s" % [ruta.get_file(), (". " + ops.error) if not ops.error.is_empty() else "."],
		AVISO if not ops.error.is_empty() else EXITO)
	_actualizar_todo()
	return OK


func _al_accion_lista(accion: StringName, ruta: String, extra: String) -> void:
	match accion:
		&"nuevo": pedir_nuevo_mapa(extra)
		&"duplicar":
			_formulario("Duplicar mapa", "Duplicar", [["nombre", "Nombre", _campo_texto(ruta.get_file().get_basename() + "_copia")]],
				func(v: Dictionary) -> void: duplicar_mapa(ruta, v["nombre"]))
		&"copiar_tiles":
			copiar_tiles_de(ruta)
		&"renombrar":
			_formulario("Renombrar mapa", "Renombrar", [["nombre", "Nombre", _campo_texto(ruta.get_file().get_basename())]],
				func(v: Dictionary) -> void: renombrar_mapa(ruta, v["nombre"]))
		&"borrar": pedir_borrar(ruta)
		&"mover_grupo":
			proyecto.indice.poner_en_grupo(ruta, extra)
			_guardar_indice()
		&"nuevo_grupo":
			_formulario("Nuevo grupo", "Crear", [["nombre", "Nombre", _campo_texto("")]],
				func(v: Dictionary) -> void: _cambio_indice(proyecto.indice.crear_grupo(str(v["nombre"]).strip_edges())))
		&"renombrar_grupo":
			_formulario("Renombrar grupo", "Renombrar", [["nombre", "Nombre", _campo_texto(extra)]],
				func(v: Dictionary) -> void: _cambio_indice(proyecto.indice.renombrar_grupo(extra, str(v["nombre"]).strip_edges())))
		&"borrar_grupo":
			_cambio_indice(proyecto.indice.borrar_grupo(extra))


func _confirmar_borrar() -> void:
	var r := _pendiente_borrar
	_pendiente_borrar = ""
	if not r.is_empty():
		borrar_mapa(r)


## Tras un cambio de grupos: si fue bien, guarda el índice; si no, avisa.
func _cambio_indice(err: Error) -> void:
	if err != OK:
		sesion.avisar(proyecto.indice.error, AVISO)
	else:
		_guardar_indice()


func _guardar_indice() -> void:
	if proyecto.indice.guardar() != OK:
		sesion.avisar(proyecto.indice.error, ERROR_ESTADO)


func pedir_nuevo_mapa(grupo: String = "") -> void:
	if proyecto == null:
		return
	var activo: MapaDoc = sesion.mapa
	var tilesets := ops.tilesets_de_pintar()
	var opcion_tileset := OptionButton.new()
	for t in tilesets:
		opcion_tileset.add_item(t.get_file().get_basename())
		opcion_tileset.set_item_metadata(opcion_tileset.item_count - 1, t)
	if activo != null and not activo.capas.is_empty():
		var i := tilesets.find(activo.capas[0].tileset_ruta)
		if i >= 0:
			opcion_tileset.select(i)
	var ancho := _campo_numero(20)
	var alto := _campo_numero(20)
	var tam := HBoxContainer.new()
	tam.add_child(ancho)
	tam.add_child(alto)
	var grupo_campo := _campo_texto(grupo if not grupo.is_empty() else (proyecto.indice.grupo_de(activo.ruta_res) if activo != null else ""))
	grupo_campo.placeholder_text = "Sin grupo"
	_formulario("Nuevo mapa", "Crear", [
		["nombre", "Nombre", _campo_texto("")],
		["carpeta", "Carpeta", _campo_texto(activo.ruta_res.get_base_dir() if activo != null else OperacionesMapas.CARPETA_MAPAS)],
		["grupo", "Grupo", grupo_campo],
		["tileset", "Tileset", opcion_tileset],
		["tamano", "Tamaño", tam],
	], func(v: Dictionary) -> void:
		crear_mapa({"nombre": v["nombre"], "carpeta": v["carpeta"], "grupo": str(v["grupo"]).strip_edges(),
			"tileset": v["tileset"], "tamano": Vector2i(int(ancho.value), int(alto.value))}))


func pedir_borrar(ruta: String) -> void:
	_pendiente_borrar = ruta
	var refs := ops.referencias(ruta)
	var texto := "¿Borrar %s?%s" % [ruta.get_file(), " Va a la papelera del sistema." if ops.usar_papelera else ""]
	if sesion.sucios().has(ruta):
		texto += "\nTiene cambios sin guardar, que se pierden."
	if not refs.is_empty():
		texto += "\nLo nombran (warps o conexiones que se quedan sin destino): %s" % _lista_archivos(refs, ", ")
	dialogo_borrar.dialog_text = texto
	dialogo_borrar.popup_centered()


func pedir_copiar_tiles() -> void:
	if sesion == null:
		return
	var destino: MapaDoc = sesion.mapa
	if destino == null:
		sesion.avisar("Abre antes el mapa en el que copiar.", AVISO)
		return
	var opcion := OptionButton.new()
	for e in proyecto.mapas:
		if e.ruta_res != destino.ruta_res:
			opcion.add_item(e.archivo)
			opcion.set_item_metadata(opcion.item_count - 1, e.ruta_res)
	_formulario("Copiar tiles de otro mapa", "Copiar", [["origen", "Desde", opcion]],
		func(v: Dictionary) -> void: copiar_tiles_de(v["origen"]))


# --- Diálogos ---------------------------------------------------------------------------------

func _crear_dialogos() -> void:
	dialogo_cambio = _dialogo("Cambios sin guardar", "Guardar", func() -> void: resolver_cambio_mapa(&"guardar"),
		func() -> void: resolver_cambio_mapa(&"cancelar"))
	dialogo_cambio.add_button("Descartar cambios", false, "descartar")
	dialogo_cambio.add_button("Dejarlo sin guardar", false, "mantener")
	dialogo_cambio.custom_action.connect(func(a: StringName) -> void: resolver_cambio_mapa(a))
	dialogo_cierre = _dialogo("Cerrar Nova", "Guardar todo y salir", func() -> void: resolver_cierre(&"guardar"),
		func() -> void: resolver_cierre(&"cancelar"))
	dialogo_cierre.add_button("Salir sin guardar", false, "salir")
	dialogo_cierre.custom_action.connect(func(a: StringName) -> void: resolver_cierre(a))
	dialogo_disco = _dialogo("Cambió en disco", "Recargar del disco", func() -> void: resolver_disco(&"recargar"),
		func() -> void: resolver_disco(&"cancelar"))
	dialogo_disco.add_button("Sobrescribir con lo de Nova", false, "sobrescribir")
	dialogo_disco.custom_action.connect(func(a: StringName) -> void: resolver_disco(a))
	dialogo_borrar = _dialogo("Borrar mapa", "Borrar", _confirmar_borrar, func() -> void: _pendiente_borrar = "")
	dialogo_borrar.get_ok_button().theme_type_variation = NovaEstilo.BOTON_PELIGRO
	dialogo_form = _dialogo("", "Aceptar", _aceptar_form, func() -> void: pass)
	var caja := VBoxContainer.new()
	caja.name = "Campos"
	caja.add_theme_constant_override("separation", 8)
	caja.custom_minimum_size = Vector2(420, 0)
	dialogo_form.add_child(caja)


func _dialogo(titulo: String, ok: String, al_aceptar: Callable, al_cancelar: Callable) -> ConfirmationDialog:
	var d := ConfirmationDialog.new()
	d.title = titulo
	d.ok_button_text = ok
	d.cancel_button_text = "Cancelar"
	d.dialog_autowrap = true
	d.min_size = Vector2i(460, 0)
	d.get_ok_button().theme_type_variation = NovaEstilo.BOTON_PRIMARIO
	d.confirmed.connect(al_aceptar)
	d.canceled.connect(al_cancelar)
	add_child(d)
	return d


## Abre dialogo_form con filas [clave, etiqueta, control]; al aceptar llama a al_aceptar({clave: valor}).
func _formulario(titulo: String, ok: String, filas: Array, al_aceptar: Callable) -> void:
	var caja := dialogo_form.get_node("Campos") as VBoxContainer
	for c in caja.get_children():
		caja.remove_child(c)
		c.queue_free()
	_campos.clear()
	for f in filas:
		caja.add_child(NovaFilaCampo.crear(f[1], f[2]))
		_campos[f[0]] = f[2]
	dialogo_form.title = titulo
	dialogo_form.ok_button_text = ok
	_al_aceptar_form = al_aceptar
	dialogo_form.popup_centered()
	for f in filas:
		if f[2] is LineEdit:
			(f[2] as LineEdit).grab_focus()
			(f[2] as LineEdit).select_all()
			break


## Acepta el formulario abierto (también lo usa la prueba).
func _aceptar_form() -> void:
	var valores := {}
	for k: String in _campos:
		var c: Control = _campos[k]
		if c is LineEdit:
			valores[k] = (c as LineEdit).text
		elif c is OptionButton:
			var o := c as OptionButton
			valores[k] = o.get_item_metadata(o.selected) if o.selected >= 0 else ""
		else:
			valores[k] = null
	dialogo_form.hide()
	if _al_aceptar_form.is_valid():
		_al_aceptar_form.call(valores)


func _campo_texto(texto: String) -> LineEdit:
	var l := LineEdit.new()
	l.text = texto
	l.text_submitted.connect(func(_t: String) -> void: _aceptar_form())
	return l


func _campo_numero(valor: int) -> SpinBox:
	var s := SpinBox.new()
	s.min_value = 1
	s.max_value = OperacionesMapas.TAMANO_MAXIMO
	s.value = valor
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return s


# --- Barra de estado --------------------------------------------------------------------------

func _al_estado(texto: String, tipo: int) -> void:
	estado_mensaje.text = texto
	estado_mensaje.tooltip_text = texto
	estado_mensaje.theme_type_variation = VARIANTES_ESTADO[clampi(tipo, 0, VARIANTES_ESTADO.size() - 1)]


func _al_cursor(c: Vector2i, valida: bool) -> void:
	var m: MapaDoc = sesion.mapa
	if m == null or not valida:
		estado_casilla.text = "Casilla —" if m == null else "Casilla %d, %d (fuera)" % [c.x, c.y]
		return
	var b := m.bloque(c)
	var partes := PackedStringArray(["Casilla %d, %d" % [c.x, c.y]])
	if m.es_de_metatiles():
		if b.metatile >= 0:
			partes.append("metatile 0x%03X" % b.metatile)
			var cat := m.tileset_metatiles.catalogo()
			if cat != null:
				partes.append(nombre_comportamiento(cat.comportamiento(b.metatile)))
				var etiqueta := cat.etiqueta(b.metatile)
				if not etiqueta.is_empty():
					partes.append(etiqueta)
		else:
			partes.append("metatile —")
	partes.append("col %d elev %d" % [b.colision, b.elevacion])
	estado_casilla.text = " · ".join(partes)


## «MB_TALL_GRASS» para el valor de RpgConst; el número si no tiene nombre.
func nombre_comportamiento(valor: int) -> String:
	if _nombres_mb.is_empty():
		var consts := (load("res://addons/nova_rpg/rpg_const.gd") as GDScript).get_script_constant_map()
		for k: String in consts:
			if k.begins_with("MB_") and typeof(consts[k]) == TYPE_INT and not _nombres_mb.has(consts[k]):
				_nombres_mb[consts[k]] = k
	return _nombres_mb.get(valor, "comportamiento %d" % valor)


# --- Atajos -----------------------------------------------------------------------------------

## Los de Porymap (docs/EDITOR_MAPAS_DISENO.md 4.8): solo con la pestaña visible y sin foco en un
## campo de texto. El zoom y los de vista los lleva el lienzo (1A).
func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or not is_visible_in_tree() or sesion == null:
		return
	# Con la vista 3D, los atajos son los suyos (EditorMapas3D.atajo).
	if vista_3d():
		return
	var foco := get_viewport().gui_get_focus_owner()
	if foco is LineEdit or foco is TextEdit:
		return
	# Con la tecla mantenida solo repiten los de zoom del lienzo.
	if k.echo:
		if lienzo != null and lienzo.manejar_atajo(k):
			get_viewport().set_input_as_handled()
		return
	if atajo(k):
		get_viewport().set_input_as_handled()


## true si la tecla era un atajo de la pestaña (y lo hizo).
func atajo(k: InputEventKey) -> bool:
	if k.is_command_or_control_pressed() and not k.alt_pressed:
		match k.keycode:
			KEY_S:
				if k.shift_pressed:
					guardar_todo()
				else:
					guardar()
				return true
			KEY_Z:
				if k.shift_pressed:
					_rehacer()
				else:
					_deshacer()
				return true
			KEY_Y:
				_rehacer()
				return true
			KEY_N:
				pedir_nuevo_mapa(lista._grupo_elegido())
				return true
			KEY_T:
				poner_pestana(5)
				return true
			KEY_M:
				poner_pestana(6)
				return true
			KEY_F5:
				probar_aqui(k.shift_pressed)
				return true
		if sesion.modo == MODO_EVENTOS and not k.shift_pressed:
			match k.keycode:
				KEY_D:
					return duplicar_eventos()
				KEY_C:
					return copiar_eventos()
				KEY_V:
					return pegar_eventos()
		if k.keycode >= KEY_1 and k.keycode < KEY_1 + PESTANAS.size():
			poner_pestana(k.keycode - KEY_1)
			return true
		# Ctrl++ / Ctrl+− / Ctrl+0 / Ctrl+9 / Ctrl+G: los de vista del lienzo.
		return lienzo != null and lienzo.manejar_atajo(k)
	if lienzo != null and lienzo.manejar_atajo(k):
		return true
	if k.shift_pressed or k.alt_pressed or k.meta_pressed:
		return false
	if (k.keycode == KEY_DELETE or k.keycode == KEY_BACKSPACE) and sesion.modo == MODO_EVENTOS:
		return borrar_eventos()
	return sesion.pulsar_atajo(k.keycode, k.get_modifiers_mask())


# --- Ayudas -----------------------------------------------------------------------------------

func _ruta_activa() -> String:
	return (sesion.mapa as MapaDoc).ruta_res if sesion != null and sesion.mapa != null else ""


func _lista_archivos(rutas: PackedStringArray, sep: String = "\n") -> String:
	var nombres := PackedStringArray()
	for r in rutas:
		nombres.append(r.get_file())
	return sep.join(nombres)
