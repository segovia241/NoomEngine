class_name DialogoNuevoMapa3D
extends ConfirmationDialog
## «Nuevo mapa…» del editor de mapas 3D: zona (nombre del archivo), nombre que se ve, tamaño en casillas,
## juego de texturas y material del suelo. Al aceptar crea el mapa (NuevoMapa3D) y lo abre.

signal creado(zona: String)

var raiz_abs := ""
var campo_zona: LineEdit
var campo_nombre: LineEdit
var campo_ancho: SpinBox
var campo_alto: SpinBox
var lista_texturas: OptionButton
var lista_material: OptionButton
var aviso: Label
var _juegos: PackedStringArray = PackedStringArray()


func _init() -> void:
	title = "Nuevo mapa 3D"
	ok_button_text = "Crear"
	var box := VBoxContainer.new()
	add_child(box)
	var rejilla := GridContainer.new()
	rejilla.columns = 2
	box.add_child(rejilla)
	campo_zona = LineEdit.new()
	campo_zona.placeholder_text = "ruta_nueva"
	campo_zona.text_changed.connect(func(_t: String) -> void: _validar())
	_fila(rejilla, "Zona (archivo)", campo_zona)
	campo_nombre = LineEdit.new()
	campo_nombre.placeholder_text = "Ruta Nueva"
	_fila(rejilla, "Nombre del lugar", campo_nombre)
	campo_ancho = _numero(32)
	_fila(rejilla, "Ancho (casillas)", campo_ancho)
	campo_alto = _numero(32)
	_fila(rejilla, "Alto (casillas)", campo_alto)
	lista_texturas = OptionButton.new()
	_fila(rejilla, "Texturas", lista_texturas)
	lista_material = OptionButton.new()
	for m: Array in CapaTerreno3D.MATERIALES:
		lista_material.add_item(m[0])
	_fila(rejilla, "Suelo", lista_material)
	aviso = Label.new()
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aviso.custom_minimum_size = Vector2(360, 0)
	box.add_child(aviso)
	confirmed.connect(crear)


func _fila(rejilla: GridContainer, texto: String, campo: Control) -> void:
	var l := Label.new()
	l.text = texto
	rejilla.add_child(l)
	campo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	campo.custom_minimum_size = Vector2(200, 0)
	rejilla.add_child(campo)


func _numero(v: int) -> SpinBox:
	var s := SpinBox.new()
	s.min_value = 1
	s.max_value = NuevoMapa3D.MAXIMO
	s.step = 1
	s.value = v
	return s


## Lo abre para el proyecto.
func preguntar(raiz: String) -> void:
	raiz_abs = raiz
	_juegos = NuevoMapa3D.juegos_de_texturas(raiz)
	lista_texturas.clear()
	for j in _juegos:
		lista_texturas.add_item(j.get_file())
	if campo_zona.text.is_empty():
		var i := 1
		while not NuevoMapa3D.zona_valida(raiz, "mapa_nuevo_%d" % i).is_empty():
			i += 1
		campo_zona.text = "mapa_nuevo_%d" % i
	_validar()
	popup_centered()


func _validar() -> void:
	var e := NuevoMapa3D.zona_valida(raiz_abs, campo_zona.text.strip_edges())
	if e.is_empty() and _juegos.is_empty():
		e = "El proyecto no tiene un juego de texturas con las de la capa (%s)." % ", ".join(NuevoMapa3D.NECESARIAS)
	aviso.text = e if not e.is_empty() else "Se crea un suelo llano; luego se sube, se baja, se pinta y se amplía con la fila Terreno."
	get_ok_button().disabled = not e.is_empty()


func crear() -> Error:
	var zona := campo_zona.text.strip_edges()
	var tex := _juegos[lista_texturas.selected] if lista_texturas.selected >= 0 and lista_texturas.selected < _juegos.size() else ""
	var err := NuevoMapa3D.crear(raiz_abs, zona, campo_nombre.text.strip_edges(), int(campo_ancho.value),
			int(campo_alto.value), tex, maxi(0, lista_material.selected))
	if err == OK:
		campo_zona.text = ""
		creado.emit(zona)
	else:
		aviso.text = NuevoMapa3D.error
	return err
