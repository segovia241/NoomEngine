class_name HerrWarps3D
extends VBoxContainer
## Los warps del mapa 3D en el editor (herramienta **Warps** del grupo Eventos; docs/EDITOR_MAPAS_3D_TILES.md,
## «Warps»): clic en un warp lo elige y arrastrarlo lo mueve; clic en una casilla vacía la apunta para
## **Añadir warp**; Supr borra el elegido. El panel (a la derecha): destino (mapas 3D y 2D del proyecto),
## warp o casilla de destino, tipo (pisar, puerta, entrar, felpudo, borde, acceso), dirección, tamaño y
## transición. Todo con deshacer (Warps3D; el historial guarda el JSON del mapa). En la vista, los warps
## son las cajas cian (HerrEventos3D) y el elegido va marcado en amarillo.

var editor: EditorMapas3D
var boton: Button
var elegido := -1
var casilla_libre := Vector2i.ZERO
var titulo: Label
var boton_anadir: Button
var datos_box: VBoxContainer
var lista_destino: OptionButton
var lista_warp_destino: OptionButton
var campo_warp_2d: LineEdit
var casilla_a_casilla: CheckBox
var campo_dx: SpinBox
var campo_dz: SpinBox
var lista_dir_destino: OptionButton
var lista_tipo: OptionButton
var lista_direccion: OptionButton
var campo_ancho: SpinBox
var campo_alto: SpinBox
var lista_transicion: OptionButton
var campo_x: SpinBox
var campo_z: SpinBox
var boton_borrar: Button
var _destinos: Array = []
var _warps_destino: Array = []
var _marca: MeshInstance3D
var _arrastrando := false
var _llenando := false


func conectar(e: EditorMapas3D) -> void:
	editor = e
	name = "Warps"
	visible = false
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	boton = Button.new()
	boton.text = "Warps"
	boton.tooltip_text = "Poner, mover, borrar y editar los warps del mapa: a otro mapa 3D o 2D, a uno de sus warps o a una casilla (6)"
	boton.toggle_mode = true
	boton.focus_mode = Control.FOCUS_NONE
	boton.button_group = editor.boton_seleccionar.button_group
	boton.pressed.connect(func() -> void: editor.herramienta(VistaMapa3D.Herramienta.WARPS))
	_crear_panel()
	_marca = MeshInstance3D.new()
	_marca.name = "MarcaWarp"
	_marca.mesh = ImmediateMesh.new()
	_marca.material_override = VistaMapa3D._material_lineas(Color(1, 0.85, 0.2))
	editor.vista.vp.add_child(_marca)
	editor.vista.trazo_eventos.connect(_al_trazo)


func activo() -> bool:
	return editor != null and editor.vista.herramienta == VistaMapa3D.Herramienta.WARPS


