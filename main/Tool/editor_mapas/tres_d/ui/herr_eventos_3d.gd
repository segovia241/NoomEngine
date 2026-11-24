class_name HerrEventos3D
extends VBoxContainer
## Personajes del mapa (NPC, los OW) y warps en el editor de mapas 3D, como los eventos del 2D:
##   - en la vista, cada personaje con su gráfico (el cuadro quieto mirando a su dirección, de pie en su
##     casilla) y cada warp como una caja cian con su destino; se ven siempre;
##   - con la herramienta **Personajes** (5): clic en un personaje lo elige, arrastrarlo lo cambia de
##     casilla (un paso de deshacer), clic en una casilla vacía la apunta para **Añadir personaje**;
##     Supr borra el elegido;
##   - el panel (a la derecha, en lugar del inspector del prop): nombre, gráfico, casilla, mirando,
##     comportamiento, radio, mensaje y estilo de la caja.
## Los datos y los cambios con deshacer: Personajes3D. docs/EDITOR_MAPAS_3D.md, «Personajes y warps».

var editor: EditorMapas3D
var boton: Button
## Nombre del personaje elegido ("" ninguno) y casilla apuntada para añadir.
var elegido := ""
var casilla_libre := Vector2i.ZERO
var graficos: PackedStringArray = PackedStringArray()

var campo_nombre: LineEdit
var lista_graficos: OptionButton
var campo_x: SpinBox
var campo_z: SpinBox
var lista_mirando: OptionButton
var lista_comportamiento: OptionButton
var campo_radio: SpinBox
var campo_mensaje: TextEdit
var campo_estilo: LineEdit
var casilla_cartel: CheckBox
## El script .pks que corre al hablarle (en vez del mensaje).
var selector_script: SelectorScript3D
var boton_anadir_cartel: Button
var boton_anadir: Button
var boton_borrar: Button
var titulo: Label
var _datos_box: VBoxContainer

## En la vista: {nombre: Sprite3D} y las cajas de los warps.
var sprites: Dictionary = {}
var _nodo: Node3D
var _warps: MeshInstance3D
var _marca: MeshInstance3D
var _arrastrando := false
var _llenando := false


func conectar(e: EditorMapas3D) -> void:
	editor = e
	name = "Personajes"
	visible = false
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	boton = Button.new()
	boton.text = "Personajes"
	boton.tooltip_text = "Ver, colocar, mover y editar los personajes del mapa (NPC); se arrastran de casilla en casilla (5)"
	boton.toggle_mode = true
	boton.focus_mode = Control.FOCUS_NONE
	boton.button_group = editor.boton_seleccionar.button_group
	boton.pressed.connect(func() -> void: editor.herramienta(VistaMapa3D.Herramienta.EVENTOS))
	editor.boton_goma.get_parent().add_child(boton)
	editor.boton_goma.get_parent().move_child(boton, editor.boton_goma.get_index() + 1)
	_crear_panel()
	_nodo = Node3D.new()
	_nodo.name = "Personajes"
	editor.vista.mundo.add_child(_nodo)
	_warps = MeshInstance3D.new()
	_warps.name = "Warps"
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.2, 0.85, 1.0, 0.35)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_warps.material_override = mat
	editor.vista.mundo.add_child(_warps)
	_marca = MeshInstance3D.new()
	_marca.name = "MarcaPersonaje"
	_marca.mesh = ImmediateMesh.new()
	_marca.material_override = VistaMapa3D._material_lineas(Color(1, 0.85, 0.2))
	editor.vista.vp.add_child(_marca)
	editor.vista.trazo_eventos.connect(_al_trazo)


func activo() -> bool:
	return editor != null and editor.vista.herramienta == VistaMapa3D.Herramienta.EVENTOS


# --- Panel --------------------------------------------------------------------------------------------

