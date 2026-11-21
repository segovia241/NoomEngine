extends Node
## Estilo de la app Nova (docs/ESTILO_NOVA.md):
##   - project.godot usa el tema de Nova (gui/theme/custom) y es el tema de proyecto efectivo;
##   - el tema cubre todos los tipos de control que usa la app y tiene todas las variantes de
##     NovaEstilo.VARIANTES, con su tipo base;
##   - la pantalla de inicio, cada pestaña (también las ocultas de batalla), el muestrario y los
##     componentes: ningún Control lleva un `theme` propio suelto, toda variante usada existe en el
##     tema, ningún botón/campo/lista/panel dibuja un StyleBox del tema por defecto de Godot y las
##     etiquetas sin override toman el color del tema de Nova.
##   godot --headless --path . res://tests/test_nova_theme.tscn
var fails := 0
var tema: Theme
var defecto: Theme
## Problemas encontrados por pantalla (se resumen para no inundar la salida).
var problemas: Array[String] = []

## Tipo → StyleBoxes que tiene que definir el tema de Nova.
const CUBIERTOS := {
	&"Button": ["normal", "hover", "pressed", "disabled", "focus"],
	&"MenuButton": ["normal", "hover", "pressed", "disabled", "focus"],
	&"OptionButton": ["normal", "hover", "pressed", "disabled", "focus"],
	&"CheckBox": ["normal", "hover", "pressed", "disabled", "focus"],
	&"CheckButton": ["normal", "hover", "pressed", "disabled", "focus"],
	&"ColorPickerButton": ["normal", "hover", "pressed", "disabled", "focus"],
	&"LinkButton": ["focus"],
	&"LineEdit": ["normal", "focus", "read_only"],
	&"TextEdit": ["normal", "focus", "read_only"],
	&"SpinBox": ["up_background", "down_background"],
	&"ItemList": ["panel", "selected", "hovered", "cursor"],
	&"Tree": ["panel", "selected", "hovered", "cursor", "title_button_normal"],
	&"TabBar": ["tab_selected", "tab_hovered", "tab_unselected", "tab_focus"],
	&"TabContainer": ["tab_selected", "tab_hovered", "tab_unselected", "panel"],
	&"HScrollBar": ["scroll", "grabber", "grabber_highlight", "grabber_pressed"],
	&"VScrollBar": ["scroll", "grabber", "grabber_highlight", "grabber_pressed"],
	&"ScrollContainer": ["panel"],
	&"Panel": ["panel"],
	&"PanelContainer": ["panel"],
	&"ProgressBar": ["background", "fill"],
	&"HSlider": ["slider", "grabber_area"],
	&"HSeparator": ["separator"],
	&"VSeparator": ["separator"],
	&"HSplitContainer": ["split_bar_background"],
	&"Window": ["embedded_border"],
	&"AcceptDialog": ["panel"],
	&"PopupMenu": ["panel", "hover", "separator"],
	&"PopupPanel": ["panel"],
	&"TooltipPanel": ["panel"],
	&"RichTextLabel": ["normal"],
	&"Label": ["normal"],
}
## StyleBox que se mira en cada control según su clase (el primero que exista de la lista).
const MIRAR := {
	&"Button": "normal", &"OptionButton": "normal", &"MenuButton": "normal",
	&"CheckBox": "hover", &"CheckButton": "hover", &"ColorPickerButton": "normal",
	&"LineEdit": "normal", &"TextEdit": "normal", &"CodeEdit": "normal",
	&"ItemList": "selected", &"Tree": "selected", &"TabBar": "tab_selected",
	&"TabContainer": "panel", &"HScrollBar": "grabber", &"VScrollBar": "grabber",
	&"Panel": "panel", &"PanelContainer": "panel", &"ProgressBar": "background",
	&"HSlider": "slider", &"VSlider": "slider", &"HSeparator": "separator",
	&"VSeparator": "separator",
}


func check(c: bool, label: String) -> void:
	print(("  OK   " if c else "  FAIL ") + label)
	if not c:
		fails += 1


