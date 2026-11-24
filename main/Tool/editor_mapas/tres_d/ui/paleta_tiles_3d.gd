class_name PaletaTiles3D
extends VBoxContainer
## La paleta de tiles 3D del editor de mapas 3D (a la izquierda, como la de tiles del 2D;
## docs/EDITOR_MAPAS_3D_TILES.md, «Interfaz»): el tileset del mapa, sus tiles con miniatura por grupos
## (Suelos, Agua, Objetos), «Nuevo tile…» (el creador de tiles desde PNG) y las opciones de la
## herramienta (tamaño del pincel y paso de altura). Elegir un tile pone el Pincel con él.

signal tile_elegido(id: int)
signal tileset_elegido(ruta: String)
signal nuevo_tile_pedido
signal editar_tile_pedido(id: int)
signal borrar_tile_pedido(id: int)
signal tamano_cambiado(n: int)
signal paso_cambiado(n: int)

const GRUPOS := [[Tileset3D.CLASE_SUELO, "Suelos"], [Tileset3D.CLASE_AGUA, "Agua"], [Tileset3D.CLASE_OBJETO, "Objetos"]]
const LADO_MINIATURA := 40

var tileset: Tileset3D
var lista_tilesets: OptionButton
var listas: Dictionary = {}   # clase -> ItemList
var titulos: Dictionary = {}  # clase -> Label
var boton_nuevo: Button
var boton_editar: Button
var boton_borrar: Button
var lista_tamano: OptionButton
var lista_paso: OptionButton
var nombre_tile: Label
var _rutas: PackedStringArray = PackedStringArray()
var _elegido := 0


func _ready() -> void:
	name = "PaletaTiles3D"
	add_child(NovaEstilo.etiqueta("Tiles 3D", NovaEstilo.ENCABEZADO))
	lista_tilesets = OptionButton.new()
	lista_tilesets.tooltip_text = "Tileset del mapa (data/tiles3d/ del proyecto)"
	lista_tilesets.focus_mode = Control.FOCUS_NONE
	lista_tilesets.item_selected.connect(func(i: int) -> void:
		if i >= 0 and i < _rutas.size():
			tileset_elegido.emit(_rutas[i]))
	add_child(lista_tilesets)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var caja := VBoxContainer.new()
	caja.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(caja)
	for g: Array in GRUPOS:
		var t := NovaEstilo.etiqueta(g[1], NovaEstilo.TEXTO_SECUNDARIO)
		caja.add_child(t)
		titulos[g[0]] = t
		var l := ItemList.new()
		l.name = "Lista_" + str(g[0])
		l.icon_mode = ItemList.ICON_MODE_TOP
		l.max_columns = 0
		l.same_column_width = true
		l.fixed_icon_size = Vector2i(LADO_MINIATURA, LADO_MINIATURA)
		l.fixed_column_width = LADO_MINIATURA + 16
		l.auto_height = true
		l.focus_mode = Control.FOCUS_NONE
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var clase: String = g[0]
		l.item_selected.connect(func(i: int) -> void: _al_elegir(clase, i))
		caja.add_child(l)
		listas[clase] = l
	nombre_tile = NovaEstilo.etiqueta("", NovaEstilo.TEXTO_PEQUENO)
	nombre_tile.clip_text = true
	add_child(nombre_tile)
	boton_nuevo = NovaEstilo.boton("Nuevo tile…", NovaEstilo.BOTON_PRIMARIO)
	boton_nuevo.tooltip_text = "Crear un tile 3D desde imágenes PNG: suelo (con borde automático), agua animada con orilla, montaña u objeto (árbol, valla, roca)"
	boton_nuevo.focus_mode = Control.FOCUS_NONE
	boton_nuevo.pressed.connect(func() -> void: nuevo_tile_pedido.emit())
	add_child(boton_nuevo)
	var fila := HBoxContainer.new()
	add_child(fila)
	boton_editar = NovaEstilo.boton("Editar tile…")
	boton_editar.tooltip_text = "Cambiar el tile elegido (textura, borde o autotile, pared, tipo, colisión…): los mapas que lo usan se ven con el cambio"
	boton_editar.focus_mode = Control.FOCUS_NONE
	boton_editar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	boton_editar.pressed.connect(func() -> void: editar_tile_pedido.emit(_elegido))
	fila.add_child(boton_editar)
	boton_borrar = NovaEstilo.boton("Borrar…", NovaEstilo.BOTON_PELIGRO)
	boton_borrar.tooltip_text = "Quitar el tile del tileset (en los mapas que lo usan, se cambia por otro o se quita)"
	boton_borrar.focus_mode = Control.FOCUS_NONE
	boton_borrar.pressed.connect(func() -> void: borrar_tile_pedido.emit(_elegido))
	fila.add_child(boton_borrar)
	add_child(HSeparator.new())
	lista_tamano = OptionButton.new()
	lista_tamano.tooltip_text = "Casillas por lado del pincel"
	for n: int in HerrTiles3D.TAMANOS:
		lista_tamano.add_item("%d × %d" % [n, n])
	lista_tamano.focus_mode = Control.FOCUS_NONE
	lista_tamano.item_selected.connect(func(i: int) -> void: tamano_cambiado.emit(HerrTiles3D.TAMANOS[i]))
	add_child(NovaFilaCampo.crear("Pincel", lista_tamano, 70))
	lista_paso = OptionButton.new()
	lista_paso.tooltip_text = "Lo que suben o bajan Subir y Bajar (16 = una casilla: acantilado; 8 = escalón que se anda)"
	for h: int in HerrTiles3D.PASOS:
		lista_paso.add_item("%d (%s)" % [h, "acantilado" if h == 16 else "escalón"])
	lista_paso.focus_mode = Control.FOCUS_NONE
	lista_paso.item_selected.connect(func(i: int) -> void: paso_cambiado.emit(HerrTiles3D.PASOS[i]))
	add_child(NovaFilaCampo.crear("Altura", lista_paso, 70))


