extends VBoxContainer
## Lista de mapas de la pestaña «Mapas» (paquete 1D; docs/EDITOR_MAPAS_DISENO.md 4.1, A3–A9): título,
## botón de mapa nuevo, buscador, vistas Grupos / Secciones / Carpetas y un árbol con el estado de
## cada mapa: ● activo, ○ abierto, ◌ sin abrir, «*» sin guardar, ⚠ con error. Clic: abrir.
## Clic derecho: menú (nuevo, duplicar, copiar tiles al mapa abierto, renombrar, borrar, mover de
## grupo, grupos). No hace las operaciones: las pide con «accion» y la pestaña las hace.
##
## Uso (lo monta editor_mapas.gd):
##   lista.proyecto = proyecto; lista.sesion = sesion; lista.refrescar()
##   lista.mapa_elegido.connect(...); lista.accion.connect(...)
## Tras abrir, cerrar o ensuciar un mapa: lista.actualizar_estados().

## Clic en un mapa (o Intro).
signal mapa_elegido(ruta: String)
## Lo pide el menú o un botón. accion: &"nuevo" (extra = grupo), &"duplicar", &"copiar_tiles",
## &"renombrar", &"borrar", &"mover_grupo" (extra = grupo, «» = sin grupo), &"nuevo_grupo",
## &"renombrar_grupo" (extra = grupo), &"borrar_grupo" (extra = grupo).
signal accion(accion: StringName, ruta: String, extra: String)

enum Vista { GRUPOS, SECCIONES, CARPETAS }

const SIN_GRUPO := "Sin grupo"
const SIN_SECCION := "Sin sección"
const MARCA_ACTIVO := "●"
const MARCA_ABIERTO := "○"
const MARCA_CERRADO := "◌"
const MARCA_ERROR := "⚠"

enum _Menu { ABRIR, NUEVO, DUPLICAR, COPIAR_TILES, RENOMBRAR, BORRAR, NUEVO_GRUPO, RENOMBRAR_GRUPO, BORRAR_GRUPO }

var proyecto: ProyectoMapas
## La SesionEditor de la pestaña (o su sustituto): se lee abiertos, mapa y los MapaDoc.sucio().
var sesion: SesionEditor
var vista: int = Vista.GRUPOS

var titulo: Label
var boton_nuevo: Button
var buscador: LineEdit
var pestanas: TabBar
var arbol: Tree
var menu: PopupMenu
var menu_grupos: PopupMenu

var _items: Dictionary = {}            # {ruta_res: TreeItem}
var _plegados: Dictionary = {}         # {"<vista>:<carpeta>": true}
var _rellenando: bool = false
var _menu_ruta: String = ""
var _menu_grupo: String = ""


func _init() -> void:
	add_theme_constant_override("separation", 8)
	var cabeza := HBoxContainer.new()
	titulo = NovaEstilo.etiqueta("Mapas", NovaEstilo.TITULO)
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cabeza.add_child(titulo)
	boton_nuevo = NovaEstilo.boton("+", NovaEstilo.BOTON_ICONO)
	boton_nuevo.tooltip_text = "Nuevo mapa (Ctrl+N)"
	boton_nuevo.pressed.connect(func() -> void: accion.emit(&"nuevo", "", _grupo_elegido()))
	cabeza.add_child(boton_nuevo)
	add_child(cabeza)

	buscador = LineEdit.new()
	buscador.theme_type_variation = NovaEstilo.CAMPO_TEXTO
	buscador.placeholder_text = "Buscar mapas…"
	buscador.clear_button_enabled = true
	buscador.text_changed.connect(func(_t: String) -> void: refrescar())
	add_child(buscador)

	pestanas = TabBar.new()
	pestanas.theme_type_variation = NovaEstilo.PESTANAS_SECCION
	for t in ["Grupos", "Secciones", "Carpetas"]:
		pestanas.add_tab(t)
	pestanas.tab_changed.connect(func(i: int) -> void:
		vista = i
		refrescar())
	add_child(pestanas)

	arbol = Tree.new()
	arbol.hide_root = true
	arbol.allow_rmb_select = true
	arbol.size_flags_vertical = Control.SIZE_EXPAND_FILL
	arbol.custom_minimum_size = Vector2(220, 200)
	arbol.item_selected.connect(_al_elegir)
	arbol.item_activated.connect(_al_elegir)
	arbol.item_mouse_selected.connect(_al_clic_item)
	arbol.empty_clicked.connect(_al_clic_vacio)
	arbol.item_collapsed.connect(_al_plegar)
	add_child(arbol)

	var pie := HBoxContainer.new()
	pie.add_theme_constant_override("separation", 4)
	var botones_pie := [["Expandir", "Expandir todos los grupos", expandir_todo.bind(true)],
		["Plegar", "Plegar todos los grupos", expandir_todo.bind(false)],
		["Nuevo grupo", "Crear un grupo vacío", _pedir_nuevo_grupo]]
	for d in botones_pie:
		var b := NovaEstilo.boton(d[0], NovaEstilo.BOTON_PLANO)
		b.tooltip_text = d[1]
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(d[2])
		pie.add_child(b)
	add_child(pie)

	menu = PopupMenu.new()
	menu.id_pressed.connect(_al_menu)
	add_child(menu)
	menu_grupos = PopupMenu.new()
	menu_grupos.name = "MoverAGrupo"
	menu_grupos.index_pressed.connect(_al_menu_grupo)
	menu.add_child(menu_grupos)


