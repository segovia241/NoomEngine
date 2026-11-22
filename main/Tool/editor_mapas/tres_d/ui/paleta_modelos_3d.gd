class_name PaletaModelos3D
extends VBoxContainer
## La paleta del editor de mapas 3D: los modelos del CatalogoModelos3D por categoría y con buscador.
## Elegir uno pone la herramienta «colocar» con él (señal modelo_elegido). «Importar .glb…» copia un
## modelo de cualquier carpeta al proyecto (graphics/modelos3d/) y lo elige.

signal modelo_elegido(ruta_res: String)
signal aviso(texto: String, es_error: bool)

var catalogo: CatalogoModelos3D
var categoria: OptionButton
var buscador: LineEdit
var lista: ItemList
var dialogo: FileDialog
var _vistos: Array[Dictionary] = []


func _ready() -> void:
	var titulo := Label.new()
	titulo.text = "Modelos 3D"
	titulo.theme_type_variation = NovaEstilo.ENCABEZADO
	add_child(titulo)
	categoria = OptionButton.new()
	categoria.tooltip_text = "Categoría (lote de props de B2W2 o los importados)"
	categoria.item_selected.connect(func(_i: int) -> void: llenar())
	add_child(categoria)
	buscador = LineEdit.new()
	buscador.placeholder_text = "Buscar…"
	buscador.clear_button_enabled = true
	buscador.text_changed.connect(func(_t: String) -> void: llenar())
	add_child(buscador)
	lista = ItemList.new()
	lista.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lista.custom_minimum_size = Vector2(0, 220)
	lista.item_selected.connect(func(i: int) -> void:
		if i >= 0 and i < _vistos.size():
			modelo_elegido.emit(_vistos[i]["ruta"]))
	add_child(lista)
	var fila := HBoxContainer.new()
	add_child(fila)
	var imp := Button.new()
	imp.text = "Importar .glb…"
	imp.tooltip_text = "Copiar un modelo .glb (y sus texturas) al proyecto, en graphics/modelos3d/"
	imp.pressed.connect(func() -> void: dialogo.popup_centered_ratio(0.6))
	fila.add_child(imp)
	var ref := Button.new()
	ref.text = "Refrescar"
	ref.tooltip_text = "Volver a buscar los modelos del proyecto"
	ref.pressed.connect(refrescar)
	fila.add_child(ref)
	dialogo = FileDialog.new()
	dialogo.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	dialogo.access = FileDialog.ACCESS_FILESYSTEM
	dialogo.filters = PackedStringArray(["*.glb ; Modelo glTF binario"])
	dialogo.title = "Importar un modelo 3D"
	dialogo.file_selected.connect(importar)
	add_child(dialogo)


func poner_catalogo(c: CatalogoModelos3D) -> void:
	catalogo = c
	refrescar()


func refrescar() -> void:
	if catalogo == null:
		return
	catalogo.refrescar()
	var actual := categoria.get_item_text(categoria.selected) if categoria.selected >= 0 else ""
	categoria.clear()
	categoria.add_item("Todas")
	for c in catalogo.categorias():
		categoria.add_item(c)
		if c == actual:
			categoria.select(categoria.item_count - 1)
	if categoria.selected < 0:
		categoria.select(0)
	llenar()


func llenar() -> void:
	lista.clear()
	if catalogo == null:
		return
	var cat := "" if categoria.selected <= 0 else categoria.get_item_text(categoria.selected)
	_vistos = catalogo.filtrar(cat, buscador.text)
	for m in _vistos:
		# Siempre con su carpeta entre paréntesis (la de graphics/bw2_campo/props/ o graphics/modelos3d).
		var i := lista.add_item("%s  (%s)" % [m["nombre"], m["categoria"]])
		lista.set_item_tooltip(i, m["ruta"] + ("\nDe la biblioteca de Nova: se copia al proyecto al usarlo." if m.get("biblioteca", false) else ""))
		if m.get("biblioteca", false):
			lista.set_item_custom_fg_color(i, Color(1, 1, 1, 0.6))


## Elige en la lista el modelo `ruta_res` (si está entre los que se ven).
func marcar(ruta_res: String) -> void:
	for i in _vistos.size():
		if _vistos[i]["ruta"] == ruta_res:
			lista.select(i)
			lista.ensure_current_is_visible()
			return
	lista.deselect_all()


func importar(origen_abs: String) -> String:
	var ruta := catalogo.importar(origen_abs)
	if ruta.is_empty():
		aviso.emit(catalogo.error, true)
		return ""
	refrescar()
	buscador.text = ""
	llenar()
	marcar(ruta)
	aviso.emit("Importado %s." % ruta, false)
	modelo_elegido.emit(ruta)
	return ruta
