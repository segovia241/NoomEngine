class_name InspectorEventos
extends VBoxContainer
## Inspector de la pestaña Eventos (paquete 2B; docs/EDITOR_MAPAS_DISENO.md 4.3 y fase 2).
##
## Columna derecha de la pestaña Eventos:
## - barra: tipo a crear (Objeto, Warp, Disparador, Cartel, Objeto oculto, Punto de curación) y +,
##   duplicar, borrar, y ‹ n / total › para recorrer los eventos del mismo tipo (como Porymap);
## - la lista de eventos del mapa por tipo (Jugador, Objetos, Warps, Disparadores, Carteles…);
## - el formulario del evento elegido: nombre, casilla, dirección (PNJ) y un control por cada
##   CampoEvento de EventoDoc.campos() (2A). Para «graphics» un selector de sprite de overworld con
##   vista previa (selector_grafico.gd); para el script, el selector de .pks + etiqueta de 2C
##   (`fabrica_selector_script`, SelectorScriptPks).
## Todo cambio va por un comando con deshacer: CmdPropiedad.de(evento, prop, valor) de 2A (o
## fabrica_propiedad) por SesionEditor.ejecutar. Los recursos van como ruta_res («» los quita), como
## EventoDoc.valor / poner. Al deshacer, rehacer o arrastrar en el lienzo, el formulario se refresca
## con evento_cambiado.
##
## Uso (lo monta la pestaña, vía INT):
##   var insp := InspectorEventos.new(); columna_derecha.add_child(insp); insp.conectar(sesion, lienzo)
##   insp.abrir_destino.connect(...)      # botón «Abrir» del mapa destino de un warp
##   insp.crear_pedido.connect(...)       # botón + si no hay fabrica_crear
## Puntos de enganche (Callable; inválido = no hay, y el botón se desactiva o se usa el sustituto):
##   fabrica_propiedad(objetivo: Object, prop: StringName, valor: Variant) -> Comando
##   fabrica_crear(mapa: MapaDoc, tipo: StringName, casilla: Vector2i) -> Comando       (2A: CmdEventoCrear; tipo de EventosMapa.TIPOS)
##   fabrica_duplicar(mapa: MapaDoc, eventos: Array[EventoDoc]) -> Comando              (2A: CmdEventoDuplicar)
##   fabrica_borrar(mapa: MapaDoc, eventos: Array[EventoDoc]) -> Comando                (2A: CmdEventoBorrar)
##   fabrica_renombrar(evento: EventoDoc, nombre: String) -> Comando                     (2A)
##   fabrica_selector_script(inspector: InspectorEventos, evento: EventoDoc, campo: CampoEvento,
##       al_cambiar: Callable) -> Control                                               (2C, ui/scripts/)
##     El Control llama a al_cambiar.call(etiqueta: String) al elegir; si tiene `poner(valor: String)`,
##     el inspector lo llama al deshacer o al cambiar de evento.

## Abrir el mapa destino de un warp (y elegir su warp de llegada).
signal abrir_destino(ruta_res: String, warp: StringName)
## Botón + sin fabrica_crear, o al elegir otro tipo: tipo de EventosMapa.TIPOS (&"pnj", &"warp"…).
## La pestaña pone el lápiz de eventos con ese tipo.
signal crear_pedido(tipo: StringName)

const Datos := preload("res://main/Tool/editor_mapas/ui/inspector/datos_evento.gd")
const Graficos := preload("res://main/Tool/editor_mapas/ui/inspector/graficos_overworld.gd")
const SelectorGrafico := preload("res://main/Tool/editor_mapas/ui/inspector/selector_grafico.gd")

const C := CampoEvento.Tipo
const ICONO_BORRAR := "res://assets/graphics/ui/trash-can-regular.png"
## Lo que crea el botón + (y el lápiz de eventos): los tipos de EventosMapa.TIPOS, en su orden.
static var NUEVOS: Array = _nuevos()


static func _nuevos() -> Array:
	var r: Array = []
	for t: StringName in EventosMapa.TIPOS:
		r.append([EventosMapa.TIPOS[t]["nombre"], t])
	return r


var sesion: SesionEditor
var mapa: MapaDoc
var lienzo: LienzoMapa
## El que enseña el formulario (el primero de los elegidos), o null.
var evento: EventoDoc

var fabrica_propiedad: Callable = Callable()
var fabrica_crear: Callable = Callable()
var fabrica_duplicar: Callable = Callable()
var fabrica_borrar: Callable = Callable()
var fabrica_renombrar: Callable = Callable()
var fabrica_selector_script: Callable = Callable()

var tipo_nuevo: OptionButton
var boton_crear: Button
var boton_duplicar: Button
var boton_borrar: Button
var boton_anterior: Button
var boton_siguiente: Button
var contador: Label
var arbol: Tree
var titulo: Label
var subtitulo: Label
var formulario: VBoxContainer
var sin_evento: Label
## El selector de sprite del formulario actual (o null).
var selector_grafico: Control