func _crear_panel() -> void:
	titulo = Label.new()
	titulo.text = "Personajes"
	titulo.theme_type_variation = "Titulo"
	add_child(titulo)
	boton_anadir = Button.new()
	boton_anadir.text = "Añadir personaje"
	boton_anadir.tooltip_text = "Pone un personaje en la casilla apuntada (clic en una casilla vacía)"
	boton_anadir.pressed.connect(func() -> void: anadir(casilla_libre))
	add_child(boton_anadir)
	boton_anadir_cartel = Button.new()
	boton_anadir_cartel.text = "Añadir cartel"
	boton_anadir_cartel.tooltip_text = "Un cartel en la casilla apuntada: lo que se lee con A delante (el dibujo es el tile Cartel o un modelo)"
	boton_anadir_cartel.pressed.connect(func() -> void: anadir_cartel(casilla_libre))
	add_child(boton_anadir_cartel)
	_datos_box = VBoxContainer.new()
	add_child(_datos_box)
	var rejilla := GridContainer.new()
	rejilla.columns = 2
	_datos_box.add_child(rejilla)
	campo_nombre = LineEdit.new()
	campo_nombre.text_submitted.connect(func(_t: String) -> void: _aplicar({"nombre": campo_nombre.text}, "Renombrar personaje"))
	campo_nombre.focus_exited.connect(func() -> void: _aplicar({"nombre": campo_nombre.text}, "Renombrar personaje"))
	_fila(rejilla, "Nombre", campo_nombre)
	lista_graficos = OptionButton.new()
	lista_graficos.fit_to_longest_item = false
	lista_graficos.item_selected.connect(func(i: int) -> void: _aplicar({"graficos": graficos[i]}, "Gráfico del personaje"))
	_fila(rejilla, "Gráfico", lista_graficos)
	campo_x = _numero(-100000, 100000)
	campo_x.value_changed.connect(func(_v: float) -> void: _aplicar({"casilla": Vector2i(int(campo_x.value), int(campo_z.value))}, "Mover personaje"))
	_fila(rejilla, "Casilla X", campo_x)
	campo_z = _numero(-100000, 100000)
	campo_z.value_changed.connect(func(_v: float) -> void: _aplicar({"casilla": Vector2i(int(campo_x.value), int(campo_z.value))}, "Mover personaje"))
	_fila(rejilla, "Casilla Z", campo_z)
	lista_mirando = OptionButton.new()
	for d: int in [1, 2, 3, 4]:
		lista_mirando.add_item(Personajes3D.DIRECCIONES[d][0], d)
	lista_mirando.item_selected.connect(func(i: int) -> void: _aplicar({"mirando": lista_mirando.get_item_id(i)}, "Girar personaje"))
	_fila(rejilla, "Mirando", lista_mirando)
	lista_comportamiento = OptionButton.new()
	for c: String in Personajes3D.COMPORTAMIENTOS:
		lista_comportamiento.add_item(c)
	lista_comportamiento.item_selected.connect(func(i: int) -> void: _aplicar({"comportamiento": i}, "Comportamiento del personaje"))
	_fila(rejilla, "Hace", lista_comportamiento)
	campo_radio = _numero(0, 8)
	campo_radio.tooltip_text = "Casillas que se aleja como mucho al deambular"
	campo_radio.value_changed.connect(func(v: float) -> void: _aplicar({"radio": int(v)}, "Radio del personaje"))
	_fila(rejilla, "Radio", campo_radio)
	campo_estilo = LineEdit.new()
	campo_estilo.placeholder_text = "diálogo"
	campo_estilo.tooltip_text = "Estilo de su caja de mensajes (data/mensajes: dialogo, grito, pensamiento…)"
	campo_estilo.text_submitted.connect(func(_t: String) -> void: _aplicar({"estilo": campo_estilo.text}, "Estilo del mensaje"))
	campo_estilo.focus_exited.connect(func() -> void: _aplicar({"estilo": campo_estilo.text}, "Estilo del mensaje"))
	_fila(rejilla, "Estilo", campo_estilo)
	casilla_cartel = CheckBox.new()
	casilla_cartel.text = "Es un cartel"
	casilla_cartel.tooltip_text = "No se ve ni se gira: es lo que se lee delante del cartel (el dibujo es el tile o el modelo de la casilla). Estilo: cartel_0…cartel_3"
	casilla_cartel.toggled.connect(func(si: bool) -> void: _aplicar({"cartel": si}, "Cartel"))
	_fila(rejilla, "Cartel", casilla_cartel)
	var et := Label.new()
	et.text = "Lo que dice (una línea en blanco separa páginas; {nombre} = el jugador)"
	et.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_datos_box.add_child(et)
	campo_mensaje = TextEdit.new()
	campo_mensaje.custom_minimum_size = Vector2(0, 110)
	campo_mensaje.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	campo_mensaje.focus_exited.connect(func() -> void: _aplicar({"mensaje": campo_mensaje.text}, "Mensaje del personaje"))
	_datos_box.add_child(campo_mensaje)
	selector_script = SelectorScript3D.new()
	selector_script.cambiado.connect(func(sc: String, et: String) -> void: _aplicar({"script": sc, "etiqueta": et}, "Script del personaje"))
	_datos_box.add_child(selector_script)
	boton_borrar = Button.new()
	boton_borrar.text = "Borrar personaje"
	boton_borrar.pressed.connect(func() -> void: borrar())
	_datos_box.add_child(boton_borrar)