func _ready() -> void:
	defecto = ThemeDB.get_default_theme()
	var ruta := str(ProjectSettings.get_setting("gui/theme/custom", ""))
	check(ruta == NovaEstilo.TEMA, "project.godot usa el tema de Nova (%s)" % ruta)
	tema = NovaEstilo.tema()
	check(tema != null and ThemeDB.get_project_theme() == tema, "es el tema de proyecto efectivo")
	if tema == null:
		_fin()
		return
	check(tema.default_font != null and tema.default_font.resource_path == NovaEstilo.FUENTE,
		"fuente de Nova (%s)" % (tema.default_font.resource_path if tema.default_font else "ninguna"))

	# Cobertura de tipos.
	var faltan: Array[String] = []
	for tipo in CUBIERTOS:
		for sb in CUBIERTOS[tipo]:
			if not tema.has_stylebox(sb, tipo):
				faltan.append("%s/%s" % [tipo, sb])
	for c in [["Label", "font_color"], ["LineEdit", "font_placeholder_color"], ["TabBar", "font_selected_color"],
			["PopupMenu", "font_hover_color"], ["TooltipLabel", "font_color"], ["Tree", "font_selected_color"]]:
		if not tema.has_color(c[1], c[0]):
			faltan.append("%s/%s" % c)
	for i in [["CheckBox", "checked"], ["CheckBox", "unchecked"], ["CheckButton", "checked"],
			["OptionButton", "arrow"], ["HSlider", "grabber"], ["Tree", "arrow"], ["PopupMenu", "radio_checked"]]:
		if not tema.has_icon(i[1], i[0]):
			faltan.append("%s/%s" % i)
	check(faltan.is_empty(), "el tema cubre todos los controles de la app %s" % ("" if faltan.is_empty() else str(faltan)))

	# Variantes declaradas.
	var mal: Array[String] = []
	for v in NovaEstilo.VARIANTES:
		var base: StringName = NovaEstilo.VARIANTES[v]
		if tema.get_type_variation_base(v) != base:
			mal.append("%s (base %s, esperaba %s)" % [v, tema.get_type_variation_base(v), base])
		elif _items(v) == 0:
			mal.append("%s (vacía)" % v)
	check(mal.is_empty(), "las %d variantes existen con su tipo base %s" % [NovaEstilo.VARIANTES.size(), "" if mal.is_empty() else str(mal)])
	var en_tema := Array(tema.get_type_variation_list(&"Button")) + Array(tema.get_type_variation_list(&"Label"))
	var sin_declarar := en_tema.filter(func(v: StringName) -> bool: return not NovaEstilo.VARIANTES.has(v))
	check(sin_declarar.is_empty(), "todas las variantes del tema están en NovaEstilo.VARIANTES %s" % ("" if sin_declarar.is_empty() else str(sin_declarar)))

	# Pantalla de inicio.
	var titulo: Control = load("res://main/Title/Main.tscn").instantiate()
	add_child(titulo)
	await _frames(3)
	_revisar("pantalla de inicio", titulo)
	titulo.queue_free()
	await _frames(2)

	# Cada pestaña (las ocultas de batalla también).
	var tool: Control = load("res://main/Tool/Tool.tscn").instantiate()
	add_child(tool)
	await _frames(2)
	for i in tool.tools.size():
		tool.open_tool(i)
		await _frames(4)
		var inst: Control = tool.tool_instances[i]
		check(inst != null, "abre la pestaña %s" % tool.tools[i].title)
		if inst:
			_revisar("pestaña " + tool.tools[i].title, inst)
	_revisar("barra superior", tool.get_node("VBoxContainer/Panel"))
	check((tool.get_node("VBoxContainer/Panel") as Panel).theme_type_variation == NovaEstilo.BARRA_SUPERIOR,
		"la barra superior usa BarraSuperior")
	var runner := ProjectRunner.find(get_tree())
	check(runner != null and runner.button.theme_type_variation == NovaEstilo.BOTON_PRIMARIO, "Run es BotonPrimario")
	tool.queue_free()
	await _frames(2)

	# Muestrario y componentes.
	var muestra: Control = preload("res://main/components/muestrario.gd").new()
	add_child(muestra)
	await _frames(2)
	_revisar("muestrario", muestra)
	var barra := NovaBarraHerramientas.new()
	var b := barra.boton("Guardar", "", Callable(), NovaEstilo.BOTON_PRIMARIO)
	barra.separador()
	var fila := NovaFilaCampo.crear("Nombre", LineEdit.new())
	muestra.add_child(barra)
	muestra.add_child(fila)
	await _frames(1)
	check(barra.theme_type_variation == NovaEstilo.BARRA_HERRAMIENTAS and b.get_parent() == barra.fila
		and b.theme_type_variation == NovaEstilo.BOTON_PRIMARIO, "NovaBarraHerramientas")
	check(fila.etiqueta.theme_type_variation == NovaEstilo.TEXTO_SECUNDARIO
		and fila.control.size_flags_horizontal == Control.SIZE_EXPAND_FILL, "NovaFilaCampo")
	_revisar("componentes", muestra)
	muestra.queue_free()

	if not problemas.is_empty():
		print("  Detalle:")
		for p in problemas.slice(0, 40):
			print("    - " + p)
	_fin()