var _controles: Dictionary = {}     # {prop: Control} del formulario actual
var _refrescos: Dictionary = {}     # {prop: Callable()} para volver a leer el valor
var _items: Dictionary = {}         # {EventoDoc: TreeItem}
var _ignorar_arbol: bool = false


func _init() -> void:
	add_theme_constant_override("separation", 8)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(NovaEstilo.etiqueta("Eventos", NovaEstilo.TITULO))

	var barra := HBoxContainer.new()
	barra.add_theme_constant_override("separation", 4)
	add_child(barra)
	tipo_nuevo = OptionButton.new()
	for n: Array in NUEVOS:
		tipo_nuevo.add_item(n[0])
	tipo_nuevo.tooltip_text = "Tipo de evento que crean el botón + y el lápiz de eventos (N)"
	tipo_nuevo.item_selected.connect(func(i: int) -> void: crear_pedido.emit(NUEVOS[i][1]))
	barra.add_child(tipo_nuevo)
	boton_crear = _boton_icono("+", "Crear un evento del tipo elegido en el centro de la vista (o pon el lápiz de eventos, N, y pulsa en el mapa)", crear)
	barra.add_child(boton_crear)
	boton_duplicar = _boton_icono("Dup.","Duplicar los eventos elegidos (Ctrl+D)", duplicar)
	barra.add_child(boton_duplicar)
	boton_borrar = _boton_icono("", "Borrar los eventos elegidos (Supr)", borrar)
	var icono: Variant = load(ICONO_BORRAR) if ResourceLoader.exists(ICONO_BORRAR) else null
	if icono is Texture2D:
		boton_borrar.icon = icono
		boton_borrar.expand_icon = true
	else:
		boton_borrar.text = "Borrar"
	barra.add_child(boton_borrar)
	var hueco := Control.new()
	hueco.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	barra.add_child(hueco)
	boton_anterior = _boton_icono("‹", "Evento anterior del mismo tipo", func() -> void: siguiente(-1))
	barra.add_child(boton_anterior)
	contador = NovaEstilo.etiqueta("0 / 0", NovaEstilo.TEXTO_SECUNDARIO)
	barra.add_child(contador)
	boton_siguiente = _boton_icono("›", "Evento siguiente del mismo tipo", func() -> void: siguiente(1))
	barra.add_child(boton_siguiente)

	arbol = Tree.new()
	arbol.hide_root = true
	arbol.custom_minimum_size = Vector2(0, 160)
	arbol.size_flags_vertical = Control.SIZE_EXPAND_FILL
	arbol.size_flags_stretch_ratio = 0.6
	arbol.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	arbol.item_selected.connect(_al_elegir_en_arbol)
	add_child(arbol)

	titulo = NovaEstilo.etiqueta("", NovaEstilo.SUBTITULO)
	titulo.clip_text = true
	add_child(titulo)
	subtitulo = NovaEstilo.etiqueta("", NovaEstilo.TEXTO_PEQUENO)
	add_child(subtitulo)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	formulario = VBoxContainer.new()
	formulario.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	formulario.add_theme_constant_override("separation", 6)
	scroll.add_child(formulario)
	sin_evento = NovaEstilo.etiqueta("Elige un evento en el mapa o en la lista.", NovaEstilo.TEXTO_SECUNDARIO)
	sin_evento.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	formulario.add_child(sin_evento)
	_actualizar_barra()


# --- Conexión --------------------------------------------------------------------------------------

## Escucha la sesión (mapa activo y eventos elegidos). lienzo (opcional): para centrar en el evento
## elegido en la lista si no se ve.
func conectar(s: SesionEditor, l: LienzoMapa = null) -> void:
	if sesion != null:
		for par in _conexiones_sesion():
			if sesion.is_connected(par[0], par[1]):
				sesion.disconnect(par[0], par[1])
	sesion = s
	lienzo = l
	if sesion != null:
		for par in _conexiones_sesion():
			sesion.connect(par[0], par[1])
	mostrar_mapa(sesion.mapa if sesion != null else null)


func _conexiones_sesion() -> Array:
	return [[&"mapa_activado", _al_activar_mapa], [&"eventos_elegidos_cambiados", _al_cambiar_elegidos]]


func _al_activar_mapa(_r: String) -> void:
	mostrar_mapa(sesion.mapa)


func _al_cambiar_elegidos(eventos: Array) -> void:
	var e: EventoDoc = eventos[0] if not eventos.is_empty() else null
	_marcar_en_arbol(e)
	mostrar_evento(e)


func mostrar_mapa(m: MapaDoc) -> void:
	if mapa != null:
		if mapa.eventos_cambiados.is_connected(_al_cambiar_eventos):
			mapa.eventos_cambiados.disconnect(_al_cambiar_eventos)
		if mapa.evento_cambiado.is_connected(_al_cambiar_evento):
			mapa.evento_cambiado.disconnect(_al_cambiar_evento)
	mapa = m
	if mapa != null:
		mapa.eventos_cambiados.connect(_al_cambiar_eventos)
		mapa.evento_cambiado.connect(_al_cambiar_evento)
	refrescar_lista()
	var e: EventoDoc = null
	if sesion != null and not sesion.eventos_elegidos.is_empty() and _es_del_mapa(sesion.eventos_elegidos[0]):
		e = sesion.eventos_elegidos[0]
	_marcar_en_arbol(e)
	mostrar_evento(e)