# --- Contenido --------------------------------------------------------------------------------

## Rehace el árbol con los mapas del proyecto, la vista y el filtro.
func refrescar() -> void:
	_rellenando = true
	arbol.clear()
	_items.clear()
	var raiz := arbol.create_item()
	if proyecto == null:
		_rellenando = false
		return
	var filtro := buscador.text.strip_edges().to_lower()
	var carpetas := _agrupar()
	for nombre: String in carpetas:
		var rutas: Array = carpetas[nombre]
		var visibles: Array = []
		for r: String in rutas:
			var e := proyecto.entrada(r)
			if e != null and _pasa_filtro(e, filtro):
				visibles.append(e)
		if visibles.is_empty() and (not filtro.is_empty() or vista != Vista.GRUPOS):
			continue
		var it := arbol.create_item(raiz)
		it.set_text(0, "%s (%d)" % [nombre, visibles.size()])
		it.set_metadata(0, {"carpeta": nombre})
		it.set_selectable(0, false)
		it.collapsed = filtro.is_empty() and _plegados.has(_clave(nombre))
		for e: EntradaMapa in visibles:
			var hijo := arbol.create_item(it)
			hijo.set_metadata(0, {"ruta": e.ruta_res})
			_items[e.ruta_res] = hijo
	actualizar_estados()
	var activo := _ruta_activa()
	if _items.has(activo):
		(_items[activo] as TreeItem).select(0)
		arbol.scroll_to_item(_items[activo])
	_rellenando = false


## Solo cambia los textos de los mapas (marca de estado y «*»), sin rehacer el árbol.
func actualizar_estados() -> void:
	var activo := _ruta_activa()
	for r: String in _items:
		var it: TreeItem = _items[r]
		var e := proyecto.entrada(r)
		if e == null:
			continue
		it.set_text(0, texto_de(r))
		var ayuda := "%s\nNodo raíz: %s" % [r, e.nombre]
		if not e.seccion.is_empty():
			ayuda += "\nSección: %s" % e.seccion
		if not e.error.is_empty():
			ayuda += "\n%s" % e.error
		it.set_tooltip_text(0, ayuda)
	var sel := arbol.get_selected()
	if sel != null and _ruta_de(sel) != activo and _items.has(activo):
		_rellenando = true
		(_items[activo] as TreeItem).select(0)
		_rellenando = false


## Texto de la fila de un mapa: «● emerald_town *».
func texto_de(ruta: String) -> String:
	var e := proyecto.entrada(ruta) if proyecto != null else null
	if e == null:
		return ""
	var abiertos: Dictionary = sesion.abiertos if sesion != null else {}
	var marca := MARCA_CERRADO
	if not e.error.is_empty():
		marca = MARCA_ERROR
	elif ruta == _ruta_activa():
		marca = MARCA_ACTIVO
	elif abiertos.has(ruta):
		marca = MARCA_ABIERTO
	var t := "%s %s" % [marca, e.archivo]
	if abiertos.has(ruta) and (abiertos[ruta] as MapaDoc).sucio():
		t += " *"
	return t


