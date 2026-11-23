class_name DialogoNuevoTile3D
extends ConfirmationDialog
## «Nuevo tile…» de la paleta de tiles 3D: el creador de tiles desde PNG, sin Blender
## (docs/EDITOR_MAPAS_3D_TILES.md, «Creador de tiles»). Clase:
##   - Suelo: la textura (tapa) y, si se quiere, la imagen del borde (sale sola donde la vecina es
##     otra: autotile de 47 o 16 piezas), pared y cornisa (cuando la casilla queda más alta: montaña);
##   - Agua: la textura (animada desplazándola, o varios PNG como fotogramas) y la orilla como borde;
##     su tipo es el del Surf;
##   - Objeto: un sprite en cruz (árboles, flores), plano (vallas, carteles) o bloque (rocas, cajas).
## Tipo de casilla (suelo, hierba alta con encuentros, arena, agua, bloquea). Lo hace GeneradorTiles3D:
## copia los PNG a graphics/tiles3d/<tileset>/, genera el atlas del borde y añade el tile al JSON.

signal creado(id: int)

const CLASES := [[Tileset3D.CLASE_SUELO, "Suelo"], [Tileset3D.CLASE_AGUA, "Agua"], [Tileset3D.CLASE_OBJETO, "Objeto"]]
const FORMAS := [["cruz", "Cruz (árbol, flores)"], ["plano", "Plano (valla, cartel)"], ["bloque", "Bloque (roca, caja)"]]
## Nombre del tileset que se crea si el proyecto no tiene ninguno.
const TILESET_NUEVO := "mis_tiles"

var raiz_abs := ""
var tileset: Tileset3D
var campo_nombre: LineEdit
var lista_clase: OptionButton
var lista_tipo: OptionButton
## PNG elegidos: campo -> ruta absoluta ("" ninguno).
var pngs: Dictionary = {"tapa": "", "borde": "", "pared": "", "cornisa": "", "sprite": ""}
var botones_png: Dictionary = {}
var filas: Dictionary = {}
var campo_ancho_borde: SpinBox
var lista_piezas: OptionButton
var campo_fotogramas: SpinBox
var lista_forma: OptionButton
var campo_alto: SpinBox
var casilla_bloquea: CheckBox
var vista_previa: TextureRect
var aviso: Label
var dialogo_png: FileDialog
var _campo_png := ""