## Los tilesets del proyecto y el del mapa (`ts`, puede ser null).
func poner(raiz_abs: String, ts: Tileset3D) -> void:
	tileset = ts
	_rutas = Tileset3D.del_proyecto(raiz_abs) if not raiz_abs.is_empty() else PackedStringArray()
	lista_tilesets.clear()
	for r in _rutas:
		var t := Tiles3DDoc.tileset(raiz_abs, r)
		lista_tilesets.add_item(t.nombre if t.error.is_empty() else r.get_file())
	if ts != null and _rutas.has(ts.ruta):
		lista_tilesets.select(_rutas.find(ts.ruta))
	llenar()


func llenar() -> void:
	for clase: String in listas:
		var l: ItemList = listas[clase]
		l.clear()
		var hay := false
		if tileset != null:
			for id in tileset.ids(clase):
				var tile := tileset.tile(id)
				var i := l.add_item(str(tile.get("nombre", id)), ImageTexture.create_from_image(tileset.miniatura(id, LADO_MINIATURA)))
				l.set_item_metadata(i, id)
				l.set_item_tooltip(i, _ayuda(id))
				hay = true
		l.visible = hay
		(titulos[clase] as Label).visible = hay
	marcar(_elegido)


func _ayuda(id: int) -> String:
	var t := tileset.tile(id)
	var partes := [str(t.get("nombre", id))]
	if t.has("borde"):
		partes.append("borde automático (%d piezas)" % int(t.get("piezas", 47)))
	if int(t.get("fotogramas", 1)) > 1:
		partes.append("animado")
	var tipo := tileset.tipo(id)
	for p: Array in Tileset3D.TIPOS:
		if int(p[1]) == tipo:
			partes.append(p[0])
	if bool(t.get("bloquea", false)):
		partes.append("bloquea")
	return " · ".join(partes)


func _al_elegir(clase: String, i: int) -> void:
	var l: ItemList = listas[clase]
	var id := int(l.get_item_metadata(i))
	marcar(id)
	tile_elegido.emit(id)


## Marca el tile `id` en su lista (y desmarca las demás).
func marcar(id: int) -> void:
	_elegido = id
	for clase: String in listas:
		var l: ItemList = listas[clase]
		l.deselect_all()
		for i in l.item_count:
			if int(l.get_item_metadata(i)) == id:
				l.select(i)
	var hay := tileset != null and tileset.tiene(id)
	nombre_tile.text = _ayuda(id) if hay else "Ningún tile elegido"
	if boton_editar != null:
		boton_editar.disabled = not hay
		boton_borrar.disabled = not hay


func elegido() -> int:
	return _elegido