func _al_cambiar_eventos() -> void:
	refrescar_lista()
	if evento != null and not _es_del_mapa(evento):
		mostrar_evento(null)
	else:
		_marcar_en_arbol(evento)
		_actualizar_barra()


func _al_cambiar_evento(e: EventoDoc, prop: StringName) -> void:
	if e != evento:
		# El nombre en la lista puede no cambiar, pero el tipo sí (un ObjectEvent al que se le quita el sprite).
		return
	if _refrescos.has(prop):
		(_refrescos[prop] as Callable).call()
	if prop == &"movement_type" and _refrescos.has(&"_direccion"):
		(_refrescos[&"_direccion"] as Callable).call()
	if prop == &"movement_type" or prop == &"graphics":
		if _refrescos.has(&"graphics"):
			(_refrescos[&"graphics"] as Callable).call()
		refrescar_lista()
		_marcar_en_arbol(evento)
	if prop == &"target_map" and _refrescos.has(&"target_warp"):
		(_refrescos[&"target_warp"] as Callable).call()


# --- Lista por tipo --------------------------------------------------------------------------------

## Vuelve a llenar la lista: un grupo por tipo (con cuántos hay), los eventos en el orden del mapa.
func refrescar_lista() -> void:
	_ignorar_arbol = true
	arbol.clear()
	_items.clear()
	var raiz := arbol.create_item()
	if mapa == null:
		_ignorar_arbol = false
		return
	var por_tipo := eventos_por_tipo()
	for t: Array in Datos.TIPOS:
		var lista: Array = por_tipo.get(t[0], [])
		if lista.is_empty():
			continue
		var grupo := arbol.create_item(raiz)
		grupo.set_text(0, "%s (%d)" % [t[1], lista.size()])
		grupo.set_selectable(0, false)
		grupo.set_custom_color(0, NovaEstilo.TEXTO_2)
		for e: EventoDoc in lista:
			var it := arbol.create_item(grupo)
			it.set_text(0, e.nombre)
			it.set_tooltip_text(0, "%s · casilla %d, %d" % [e.ruta, e.casilla().x, e.casilla().y])
			it.set_metadata(0, e)
			var g := Datos.grafico_de(e)
			var ic := Graficos.icono(g, Datos.direccion_de(e)) if g != null else null
			if ic != null:
				it.set_icon(0, ic)
				it.set_icon_max_width(0, 24)
			_items[e] = it
	_ignorar_arbol = false


## {tipo: Array[EventoDoc]} en el orden del mapa (el jugador aparte, primero).
func eventos_por_tipo() -> Dictionary:
	var r := {}
	if mapa == null:
		return r
	var todos: Array[EventoDoc] = []
	if mapa.jugador != null:
		todos.append(mapa.jugador)
	todos.append_array(mapa.eventos)
	for e: EventoDoc in todos:
		var t := Datos.tipo_de(e)
		if not r.has(t):
			r[t] = []
		(r[t] as Array).append(e)
	return r


func _marcar_en_arbol(e: EventoDoc) -> void:
	_ignorar_arbol = true
	arbol.deselect_all()
	if e != null and _items.has(e):
		var it: TreeItem = _items[e]
		it.select(0)
		arbol.scroll_to_item(it)
	_ignorar_arbol = false


func _al_elegir_en_arbol() -> void:
	if _ignorar_arbol:
		return
	var it := arbol.get_selected()
	if it == null or not it.get_metadata(0) is EventoDoc:
		return
	elegir(it.get_metadata(0))


## Elige un evento (como hacer clic en él): en la sesión, o solo en el formulario sin sesión.
func elegir(e: EventoDoc) -> void:
	if lienzo != null and e != null and not lienzo.rect_casillas_visible().has_point(e.casilla()):
		lienzo.centrar_en(e.casilla())
	if sesion != null:
		var lista: Array[EventoDoc] = []
		if e != null:
			lista.append(e)
		sesion.elegir_eventos(lista)
	else:
		_marcar_en_arbol(e)
		mostrar_evento(e)


## ‹ / ›: el anterior o siguiente del mismo tipo que el elegido (da la vuelta).
func siguiente(delta: int) -> void:
	if evento == null:
		return
	var lista: Array = eventos_por_tipo().get(Datos.tipo_de(evento), [])
	var i := lista.find(evento)
	if i < 0 or lista.size() < 2:
		return
	elegir(lista[posmod(i + delta, lista.size())])


# --- Barra: crear, duplicar, borrar ----------------------------------------------------------------

## El tipo elegido en el desplegable (EventosMapa.TIPOS).
func tipo_elegido() -> StringName:
	return NUEVOS[maxi(tipo_nuevo.selected, 0)][1]


