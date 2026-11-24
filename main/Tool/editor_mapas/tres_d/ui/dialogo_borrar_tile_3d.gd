class_name DialogoBorrarTile3D
extends ConfirmationDialog
## «Borrar tile…» de la paleta de tiles 3D: quita un tile del tileset y, en los mapas que lo usan (el
## abierto, con deshacer; los demás del proyecto, guardados en el disco), lo cambia por otro de su clase
## o lo quita (la casilla si es de suelo, el objeto si es un objeto). Lo hace EditorMapas3D.borrar_tile.

signal borrar_pedido(id: int, nuevo: int)

var id := 0
var etiqueta: Label
var lista_nuevo: OptionButton
var _opciones: Array[int] = []


func _init() -> void:
	title = "Borrar tile"
	ok_button_text = "Borrar"
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(380, 0)
	add_child(box)
	etiqueta = NovaEstilo.etiqueta("", NovaEstilo.TEXTO_SECUNDARIO)
	etiqueta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(etiqueta)
	lista_nuevo = OptionButton.new()
	lista_nuevo.fit_to_longest_item = false
	box.add_child(NovaFilaCampo.crear("En los mapas", lista_nuevo, 110))
	confirmed.connect(func() -> void: borrar_pedido.emit(id, elegido()))


## Lo abre para el tile `id_tile` de `ts`; `usos`: los mapas que lo usan.
func preguntar(ts: Tileset3D, id_tile: int, usos: PackedStringArray) -> void:
	id = id_tile
	var nombre := str(ts.tile(id).get("nombre", id))
	etiqueta.text = "Se quita «%s» del tileset «%s».\n%s" % [nombre, ts.nombre,
			"No lo usa ningún mapa." if usos.is_empty() else "Lo usan %d mapas: %s." % [usos.size(), ", ".join(usos)]]
	lista_nuevo.clear()
	_opciones.clear()
	var objeto := ts.es_objeto(id)
	lista_nuevo.add_item("Quitarlo" + (" (el objeto)" if objeto else " (la casilla)"))
	_opciones.append(0)
	for otro in ts.orden:
		if otro != id and ts.es_objeto(otro) == objeto:
			lista_nuevo.add_item("Cambiarlo por «%s»" % ts.tile(otro).get("nombre", otro))
			_opciones.append(otro)
	lista_nuevo.select(0 if objeto or _opciones.size() == 1 else 1)
	popup_centered()


func elegido() -> int:
	return _opciones[maxi(0, lista_nuevo.selected)]