## Rutas de los mapas que se ven (en orden), para las pruebas y el teclado.
func rutas_visibles() -> PackedStringArray:
	var res := PackedStringArray()
	var raiz := arbol.get_root()
	if raiz == null:
		return res
	for carpeta in raiz.get_children():
		for it in carpeta.get_children():
			res.append(_ruta_de(it))
	return res


## Nombres de las carpetas (grupos, secciones o carpetas) que se ven, sin el recuento.
func carpetas_visibles() -> PackedStringArray:
	var res := PackedStringArray()
	var raiz := arbol.get_root()
	if raiz == null:
		return res
	for carpeta in raiz.get_children():
		res.append(str(carpeta.get_metadata(0).get("carpeta", "")))
	return res


## Elige un mapa como si se pulsara (emite mapa_elegido).
func elegir(ruta: String) -> void:
	if _items.has(ruta):
		(_items[ruta] as TreeItem).select(0)
	else:
		mapa_elegido.emit(ruta)


func poner_vista(v: int) -> void:
	pestanas.current_tab = v   # tab_changed → refrescar


func expandir_todo(abrir: bool) -> void:
	var raiz := arbol.get_root()
	if raiz == null:
		return
	for carpeta in raiz.get_children():
		carpeta.collapsed = not abrir   # item_collapsed apunta el estado


# --- Privado ----------------------------------------------------------------------------------

## {nombre de carpeta: [ruta_res, ...]} en el orden de la vista.
func _agrupar() -> Dictionary:
	var res := {}
	match vista:
		Vista.GRUPOS:
			var puestos := {}
			for g in proyecto.indice.grupos:
				var lista: Array = []
				for r in g["mapas"]:
					if proyecto.entrada(r) != null:
						lista.append(r)
						puestos[r] = true
				res[g["nombre"]] = lista
			var sueltos: Array = []
			for e in proyecto.mapas:
				if not puestos.has(e.ruta_res):
					sueltos.append(e.ruta_res)
			if not sueltos.is_empty():
				res[SIN_GRUPO] = sueltos
		Vista.SECCIONES:
			var claves := {}
			for e in proyecto.mapas:
				var s := e.seccion if not e.seccion.is_empty() else ""
				if not claves.has(s):
					claves[s] = []
				claves[s].append(e.ruta_res)
			var nombres := claves.keys()
			nombres.sort()
			for s: String in nombres:
				if not s.is_empty():
					res[s] = claves[s]
			if claves.has(""):
				res[SIN_SECCION] = claves[""]
		Vista.CARPETAS:
			var claves := {}
			for e in proyecto.mapas:
				var c := e.ruta_res.get_base_dir().trim_prefix("res://")
				if c.is_empty():
					c = "res://"
				if not claves.has(c):
					claves[c] = []
				claves[c].append(e.ruta_res)
			var nombres := claves.keys()
			nombres.sort()
			for c: String in nombres:
				res[c] = claves[c]
	return res


func _pasa_filtro(e: EntradaMapa, filtro: String) -> bool:
	if filtro.is_empty():
		return true
	return e.archivo.to_lower().contains(filtro) or e.nombre.to_lower().contains(filtro) \
		or e.ruta_res.to_lower().contains(filtro) or e.seccion.to_lower().contains(filtro)


func _clave(carpeta: String) -> String:
	return "%d:%s" % [vista, carpeta]


func _ruta_activa() -> String:
	if sesion == null or sesion.mapa == null:
		return ""
	return (sesion.mapa as MapaDoc).ruta_res


func _ruta_de(it: TreeItem) -> String:
	var meta: Variant = it.get_metadata(0) if it != null else null
	return str(meta.get("ruta", "")) if meta is Dictionary else ""


func _carpeta_de(it: TreeItem) -> String:
	var meta: Variant = it.get_metadata(0) if it != null else null
	return str(meta.get("carpeta", "")) if meta is Dictionary else ""


## Grupo del mapa o carpeta elegidos (para «nuevo mapa» en ese grupo); «» si no es la vista de grupos.
func _grupo_elegido() -> String:
	if vista != Vista.GRUPOS or proyecto == null:
		return ""
	var activo := _ruta_activa()
	return proyecto.indice.grupo_de(activo) if not activo.is_empty() else ""