func _fila(rejilla: GridContainer, texto: String, campo: Control) -> void:
	var l := Label.new()
	l.text = texto
	rejilla.add_child(l)
	campo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rejilla.add_child(campo)


func _numero(minimo: float, maximo: float) -> SpinBox:
	var s := SpinBox.new()
	s.min_value = minimo
	s.max_value = maximo
	s.step = 1
	return s


## Rellena el panel con el personaje elegido.
func llenar() -> void:
	if editor == null or editor.doc == null:
		return
	_llenando = true
	graficos = Personajes3D.graficos_disponibles(editor.doc.raiz_abs)
	var p := Personajes3D.uno(editor.doc, elegido) if not elegido.is_empty() else {}
	if p.is_empty():
		elegido = ""
	_datos_box.visible = not p.is_empty()
	titulo.text = "Personaje: %s" % elegido if not p.is_empty() else "Personajes (%d)" % Personajes3D.lista(editor.doc).size()
	boton_anadir.text = "Añadir personaje en (%d, %d)" % [casilla_libre.x, casilla_libre.y]
	boton_anadir_cartel.text = "Añadir cartel en (%d, %d)" % [casilla_libre.x, casilla_libre.y]
	if not p.is_empty():
		campo_nombre.text = p["nombre"]
		if not graficos.has(p["graficos"]) and not str(p["graficos"]).is_empty():
			graficos.append(p["graficos"])
		lista_graficos.clear()
		for g in graficos:
			lista_graficos.add_item(g.trim_prefix("res://data/characters/").get_basename())
		lista_graficos.select(graficos.find(p["graficos"]))
		campo_x.set_value_no_signal((p["casilla"] as Vector2i).x)
		campo_z.set_value_no_signal((p["casilla"] as Vector2i).y)
		lista_mirando.select(lista_mirando.get_item_index(int(p["mirando"])))
		lista_comportamiento.select(int(p["comportamiento"]))
		campo_radio.set_value_no_signal(int(p["radio"]))
		campo_radio.editable = int(p["comportamiento"]) == 2
		campo_estilo.text = p["estilo"]
		casilla_cartel.set_pressed_no_signal(bool(p.get("cartel", false)))
		selector_script.tipo = "cartel" if bool(p.get("cartel", false)) else "npc"
		selector_script.base_nombre = String(p["nombre"])
		selector_script.poner(editor.doc.raiz_abs, editor.doc.zona, String(p.get("script", "")), String(p.get("etiqueta", "")))
		if campo_mensaje.text != p["mensaje"]:
			campo_mensaje.text = p["mensaje"]
	_llenando = false