## Pone el desplegable en un tipo (sin señal).
func poner_tipo(tipo: StringName) -> void:
	for i in NUEVOS.size():
		if NUEVOS[i][1] == tipo:
			tipo_nuevo.select(i)


## Botón +: con fabrica_crear, un evento del tipo elegido en la casilla libre más cerca del centro de
## la vista (y lo elige); sin ella, crear_pedido.
func crear() -> void:
	if mapa == null:
		return
	var tipo := tipo_elegido()
	if not fabrica_crear.is_valid():
		crear_pedido.emit(tipo)
		return
	var cmd: Variant = fabrica_crear.call(mapa, tipo, casilla_para_nuevo())
	_ejecutar(cmd)
	if cmd is Comando and (cmd as Object).has_method(&"creados"):
		var nuevos: Array[EventoDoc] = (cmd as Object).call(&"creados", mapa)
		if not nuevos.is_empty():
			elegir(nuevos[0])


## Dónde pone + el evento nuevo: la casilla sin eventos más cerca del centro de lo que se ve.
func casilla_para_nuevo() -> Vector2i:
	if mapa == null:
		return Vector2i.ZERO
	var centro := mapa.tamano / 2
	if lienzo != null:
		var r := lienzo.rect_casillas_visible().intersection(Rect2i(Vector2i.ZERO, mapa.tamano))
		if r.has_area():
			centro = r.get_center()
	for radio in maxi(mapa.tamano.x, mapa.tamano.y):
		for y in range(centro.y - radio, centro.y + radio + 1):
			for x in range(centro.x - radio, centro.x + radio + 1):
				var c := Vector2i(x, y)
				if maxi(absi(x - centro.x), absi(y - centro.y)) == radio and mapa.dentro(c) and mapa.evento_en(c) == null:
					return c
	return centro


func duplicar() -> void:
	if fabrica_duplicar.is_valid() and mapa != null and not _elegidos().is_empty():
		_ejecutar(fabrica_duplicar.call(mapa, _elegidos()))


func borrar() -> void:
	if fabrica_borrar.is_valid() and mapa != null and not _elegidos().is_empty():
		_ejecutar(fabrica_borrar.call(mapa, _elegidos()))


func _elegidos() -> Array[EventoDoc]:
	if sesion != null:
		return sesion.eventos_elegidos
	var r: Array[EventoDoc] = []
	if evento != null:
		r.append(evento)
	return r


func _actualizar_barra() -> void:
	var hay := evento != null
	boton_crear.disabled = mapa == null
	boton_duplicar.disabled = not hay or not fabrica_duplicar.is_valid() or evento.clase == &"PlayerAvatar"
	boton_borrar.disabled = not hay or not fabrica_borrar.is_valid() or evento.clase == &"PlayerAvatar"
	var lista: Array = eventos_por_tipo().get(Datos.tipo_de(evento), []) if hay else []
	var i := lista.find(evento)
	contador.text = "%d / %d" % [i + 1, lista.size()] if i >= 0 else "— / %d" % (mapa.eventos.size() if mapa != null else 0)
	boton_anterior.disabled = lista.size() < 2
	boton_siguiente.disabled = lista.size() < 2


# --- Formulario ------------------------------------------------------------------------------------

## Enseña el formulario de un evento (null = ninguno).
func mostrar_evento(e: EventoDoc) -> void:
	evento = e
	for n in formulario.get_children():
		if n != sin_evento:
			formulario.remove_child(n)
			n.queue_free()
	_controles.clear()
	_refrescos.clear()
	selector_grafico = null
	sin_evento.visible = e == null
	_actualizar_barra()
	if e == null:
		titulo.text = ""
		subtitulo.text = ""
		return
	titulo.text = e.nombre
	var extra := ""
	if sesion != null and sesion.eventos_elegidos.size() > 1:
		extra = " · y %d más elegidos" % (sesion.eventos_elegidos.size() - 1)
	subtitulo.text = "%s · %s%s%s" % [Datos.info_tipo(Datos.tipo_de(e))[1], e.clase,
		" · instanciado (solo la casilla)" if e.instanciado else "", extra]
	var campos := e.campos()
	_fila("Nombre", _control_nombre(e), &"_nombre")
	var tiene_casilla := false
	for c: CampoEvento in campos:
		if c.tipo == C.CASILLA and c.prop == &"position":
			tiene_casilla = true
	if not tiene_casilla:
		_fila("Casilla", _control_casilla(), &"casilla")
	if e.clase == &"ObjectEvent" and not e.instanciado:
		_fila("Dirección", _control_direccion(), &"_direccion")
	for c: CampoEvento in campos:
		if not e.editable(c.prop):
			continue
		var ctrl := _control_para(c)
		if ctrl == null:
			continue
		var fila := _fila(c.etiqueta, ctrl, c.prop)
		if c.prop == &"position":
			_controles[&"casilla"] = ctrl
		if not c.ayuda.is_empty():
			fila.tooltip_text = c.ayuda
			fila.etiqueta.tooltip_text = c.ayuda
			fila.etiqueta.mouse_filter = Control.MOUSE_FILTER_PASS
	if e.clase == &"RpgWarp":
		var abrir := NovaEstilo.boton("Abrir el mapa destino", NovaEstilo.BOTON_SECUNDARIO)
		abrir.tooltip_text = "Abre el mapa destino y elige su warp (también con doble clic en el warp)"
		abrir.pressed.connect(func() -> void: pedir_destino())
		formulario.add_child(abrir)
		_controles[&"_abrir_destino"] = abrir