func _al_elegir() -> void:
	if _rellenando:
		return
	var ruta := _ruta_de(arbol.get_selected())
	if not ruta.is_empty():
		mapa_elegido.emit(ruta)


func _al_plegar(it: TreeItem) -> void:
	var carpeta := _carpeta_de(it)
	if carpeta.is_empty() or not buscador.text.strip_edges().is_empty():
		return
	if it.collapsed:
		_plegados[_clave(carpeta)] = true
	else:
		_plegados.erase(_clave(carpeta))


func _al_clic_item(pos: Vector2, boton: int) -> void:
	if boton != MOUSE_BUTTON_RIGHT:
		return
	var it := arbol.get_item_at_position(pos)
	_abrir_menu(_ruta_de(it), _carpeta_de(it), pos)


func _al_clic_vacio(pos: Vector2, boton: int) -> void:
	if boton == MOUSE_BUTTON_RIGHT:
		_abrir_menu("", "", pos)


func _abrir_menu(ruta: String, carpeta: String, pos: Vector2) -> void:
	_menu_ruta = ruta
	_menu_grupo = carpeta if vista == Vista.GRUPOS and carpeta != SIN_GRUPO else ""
	menu.clear()
	if not ruta.is_empty():
		_menu_grupo = proyecto.indice.grupo_de(ruta)
		menu.add_item("Abrir", _Menu.ABRIR)
		menu.add_separator()
		menu.add_item("Duplicar mapa…", _Menu.DUPLICAR)
		menu.add_item("Copiar sus tiles al mapa abierto", _Menu.COPIAR_TILES)
		menu.set_item_disabled(menu.get_item_index(_Menu.COPIAR_TILES), _ruta_activa().is_empty() or _ruta_activa() == ruta)
		menu.add_item("Renombrar…", _Menu.RENOMBRAR)
		menu_grupos.clear()
		menu_grupos.add_item("(Sin grupo)")
		for g in proyecto.indice.nombres_grupos():
			menu_grupos.add_item(g)
		menu.add_submenu_node_item("Mover a grupo", menu_grupos)
		menu.add_separator()
		menu.add_item("Borrar mapa…", _Menu.BORRAR)
		menu.add_separator()
	menu.add_item("Nuevo mapa%s…" % ((" en «%s»" % _menu_grupo) if not _menu_grupo.is_empty() else ""), _Menu.NUEVO)
	menu.add_item("Nuevo grupo…", _Menu.NUEVO_GRUPO)
	if ruta.is_empty() and not _menu_grupo.is_empty():
		menu.add_item("Renombrar grupo…", _Menu.RENOMBRAR_GRUPO)
		menu.add_item("Borrar grupo", _Menu.BORRAR_GRUPO)
		menu.set_item_disabled(menu.get_item_index(_Menu.BORRAR_GRUPO), not proyecto.indice.mapas_de(_menu_grupo).is_empty())
	menu.reset_size()
	menu.popup(Rect2i(Vector2i(arbol.get_screen_position() + pos), Vector2i.ZERO))


func _al_menu(id: int) -> void:
	match id:
		_Menu.ABRIR: mapa_elegido.emit(_menu_ruta)
		_Menu.NUEVO: accion.emit(&"nuevo", "", _menu_grupo)
		_Menu.DUPLICAR: accion.emit(&"duplicar", _menu_ruta, "")
		_Menu.COPIAR_TILES: accion.emit(&"copiar_tiles", _menu_ruta, "")
		_Menu.RENOMBRAR: accion.emit(&"renombrar", _menu_ruta, "")
		_Menu.BORRAR: accion.emit(&"borrar", _menu_ruta, "")
		_Menu.NUEVO_GRUPO: accion.emit(&"nuevo_grupo", "", "")
		_Menu.RENOMBRAR_GRUPO: accion.emit(&"renombrar_grupo", "", _menu_grupo)
		_Menu.BORRAR_GRUPO: accion.emit(&"borrar_grupo", "", _menu_grupo)


func _pedir_nuevo_grupo() -> void:
	accion.emit(&"nuevo_grupo", "", "")


func _al_menu_grupo(indice: int) -> void:
	var grupo := "" if indice == 0 else menu_grupos.get_item_text(indice)
	accion.emit(&"mover_grupo", _menu_ruta, grupo)
