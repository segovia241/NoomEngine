class_name SeccionDatos
extends VBoxContainer
## Base de las secciones de la pestaña «Datos» (docs/NOVA_DATOS.md): a la izquierda la lista
## (con buscador y «Nuevo»), a la derecha el formulario del elegido y, arriba, Guardar.
## Los cambios se quedan en memoria (`docs`) al pasar de uno a otro; «Guardar» escribe todos los
## que cambiaron (en la lista llevan «●»). Cada sección hereda y rellena:
##   _ids() -> PackedStringArray        ids de la lista
##   _texto_fila(id) -> String          lo que se ve en la lista
##   _abrir_doc(id) -> Object           el documento (con modificado(), guardar() y error)
##   _crear_doc(id) -> Object           uno nuevo (o null; `error` del documento si no se puede)
##   _construir_formulario(doc)         rellena `formulario`
## Estilo: tema global y componentes de main/components (docs/ESTILO_NOVA.md).

signal guardado(id: String)

var proyecto: ProyectoDatos
## id -> documento abierto (con sus cambios aún sin guardar).
var docs: Dictionary = {}
var actual: String = ""

var barra: NovaBarraHerramientas
var boton_guardar: Button
var boton_nuevo: Button
var estado: Label
var filtro: LineEdit
var lista: ItemList
var formulario: VBoxContainer
var titulo_form: Label
var _ids_mostrados: PackedStringArray = []
var _nombre_nuevo: LineEdit


func _init() -> void:
	add_theme_constant_override("separation", 8)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	barra = NovaBarraHerramientas.new()
	add_child(barra)
	boton_guardar = barra.boton("Guardar", "Guarda todos los cambios en el proyecto (Ctrl+S)", guardar_todo, NovaEstilo.BOTON_PRIMARIO)
	barra.separador()
	_nombre_nuevo = LineEdit.new()
	_nombre_nuevo.placeholder_text = "id nuevo"
	_nombre_nuevo.custom_minimum_size = Vector2(160, 0)
	_nombre_nuevo.text_submitted.connect(func(_t: String) -> void: nuevo(_nombre_nuevo.text))
	barra.fila.add_child(_nombre_nuevo)
	boton_nuevo = barra.boton("Nuevo", "Crea uno nuevo con ese id", func() -> void: nuevo(_nombre_nuevo.text), NovaEstilo.BOTON_SECUNDARIO)
	barra.separador()
	estado = NovaEstilo.etiqueta("", NovaEstilo.TEXTO_ESTADO)
	barra.fila.add_child(estado)

	var split := HSplitContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(split)
	var izq := VBoxContainer.new()
	izq.custom_minimum_size = Vector2(260, 0)
	split.add_child(izq)
	filtro = LineEdit.new()
	filtro.placeholder_text = "Buscar…"
	filtro.clear_button_enabled = true
	filtro.text_changed.connect(func(_t: String) -> void: refrescar_lista())
	izq.add_child(filtro)
	lista = ItemList.new()
	lista.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lista.item_selected.connect(func(i: int) -> void: seleccionar(_ids_mostrados[i]))
	izq.add_child(lista)

	var der := PanelContainer.new()
	der.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.add_child(der)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	der.add_child(scroll)
	var caja := VBoxContainer.new()
	caja.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	caja.add_theme_constant_override("separation", 8)
	scroll.add_child(caja)
	titulo_form = NovaEstilo.etiqueta("", NovaEstilo.SUBTITULO)
	caja.add_child(titulo_form)
	formulario = VBoxContainer.new()
	formulario.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	formulario.add_theme_constant_override("separation", 6)
	caja.add_child(formulario)


func _shortcut_input(ev: InputEvent) -> void:
	if is_visible_in_tree() and ev is InputEventKey and ev.pressed and ev.keycode == KEY_S and ev.is_command_or_control_pressed():
		guardar_todo()
		get_viewport().set_input_as_handled()


## Abre el proyecto (o lo quita con null).
func usar_proyecto(p: ProyectoDatos) -> void:
	proyecto = p
	docs.clear()
	actual = ""
	_limpiar_formulario()
	titulo_form.text = "" if p != null else "Abre un proyecto para editar sus datos."
	refrescar_lista()


func refrescar_lista() -> void:
	lista.clear()
	_ids_mostrados = PackedStringArray()
	if proyecto == null:
		return
	var q := filtro.text.strip_edges().to_lower()
	var ids := _ids()
	for id: String in docs:
		if not ids.has(id):
			ids.append(id)
	ids.sort()
	for id in ids:
		var t := _texto_fila(id)
		if not q.is_empty() and not (id.to_lower().contains(q) or t.to_lower().contains(q)):
			continue
		_ids_mostrados.append(id)
		var marca := "● " if docs.has(id) and docs[id].modificado() else ""
		var i := lista.add_item(marca + t)
		lista.set_item_tooltip(i, id)
		if id == actual:
			lista.select(i)