func _crear_panel() -> void:
	titulo = NovaEstilo.etiqueta("Warps", NovaEstilo.TITULO)
	add_child(titulo)
	boton_anadir = NovaEstilo.boton("Añadir warp", NovaEstilo.BOTON_PRIMARIO)
	boton_anadir.tooltip_text = "Pone un warp en la casilla apuntada (clic en una casilla sin warp)"
	boton_anadir.pressed.connect(func() -> void: anadir(casilla_libre))
	add_child(boton_anadir)
	datos_box = VBoxContainer.new()
	add_child(datos_box)
	lista_destino = OptionButton.new()
	lista_destino.fit_to_longest_item = false
	lista_destino.tooltip_text = "El mapa al que lleva (3D: data/mapas3d; 2D: scenes/maps)"
	lista_destino.item_selected.connect(func(i: int) -> void:
		if i >= 0 and i < _destinos.size():
			var w := _actual().duplicate(true)
			Warps3D.poner_destino(w, _destinos[i][0])
			_aplicar({"zona": w.get("zona", ""), "mapa2d": w.get("mapa2d", null), "warp": w.get("warp", null),
				"warp_2d": w.get("warp_2d", null)}, "Destino del warp"))
	_fila("Lleva a", lista_destino)
	lista_warp_destino = OptionButton.new()
	lista_warp_destino.fit_to_longest_item = false
	lista_warp_destino.tooltip_text = "El warp del mapa de destino al que se llega"
	lista_warp_destino.item_selected.connect(func(i: int) -> void:
		if i >= 0 and i < _warps_destino.size():
			_aplicar({"warp": int(_warps_destino[i][0])}, "Warp de destino"))
	_fila("Al warp", lista_warp_destino)
	campo_warp_2d = LineEdit.new()
	campo_warp_2d.placeholder_text = "nombre del RpgWarp"
	campo_warp_2d.tooltip_text = "El warp del mapa 2D (su nombre); vacío y sin casilla: al centro del mapa"
	campo_warp_2d.text_submitted.connect(func(t: String) -> void: _aplicar({"warp_2d": t if not t.is_empty() else null}, "Warp de destino"))
	campo_warp_2d.focus_exited.connect(func() -> void: _aplicar({"warp_2d": campo_warp_2d.text if not campo_warp_2d.text.is_empty() else null}, "Warp de destino"))
	_fila("Al warp 2D", campo_warp_2d)
	casilla_a_casilla = CheckBox.new()
	casilla_a_casilla.text = "A una casilla"
	casilla_a_casilla.tooltip_text = "Llegar a una casilla del mapa de destino en vez de a uno de sus warps"
	casilla_a_casilla.toggled.connect(func(si: bool) -> void:
		_aplicar({"casilla_destino": [int(campo_dx.value), int(campo_dz.value)] if si else null,
			"direccion_destino": int(lista_dir_destino.get_selected_id()) if si else null}, "Casilla de destino"))
	_fila("Destino", casilla_a_casilla)
	campo_dx = _numero(-100000, 100000)
	campo_dx.value_changed.connect(func(_v: float) -> void: _casilla_destino())
	_fila("Casilla X", campo_dx)
	campo_dz = _numero(-100000, 100000)
	campo_dz.value_changed.connect(func(_v: float) -> void: _casilla_destino())
	_fila("Casilla Z", campo_dz)
	lista_dir_destino = OptionButton.new()
	lista_dir_destino.add_item("La de ahora", 0)
	for d: Array in Warps3D.DIRECCIONES:
		lista_dir_destino.add_item(d[1], d[0])
	lista_dir_destino.item_selected.connect(func(_i: int) -> void: _casilla_destino())
	_fila("Mirando", lista_dir_destino)
	datos_box.add_child(HSeparator.new())
	lista_tipo = OptionButton.new()
	for t: Array in Warps3D.TIPOS:
		lista_tipo.add_item(t[1])
	lista_tipo.tooltip_text = "Pisar: al pisarlo. Puerta / Entrar: empujando contra él. Borde: empujando desde encima hacia su dirección (el borde del mapa)"
	lista_tipo.item_selected.connect(func(i: int) -> void: _aplicar({"tipo": Warps3D.TIPOS[i][0]}, "Tipo de warp"))
	_fila("Tipo", lista_tipo)
	lista_direccion = OptionButton.new()
	for d: Array in Warps3D.DIRECCIONES:
		lista_direccion.add_item(d[1], d[0])
	lista_direccion.tooltip_text = "Puerta / entrar / felpudo: se entra yendo al revés; borde: hacia dónde se empuja; al llegar a este warp, hacia dónde se mira"
	lista_direccion.item_selected.connect(func(i: int) -> void: _aplicar({"direccion": lista_direccion.get_item_id(i)}, "Dirección del warp"))
	_fila("Dirección", lista_direccion)
	campo_x = _numero(-100000, 100000)
	campo_x.value_changed.connect(func(_v: float) -> void: _aplicar({"casilla": [int(campo_x.value), int(campo_z.value)]}, "Mover warp"))
	_fila("Casilla X", campo_x)
	campo_z = _numero(-100000, 100000)
	campo_z.value_changed.connect(func(_v: float) -> void: _aplicar({"casilla": [int(campo_x.value), int(campo_z.value)]}, "Mover warp"))
	_fila("Casilla Z", campo_z)
	campo_ancho = _numero(1, 32)
	campo_ancho.value_changed.connect(func(v: float) -> void: _aplicar({"ancho": int(v)}, "Tamaño del warp"))
	_fila("Ancho", campo_ancho)
	campo_alto = _numero(1, 32)
	campo_alto.value_changed.connect(func(v: float) -> void: _aplicar({"alto": int(v)}, "Tamaño del warp"))
	_fila("Alto", campo_alto)
	lista_transicion = OptionButton.new()
	for t: Array in Warps3D.TRANSICIONES:
		lista_transicion.add_item(t[1], t[0] + 1)
	lista_transicion.item_selected.connect(func(i: int) -> void:
		var v: int = Warps3D.TRANSICIONES[i][0]
		_aplicar({"transicion": v if v >= 0 else null}, "Transición del warp"))
	_fila("Transición", lista_transicion)
	boton_borrar = NovaEstilo.boton("Borrar warp", NovaEstilo.BOTON_PELIGRO)
	boton_borrar.pressed.connect(func() -> void: borrar())
	datos_box.add_child(boton_borrar)


