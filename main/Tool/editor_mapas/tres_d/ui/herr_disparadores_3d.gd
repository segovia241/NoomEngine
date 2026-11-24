class_name HerrDisparadores3D
extends VBoxContainer
## Las casillas disparadoras del mapa 3D (herramienta **Disparadores**, tecla 7, grupo Eventos;
## docs/EDITOR_MAPAS_3D_TILES.md, «Scripts»): un rectángulo de casillas que corre una etiqueta de un .pks
## al pisarlo (Disparador3DBW2). Clic en una casilla vacía la apunta para **Añadir disparador**; clic en
## uno lo elige y arrastrarlo lo mueve; Supr lo borra. El panel: casilla, ancho, alto y el script
## (SelectorScript3D). En la vista, cajas magenta. Todo con deshacer (Disparadores3D).

var editor: EditorMapas3D
var boton: Button
var elegido := ""
var casilla_libre := Vector2i.ZERO
var titulo: Label
var boton_anadir: Button
var datos_box: VBoxContainer
var campo_x: SpinBox
var campo_z: SpinBox
var campo_ancho: SpinBox
var campo_alto: SpinBox
var selector_script: SelectorScript3D
var boton_borrar: Button
var _cajas: MeshInstance3D
var _arrastrando := false
var _llenando := false


func conectar(e: EditorMapas3D) -> void:
	editor = e
	name = "Disparadores"
	visible = false
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	boton = Button.new()
	boton.text = "Disparadores"
	boton.tooltip_text = "Casillas que corren un script .pks al pisarlas (7)"
	boton.toggle_mode = true
	boton.focus_mode = Control.FOCUS_NONE
	boton.button_group = editor.boton_seleccionar.button_group
	boton.pressed.connect(func() -> void: editor.herramienta(VistaMapa3D.Herramienta.DISPARADORES))
	titulo = NovaEstilo.etiqueta("Disparadores", NovaEstilo.TITULO)
	add_child(titulo)
	boton_anadir = NovaEstilo.boton("Añadir disparador", NovaEstilo.BOTON_PRIMARIO)
	boton_anadir.pressed.connect(func() -> void: anadir(casilla_libre))
	add_child(boton_anadir)
	datos_box = VBoxContainer.new()
	add_child(datos_box)
	campo_x = _numero(-100000, 100000)
	campo_z = _numero(-100000, 100000)
	for c: SpinBox in [campo_x, campo_z]:
		c.value_changed.connect(func(_v: float) -> void: _aplicar({"casilla": Vector2i(int(campo_x.value), int(campo_z.value))}, "Mover disparador"))
	datos_box.add_child(NovaFilaCampo.crear("Casilla X", campo_x, 90))
	datos_box.add_child(NovaFilaCampo.crear("Casilla Z", campo_z, 90))
	campo_ancho = _numero(1, 32)
	campo_ancho.value_changed.connect(func(v: float) -> void: _aplicar({"ancho": int(v)}, "Tamaño del disparador"))
	datos_box.add_child(NovaFilaCampo.crear("Ancho", campo_ancho, 90))
	campo_alto = _numero(1, 32)
	campo_alto.value_changed.connect(func(v: float) -> void: _aplicar({"alto": int(v)}, "Tamaño del disparador"))
	datos_box.add_child(NovaFilaCampo.crear("Alto", campo_alto, 90))
	selector_script = SelectorScript3D.new()
	selector_script.tipo = "casilla"
	selector_script.cambiado.connect(func(sc: String, et: String) -> void: _aplicar({"script": sc, "etiqueta": et}, "Script del disparador"))
	datos_box.add_child(selector_script)
	boton_borrar = NovaEstilo.boton("Borrar disparador", NovaEstilo.BOTON_PELIGRO)
	boton_borrar.pressed.connect(func() -> void: borrar())
	datos_box.add_child(boton_borrar)
	_cajas = MeshInstance3D.new()
	_cajas.name = "Disparadores"
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(1.0, 0.3, 0.9, 0.35)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_cajas.material_override = mat
	editor.vista.mundo.add_child(_cajas)
	editor.vista.trazo_eventos.connect(_al_trazo)


func _numero(minimo: float, maximo: float) -> SpinBox:
	var s := SpinBox.new()
	s.min_value = minimo
	s.max_value = maximo
	s.step = 1
	return s


func activo() -> bool:
	return editor != null and editor.vista.herramienta == VistaMapa3D.Herramienta.DISPARADORES


