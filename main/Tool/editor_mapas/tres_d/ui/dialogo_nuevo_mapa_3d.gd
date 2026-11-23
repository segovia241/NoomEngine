class_name DialogoNuevoMapa3D
extends ConfirmationDialog
## «Nuevo mapa…» del editor de mapas 3D: zona (nombre del archivo), nombre que se ve, tamaño en casillas
## y cómo se hace:
##   - Por tiles (por defecto; docs/EDITOR_MAPAS_3D_TILES.md): el tileset y el tile del suelo;
##   - Capa de terreno de B2W2 (la de antes): el juego de texturas y el material del suelo.
## Al aceptar crea el mapa (NuevoMapa3D) y lo abre.

signal creado(zona: String)

const MODO_TILES := 0
const MODO_CAPA := 1

var raiz_abs := ""
var campo_zona: LineEdit
var campo_nombre: LineEdit
var campo_ancho: SpinBox
var campo_alto: SpinBox
var lista_modo: OptionButton
var lista_tileset: OptionButton
var lista_tile: OptionButton
var lista_texturas: OptionButton
var lista_material: OptionButton
var aviso: Label
var filas: Dictionary = {}
var _juegos: PackedStringArray = PackedStringArray()
var _tilesets: PackedStringArray = PackedStringArray()
var _tiles: Array[int] = []


func _init() -> void:
	title = "Nuevo mapa 3D"
	ok_button_text = "Crear"
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(380, 0)
	add_child(box)
	campo_zona = LineEdit.new()
	campo_zona.placeholder_text = "ruta_nueva"
	campo_zona.text_changed.connect(func(_t: String) -> void: _validar())
	box.add_child(NovaFilaCampo.crear("Zona (archivo)", campo_zona, 130))
	campo_nombre = LineEdit.new()
	campo_nombre.placeholder_text = "Ruta Nueva"
	box.add_child(NovaFilaCampo.crear("Nombre del lugar", campo_nombre, 130))
	campo_ancho = _numero(32)
	box.add_child(NovaFilaCampo.crear("Ancho (casillas)", campo_ancho, 130))
	campo_alto = _numero(32)
	box.add_child(NovaFilaCampo.crear("Alto (casillas)", campo_alto, 130))
	lista_modo = OptionButton.new()
	lista_modo.add_item("Por tiles (como el 2D)")
	lista_modo.add_item("Capa de terreno de B2W2")
	lista_modo.tooltip_text = "Por tiles: se pinta con la paleta de tiles 3D (agua con orilla, montañas, árboles…). La capa de terreno es la de los mapas de B2W2 de antes"
	lista_modo.item_selected.connect(func(_i: int) -> void: _al_cambiar_modo())
	box.add_child(NovaFilaCampo.crear("Cómo se hace", lista_modo, 130))
	lista_tileset = OptionButton.new()
	lista_tileset.item_selected.connect(func(_i: int) -> void: _llenar_tiles())
	filas["tileset"] = NovaFilaCampo.crear("Tileset", lista_tileset, 130)
	box.add_child(filas["tileset"])
	lista_tile = OptionButton.new()
	filas["tile"] = NovaFilaCampo.crear("Suelo", lista_tile, 130)
	box.add_child(filas["tile"])
	lista_texturas = OptionButton.new()
	filas["texturas"] = NovaFilaCampo.crear("Texturas", lista_texturas, 130)
	box.add_child(filas["texturas"])
	lista_material = OptionButton.new()
	for m: Array in CapaTerreno3D.MATERIALES:
		lista_material.add_item(m[0])
	filas["material"] = NovaFilaCampo.crear("Suelo", lista_material, 130)
	box.add_child(filas["material"])
	aviso = NovaEstilo.etiqueta("", NovaEstilo.TEXTO_SECUNDARIO)
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(aviso)
	confirmed.connect(crear)
	_al_cambiar_modo()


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
	_tilesets = Tileset3D.del_proyecto(raiz)
	lista_tileset.clear()
	for t in _tilesets:
		lista_tileset.add_item(Tiles3DDoc.tileset(raiz, t).nombre)
	var defecto := Tiles3DDoc.tileset_por_defecto(raiz)
	if _tilesets.has(defecto):
		lista_tileset.select(_tilesets.find(defecto))
	_llenar_tiles()
	if campo_zona.text.is_empty():
		var i := 1
		while not NuevoMapa3D.zona_valida(raiz, "mapa_nuevo_%d" % i).is_empty():
			i += 1
		campo_zona.text = "mapa_nuevo_%d" % i
	_validar()
	popup_centered()


func modo() -> int:
	return maxi(0, lista_modo.selected)


func _al_cambiar_modo() -> void:
	var tiles := modo() == MODO_TILES
	filas["tileset"].visible = tiles
	filas["tile"].visible = tiles
	filas["texturas"].visible = not tiles
	filas["material"].visible = not tiles
	_validar()


func _llenar_tiles() -> void:
	lista_tile.clear()
	_tiles.clear()
	var i := lista_tileset.selected
	if i < 0 or i >= _tilesets.size():
		return
	var ts := Tiles3DDoc.tileset(raiz_abs, _tilesets[i])
	for id in ts.ids(Tileset3D.CLASE_SUELO) + ts.ids(Tileset3D.CLASE_AGUA):
		lista_tile.add_item(str(ts.tile(id).get("nombre", id)))
		_tiles.append(id)


func _validar() -> void:
	var e := NuevoMapa3D.zona_valida(raiz_abs, campo_zona.text.strip_edges())
	if e.is_empty() and modo() == MODO_CAPA and _juegos.is_empty():
		e = "El proyecto no tiene un juego de texturas con las de la capa (%s)." % ", ".join(NuevoMapa3D.NECESARIAS)
	if e.is_empty() and modo() == MODO_TILES and _tilesets.is_empty():
		e = "El proyecto no tiene tilesets 3D: crea el mapa y después «Nuevo tile…» en la paleta, o usa la capa de terreno."
	if not e.is_empty():
		aviso.text = e
	elif modo() == MODO_TILES:
		aviso.text = "Se crea un suelo llano del tile elegido; luego se pinta con la paleta de tiles (bordes automáticos), se sube, se baja y se amplía."
	else:
		aviso.text = "Se crea un suelo llano; luego se sube, se baja, se pinta y se amplía con la fila B2W2… > Terreno."
	get_ok_button().disabled = not e.is_empty()


func crear() -> Error:
	var zona := campo_zona.text.strip_edges()
	var err := OK
	if modo() == MODO_TILES:
		var ts := _tilesets[lista_tileset.selected] if lista_tileset.selected >= 0 and lista_tileset.selected < _tilesets.size() else ""
		var tile := _tiles[lista_tile.selected] if lista_tile.selected >= 0 and lista_tile.selected < _tiles.size() else 0
		err = NuevoMapa3D.crear_con_tiles(raiz_abs, zona, campo_nombre.text.strip_edges(), int(campo_ancho.value),
				int(campo_alto.value), ts, tile)
	else:
		var tex := _juegos[lista_texturas.selected] if lista_texturas.selected >= 0 and lista_texturas.selected < _juegos.size() else ""
		err = NuevoMapa3D.crear(raiz_abs, zona, campo_nombre.text.strip_edges(), int(campo_ancho.value),
				int(campo_alto.value), tex, maxi(0, lista_material.selected))
	if err == OK:
		campo_zona.text = ""
		creado.emit(zona)
	else:
		aviso.text = NuevoMapa3D.error
	return err