## El control de una propiedad en el formulario actual (para la pestaña y las pruebas), o null.
func control_de(prop: StringName) -> Control:
	return _controles.get(prop)


## Emite abrir_destino con el destino del warp que se enseña.
func pedir_destino() -> void:
	if evento == null or evento.clase != &"RpgWarp":
		return
	var d := Datos.destino_warp(evento)
	if str(d[0]).is_empty():
		if sesion != null:
			sesion.avisar("El warp «%s» no tiene mapa destino." % evento.nombre, SesionEditor.TipoEstado.AVISO)
		return
	abrir_destino.emit(d[0], d[1])


## Cambia una propiedad del evento que se enseña con un comando (deshacer). Lo usan los controles.
func cambiar(prop: StringName, valor: Variant) -> void:
	if evento == null:
		return
	if MapaDoc.iguales(evento.valor(prop), valor):
		return
	_ejecutar(_crear_comando(evento, prop, valor))


func _ejecutar(c: Variant) -> void:
	if not c is Comando:
		return
	if sesion != null and sesion.mapa == mapa:
		sesion.ejecutar(c)
	elif mapa != null:
		(c as Comando).hacer(mapa)


## CmdPropiedad.de de 2A; fabrica_propiedad manda si está.
func _crear_comando(objetivo: Object, prop: StringName, valor: Variant) -> Comando:
	if fabrica_propiedad.is_valid():
		return fabrica_propiedad.call(objetivo, prop, valor)
	return CmdPropiedad.de(objetivo, prop, valor)


func _fila(texto: String, ctrl: Control, prop: StringName) -> NovaFilaCampo:
	var f := NovaFilaCampo.crear(texto, ctrl)
	formulario.add_child(f)
	_controles[prop] = ctrl
	return f


# --- Controles por tipo de campo ------------------------------------------------------------------

func _control_para(c: CampoEvento) -> Control:
	match c.tipo:
		C.ENTERO:
			return _control_entero(c)
		C.REAL:
			return _control_real(c)
		C.BOOL:
			var cb := CheckBox.new()
			var leer := func() -> void: cb.set_pressed_no_signal(bool(evento.valor(c.prop)) if evento.valor(c.prop) != null else false)
			leer.call()
			cb.toggled.connect(func(v: bool) -> void: cambiar(c.prop, v))
			_refrescos[c.prop] = leer
			return cb
		C.TEXTO, C.FLAG, C.VAR, C.NOMBRE:
			return _control_linea(c)
		C.TEXTO_LARGO:
			return _control_texto_largo(c)
		C.ENUM:
			return _control_enum(c)
		C.RECURSO:
			if c.tipo_recurso == "RpgObjectGraphics":
				return _control_grafico(c)
			return _control_recurso(c)
		C.ETIQUETA_PKS:
			return _control_script(c)
		C.MAPA:
			return _control_mapa(c)
		C.WARP_DESTINO:
			return _control_warp_destino(c)
		C.TAMANO:
			return _control_vector(c)
		C.CASILLA:
			return _control_casilla() if c.prop == &"position" else _control_vector(c)
	return null


func _control_nombre(e: EventoDoc) -> Control:
	var l := LineEdit.new()
	l.text = e.nombre
	if fabrica_renombrar.is_valid() and not e.instanciado:
		var confirmar := func() -> void:
			var t := l.text.strip_edges()
			if t.is_empty() or t == evento.nombre:
				l.text = evento.nombre
				return
			_ejecutar(fabrica_renombrar.call(evento, t))
		l.text_submitted.connect(func(_t: String) -> void: confirmar.call())
		l.focus_exited.connect(confirmar)
	else:
		l.editable = false
		l.tooltip_text = "Este nodo no se puede renombrar aquí." if e.instanciado else "Sin fábrica de renombrar."
	return l


func _control_casilla() -> Control:
	var caja := HBoxContainer.new()
	var x := _spin(-999, 9999, 1)
	var y := _spin(-999, 9999, 1)
	caja.add_child(NovaEstilo.etiqueta("X", NovaEstilo.TEXTO_SECUNDARIO))
	caja.add_child(x)
	caja.add_child(NovaEstilo.etiqueta("Y", NovaEstilo.TEXTO_SECUNDARIO))
	caja.add_child(y)
	var leer := func() -> void:
		var c := evento.casilla()
		x.set_value_no_signal(c.x)
		y.set_value_no_signal(c.y)
	leer.call()
	var poner := func(_v: float) -> void:
		cambiar(&"position", Vector2(Vector2i(int(x.value), int(y.value)) * MapaDoc.TILE))
	x.value_changed.connect(poner)
	y.value_changed.connect(poner)
	_refrescos[&"casilla"] = leer
	_refrescos[&"position"] = leer
	return caja


