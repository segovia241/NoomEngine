class_name SeccionTiendas
extends SeccionDatos
## Datos > Tiendas: los inventarios de las tiendas, que son los bloques `mart` de los scripts .pks
## (lo que abre `pokemart(Nombre)`; docs/NOVA_DATOS.md). Añadir, quitar y ordenar objetos, con su
## nombre y su precio (el del GameItem; se cambia en Datos > Objetos). Una tienda nueva se añade al
## final del script elegido.

var _resumen: Dictionary = {}
var _scripts: OptionButton
var _lista_obj: ItemList


func _init() -> void:
	super._init()
	_scripts = OptionButton.new()
	_scripts.tooltip_text = "Script .pks donde se crea la tienda nueva"
	_scripts.custom_minimum_size = Vector2(200, 0)
	barra.fila.add_child(_scripts)
	barra.fila.move_child(_scripts, boton_nuevo.get_index())
	_nombre_nuevo.placeholder_text = "Nombre_Mart"


func usar_proyecto(p: ProyectoDatos) -> void:
	_resumen = ObjetoJuegoDoc.resumen(p) if p != null else {}
	_scripts.clear()
	if p != null:
		for r in p.scripts_pks():
			_scripts.add_item(r.trim_prefix("res://"))
			_scripts.set_item_metadata(_scripts.item_count - 1, r)
	super.usar_proyecto(p)
	if p != null:
		for t in TiendaDoc.listar(p):
			docs[t.id] = t
		refrescar_lista()


func _ids() -> PackedStringArray:
	return PackedStringArray(docs.keys())


func _texto_fila(id: String) -> String:
	var t: TiendaDoc = docs.get(id, null)
	return "%s  (%s, %d)" % [t.nombre, t.script_res.get_file(), t.objetos.size()] if t != null else id


func _crear_doc(id: String) -> Object:
	if _scripts.selected < 0:
		var t := TiendaDoc.new()
		t.error = "El proyecto no tiene scripts .pks"
		return t
	return TiendaDoc.crear(proyecto, String(_scripts.get_item_metadata(_scripts.selected)), id)


func _construir_formulario(doc: Object) -> void:
	var t: TiendaDoc = doc
	nota("En el script del dependiente: pokemart(%s). Precio de cada objeto: el de Datos > Objetos." % t.nombre)
	_lista_obj = ItemList.new()
	_lista_obj.custom_minimum_size = Vector2(0, 320)
	_lista_obj.fixed_icon_size = Vector2i(24, 24)
	formulario.add_child(_lista_obj)
	var botones := HBoxContainer.new()
	formulario.add_child(botones)
	var mover := func(delta: int) -> void:
		var sel := _lista_obj.get_selected_items()
		if sel.is_empty():
			return
		var i: int = sel[0]
		var j := i + delta
		if j < 0 or j >= t.objetos.size():
			return
		var o := t.objetos[i]
		t.objetos.remove_at(i)
		t.objetos.insert(j, o)
		_pintar(t, j)
	var subir := NovaEstilo.boton("Subir", NovaEstilo.BOTON_SECUNDARIO)
	subir.pressed.connect(func() -> void: mover.call(-1))
	botones.add_child(subir)
	var bajar := NovaEstilo.boton("Bajar", NovaEstilo.BOTON_SECUNDARIO)
	bajar.pressed.connect(func() -> void: mover.call(1))
	botones.add_child(bajar)
	var quitar := NovaEstilo.boton("Quitar", NovaEstilo.BOTON_PELIGRO)
	quitar.pressed.connect(func() -> void:
		var sel := _lista_obj.get_selected_items()
		if not sel.is_empty():
			t.objetos.remove_at(sel[0])
			_pintar(t, mini(sel[0], t.objetos.size() - 1)))
	botones.add_child(quitar)
	var anadir := BattleSearchPicker.new()
	anadir.empty_text = "Añadir objeto…"
	anadir.allow_empty = false
	anadir.set_value("")
	anadir.custom_minimum_size = Vector2(220, 0)
	var entradas: Array = []
	var ids := PackedStringArray(_resumen.keys())
	ids.sort()
	for id in ids:
		var r: Dictionary = _resumen[id]
		entradas.append({"id": id, "text": "%s (%s)" % [r["name"], id], "key": BattleSearchPicker.key_of("%s %s" % [r["name"], id]), "hint": "%d ₽" % r["price"]})
	anadir.entries = entradas
	anadir.picked.connect(func(id: String) -> void:
		anadir.set_value("")
		anadir_objeto(t, id))
	botones.add_child(anadir)
	_pintar(t, -1)


func anadir_objeto(t: TiendaDoc, id_objeto: String) -> void:
	if id_objeto.is_empty() or t.objetos.has(id_objeto):
		return
	t.objetos.append(id_objeto)
	_pintar(t, t.objetos.size() - 1)


func _pintar(t: TiendaDoc, elegido: int) -> void:
	if _lista_obj == null:
		return
	_lista_obj.clear()
	for o in t.objetos:
		var r: Dictionary = _resumen.get(o, {})
		var i := _lista_obj.add_item("%s   %d ₽" % [r.get("name", o + " (no existe)"), int(r.get("price", 0))], proyecto.icono_objeto(o))
		_lista_obj.set_item_tooltip(i, TiendaDoc.constante_de(o))
	if elegido >= 0 and elegido < _lista_obj.item_count:
		_lista_obj.select(elegido)
	marcar_cambio()