func seleccionar(id: String) -> void:
	if proyecto == null:
		return
	if not docs.has(id):
		var d: Object = _abrir_doc(id)
		if d == null:
			return
		if not String(d.get("error")).is_empty():
			_mensaje(String(d.get("error")), true)
		docs[id] = d
	actual = id
	_limpiar_formulario()
	titulo_form.text = _texto_fila(id)
	_construir_formulario(docs[id])
	var i := _ids_mostrados.find(id)
	if i >= 0:
		lista.select(i)


func doc_actual() -> Object:
	return docs.get(actual, null)


func nuevo(id: String) -> void:
	if proyecto == null:
		return
	var d: Object = _crear_doc(id)
	if d == null:
		return
	if not String(d.get("error")).is_empty():
		_mensaje(String(d.get("error")), true)
		return
	var nuevo_id := _id_de_doc(d, id)
	docs[nuevo_id] = d
	_nombre_nuevo.text = ""
	_al_crear(nuevo_id)
	refrescar_lista()
	seleccionar(nuevo_id)
	_mensaje("Nuevo: %s (sin guardar)" % nuevo_id)


## Guarda los documentos con cambios. Devuelve cuántos fallaron.
func guardar_todo() -> int:
	var hechos := 0
	var fallos := PackedStringArray()
	for id: String in docs:
		var d: Object = docs[id]
		if not d.modificado():
			continue
		if d.guardar() == OK:
			hechos += 1
			guardado.emit(id)
		else:
			fallos.append("%s: %s" % [id, d.get("error")])
	refrescar_lista()
	if not fallos.is_empty():
		_mensaje("No se guardó " + "; ".join(fallos), true)
	else:
		_mensaje("Guardado (%d)" % hechos if hechos > 0 else "No hay cambios")
	return fallos.size()


func hay_cambios() -> bool:
	for d: Object in docs.values():
		if d.modificado():
			return true
	return false


## Tras cambiar un campo: marca la fila.
func marcar_cambio() -> void:
	var i := _ids_mostrados.find(actual)
	if i >= 0 and docs.has(actual):
		lista.set_item_text(i, ("● " if docs[actual].modificado() else "") + _texto_fila(actual))


func _mensaje(t: String, es_error := false) -> void:
	estado.text = t
	estado.theme_type_variation = NovaEstilo.TEXTO_ERROR if es_error else NovaEstilo.TEXTO_ESTADO


func _limpiar_formulario() -> void:
	for c in formulario.get_children():
		formulario.remove_child(c)
		c.queue_free()


# --- Ayudas para los formularios ------------------------------------------------------------

func fila(texto: String, control: Control) -> Control:
	var f := NovaFilaCampo.crear(texto, control, 150)
	formulario.add_child(f)
	return control


func encabezado(texto: String) -> void:
	formulario.add_child(HSeparator.new())
	formulario.add_child(NovaEstilo.etiqueta(texto, NovaEstilo.ENCABEZADO))


func nota(texto: String) -> Label:
	var l := NovaEstilo.etiqueta(texto, NovaEstilo.TEXTO_PEQUENO)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	formulario.add_child(l)
	return l


## LineEdit ligado a una función que recibe el texto.
static func campo_texto(valor: String, al_cambiar: Callable, ayuda := "") -> LineEdit:
	var e := LineEdit.new()
	e.text = valor
	e.placeholder_text = ayuda
	e.text_changed.connect(al_cambiar)
	return e


static func campo_multilinea(valor: String, al_cambiar: Callable, alto := 64) -> TextEdit:
	var t := TextEdit.new()
	t.text = valor
	t.custom_minimum_size = Vector2(0, alto)
	t.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	t.text_changed.connect(func() -> void: al_cambiar.call(t.text))
	return t


static func campo_numero(valor: int, minimo: int, maximo: int, al_cambiar: Callable) -> SpinBox:
	var s := SpinBox.new()
	s.min_value = minimo
	s.max_value = maximo
	s.value = valor
	s.value_changed.connect(func(v: float) -> void: al_cambiar.call(int(v)))
	return s


## OptionButton con [texto, valor] (metadata = valor); elige el de `valor`.
static func campo_opciones(opciones: Array, valor: Variant, al_cambiar: Callable) -> OptionButton:
	var o := OptionButton.new()
	o.fit_to_longest_item = false
	o.clip_text = true
	var elegido := 0
	for i in opciones.size():
		o.add_item(String(opciones[i][0]))
		o.set_item_metadata(i, opciones[i][1])
		if typeof(opciones[i][1]) == typeof(valor) and opciones[i][1] == valor:
			elegido = i
	if o.item_count > 0:
		o.select(elegido)
	o.item_selected.connect(func(i: int) -> void: al_cambiar.call(o.get_item_metadata(i)))
	return o


# --- Para las secciones ---------------------------------------------------------------------

func _ids() -> PackedStringArray:
	return PackedStringArray()


func _texto_fila(id: String) -> String:
	return id


func _abrir_doc(_id: String) -> Object:
	return null


func _crear_doc(_id: String) -> Object:
	return null


## El id con el que queda un documento nuevo (por si lo normaliza).
func _id_de_doc(d: Object, id: String) -> String:
	var v: Variant = d.get("id")
	return String(v) if v != null and not String(v).is_empty() else id


func _al_crear(_id: String) -> void:
	pass


func _construir_formulario(_doc: Object) -> void:
	pass