func _fila(texto: String, campo: Control) -> void:
	datos_box.add_child(NovaFilaCampo.crear(texto, campo, 90))


func _numero(minimo: float, maximo: float) -> SpinBox:
	var s := SpinBox.new()
	s.min_value = minimo
	s.max_value = maximo
	s.step = 1
	return s


func _actual() -> Dictionary:
	var l := Warps3D.lista(editor.doc) if editor.doc != null else []
	return l[elegido] if elegido >= 0 and elegido < l.size() else {}


func _casilla_destino() -> void:
	if casilla_a_casilla.button_pressed:
		_aplicar({"casilla_destino": [int(campo_dx.value), int(campo_dz.value)],
			"direccion_destino": int(lista_dir_destino.get_selected_id())}, "Casilla de destino")


## Rellena el panel con el warp elegido.
func llenar() -> void:
	if editor == null or editor.doc == null:
		return
	_llenando = true
	var l := Warps3D.lista(editor.doc)
	if elegido >= l.size():
		elegido = -1
	var w := _actual()
	datos_box.visible = not w.is_empty()
	titulo.text = "Warp %d" % elegido if not w.is_empty() else "Warps (%d)" % l.size()
	boton_anadir.text = "Añadir warp en (%d, %d)" % [casilla_libre.x, casilla_libre.y]
	if not w.is_empty():
		_destinos = Warps3D.destinos(editor.doc.raiz_abs)
		lista_destino.clear()
		var clave := Warps3D.clave_destino(w)
		var sel := -1
		for i in _destinos.size():
			lista_destino.add_item(_destinos[i][1])
			if _destinos[i][0] == clave:
				sel = i
		lista_destino.select(sel)
		var es_2d := not String(w.get("mapa2d", "")).is_empty()
		lista_warp_destino.get_parent().visible = not es_2d
		campo_warp_2d.get_parent().visible = es_2d
		_warps_destino = Warps3D.warps_de_zona(editor.doc.raiz_abs, String(w.get("zona", ""))) if not es_2d else []
		lista_warp_destino.clear()
		for i in _warps_destino.size():
			lista_warp_destino.add_item(_warps_destino[i][1])
			if int(_warps_destino[i][0]) == int(w.get("warp", 0)):
				lista_warp_destino.select(i)
		if es_2d:
			var nombres := Warps3D.warps_de_2d(editor.doc.raiz_abs, String(w["mapa2d"]))
			campo_warp_2d.placeholder_text = ", ".join(nombres) if not nombres.is_empty() else "nombre del RpgWarp"
		campo_warp_2d.text = String(w.get("warp_2d", ""))
		var a_casilla := w.has("casilla_destino")
		casilla_a_casilla.set_pressed_no_signal(a_casilla)
		for c: Control in [campo_dx, campo_dz, lista_dir_destino]:
			c.get_parent().visible = a_casilla
		if a_casilla:
			campo_dx.set_value_no_signal(int(w["casilla_destino"][0]))
			campo_dz.set_value_no_signal(int(w["casilla_destino"][1]))
			lista_dir_destino.select(lista_dir_destino.get_item_index(int(w.get("direccion_destino", 0))))
		var ti := 0
		for i in Warps3D.TIPOS.size():
			if Warps3D.TIPOS[i][0] == String(w.get("tipo", "ninguno")):
				ti = i
		lista_tipo.select(ti)
		lista_direccion.select(maxi(0, lista_direccion.get_item_index(int(w.get("direccion", 2)))))
		var o := Warps3D.casilla(w)
		campo_x.set_value_no_signal(o.x)
		campo_z.set_value_no_signal(o.y)
		campo_ancho.set_value_no_signal(int(w.get("ancho", 1)))
		campo_alto.set_value_no_signal(int(w.get("alto", 1)))
		lista_transicion.select(maxi(0, lista_transicion.get_item_index(int(w.get("transicion", -1)) + 1)))
	_llenando = false
	_dibujar_marca()