func _aplicar(cambio: Dictionary, nombre: String) -> void:
	if _llenando or elegido.is_empty() or editor.doc == null:
		return
	var actual := Personajes3D.uno(editor.doc, elegido)
	var igual := true
	for k in cambio:
		igual = igual and actual.get(k) == cambio[k]
	if igual:
		return
	var c := Personajes3D.Cambiar.new(elegido, cambio, nombre)
	if editor.ejecutar(c) and not c.resultado.is_empty():
		elegido = c.resultado
	llenar()


# --- Acciones ------------------------------------------------------------------------------------------

func elegir(nombre: String) -> void:
	elegido = nombre
	llenar()
	refrescar()


## Pone un personaje nuevo en la casilla (con el primer gráfico del proyecto) y lo elige.
func anadir(c: Vector2i) -> String:
	if editor.doc == null:
		return ""
	if not Personajes3D.en_casilla(editor.doc, c).is_empty():
		editor.avisar("Ya hay un personaje en (%d, %d)." % [c.x, c.y], true)
		return ""
	var lista := Personajes3D.graficos_disponibles(editor.doc.raiz_abs)
	var g := ""
	for preferido in ["res://data/characters/bw2/youngster.tres", "res://data/characters/bw2/lass.tres"]:
		if lista.has(preferido):
			g = preferido
			break
	if g.is_empty() and not lista.is_empty():
		g = lista[0]
	var cmd := Personajes3D.Crear.new(Personajes3D.nuevo(c, g))
	if not editor.ejecutar(cmd):
		return ""
	elegir(cmd.creado)
	return cmd.creado


## Pone un cartel (personaje sin gráfico que no se gira; estilo cartel_0) en la casilla y lo elige.
func anadir_cartel(c: Vector2i) -> String:
	if editor.doc == null:
		return ""
	if not Personajes3D.en_casilla(editor.doc, c).is_empty():
		editor.avisar("Ya hay un personaje en (%d, %d)." % [c.x, c.y], true)
		return ""
	var d := Personajes3D.nuevo(c, "")
	d["nombre"] = "Cartel"
	d["cartel"] = true
	d["estilo"] = "cartel_0"
	d["mensaje"] = "Lo que pone el cartel."
	var cmd := Personajes3D.Crear.new(d)
	if not editor.ejecutar(cmd):
		return ""
	elegir(cmd.creado)
	return cmd.creado


func borrar() -> bool:
	if elegido.is_empty():
		return false
	var n := elegido
	elegido = ""
	return editor.ejecutar(Personajes3D.Borrar.new(n))


## Mueve el elegido a la casilla (un paso de deshacer).
func mover_a(c: Vector2i) -> bool:
	if elegido.is_empty():
		return false
	var p := Personajes3D.uno(editor.doc, elegido)
	if p.is_empty() or p["casilla"] == c:
		return false
	if not Personajes3D.en_casilla(editor.doc, c).is_empty():
		editor.avisar("Ya hay un personaje en (%d, %d)." % [c.x, c.y], true)
		return false
	return editor.ejecutar(Personajes3D.Cambiar.new(elegido, {"casilla": c}, "Mover personaje"))


func _al_trazo(fase: int, c: Vector2i) -> void:
	if not activo() or editor.doc == null:
		return
	match fase:
		0:
			var n := Personajes3D.en_casilla(editor.doc, c)
			if n.is_empty():
				casilla_libre = c
				elegir("")
				_arrastrando = false
			else:
				elegir(n)
				_arrastrando = true
		1:
			if _arrastrando and sprites.has(elegido):
				_colocar(sprites[elegido], c)
				_dibujar_marca(c)
		2:
			if _arrastrando:
				_arrastrando = false
				if not mover_a(c):
					refrescar()


# --- Vista ---------------------------------------------------------------------------------------------