func _fin() -> void:
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if fails == 0 else "FALLA", fails])
	get_tree().quit(0 if fails == 0 else 1)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _items(tipo: StringName) -> int:
	var n := 0
	for dt in Theme.DATA_TYPE_MAX:
		n += tema.get_theme_item_list(dt, tipo).size()
	return n


## Recorre todos los Control (también los internos: el LineEdit del SpinBox, las barras de los
## árboles, el contenido de los diálogos...) y cuenta lo que no va con el tema de Nova.
func _revisar(donde: String, raiz: Node) -> void:
	var antes := problemas.size()
	var n := [0]
	_recorrer(raiz, false, n)
	var nuevos := problemas.size() - antes
	check(nuevos == 0, "%s: %d controles con el estilo de Nova%s" % [donde, n[0], "" if nuevos == 0 else " (%d problemas)" % nuevos])


func _recorrer(nodo: Node, interno: bool, n: Array) -> void:
	var visibles := nodo.get_children(false)
	for hijo in nodo.get_children(true):
		var es_interno := interno or not visibles.has(hijo)
		if hijo is Control:
			n[0] += 1
			_revisar_control(hijo, es_interno)
		_recorrer(hijo, es_interno, n)


func _revisar_control(c: Control, interno: bool) -> void:
	var ruta := "%s (%s)" % [c.name, c.get_class()]
	if c.theme != null:
		problemas.append("%s lleva un theme propio (%s): usa una variante" % [ruta, c.theme.resource_path])
	if not interno and c.theme_type_variation != &"" and tema.get_type_variation_base(c.theme_type_variation) == &"":
		problemas.append("%s usa la variante «%s», que no está en el tema" % [ruta, c.theme_type_variation])
	var clase := StringName(c.get_class())
	if MIRAR.has(clase):
		var item: String = MIRAR[clase]
		if not c.has_theme_stylebox_override(item):
			var sb := c.get_theme_stylebox(item)
			if sb != null and sb == defecto.get_stylebox(item, clase):
				problemas.append("%s dibuja el StyleBox «%s» por defecto de Godot" % [ruta, item])
	if c is Label and not c.has_theme_color_override("font_color"):
		var tipo := c.theme_type_variation if c.theme_type_variation != &"" and tema.has_color(&"font_color", c.theme_type_variation) else &"Label"
		if interno and not tema.has_color(&"font_color", tipo):
			return
		var esperado := tema.get_color(&"font_color", tipo)
		if c.get_theme_color(&"font_color") != esperado and c.get_theme_color(&"font_color") == defecto.get_color(&"font_color", &"Label"):
			problemas.append("%s tiene el color de texto por defecto de Godot" % ruta)