func _init() -> void:
	title = "Nuevo tile 3D"
	ok_button_text = "Crear tile"
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(460, 0)
	add_child(box)
	campo_nombre = LineEdit.new()
	campo_nombre.placeholder_text = "Hierba de la ruta"
	campo_nombre.text_changed.connect(func(_t: String) -> void: _validar())
	box.add_child(NovaFilaCampo.crear("Nombre", campo_nombre, 130))
	lista_clase = OptionButton.new()
	for c: Array in CLASES:
		lista_clase.add_item(c[1])
	lista_clase.item_selected.connect(func(_i: int) -> void: _al_cambiar_clase())
	box.add_child(NovaFilaCampo.crear("Clase", lista_clase, 130))
	for d: Array in [["tapa", "Textura (PNG)", "La textura del suelo; se repite por el mapa (16 px = una casilla)"],
			["sprite", "Sprite (PNG)", "El dibujo del objeto (de pie, como un sprite 2D)"],
			["borde", "Borde (PNG)", "Opcional: la tira del borde, con el canto en la fila de arriba. Sale sola donde la vecina es otro tile (autotile)"],
			["pared", "Pared (PNG)", "Opcional: la cara del acantilado cuando la casilla queda más alta (montaña). Si no, la del tileset"],
			["cornisa", "Cornisa (PNG)", "Opcional: la tira de arriba de la pared (la hierba que asoma por el borde)"]]:
		var b := Button.new()
		b.text = "Elegir…"
		b.tooltip_text = d[2]
		b.clip_text = true
		var campo: String = d[0]
		b.pressed.connect(func() -> void: _elegir_png(campo))
		botones_png[campo] = b
		var fila := NovaFilaCampo.crear(d[1], b, 130)
		filas[campo] = fila
		box.add_child(fila)
	campo_ancho_borde = _numero(0, 0, 16)
	campo_ancho_borde.tooltip_text = "Ancho del borde en píxeles (0 = el alto de la imagen, hasta media casilla)"
	filas["ancho_borde"] = NovaFilaCampo.crear("Ancho del borde", campo_ancho_borde, 130)
	box.add_child(filas["ancho_borde"])
	lista_piezas = OptionButton.new()
	lista_piezas.add_item("47 piezas (con esquinas de dentro)")
	lista_piezas.add_item("16 piezas (solo los lados)")
	filas["piezas"] = NovaFilaCampo.crear("Autotile", lista_piezas, 130)
	box.add_child(filas["piezas"])
	campo_fotogramas = _numero(4, 1, 8)
	campo_fotogramas.tooltip_text = "Fotogramas de la animación del agua (la textura se desplaza un píxel en cada uno)"
	filas["fotogramas"] = NovaFilaCampo.crear("Fotogramas", campo_fotogramas, 130)
	box.add_child(filas["fotogramas"])
	lista_forma = OptionButton.new()
	for f: Array in FORMAS:
		lista_forma.add_item(f[1])
	filas["forma"] = NovaFilaCampo.crear("Forma", lista_forma, 130)
	box.add_child(filas["forma"])
	campo_alto = _numero(0, 0, 256)
	campo_alto.tooltip_text = "Alto en unidades (16 = una casilla; 0 = el del sprite)"
	filas["alto"] = NovaFilaCampo.crear("Alto", campo_alto, 130)
	box.add_child(filas["alto"])
	casilla_bloquea = CheckBox.new()
	casilla_bloquea.text = "No se puede atravesar"
	casilla_bloquea.button_pressed = true
	filas["bloquea"] = NovaFilaCampo.crear("Colisión", casilla_bloquea, 130)
	box.add_child(filas["bloquea"])
	lista_tipo = OptionButton.new()
	for t: Array in Tileset3D.TIPOS:
		lista_tipo.add_item(t[0])
	filas["tipo"] = NovaFilaCampo.crear("Tipo de casilla", lista_tipo, 130)
	box.add_child(filas["tipo"])
	vista_previa = TextureRect.new()
	vista_previa.custom_minimum_size = Vector2(64, 64)
	vista_previa.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	vista_previa.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vista_previa.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	box.add_child(vista_previa)
	aviso = NovaEstilo.etiqueta("", NovaEstilo.TEXTO_SECUNDARIO)
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(aviso)
	dialogo_png = FileDialog.new()
	dialogo_png.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	dialogo_png.access = FileDialog.ACCESS_FILESYSTEM
	dialogo_png.filters = PackedStringArray(["*.png ; Imagen PNG"])
	dialogo_png.file_selected.connect(func(r: String) -> void: poner_png(_campo_png, r))
	add_child(dialogo_png)
	confirmed.connect(crear)
	_al_cambiar_clase()


func _numero(v: int, minimo: int, maximo: int) -> SpinBox:
	var s := SpinBox.new()
	s.min_value = minimo
	s.max_value = maximo
	s.step = 1
	s.value = v
	return s


## Lo abre para el tileset `ts` del proyecto (null: se creará «mis_tiles»).
func preguntar(raiz: String, ts: Tileset3D) -> void:
	raiz_abs = raiz
	tileset = ts
	_validar()
	popup_centered()


func clase() -> String:
	return CLASES[maxi(0, lista_clase.selected)][0]


func _al_cambiar_clase() -> void:
	var c := clase()
	var objeto := c == Tileset3D.CLASE_OBJETO
	filas["tapa"].visible = not objeto
	filas["sprite"].visible = objeto
	for campo in ["borde", "ancho_borde", "piezas", "pared", "cornisa"]:
		filas[campo].visible = not objeto
	filas["fotogramas"].visible = c == Tileset3D.CLASE_AGUA
	for campo in ["forma", "alto", "bloquea"]:
		filas[campo].visible = objeto
	# El tipo por defecto de cada clase.
	var tipo := Tileset3D.TIPO_AGUA if c == Tileset3D.CLASE_AGUA else Tileset3D.TIPO_SUELO
	for i in Tileset3D.TIPOS.size():
		if int(Tileset3D.TIPOS[i][1]) == tipo:
			lista_tipo.select(i)
	_validar()