## Dirección del PNJ (a dónde mira en el lienzo y al empezar): sale de movement_type; pulsar una
## pone el movimiento «Mirar a …» (FACE_*), como hace Porymap con el desplegable de movimiento.
func _control_direccion() -> Control:
	var caja := HBoxContainer.new()
	caja.add_theme_constant_override("separation", 4)
	var grupo := ButtonGroup.new()
	var botones: Array[Button] = []
	for d in [Graficos.SUR, Graficos.NORTE, Graficos.OESTE, Graficos.ESTE]:
		var b := Button.new()
		b.text = Graficos.NOMBRES_DIRECCION[d]
		b.toggle_mode = true
		b.button_group = grupo
		b.focus_mode = Control.FOCUS_NONE
		b.tooltip_text = "Mirar al %s (movement_type FACE_%s)" % [Graficos.NOMBRES_DIRECCION[d].to_lower(),
			["", "DOWN", "UP", "LEFT", "RIGHT"][d]]
		var dir: int = d
		b.pressed.connect(func() -> void: poner_direccion(dir))
		caja.add_child(b)
		botones.append(b)
	var leer := func() -> void:
		var actual := Datos.direccion_de(evento)
		for i in botones.size():
			botones[i].set_pressed_no_signal(i + 1 == actual)
	leer.call()
	_refrescos[&"_direccion"] = leer
	return caja


## Pone la dirección del PNJ que se enseña (1 sur, 2 norte, 3 oeste, 4 este): movement_type FACE_*.
## Si su movimiento ya empieza mirando ahí, no cambia nada.
func poner_direccion(dir: int) -> void:
	if evento == null or evento.clase != &"ObjectEvent" or dir < 1 or dir > 4:
		return
	if Datos.direccion_de(evento) == dir:
		return
	cambiar(&"movement_type", Graficos.MOVIMIENTO_MIRAR[dir])


func _control_entero(c: CampoEvento) -> Control:
	var mn := c.minimo if c.maximo > c.minimo else -2147483647
	var mx := c.maximo if c.maximo > c.minimo else 2147483647
	var s := _spin(mn, mx, 1)
	var leer := func() -> void:
		var v: Variant = evento.valor(c.prop)
		s.set_value_no_signal(float(v) if (v is int or v is float) else float(c.defecto if c.defecto != null else 0))
	leer.call()
	s.value_changed.connect(func(v: float) -> void: cambiar(c.prop, int(v)))
	_refrescos[c.prop] = leer
	return s


func _control_real(c: CampoEvento) -> Control:
	var s := _spin(-100000, 100000, 0.01)
	var leer := func() -> void:
		var v: Variant = evento.valor(c.prop)
		s.set_value_no_signal(float(v) if (v is int or v is float) else 0.0)
	leer.call()
	s.value_changed.connect(func(v: float) -> void: cambiar(c.prop, v))
	_refrescos[c.prop] = leer
	return s


func _control_vector(c: CampoEvento) -> Control:
	var caja := HBoxContainer.new()
	var mn := c.minimo if c.maximo > c.minimo else 0
	var mx := c.maximo if c.maximo > c.minimo else 4096
	var x := _spin(mn, mx, 1)
	var y := _spin(mn, mx, 1)
	caja.add_child(x)
	caja.add_child(NovaEstilo.etiqueta("×", NovaEstilo.TEXTO_SECUNDARIO))
	caja.add_child(y)
	var leer := func() -> void:
		var v: Variant = evento.valor(c.prop)
		var w: Vector2i = v if v is Vector2i else (Vector2i(v) if v is Vector2 else (c.defecto if c.defecto is Vector2i else Vector2i.ZERO))
		x.set_value_no_signal(w.x)
		y.set_value_no_signal(w.y)
	leer.call()
	var poner := func(_v: float) -> void: cambiar(c.prop, Vector2i(int(x.value), int(y.value)))
	x.value_changed.connect(poner)
	y.value_changed.connect(poner)
	_refrescos[c.prop] = leer
	return caja


func _control_linea(c: CampoEvento) -> Control:
	var l := LineEdit.new()
	match c.tipo:
		C.FLAG:
			l.placeholder_text = "FLAG_…"
		C.VAR:
			l.placeholder_text = "VAR_…"
	var leer := func() -> void:
		var v: Variant = evento.valor(c.prop)
		l.text = str(v) if v != null else ""
	leer.call()
	var confirmar := func() -> void:
		var t := l.text.strip_edges()
		var v: Variant = StringName(t) if (c.defecto is StringName or evento.valor(c.prop) is StringName) else t
		cambiar(c.prop, v)
	l.text_submitted.connect(func(_t: String) -> void: confirmar.call())
	l.focus_exited.connect(confirmar)
	_refrescos[c.prop] = leer
	return l


