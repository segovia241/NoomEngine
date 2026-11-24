class_name SeccionObjetos
extends SeccionDatos
## Datos > Objetos: los GameItem de res://data/items/ (docs/NOVA_DATOS.md): nombre, plural,
## bolsillo, precio y venta, descripción, icono, usos, efecto (de los que ya existen en
## ItemEffects o en el proyecto) y sus parámetros, movimiento (MT) y objeto de combate.

var _resumen: Dictionary = {}
var _efectos: PackedStringArray = []
var _icono: TextureRect


func usar_proyecto(p: ProyectoDatos) -> void:
	_resumen = ObjetoJuegoDoc.resumen(p) if p != null else {}
	_efectos = ObjetoJuegoDoc.efectos_conocidos(p) if p != null else PackedStringArray()
	super.usar_proyecto(p)


func _ids() -> PackedStringArray:
	var l := PackedStringArray(_resumen.keys())
	l.sort()
	return l


func _texto_fila(id: String) -> String:
	var d: ObjetoJuegoDoc = docs.get(id, null)
	var nombre := d.recurso.texto("name") if d != null else String((_resumen.get(id, {}) as Dictionary).get("name", ""))
	return "%s  (%s)" % [nombre, id] if not nombre.is_empty() else id


func _abrir_doc(id: String) -> Object:
	return ObjetoJuegoDoc.abrir(proyecto, id)


func _crear_doc(id: String) -> Object:
	return ObjetoJuegoDoc.crear(proyecto, id)


func guardar_todo() -> int:
	var fallos := super.guardar_todo()
	for id: String in docs:
		_resumen[id] = {"name": (docs[id] as ObjetoJuegoDoc).recurso.texto("name"), "price": (docs[id] as ObjetoJuegoDoc).recurso.entero("price")}
	return fallos


func _construir_formulario(doc: Object) -> void:
	var d: ObjetoJuegoDoc = doc
	var cambio := func(prop: String) -> Callable:
		return func(v: Variant) -> void:
			d.poner(prop, v)
			marcar_cambio()
			titulo_form.text = _texto_fila(actual)
	nota("En los scripts: ITEM_%s (giveitem, finditem, pokemart…)." % d.id.to_upper())
	fila("Nombre", campo_texto(d.recurso.texto("name"), cambio.call("name")))
	fila("Plural", campo_texto(d.recurso.texto("name_plural"), cambio.call("name_plural")))
	var op_bol: Array = []
	for i in ObjetoJuegoDoc.BOLSILLOS.size():
		op_bol.append([ObjetoJuegoDoc.BOLSILLOS[i], i + 1])
	fila("Bolsillo", campo_opciones(op_bol, d.recurso.entero("pocket"), cambio.call("pocket")))
	fila("Precio", campo_numero(d.recurso.entero("price"), 0, 999999, cambio.call("price")))
	fila("Venta", campo_numero(d.recurso.entero("sell_price"), -1, 999999, cambio.call("sell_price")))
	nota("Venta -1 = la mitad del precio.")
	fila("Descripción", campo_multilinea(d.recurso.texto("description"), cambio.call("description")))

	var caja_icono := HBoxContainer.new()
	_icono = TextureRect.new()
	_icono.custom_minimum_size = Vector2(48, 48)
	_icono.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icono.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icono.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icono.texture = d.textura()
	caja_icono.add_child(_icono)
	var ruta_icono := campo_texto(d.icono(), func(t: String) -> void:
		var r := t.strip_edges()
		if r.is_empty() or (r.begins_with("res://") and proyecto.existe(r)):
			d.poner_icono(r)
			_icono.texture = d.textura()
			marcar_cambio(), "vacío = graphics/items/%s.png" % d.id)
	ruta_icono.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	caja_icono.add_child(ruta_icono)
	fila("Icono", caja_icono)

	encabezado("Usos y efecto")
	var op_campo: Array = []
	for i in ObjetoJuegoDoc.USOS_CAMPO.size():
		op_campo.append([ObjetoJuegoDoc.USOS_CAMPO[i], i])
	fila("Fuera de combate", campo_opciones(op_campo, d.recurso.entero("field_use"), cambio.call("field_use")))
	var op_comb: Array = []
	for i in ObjetoJuegoDoc.USOS_COMBATE.size():
		op_comb.append([ObjetoJuegoDoc.USOS_COMBATE[i], i])
	fila("En combate", campo_opciones(op_comb, d.recurso.entero("battle_use"), cambio.call("battle_use")))
	var consumible := CheckBox.new()
	consumible.button_pressed = d.recurso.valor("consumable") == true
	consumible.toggled.connect(cambio.call("consumable"))
	fila("Se gasta", consumible)
	var op_ef: Array = [["(ninguno)", ""]]
	var actual_ef := d.recurso.texto("effect")
	for e in _efectos:
		op_ef.append([e, e])
	if not actual_ef.is_empty() and not _efectos.has(actual_ef):
		op_ef.append([actual_ef + " (propio)", actual_ef])
	fila("Efecto", campo_opciones(op_ef, actual_ef, cambio.call("effect")))
	var aviso := NovaEstilo.etiqueta("", NovaEstilo.TEXTO_ERROR)
	fila("Parámetros", campo_texto(d.parametros_texto(), func(t: String) -> void:
		aviso.text = d.poner_parametros_texto(t)
		marcar_cambio(), "{\"amount\": 20}"))
	formulario.add_child(aviso)
	fila("Movimiento (MT)", SelectorDex.crear("moves", d.recurso.texto("move"), "(ninguno)", func(nombre: String) -> void:
		d.poner("move", BattleTeamEditor.to_id(nombre))
		marcar_cambio()))
	fila("Objeto de combate", SelectorDex.crear("items", d.recurso.texto("battle_item"), "(ninguno)", func(nombre: String) -> void:
		d.poner("battle_item", BattleTeamEditor.to_id(nombre))
		marcar_cambio()))
	fila("Etiquetas", campo_texto(", ".join(PackedStringArray(d.recurso.valor("flags"))), func(t: String) -> void:
		var l := PackedStringArray()
		for x in t.split(",", false):
			if not x.strip_edges().is_empty():
				l.append(x.strip_edges())
		d.poner("flags", l)
		marcar_cambio(), "KeyItem, Berry, PokeBall, Healing…"))
