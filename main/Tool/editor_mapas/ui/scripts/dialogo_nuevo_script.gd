extends ConfirmationDialog
## «Nuevo script» del selector de scripts (SelectorScriptPks): tipo (PNJ, cartel, disparador,
## objeto; o los mapscripts del mapa), etiqueta (la propuesta, editable) y mensaje. Enseña el
## esqueleto que se va a añadir y dónde. Al aceptar emite aceptado(tipo, etiqueta, texto).

signal aceptado(tipo: int, etiqueta: String, texto: String)

var opcion_tipo: OptionButton
var campo_etiqueta: LineEdit
var campo_texto: TextEdit
var destino: Label
var vista: TextEdit

var _pk: PksEtiquetas
var _ruta: String = ""
var _nodo: String = ""
var _tipos: Array[int] = []
var _etiqueta_tocada: bool = false


func _init() -> void:
	title = "Nuevo script"
	ok_button_text = "Crear y enlazar"
	cancel_button_text = "Cancelar"
	min_size = Vector2i(560, 480)
	var caja := VBoxContainer.new()
	opcion_tipo = OptionButton.new()
	opcion_tipo.item_selected.connect(func(_i: int) -> void: _actualizar(true))
	caja.add_child(NovaFilaCampo.crear("Tipo", opcion_tipo))
	campo_etiqueta = LineEdit.new()
	campo_etiqueta.text_changed.connect(func(_t: String) -> void:
		_etiqueta_tocada = true
		_actualizar(false))
	caja.add_child(NovaFilaCampo.crear("Etiqueta", campo_etiqueta))
	campo_texto = TextEdit.new()
	campo_texto.custom_minimum_size = Vector2(0, 90)
	campo_texto.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	campo_texto.text_changed.connect(func() -> void: _actualizar(false))
	caja.add_child(NovaFilaCampo.crear("Mensaje", campo_texto))
	destino = Label.new()
	destino.theme_type_variation = NovaEstilo.TEXTO_SECUNDARIO
	destino.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caja.add_child(destino)
	vista = TextEdit.new()
	vista.editable = false
	vista.theme_type_variation = NovaEstilo.CONSOLA
	vista.syntax_highlighter = PanelPks.resaltado()
	vista.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vista.custom_minimum_size = Vector2(0, 140)
	caja.add_child(vista)
	add_child(caja)
	confirmed.connect(func() -> void:
		aceptado.emit(tipo_elegido(), campo_etiqueta.text.strip_edges(), campo_texto.text))


## pk: el .pks donde va (para la etiqueta libre); solo_mapa: solo «Scripts del mapa».
func preparar(pk: PksEtiquetas, ruta: String, nodo: String, tipo: int, solo_mapa: bool) -> void:
	_pk = pk
	_ruta = ruta
	_nodo = nodo
	_etiqueta_tocada = false
	_tipos.clear()
	opcion_tipo.clear()
	for t in PksEtiquetas.Plantilla.values():
		if (t == PksEtiquetas.Plantilla.MAPA) == solo_mapa:
			_tipos.append(t)
			opcion_tipo.add_item(PksEtiquetas.NOMBRES_PLANTILLA[t])
	opcion_tipo.select(maxi(0, _tipos.find(tipo)))
	campo_texto.text = ""
	_actualizar(true)


func tipo_elegido() -> int:
	return _tipos[opcion_tipo.selected] if opcion_tipo.selected >= 0 else PksEtiquetas.Plantilla.PNJ


func _actualizar(nueva_etiqueta: bool) -> void:
	var t := tipo_elegido()
	if nueva_etiqueta and not _etiqueta_tocada and _pk != null:
		campo_etiqueta.set_block_signals(true)
		campo_etiqueta.text = _pk.etiqueta_propuesta(_nodo, t, _ruta)
		campo_etiqueta.set_block_signals(false)
	var lleva_texto := t != PksEtiquetas.Plantilla.OBJETO and t != PksEtiquetas.Plantilla.MAPA
	campo_texto.editable = lleva_texto
	campo_texto.placeholder_text = PksEtiquetas.TEXTO_DEFECTO[t] if lleva_texto else "(este tipo no lleva mensaje)"
	var etq := campo_etiqueta.text.strip_edges()
	var problema := ""
	if PksEtiquetas.identificador(etq) != etq or etq.is_empty():
		problema = "La etiqueta solo puede llevar letras sin tilde, cifras y «_»."
	elif _pk != null and _pk.info.has(etq):
		problema = "Esa etiqueta ya está en el archivo."
	var crea := _pk == null or not FileAccess.file_exists(_pk.proyecto.a_abs(_ruta) if _pk.proyecto != null else _ruta)
	destino.text = problema if not problema.is_empty() else \
		("Se añade al final de %s%s." % [_ruta, " (se crea el archivo)" if crea else ""])
	destino.theme_type_variation = NovaEstilo.TEXTO_AVISO if not problema.is_empty() else NovaEstilo.TEXTO_SECUNDARIO
	get_ok_button().disabled = not problema.is_empty()
	vista.text = PksEtiquetas.esqueleto(etq if not etq.is_empty() else "Etiqueta", t, campo_texto.text)