func _control_texto_largo(c: CampoEvento) -> Control:
	var t := TextEdit.new()
	t.custom_minimum_size = Vector2(0, 84)
	t.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	var leer := func() -> void:
		var v: Variant = evento.valor(c.prop)
		var nuevo := str(v) if v != null else ""
		if t.text != nuevo:
			t.text = nuevo
	leer.call()
	t.focus_exited.connect(func() -> void: cambiar(c.prop, t.text))
	_refrescos[c.prop] = leer
	return t


## ENUM: opciones «Nombre:valor» o solo nombres (índice = valor).
func _control_enum(c: CampoEvento) -> Control:
	var o := OptionButton.new()
	o.fit_to_longest_item = false
	o.clip_text = true
	for i in c.opciones.size():
		var op := c.opciones[i]
		var partes := op.rsplit(":", true, 1)
		if partes.size() == 2 and partes[1].is_valid_int():
			o.add_item(partes[0], int(partes[1]))
		else:
			o.add_item(op, i)
	var leer := func() -> void:
		var v: Variant = evento.valor(c.prop)
		var n: int = int(v) if (v is int or v is float) else (int(c.defecto) if c.defecto is int else 0)
		var i := o.get_item_index(n)
		if i < 0:
			o.add_item("valor %d" % n, n)
			i = o.get_item_index(n)
		o.select(i)
	leer.call()
	o.item_selected.connect(func(i: int) -> void: cambiar(c.prop, o.get_item_id(i)))
	_refrescos[c.prop] = leer
	return o


func _control_grafico(c: CampoEvento) -> Control:
	var s := SelectorGrafico.new()
	s.preparar(mapa.proyecto if mapa != null else null, Datos.ruta_recurso(evento, c.prop), Datos.direccion_de(evento))
	s.elegido.connect(func(ruta: String) -> void: poner_recurso(c, ruta))
	_refrescos[c.prop] = func() -> void: s.poner(Datos.ruta_recurso(evento, c.prop), Datos.direccion_de(evento))
	selector_grafico = s
	return s


## Recurso que no es un sprite (puerta, sonidos): su ruta_res (vacía = ninguno) y, si es una
## textura, una vista previa.
func _control_recurso(c: CampoEvento) -> Control:
	var caja := VBoxContainer.new()
	var l := LineEdit.new()
	l.placeholder_text = "res://…"
	caja.add_child(l)
	var vista := TextureRect.new()
	vista.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vista.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	vista.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	vista.custom_minimum_size = Vector2(0, 48)
	vista.visible = false
	caja.add_child(vista)
	var leer := func() -> void:
		var r := Datos.ruta_recurso(evento, c.prop)
		l.text = r
		var tex: Texture2D = mapa.proyecto.textura(r) if c.tipo_recurso == "Texture2D" and not r.is_empty() and mapa != null else null
		vista.texture = tex
		vista.visible = tex != null
	leer.call()
	var confirmar := func() -> void:
		var r := l.text.strip_edges()
		if r == Datos.ruta_recurso(evento, c.prop):
			return
		if not r.is_empty() and mapa != null and not mapa.proyecto.existe(r):
			if sesion != null:
				sesion.avisar("No existe %s en el proyecto." % r, SesionEditor.TipoEstado.AVISO)
			l.text = Datos.ruta_recurso(evento, c.prop)
			return
		poner_recurso(c, r)
	l.text_submitted.connect(func(_t: String) -> void: confirmar.call())
	l.focus_exited.connect(confirmar)
	_refrescos[c.prop] = leer
	return caja


## Pone un recurso por su ruta_res («» = quitarlo), como EventoDoc.poner (2A añade el
## ext_resource que haga falta y deshacer lo quita).
func poner_recurso(c: CampoEvento, ruta: String) -> void:
	if evento == null or ruta == Datos.ruta_recurso(evento, c.prop):
		return
	cambiar(c.prop, ruta)


## Script .pks + etiqueta: el selector de 2C (fabrica_selector_script; la pestaña pone
## SelectorScriptPks) o, sin él, un campo de texto con las etiquetas del .pks del mapa
## (PksEtiquetas) y un aviso si la etiqueta no está en el archivo.
func _control_script(c: CampoEvento) -> Control:
	if fabrica_selector_script.is_valid():
		var ctrl: Variant = fabrica_selector_script.call(self, evento, c, func(v: String) -> void: cambiar(c.prop, v))
		if ctrl is Control:
			if (ctrl as Control).has_method(&"poner"):
				_refrescos[c.prop] = func() -> void:
					var v: Variant = evento.valor(c.prop)
					(ctrl as Control).call(&"poner", str(v) if v != null else "")
			return ctrl
	var caja := VBoxContainer.new()
	var fila := HBoxContainer.new()
	caja.add_child(fila)
	var l := LineEdit.new()
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.placeholder_text = "Etiqueta del script"
	fila.add_child(l)
	var etiquetas := etiquetas_pks()
	var menu := MenuButton.new()
	menu.text = "▾"
	menu.tooltip_text = "Etiquetas del .pks del mapa" if not etiquetas.is_empty() else "El mapa no tiene etiquetas de script (o aún no hay selector de scripts)"
	menu.disabled = etiquetas.is_empty()
	for t in etiquetas:
		menu.get_popup().add_item(t)
	menu.get_popup().index_pressed.connect(func(i: int) -> void:
		l.text = menu.get_popup().get_item_text(i)
		cambiar(c.prop, l.text))
	fila.add_child(menu)
	var aviso := NovaEstilo.etiqueta("", NovaEstilo.TEXTO_AVISO)
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caja.add_child(aviso)
	var leer := func() -> void:
		var v: Variant = evento.valor(c.prop)
		l.text = str(v) if v != null else ""
		aviso.text = "La etiqueta no está en el .pks del mapa." if not l.text.is_empty() and not etiquetas.is_empty() and not l.text in etiquetas else ""
		aviso.visible = not aviso.text.is_empty()
	leer.call()
	var confirmar := func() -> void: cambiar(c.prop, l.text.strip_edges())
	l.text_submitted.connect(func(_t: String) -> void: confirmar.call())
	l.focus_exited.connect(confirmar)
	_refrescos[c.prop] = leer
	return caja