func _elegir_png(campo: String) -> void:
	_campo_png = campo
	dialogo_png.title = "Elegir %s (PNG)" % campo
	dialogo_png.popup_centered_ratio(0.6)


## Pone el PNG de un campo (ruta absoluta; "" lo quita).
func poner_png(campo: String, ruta: String) -> void:
	pngs[campo] = ruta
	(botones_png[campo] as Button).text = ruta.get_file() if not ruta.is_empty() else "Elegir…"
	if campo in ["tapa", "sprite"] and campo_nombre.text.strip_edges().is_empty() and not ruta.is_empty():
		campo_nombre.text = ruta.get_file().get_basename().capitalize()
	_validar()


func _validar() -> void:
	var principal := "sprite" if clase() == Tileset3D.CLASE_OBJETO else "tapa"
	var e := ""
	if campo_nombre.text.strip_edges().is_empty():
		e = "Falta el nombre del tile."
	elif (pngs[principal] as String).is_empty():
		e = "Elige la imagen PNG del %s." % ("sprite" if principal == "sprite" else "suelo")
	var img := GeneradorTiles3D.imagen(pngs[principal])
	vista_previa.texture = ImageTexture.create_from_image(img) if img != null else null
	if e.is_empty() and img == null:
		e = "No se pudo leer %s." % (pngs[principal] as String).get_file()
	aviso.text = e if not e.is_empty() else "Se copia al proyecto (graphics/tiles3d/) y sale en la paleta."
	get_ok_button().disabled = not e.is_empty()


## Crea el tile (en el tileset, o en uno nuevo «mis_tiles» si el proyecto no tiene) y lo guarda.
func crear() -> int:
	if tileset == null:
		var ruta := "res://%s/%s.json" % [Tileset3D.CARPETA_DATOS, TILESET_NUEVO]
		tileset = Tileset3D.cargar(ruta, raiz_abs) if FileAccess.file_exists(raiz_abs.path_join(ruta.trim_prefix("res://"))) \
				else GeneradorTiles3D.nuevo_tileset(raiz_abs, TILESET_NUEVO, "Mis tiles")
	var op := {"nombre": campo_nombre.text.strip_edges(), "tipo": int(Tileset3D.TIPOS[maxi(0, lista_tipo.selected)][1])}
	var id := 0
	if clase() == Tileset3D.CLASE_OBJETO:
		op["sprite"] = pngs["sprite"]
		op["forma"] = FORMAS[maxi(0, lista_forma.selected)][0]
		op["bloquea"] = casilla_bloquea.button_pressed
		if campo_alto.value > 0:
			op["alto"] = campo_alto.value
		# El tipo de un objeto: solo si no es «Suelo» (si no, manda el del suelo de debajo).
		if int(op["tipo"]) == Tileset3D.TIPO_SUELO:
			op.erase("tipo")
		id = GeneradorTiles3D.anadir_objeto(tileset, op)
	else:
		op["tapa"] = pngs["tapa"]
		if not (pngs["borde"] as String).is_empty():
			op["borde"] = [[pngs["borde"], int(campo_ancho_borde.value)]]
			op["piezas"] = 16 if lista_piezas.selected == 1 else 47
		for campo in ["pared", "cornisa"]:
			if not (pngs[campo] as String).is_empty():
				op[campo] = pngs[campo]
		if clase() == Tileset3D.CLASE_AGUA and campo_fotogramas.value > 1:
			op["desplazar"] = int(campo_fotogramas.value)
		id = GeneradorTiles3D.anadir_suelo(tileset, op, clase() == Tileset3D.CLASE_AGUA)
	if id <= 0:
		aviso.text = GeneradorTiles3D.error
		return 0
	if tileset.guardar() != OK:
		aviso.text = tileset.error
		return 0
	Tiles3DDoc.olvidar_tilesets()
	for campo: String in pngs:
		poner_png(campo, "")
	campo_nombre.text = ""
	creado.emit(id)
	return id