func llenar() -> void:
	if editor == null or editor.doc == null:
		return
	_llenando = true
	var d := Disparadores3D.uno(editor.doc, elegido) if not elegido.is_empty() else {}
	if d.is_empty():
		elegido = ""
	datos_box.visible = not d.is_empty()
	titulo.text = "Disparador: %s" % elegido if not d.is_empty() else "Disparadores (%d)" % Disparadores3D.lista(editor.doc).size()
	boton_anadir.text = "Añadir disparador en (%d, %d)" % [casilla_libre.x, casilla_libre.y]
	if not d.is_empty():
		campo_x.set_value_no_signal((d["casilla"] as Vector2i).x)
		campo_z.set_value_no_signal((d["casilla"] as Vector2i).y)
		campo_ancho.set_value_no_signal(int(d["ancho"]))
		campo_alto.set_value_no_signal(int(d["alto"]))
		selector_script.base_nombre = elegido
		selector_script.poner(editor.doc.raiz_abs, editor.doc.zona, String(d["script"]), String(d["etiqueta"]))
	_llenando = false
	refrescar()


func _aplicar(cambio: Dictionary, nombre: String) -> void:
	if _llenando or elegido.is_empty() or editor.doc == null:
		return
	var actual := Disparadores3D.uno(editor.doc, elegido)
	var igual := true
	for k in cambio:
		igual = igual and actual.get(k) == cambio[k]
	if igual:
		return
	editor.ejecutar(Disparadores3D.Cambiar.new(elegido, cambio, nombre))
	llenar()


func elegir(nombre: String) -> void:
	elegido = nombre
	llenar()


## Pone un disparador en la casilla y lo elige (su script: «Nueva etiqueta» o una del .pks).
func anadir(c: Vector2i) -> String:
	if editor.doc == null:
		return ""
	if not Disparadores3D.en_casilla(editor.doc, c).is_empty():
		editor.avisar("Ya hay un disparador en (%d, %d)." % [c.x, c.y], true)
		return ""
	var cmd := Disparadores3D.Crear.new(Disparadores3D.nuevo(c))
	if not editor.ejecutar(cmd):
		return ""
	elegir(cmd.creado)
	return cmd.creado


func borrar() -> bool:
	if elegido.is_empty():
		return false
	var n := elegido
	elegido = ""
	return editor.ejecutar(Disparadores3D.Borrar.new(n))


func _al_trazo(fase: int, c: Vector2i) -> void:
	if not activo() or editor.doc == null:
		return
	match fase:
		0:
			var n := Disparadores3D.en_casilla(editor.doc, c)
			if n.is_empty():
				casilla_libre = c
				_arrastrando = false
				elegir("")
			else:
				_arrastrando = true
				elegir(n)
		2:
			if _arrastrando:
				_arrastrando = false
				var d := Disparadores3D.uno(editor.doc, elegido)
				if not d.is_empty() and d["casilla"] != c:
					editor.ejecutar(Disparadores3D.Cambiar.new(elegido, {"casilla": c}, "Mover disparador"))


## Las cajas magenta de los disparadores (la elegida, más alta).
func refrescar() -> void:
	if editor == null or editor.doc == null:
		if _cajas != null:
			_cajas.mesh = null
		return
	var im := ImmediateMesh.new()
	var hay := false
	for d in Disparadores3D.lista(editor.doc):
		var o: Vector2i = d["casilla"]
		var y := editor.doc.terreno.altura_en(Terreno3D.centro_casilla(o)) + 0.5
		var h := 10.0 if d["nombre"] == elegido else 4.0
		var x0 := o.x * 16.0 + 2.0
		var z0 := o.y * 16.0 + 2.0
		var x1 := (o.x + int(d["ancho"])) * 16.0 - 2.0
		var z1 := (o.y + int(d["alto"])) * 16.0 - 2.0
		var b := [Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1)]
		if not hay:
			im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
			hay = true
		for v in [b[0], b[1], b[2], b[0], b[2], b[3]]:
			im.surface_add_vertex(v)
		for i in 4:
			var a: Vector3 = b[i]
			var e: Vector3 = b[(i + 1) % 4]
			for v in [a, e, e + Vector3(0, h, 0), a, e + Vector3(0, h, 0), a + Vector3(0, h, 0)]:
				im.surface_add_vertex(v)
	if hay:
		im.surface_end()
	_cajas.mesh = im if hay else null