## Etiquetas del .pks del mapa (PksEtiquetas.de_mapa de 2C), o [] si no hay script.
func etiquetas_pks() -> PackedStringArray:
	if mapa == null:
		return PackedStringArray()
	var pe := PksEtiquetas.de_mapa(mapa)
	return pe.etiquetas() if pe != null else PackedStringArray()


func _control_mapa(c: CampoEvento) -> Control:
	var o := OptionButton.new()
	o.clip_text = true
	o.fit_to_longest_item = false
	var rutas := PackedStringArray([""])
	if mapa != null:
		for e: EntradaMapa in mapa.proyecto.mapas:
			rutas.append(e.ruta_res)
	var leer := func() -> void:
		o.clear()
		var actual: String = str(evento.valor(c.prop)) if evento.valor(c.prop) != null else ""
		var lista := rutas.duplicate()
		if not actual in lista:
			lista.append(actual)
		for r in lista:
			o.add_item("(ninguno)" if r.is_empty() else r.get_file().get_basename() + ("" if r in rutas else " (no existe)"))
			o.set_item_metadata(o.item_count - 1, r)
			o.set_item_tooltip(o.item_count - 1, r)
			if r == actual:
				o.select(o.item_count - 1)
	leer.call()
	o.item_selected.connect(func(i: int) -> void: cambiar(c.prop, str(o.get_item_metadata(i))))
	_refrescos[c.prop] = leer
	return o


## Los id de los warps del mapa destino (leídos como texto: el mapa no se abre entero).
func _control_warp_destino(c: CampoEvento) -> Control:
	var o := OptionButton.new()
	o.clip_text = true
	var leer := func() -> void:
		o.clear()
		var actual := str(evento.valor(c.prop)) if evento.valor(c.prop) != null else ""
		var destino := Datos.destino_warp(evento)[0] as String
		var ids := warps_de(destino)
		if not actual in ids:
			ids.insert(0, actual)
		for id in ids:
			var texto := "(ninguno)" if id.is_empty() else id
			if not id.is_empty() and not id in warps_de(destino):
				texto += " (no existe)"
			o.add_item(texto)
			o.set_item_metadata(o.item_count - 1, id)
			if id == actual:
				o.select(o.item_count - 1)
	leer.call()
	o.item_selected.connect(func(i: int) -> void: cambiar(c.prop, StringName(str(o.get_item_metadata(i)))))
	_refrescos[c.prop] = leer
	return o


## Ids de los RpgWarp de una escena del proyecto (sin abrirla con MapaDoc). [] si no hay.
func warps_de(ruta_res: String) -> PackedStringArray:
	var r := PackedStringArray()
	if ruta_res.is_empty() or mapa == null or not mapa.proyecto.existe(ruta_res):
		return r
	var doc := TscnDocumento.leer(mapa.proyecto.a_abs(ruta_res))
	if not doc.error.is_empty():
		return r
	for s: TscnSeccion in doc.nodos():
		var sc: Variant = s.valor("script") if s.tiene("script") else null
		if not sc is TscnRef:
			continue
		var ext := doc.ext((sc as TscnRef).id)
		if ext == null:
			continue
		var p := ext.atributo("path")
		if not p.ends_with("rpg_warp.gd") and mapa.proyecto.clases.clase_motor(p) != &"RpgWarp":
			continue
		var id: Variant = s.valor("id", &"door")
		r.append(str(id))
	return r


# --- Ayudas ----------------------------------------------------------------------------------------

func _es_del_mapa(e: EventoDoc) -> bool:
	return mapa != null and e != null and (e == mapa.jugador or e in mapa.eventos)


func _spin(mn: float, mx: float, paso: float) -> SpinBox:
	var s := SpinBox.new()
	s.min_value = mn
	s.max_value = mx
	s.step = paso
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.select_all_on_focus = true
	return s


func _boton_icono(texto: String, ayuda: String, al_pulsar: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.tooltip_text = ayuda
	b.theme_type_variation = NovaEstilo.BOTON_ICONO
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(al_pulsar)
	return b