func _aplicar(cambio: Dictionary, nombre: String) -> void:
	if _llenando or elegido < 0 or editor.doc == null:
		return
	var actual := _actual()
	var igual := true
	for k in cambio:
		igual = igual and ((cambio[k] == null and not actual.has(k)) or (actual.has(k) and str(actual[k]) == str(cambio[k])))
	if igual:
		return
	editor.ejecutar(Warps3D.Cambiar.new(elegido, cambio, nombre))
	llenar()


# --- Acciones -----------------------------------------------------------------------------------------

func elegir(i: int) -> void:
	elegido = i
	llenar()


## Pone un warp nuevo en la casilla (hacia el primer mapa 3D que no sea este) y lo elige.
func anadir(c: Vector2i) -> int:
	if editor.doc == null:
		return -1
	if Warps3D.en_casilla(editor.doc, c) >= 0:
		editor.avisar("Ya hay un warp en (%d, %d)." % [c.x, c.y], true)
		return -1
	var w := Warps3D.nuevo(c)
	for z in Mapa3DDoc.zonas(editor.doc.raiz_abs):
		if z != editor.doc.zona:
			w["zona"] = z
			break
	var cmd := Warps3D.Crear.new(w)
	if not editor.ejecutar(cmd):
		return -1
	elegir(cmd.creado)
	return cmd.creado


func borrar() -> bool:
	if elegido < 0:
		return false
	var i := elegido
	elegido = -1
	return editor.ejecutar(Warps3D.Borrar.new(i))


func mover_a(c: Vector2i) -> bool:
	var w := _actual()
	if w.is_empty() or Warps3D.casilla(w) == c:
		return false
	return editor.ejecutar(Warps3D.Cambiar.new(elegido, {"casilla": [c.x, c.y]}, "Mover warp"))


func _al_trazo(fase: int, c: Vector2i) -> void:
	if not activo() or editor.doc == null:
		return
	match fase:
		0:
			var i := Warps3D.en_casilla(editor.doc, c)
			if i < 0:
				casilla_libre = c
				_arrastrando = false
				elegir(-1)
			else:
				_arrastrando = true
				elegir(i)
		1:
			if _arrastrando:
				_dibujar_marca(c)
		2:
			if _arrastrando:
				_arrastrando = false
				if not mover_a(c):
					_dibujar_marca()


## El rectángulo amarillo del warp elegido (o en `c` mientras se arrastra).
func _dibujar_marca(c := Vector2i(-99999, -99999)) -> void:
	var im := _marca.mesh as ImmediateMesh
	im.clear_surfaces()
	var w := _actual()
	if w.is_empty() or editor.doc == null:
		return
	var o := Warps3D.casilla(w) if c.x == -99999 else c
	var t := editor.doc.terreno
	var y := t.altura_en(Terreno3D.centro_casilla(o)) + 1.0
	var x0 := o.x * 16.0
	var z0 := o.y * 16.0
	var x1 := (o.x + maxi(1, int(w.get("ancho", 1)))) * 16.0
	var z1 := (o.y + maxi(1, int(w.get("alto", 1)))) * 16.0
	var q := [Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1)]
	im.surface_begin(Mesh.PRIMITIVE_LINES)
	for i in 4:
		im.surface_add_vertex(q[i])
		im.surface_add_vertex(q[(i + 1) % 4])
		im.surface_add_vertex(q[i])
		im.surface_add_vertex(q[i] + Vector3(0, 12, 0))
	im.surface_end()