## Vuelve a poner los personajes y los warps como están en el documento.
func refrescar() -> void:
	if editor == null:
		return
	for n in _nodo.get_children():
		n.free()
	sprites.clear()
	(_marca.mesh as ImmediateMesh).clear_surfaces()
	if editor.doc == null:
		_warps.mesh = null
		return
	for p in Personajes3D.lista(editor.doc):
		var s := Sprite3D.new()
		s.name = p["nombre"]
		s.texture = Personajes3D.hoja(editor.doc.raiz_abs, p["graficos"])
		s.region_enabled = true
		s.region_rect = Personajes3D.cuadro(int(p["mirando"]))
		s.pixel_size = 1.0
		s.centered = true
		s.offset = Vector2(0, 16)
		s.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		s.shaded = false
		if s.texture == null:
			s.modulate = Color(1, 0.4, 0.8)
		_colocar(s, p["casilla"])
		_nodo.add_child(s)
		sprites[p["nombre"]] = s
	if not elegido.is_empty() and sprites.has(elegido):
		_dibujar_marca(Personajes3D.uno(editor.doc, elegido)["casilla"])
	_dibujar_warps()


func _colocar(s: Sprite3D, c: Vector2i) -> void:
	var p := Terreno3D.centro_casilla(c)
	p.y = editor.doc.terreno.altura_en(p)
	s.position = p


func _dibujar_marca(c: Vector2i) -> void:
	var im := _marca.mesh as ImmediateMesh
	im.clear_surfaces()
	var t := editor.doc.terreno
	var y := t.altura_en(Terreno3D.centro_casilla(c)) + 0.5
	var x0 := c.x * 16.0
	var z0 := c.y * 16.0
	var q := [Vector3(x0, y, z0), Vector3(x0 + 16, y, z0), Vector3(x0 + 16, y, z0 + 16), Vector3(x0, y, z0 + 16)]
	im.surface_begin(Mesh.PRIMITIVE_LINES)
	for i in 4:
		im.surface_add_vertex(q[i])
		im.surface_add_vertex(q[(i + 1) % 4])
		im.surface_add_vertex(q[i])
		im.surface_add_vertex(q[i] + Vector3(0, 32, 0))
	im.surface_end()


## Los warps del JSON (`warps`: casilla, ancho, alto, zona de destino) como cajas cian de 8 de alto.
func _dibujar_warps() -> void:
	var warps: Array = editor.doc.info.get("warps", [])
	var im := ImmediateMesh.new()
	var hay := false
	for w: Dictionary in warps:
		var c0 := Vector2i(int(w["casilla"][0]), int(w["casilla"][1]))
		var ancho := maxi(1, int(w.get("ancho", 1)))
		var alto := maxi(1, int(w.get("alto", 1)))
		var y := editor.doc.terreno.altura_en(Terreno3D.centro_casilla(c0)) + 0.4
		var x0 := c0.x * 16.0 + 1.0
		var z0 := c0.y * 16.0 + 1.0
		var x1 := (c0.x + ancho) * 16.0 - 1.0
		var z1 := (c0.y + alto) * 16.0 - 1.0
		var b := [Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1)]
		if not hay:
			im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
			hay = true
		for v in [b[0], b[1], b[2], b[0], b[2], b[3]]:
			im.surface_add_vertex(v)
		for i in 4:
			var a: Vector3 = b[i]
			var d: Vector3 = b[(i + 1) % 4]
			for v in [a, d, d + Vector3(0, 8, 0), a, d + Vector3(0, 8, 0), a + Vector3(0, 8, 0)]:
				im.surface_add_vertex(v)
		var et := Label3D.new()
		et.text = "→ %s" % str(w.get("zona", "?"))
		et.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		et.pixel_size = 0.4
		et.font_size = 24
		et.outline_size = 6
		et.no_depth_test = true
		et.position = Vector3((x0 + x1) / 2.0, y + 14.0, (z0 + z1) / 2.0)
		_nodo.add_child(et)
	if hay:
		im.surface_end()
	_warps.mesh = im if hay else null
