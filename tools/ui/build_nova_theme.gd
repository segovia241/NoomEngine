extends SceneTree
## Genera el tema global de la app Nova, themes/nova_theme.tres (docs/ESTILO_NOVA.md):
##   timeout 300 godot --headless --path . --script res://tools/ui/build_nova_theme.gd
## La paleta y los nombres de las variantes están en main/components/nova_estilo.gd. El tema se
## cambia aquí (o en la paleta) y se regenera; no edites el .tres a mano, se sobrescribe.
## Cubre todos los tipos de control que usa la app (botones, campos, listas, árboles, pestañas,
## barras de desplazamiento, ventanas y diálogos, menús emergentes, tooltips...) con estados
## normal / hover / pulsado / foco / desactivado, y las variantes (BotonPrimario, Titulo...).

const E := preload("res://main/components/nova_estilo.gd")
const SALIDA := "res://themes/nova_theme.tres"

var t := Theme.new()


func _initialize() -> void:
	var font := load(E.FUENTE) as Font
	t.default_font = font
	t.default_font_size = E.TAM_TEXTO
	_botones()
	_casillas()
	_campos()
	_listas()
	_pestanas()
	_desplazamiento()
	_paneles()
	_textos()
	_ventanas()
	_menus()
	_otros()
	_variantes_botones()
	_variantes_textos()
	_variantes_paneles()
	var err := ResourceSaver.save(t, SALIDA)
	print("Tema de Nova guardado en %s (%s)" % [SALIDA, error_string(err)])
	quit(0 if err == OK else 1)


# --- Utilidades -----------------------------------------------------------------------------

static func caja(bg: Color, borde := Color.TRANSPARENT, ancho := 0, radio := E.RADIO,
		mh := 12.0, mv := 8.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = borde
	s.set_border_width_all(ancho)
	s.set_corner_radius_all(radio)
	s.content_margin_left = mh
	s.content_margin_right = mh
	s.content_margin_top = mv
	s.content_margin_bottom = mv
	s.anti_aliasing = true
	return s


## Contorno de foco: se dibuja encima del estado normal, sin fondo.
static func foco(radio := E.RADIO) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.draw_center = false
	s.border_color = E.ACENTO_CLARO
	s.set_border_width_all(2)
	s.set_corner_radius_all(radio + 1)
	s.set_expand_margin_all(1)
	return s


static func vacio(mh := 0.0, mv := 0.0) -> StyleBoxEmpty:
	var s := StyleBoxEmpty.new()
	s.content_margin_left = mh
	s.content_margin_right = mh
	s.content_margin_top = mv
	s.content_margin_bottom = mv
	return s


static func linea(color: Color, grosor: int, vertical: bool) -> StyleBoxLine:
	var s := StyleBoxLine.new()
	s.color = color
	s.thickness = grosor
	s.vertical = vertical
	return s


## Icono a partir de un SVG (se guarda dentro del tema).
static func icono(svg: String) -> ImageTexture:
	var img := Image.new()
	img.load_svg_from_string(svg, 1.0)
	return ImageTexture.create_from_image(img)


static func hex(c: Color) -> String:
	return "#" + c.to_html(false)


func estilos(tipo: StringName, mapa: Dictionary) -> void:
	for k in mapa:
		t.set_stylebox(k, tipo, mapa[k])


func colores(tipo: StringName, mapa: Dictionary) -> void:
	for k in mapa:
		t.set_color(k, tipo, mapa[k])


func constantes(tipo: StringName, mapa: Dictionary) -> void:
	for k in mapa:
		t.set_constant(k, tipo, mapa[k])


func iconos(tipo: StringName, mapa: Dictionary) -> void:
	for k in mapa:
		t.set_icon(k, tipo, mapa[k])


func variante(nombre: StringName, base: StringName) -> void:
	t.set_type_variation(nombre, base)


## Colores de texto de un botón: normal, hover/pulsado y desactivado.
func colores_boton(tipo: StringName, normal: Color, activo: Color, desactivado := E.TEXTO_DESACTIVADO) -> void:
	var m := {
		"font_color": normal, "font_hover_color": activo, "font_pressed_color": activo,
		"font_hover_pressed_color": activo, "font_focus_color": normal,
		"font_disabled_color": desactivado,
	}
	if tipo in [&"Button", &"BotonPrimario", &"BotonSecundario", &"BotonPeligro", &"BotonPlano", &"BotonIcono", &"BotonTarjeta"]:
		m.merge({"icon_normal_color": normal, "icon_hover_color": activo, "icon_pressed_color": activo,
			"icon_hover_pressed_color": activo, "icon_focus_color": normal, "icon_disabled_color": desactivado})
	colores(tipo, m)


# --- Botones --------------------------------------------------------------------------------

func _boton_base() -> Dictionary:
	return {
		"normal": caja(E.SUPERFICIE_2, E.BORDE_2, 1, E.RADIO_PEQUENO, 12, 6),
		"hover": caja(E.SUPERFICIE_3, E.BORDE_HOVER, 1, E.RADIO_PEQUENO, 12, 6),
		"pressed": caja(E.ACENTO_FONDO, E.ACENTO_OSCURO, 1, E.RADIO_PEQUENO, 12, 6),
		"hover_pressed": caja(E.ACENTO_FONDO, E.ACENTO_CLARO, 1, E.RADIO_PEQUENO, 12, 6),
		"disabled": caja(E.SUPERFICIE, E.BORDE, 1, E.RADIO_PEQUENO, 12, 6),
		"focus": foco(E.RADIO_PEQUENO),
	}


func _botones() -> void:
	var base := _boton_base()
	estilos(&"Button", base)
	colores_boton(&"Button", E.TEXTO, Color.WHITE)
	constantes(&"Button", {"h_separation": 8, "outline_size": 0})
	estilos(&"MenuButton", {
		"normal": caja(Color.TRANSPARENT, Color.TRANSPARENT, 0, E.RADIO_PEQUENO, 12, 6),
		"hover": base["hover"], "pressed": base["pressed"], "disabled": vacio(12, 6),
		"focus": foco(E.RADIO_PEQUENO),
	})
	colores_boton(&"MenuButton", E.TEXTO, Color.WHITE)
	var opt := base.duplicate()
	for k in ["normal", "hover", "pressed", "disabled"]:
		var s: StyleBoxFlat = (opt[k] as StyleBoxFlat).duplicate()
		s.content_margin_right = 30
		opt[k] = s
		var m: StyleBoxFlat = s.duplicate()
		m.content_margin_right = 12
		m.content_margin_left = 30
		opt[k + "_mirrored"] = m
	opt.erase("hover_pressed")
	estilos(&"OptionButton", opt)
	colores_boton(&"OptionButton", E.TEXTO, Color.WHITE)
	constantes(&"OptionButton", {"arrow_margin": 10, "h_separation": 8, "modulate_arrow": 1})
	iconos(&"OptionButton", {"arrow": icono(_svg_flecha_abajo(E.TEXTO_2))})
	estilos(&"ColorPickerButton", base)
	colores_boton(&"ColorPickerButton", E.TEXTO, Color.WHITE)
	estilos(&"LinkButton", {"focus": foco(2)})
	colores(&"LinkButton", {"font_color": E.ACENTO_CLARO, "font_hover_color": Color("ff5c74"),
		"font_pressed_color": E.ACENTO, "font_focus_color": E.ACENTO_CLARO})


func _variantes_botones() -> void:
	variante(E.BOTON_PRIMARIO, &"Button")
	estilos(E.BOTON_PRIMARIO, {
		"normal": caja(E.ACENTO_OSCURO, Color.TRANSPARENT, 0, E.RADIO, 16, 10),
		"hover": caja(E.ACENTO_CLARO, Color.TRANSPARENT, 0, E.RADIO, 16, 10),
		"pressed": caja(E.ACENTO, Color.TRANSPARENT, 0, E.RADIO, 16, 10),
		"hover_pressed": caja(E.ACENTO_CLARO, Color.TRANSPARENT, 0, E.RADIO, 16, 10),
		"disabled": caja(Color("4a1520"), Color.TRANSPARENT, 0, E.RADIO, 16, 10),
		"focus": foco(E.RADIO),
	})
	colores_boton(E.BOTON_PRIMARIO, Color.WHITE, Color.WHITE, Color(1, 1, 1, 0.45))

	variante(E.BOTON_SECUNDARIO, &"Button")
	estilos(E.BOTON_SECUNDARIO, {
		"normal": caja(Color("110f14"), E.ACENTO, 2, E.RADIO, 16, 10),
		"hover": caja(Color("1d1419"), E.ACENTO_CLARO, 2, E.RADIO, 16, 10),
		"pressed": caja(E.ACENTO_FONDO, E.ACENTO_CLARO, 2, E.RADIO, 16, 10),
		"hover_pressed": caja(E.ACENTO_FONDO, E.ACENTO_CLARO, 2, E.RADIO, 16, 10),
		"disabled": caja(E.SUPERFICIE, Color("4a1520"), 2, E.RADIO, 16, 10),
		"focus": foco(E.RADIO),
	})
	colores_boton(E.BOTON_SECUNDARIO, E.TEXTO, Color.WHITE)

	variante(E.BOTON_PELIGRO, &"Button")
	var rojo := Color("e5484d")
	estilos(E.BOTON_PELIGRO, {
		"normal": caja(Color("2b1012"), Color("6e2328"), 1, E.RADIO_PEQUENO, 12, 6),
		"hover": caja(Color("4a1418"), rojo, 1, E.RADIO_PEQUENO, 12, 6),
		"pressed": caja(Color("641a1f"), rojo, 1, E.RADIO_PEQUENO, 12, 6),
		"hover_pressed": caja(Color("641a1f"), rojo, 1, E.RADIO_PEQUENO, 12, 6),
		"disabled": caja(E.SUPERFICIE, E.BORDE, 1, E.RADIO_PEQUENO, 12, 6),
		"focus": foco(E.RADIO_PEQUENO),
	})
	colores_boton(E.BOTON_PELIGRO, Color("ffb3b3"), Color.WHITE)

	variante(E.BOTON_PLANO, &"Button")
	estilos(E.BOTON_PLANO, {
		"normal": caja(Color.TRANSPARENT, Color.TRANSPARENT, 0, E.RADIO_PEQUENO, 10, 6),
		"hover": caja(E.SUPERFICIE_3, Color.TRANSPARENT, 0, E.RADIO_PEQUENO, 10, 6),
		"pressed": caja(E.ACENTO_FONDO, Color.TRANSPARENT, 0, E.RADIO_PEQUENO, 10, 6),
		"hover_pressed": caja(E.ACENTO_FONDO, Color.TRANSPARENT, 0, E.RADIO_PEQUENO, 10, 6),
		"disabled": caja(Color.TRANSPARENT, Color.TRANSPARENT, 0, E.RADIO_PEQUENO, 10, 6),
		"focus": foco(E.RADIO_PEQUENO),
	})
	colores_boton(E.BOTON_PLANO, E.TEXTO_2, Color.WHITE)

	# Botón cuadrado de icono (+, papelera...): como button_ui de antes.
	variante(E.BOTON_ICONO, &"Button")
	estilos(E.BOTON_ICONO, {
		"normal": caja(E.FONDO, E.BORDE_2, 2, E.RADIO, 8, 8),
		"hover": caja(E.SUPERFICIE_3, E.BORDE_HOVER, 2, E.RADIO, 8, 8),
		"pressed": caja(E.ACENTO_FONDO, E.ACENTO, 2, E.RADIO, 8, 8),
		"hover_pressed": caja(E.ACENTO_FONDO, E.ACENTO_CLARO, 2, E.RADIO, 8, 8),
		"disabled": caja(E.FONDO, E.BORDE, 2, E.RADIO, 8, 8),
		"focus": foco(E.RADIO),
	})
	colores_boton(E.BOTON_ICONO, E.TEXTO, Color.WHITE)

	# Tarjeta pulsable (proyectos recientes, opciones de layout y de mapa).
	variante(E.BOTON_TARJETA, &"Button")
	var sel := caja(Color("2a0616"), Color("d70629"), 4, E.RADIO, 8, 8)
	estilos(E.BOTON_TARJETA, {
		"normal": caja(Color("0d0f11"), Color("1a1b1d"), 4, E.RADIO, 8, 8),
		"hover": caja(Color("1a0b10"), Color("8a0a20"), 4, E.RADIO, 8, 8),
		"pressed": sel,
		"hover_pressed": sel,
		"disabled": caja(Color("0d0f11"), Color("1a1b1d"), 4, E.RADIO, 8, 8),
		"focus": caja(Color.TRANSPARENT, Color("d70629"), 4, E.RADIO, 8, 8),
	})
	(t.get_stylebox(&"focus", E.BOTON_TARJETA) as StyleBoxFlat).draw_center = false
	colores_boton(E.BOTON_TARJETA, E.TEXTO, Color.WHITE)


# --- Casillas e interruptores ---------------------------------------------------------------

func _svg_casilla(marcada: bool, apagada: bool, redonda: bool) -> String:
	var fondo := E.ACENTO if marcada else E.SUPERFICIE_2
	var borde := E.ACENTO_CLARO if marcada else E.BORDE_HOVER
	var marca := Color.WHITE
	if apagada:
		fondo = Color("3a1a20") if marcada else E.SUPERFICIE
		borde = fondo if marcada else E.BORDE_2
		marca = E.TEXTO_DESACTIVADO
	var forma := ""
	if redonda:
		forma = "<circle cx='9' cy='9' r='7.5' fill='%s' stroke='%s' stroke-width='1.5'/>" % [hex(fondo), hex(borde)]
		if marcada:
			forma += "<circle cx='9' cy='9' r='3.2' fill='%s'/>" % hex(marca)
	else:
		forma = "<rect x='1.25' y='1.25' width='15.5' height='15.5' rx='4' fill='%s' stroke='%s' stroke-width='1.5'/>" % [hex(fondo), hex(borde)]
		if marcada:
			forma += "<path d='M5 9.3l2.6 2.6L13 6.4' fill='none' stroke='%s' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'/>" % hex(marca)
	return "<svg xmlns='http://www.w3.org/2000/svg' width='18' height='18'>%s</svg>" % forma


func _svg_interruptor(on: bool, apagado: bool, espejo := false) -> String:
	var fondo := E.ACENTO if on else E.SUPERFICIE_3
	var bola := Color.WHITE if on else E.TEXTO_2
	if apagado:
		fondo = Color("3a1a20") if on else E.SUPERFICIE
		bola = E.TEXTO_DESACTIVADO
	var derecha := on != espejo
	var cx := 25.0 if derecha else 11.0
	return ("<svg xmlns='http://www.w3.org/2000/svg' width='36' height='22'>"
		+ "<rect x='1' y='2' width='34' height='18' rx='9' fill='%s' stroke='%s' stroke-width='1'/>" % [hex(fondo), hex(E.BORDE_HOVER if not on else fondo)]
		+ "<circle cx='%s' cy='11' r='6.5' fill='%s'/></svg>" % [cx, hex(bola)])


func _svg_flecha_abajo(c: Color) -> String:
	return ("<svg xmlns='http://www.w3.org/2000/svg' width='14' height='14'>"
		+ "<path d='M3 5l4 4 4-4' fill='none' stroke='%s' stroke-width='1.8' stroke-linecap='round' stroke-linejoin='round'/></svg>" % hex(c))


func _svg_flecha_derecha(c: Color) -> String:
	return ("<svg xmlns='http://www.w3.org/2000/svg' width='14' height='14'>"
		+ "<path d='M5 3l4 4-4 4' fill='none' stroke='%s' stroke-width='1.8' stroke-linecap='round' stroke-linejoin='round'/></svg>" % hex(c))


func _svg_flecha_izquierda(c: Color) -> String:
	return ("<svg xmlns='http://www.w3.org/2000/svg' width='14' height='14'>"
		+ "<path d='M9 3L5 7l4 4' fill='none' stroke='%s' stroke-width='1.8' stroke-linecap='round' stroke-linejoin='round'/></svg>" % hex(c))


func _svg_flecha_arriba(c: Color) -> String:
	return ("<svg xmlns='http://www.w3.org/2000/svg' width='14' height='14'>"
		+ "<path d='M3 9l4-4 4 4' fill='none' stroke='%s' stroke-width='1.8' stroke-linecap='round' stroke-linejoin='round'/></svg>" % hex(c))


func _svg_tirador(c: Color, borde: Color) -> String:
	return ("<svg xmlns='http://www.w3.org/2000/svg' width='16' height='16'>"
		+ "<circle cx='8' cy='8' r='6.5' fill='%s' stroke='%s' stroke-width='2'/></svg>" % [hex(c), hex(borde)])


func _casillas() -> void:
	for tipo in [&"CheckBox", &"CheckButton"]:
		var hover := caja(E.SUPERFICIE_3, Color.TRANSPARENT, 0, E.RADIO_PEQUENO, 6, 4)
		estilos(tipo, {
			"normal": vacio(6, 4), "pressed": vacio(6, 4), "disabled": vacio(6, 4),
			"hover": hover, "hover_pressed": hover, "focus": foco(E.RADIO_PEQUENO),
		})
		colores(tipo, {"font_color": E.TEXTO, "font_pressed_color": E.TEXTO, "font_hover_color": Color.WHITE,
			"font_hover_pressed_color": Color.WHITE, "font_focus_color": E.TEXTO,
			"font_disabled_color": E.TEXTO_DESACTIVADO})
		constantes(tipo, {"h_separation": 8})
	iconos(&"CheckBox", {
		"checked": icono(_svg_casilla(true, false, false)),
		"unchecked": icono(_svg_casilla(false, false, false)),
		"checked_disabled": icono(_svg_casilla(true, true, false)),
		"unchecked_disabled": icono(_svg_casilla(false, true, false)),
		"radio_checked": icono(_svg_casilla(true, false, true)),
		"radio_unchecked": icono(_svg_casilla(false, false, true)),
		"radio_checked_disabled": icono(_svg_casilla(true, true, true)),
		"radio_unchecked_disabled": icono(_svg_casilla(false, true, true)),
	})
	colores(&"CheckBox", {"checkbox_checked_color": Color.WHITE, "checkbox_unchecked_color": Color.WHITE})
	iconos(&"CheckButton", {
		"checked": icono(_svg_interruptor(true, false)),
		"unchecked": icono(_svg_interruptor(false, false)),
		"checked_disabled": icono(_svg_interruptor(true, true)),
		"unchecked_disabled": icono(_svg_interruptor(false, true)),
		"checked_mirrored": icono(_svg_interruptor(true, false, true)),
		"unchecked_mirrored": icono(_svg_interruptor(false, false, true)),
		"checked_disabled_mirrored": icono(_svg_interruptor(true, true, true)),
		"unchecked_disabled_mirrored": icono(_svg_interruptor(false, true, true)),
	})
	colores(&"CheckButton", {"button_checked_color": Color.WHITE, "button_unchecked_color": Color.WHITE})
	# Las casillas de los menús emergentes, iguales.
	iconos(&"PopupMenu", {
		"checked": icono(_svg_casilla(true, false, false)),
		"unchecked": icono(_svg_casilla(false, false, false)),
		"checked_disabled": icono(_svg_casilla(true, true, false)),
		"unchecked_disabled": icono(_svg_casilla(false, true, false)),
		"radio_checked": icono(_svg_casilla(true, false, true)),
		"radio_unchecked": icono(_svg_casilla(false, false, true)),
		"radio_checked_disabled": icono(_svg_casilla(true, true, true)),
		"radio_unchecked_disabled": icono(_svg_casilla(false, true, true)),
		"submenu": icono(_svg_flecha_derecha(E.TEXTO_2)),
		"submenu_mirrored": icono(_svg_flecha_izquierda(E.TEXTO_2)),
	})
	iconos(&"Tree", {
		"checked": icono(_svg_casilla(true, false, false)),
		"unchecked": icono(_svg_casilla(false, false, false)),
		"checked_disabled": icono(_svg_casilla(true, true, false)),
		"unchecked_disabled": icono(_svg_casilla(false, true, false)),
		"arrow": icono(_svg_flecha_abajo(E.TEXTO_2)),
		"arrow_collapsed": icono(_svg_flecha_derecha(E.TEXTO_2)),
		"arrow_collapsed_mirrored": icono(_svg_flecha_izquierda(E.TEXTO_2)),
	})


# --- Campos ---------------------------------------------------------------------------------

func _campos() -> void:
	var campo := {
		"normal": caja(E.SUPERFICIE_2, E.BORDE_2, 1, E.RADIO_PEQUENO, 10, 6),
		"focus": caja(E.SUPERFICIE_2, E.ACENTO, 2, E.RADIO_PEQUENO, 10, 6),
		"read_only": caja(E.SUPERFICIE, E.BORDE, 1, E.RADIO_PEQUENO, 10, 6),
	}
	# El foco de LineEdit se dibuja encima del normal: solo borde.
	(campo["focus"] as StyleBoxFlat).draw_center = false
	estilos(&"LineEdit", campo)
	colores(&"LineEdit", {
		"font_color": E.TEXTO, "font_selected_color": Color.WHITE, "font_uneditable_color": E.TEXTO_3,
		"font_placeholder_color": E.TEXTO_3, "caret_color": E.ACENTO_CLARO,
		"selection_color": Color(E.ACENTO, 0.45), "clear_button_color": E.TEXTO_2,
		"clear_button_color_pressed": E.ACENTO_CLARO,
	})
	constantes(&"LineEdit", {"caret_width": 2, "minimum_character_width": 4})
	estilos(&"TextEdit", {
		"normal": caja(E.SUPERFICIE_2, E.BORDE_2, 1, E.RADIO_PEQUENO, 10, 8),
		"focus": (campo["focus"] as StyleBoxFlat).duplicate(),
		"read_only": caja(E.SUPERFICIE, E.BORDE, 1, E.RADIO_PEQUENO, 10, 8),
	})
	colores(&"TextEdit", {
		"background_color": Color.TRANSPARENT, "font_color": E.TEXTO, "font_selected_color": Color.WHITE,
		"font_readonly_color": E.TEXTO_2, "font_placeholder_color": E.TEXTO_3,
		"selection_color": Color(E.ACENTO, 0.45), "current_line_color": Color(1, 1, 1, 0.04),
		"caret_color": E.ACENTO_CLARO, "word_highlighted_color": Color(E.ACENTO, 0.2),
		"search_result_color": Color(E.AVISO, 0.25), "search_result_border_color": Color(E.AVISO, 0.6),
	})
	estilos(&"CodeEdit", {
		"normal": caja(E.HUNDIDO, E.BORDE, 1, E.RADIO_PEQUENO, 10, 8),
		"focus": (campo["focus"] as StyleBoxFlat).duplicate(),
		"read_only": caja(E.HUNDIDO, E.BORDE, 1, E.RADIO_PEQUENO, 10, 8),
	})
	# SpinBox: el campo es un LineEdit (hereda); los botones arriba/abajo, a juego.
	var sb_btn := caja(E.SUPERFICIE_2, Color.TRANSPARENT, 0, 0, 4, 0)
	var sb_hover := caja(E.SUPERFICIE_3, Color.TRANSPARENT, 0, 0, 4, 0)
	var sb_press := caja(E.ACENTO_FONDO, Color.TRANSPARENT, 0, 0, 4, 0)
	estilos(&"SpinBox", {
		"up_background": sb_btn, "up_background_hovered": sb_hover, "up_background_pressed": sb_press,
		"up_background_disabled": sb_btn, "down_background": sb_btn, "down_background_hovered": sb_hover,
		"down_background_pressed": sb_press, "down_background_disabled": sb_btn,
		"field_and_buttons_separator": vacio(), "up_down_buttons_separator": vacio(),
	})
	iconos(&"SpinBox", {
		"up": icono(_svg_flecha_arriba(E.TEXTO_2)), "up_hover": icono(_svg_flecha_arriba(Color.WHITE)),
		"up_pressed": icono(_svg_flecha_arriba(E.ACENTO_CLARO)), "up_disabled": icono(_svg_flecha_arriba(E.TEXTO_DESACTIVADO)),
		"down": icono(_svg_flecha_abajo(E.TEXTO_2)), "down_hover": icono(_svg_flecha_abajo(Color.WHITE)),
		"down_pressed": icono(_svg_flecha_abajo(E.ACENTO_CLARO)), "down_disabled": icono(_svg_flecha_abajo(E.TEXTO_DESACTIVADO)),
	})
	constantes(&"SpinBox", {"buttons_width": 20, "field_and_buttons_separation": 2, "buttons_vertical_separation": 0})

	# Campo de formulario grande (como input_ui de antes).
	variante(E.CAMPO_TEXTO, &"LineEdit")
	var grande := caja(Color("13161b"), Color("232833"), 2, E.RADIO, 16, 12)
	var grande_foco := caja(Color("13161b"), E.ACENTO, 2, E.RADIO, 16, 12)
	grande_foco.draw_center = false
	estilos(E.CAMPO_TEXTO, {"normal": grande, "focus": grande_foco,
		"read_only": caja(Color("13161b"), Color("13161b"), 0, E.RADIO, 16, 12)})


# --- Listas y árboles -----------------------------------------------------------------------

func _listas() -> void:
	var sel := caja(E.ACENTO_SELECCION, Color.TRANSPARENT, 0, E.RADIO_PEQUENO, 6, 4)
	var sel_foco := caja(E.ACENTO_SELECCION, E.ACENTO_OSCURO, 1, E.RADIO_PEQUENO, 6, 4)
	var hover := caja(Color(1, 1, 1, 0.05), Color.TRANSPARENT, 0, E.RADIO_PEQUENO, 6, 4)
	var cursor := caja(Color.TRANSPARENT, E.ACENTO, 1, E.RADIO_PEQUENO, 6, 4)
	cursor.draw_center = false
	var cursor_off := cursor.duplicate()
	cursor_off.border_color = E.BORDE_HOVER
	var marco := caja(E.SUPERFICIE, E.BORDE, 1, E.RADIO, 6, 6)
	estilos(&"ItemList", {
		"panel": marco, "focus": vacio(), "hovered": hover, "selected": sel, "selected_focus": sel_foco,
		"hovered_selected": sel_foco, "hovered_selected_focus": sel_foco, "cursor": cursor,
		"cursor_unfocused": cursor_off,
	})
	colores(&"ItemList", {"font_color": E.TEXTO, "font_hovered_color": Color.WHITE,
		"font_selected_color": Color.WHITE, "font_hovered_selected_color": Color.WHITE,
		"guide_color": Color(1, 1, 1, 0.04)})
	constantes(&"ItemList", {"v_separation": 4, "h_separation": 8, "icon_margin": 6})
	estilos(&"Tree", {
		"panel": marco.duplicate(), "focus": vacio(), "hovered": hover.duplicate(),
		"hovered_dimmed": hover.duplicate(), "selected": sel.duplicate(), "selected_focus": sel_foco.duplicate(),
		"hovered_selected": sel_foco.duplicate(), "hovered_selected_focus": sel_foco.duplicate(),
		"cursor": cursor.duplicate(), "cursor_unfocused": cursor_off.duplicate(),
		"button_hover": hover.duplicate(), "button_pressed": sel.duplicate(),
		"title_button_normal": caja(E.SUPERFICIE_2, E.BORDE, 0, 0, 8, 6),
		"title_button_hover": caja(E.SUPERFICIE_3, E.BORDE, 0, 0, 8, 6),
		"title_button_pressed": caja(E.ACENTO_FONDO, E.BORDE, 0, 0, 8, 6),
		"custom_button": caja(E.SUPERFICIE_2, E.BORDE_2, 1, E.RADIO_PEQUENO, 6, 2),
		"custom_button_hover": caja(E.SUPERFICIE_3, E.BORDE_HOVER, 1, E.RADIO_PEQUENO, 6, 2),
		"custom_button_pressed": caja(E.ACENTO_FONDO, E.ACENTO, 1, E.RADIO_PEQUENO, 6, 2),
	})
	colores(&"Tree", {"font_color": E.TEXTO, "font_hovered_color": Color.WHITE,
		"font_hovered_dimmed_color": E.TEXTO, "font_selected_color": Color.WHITE,
		"font_hovered_selected_color": Color.WHITE, "font_disabled_color": E.TEXTO_DESACTIVADO,
		"title_button_color": E.TEXTO_2, "guide_color": Color(1, 1, 1, 0.04),
		"relationship_line_color": E.BORDE_2, "parent_hl_line_color": E.BORDE_HOVER,
		"children_hl_line_color": E.BORDE_2, "drop_position_color": E.ACENTO_CLARO,
		"custom_button_font_highlight": Color.WHITE})
	constantes(&"Tree", {"v_separation": 4, "h_separation": 6, "item_margin": 14,
		"inner_item_margin_left": 4, "inner_item_margin_right": 4, "draw_guides": 0,
		"draw_relationship_lines": 0, "scroll_border": 4})

	# Lista grande del editor de regiones (como list_ui de antes).
	variante(E.LISTA_GRANDE, &"ItemList")
	var gsel := caja(Color("600a19"), Color("bf0f2a"), 2, 16, 12, 6)
	estilos(E.LISTA_GRANDE, {"panel": vacio(), "selected": gsel, "selected_focus": gsel,
		"hovered_selected": gsel, "hovered_selected_focus": gsel,
		"hovered": caja(Color(1, 1, 1, 0.04), Color.TRANSPARENT, 0, 16, 12, 6)})
	colores(E.LISTA_GRANDE, {"font_color": Color(0.54, 0.54, 0.54), "font_hovered_color": Color.WHITE,
		"font_selected_color": Color.WHITE, "guide_color": Color.TRANSPARENT})
	constantes(E.LISTA_GRANDE, {"h_separation": 20, "v_separation": 24, "icon_margin": 4})
	t.set_font_size(&"font_size", E.LISTA_GRANDE, 20)


# --- Pestañas -------------------------------------------------------------------------------

func _pestanas() -> void:
	# TabBar: las pestañas grandes de Nova (barra superior y Maps), como tab_bar.tres de antes.
	var pest := func(bg: Color, borde: Color, inferior: int) -> StyleBoxFlat:
		var s := caja(bg, borde, 0, E.RADIO, 32, 14)
		s.border_width_left = 3 if inferior > 0 else 0
		s.border_width_right = 3 if inferior > 0 else 0
		s.border_width_top = 1 if inferior > 0 else 0
		s.border_width_bottom = inferior
		return s
	var seleccionada: StyleBoxFlat = pest.call(Color("2a0c12"), E.ACENTO_OSCURO, 6)
	var encima: StyleBoxFlat = pest.call(Color("1a0b10"), Color("6e0d1d"), 6)
	var normal: StyleBoxFlat = pest.call(Color.TRANSPARENT, Color.TRANSPARENT, 0)
	var foco_p := foco(E.RADIO)
	estilos(&"TabBar", {"tab_selected": seleccionada, "tab_hovered": encima, "tab_unselected": normal,
		"tab_disabled": normal.duplicate(), "tab_focus": foco_p,
		"button_pressed": caja(E.ACENTO_FONDO, Color.TRANSPARENT, 0, E.RADIO_PEQUENO, 4, 4),
		"button_highlight": caja(E.SUPERFICIE_3, Color.TRANSPARENT, 0, E.RADIO_PEQUENO, 4, 4)})
	colores(&"TabBar", {"font_selected_color": Color.WHITE, "font_hovered_color": Color.WHITE,
		"font_unselected_color": E.TEXTO_2, "font_disabled_color": E.TEXTO_DESACTIVADO,
		"icon_selected_color": Color.WHITE, "icon_hovered_color": Color.WHITE,
		"icon_unselected_color": E.TEXTO_2, "icon_disabled_color": E.TEXTO_DESACTIVADO,
		"drop_mark_color": E.ACENTO_CLARO})
	constantes(&"TabBar", {"h_separation": 16, "icon_max_width": 24})
	t.set_font_size(&"font_size", &"TabBar", 16)

	# Pestañas de sección más pequeñas (para barras dentro de una herramienta).
	variante(E.PESTANAS_SECCION, &"TabBar")
	estilos(E.PESTANAS_SECCION, {
		"tab_selected": _pestana_linea(E.ACENTO, Color("1a0b10")),
		"tab_hovered": _pestana_linea(E.BORDE_HOVER, E.SUPERFICIE_3),
		"tab_unselected": _pestana_linea(Color.TRANSPARENT, Color.TRANSPARENT),
		"tab_disabled": _pestana_linea(Color.TRANSPARENT, Color.TRANSPARENT),
		"tab_focus": foco(E.RADIO_PEQUENO),
	})
	constantes(E.PESTANAS_SECCION, {"h_separation": 8, "icon_max_width": 18})
	t.set_font_size(&"font_size", E.PESTANAS_SECCION, 15)

	# TabContainer (dentro de las herramientas): pestañas con subrayado rojo y panel de tarjeta.
	estilos(&"TabContainer", {
		"tab_selected": _pestana_linea(E.ACENTO, Color("1a0b10")),
		"tab_hovered": _pestana_linea(E.BORDE_HOVER, E.SUPERFICIE_3),
		"tab_unselected": _pestana_linea(Color.TRANSPARENT, Color.TRANSPARENT),
		"tab_disabled": _pestana_linea(Color.TRANSPARENT, Color.TRANSPARENT),
		"tab_focus": foco(E.RADIO_PEQUENO),
		"panel": caja(E.SUPERFICIE, E.BORDE, 1, E.RADIO, 10, 10),
		"tabbar_background": vacio(),
	})
	colores(&"TabContainer", {"font_selected_color": Color.WHITE, "font_hovered_color": Color.WHITE,
		"font_unselected_color": E.TEXTO_2, "font_disabled_color": E.TEXTO_DESACTIVADO,
		"icon_selected_color": Color.WHITE, "icon_hovered_color": Color.WHITE,
		"icon_unselected_color": E.TEXTO_2, "icon_disabled_color": E.TEXTO_DESACTIVADO,
		"drop_mark_color": E.ACENTO_CLARO})
	constantes(&"TabContainer", {"side_margin": 4, "icon_separation": 6})
	t.set_font_size(&"font_size", &"TabContainer", 15)


func _pestana_linea(linea_color: Color, bg: Color) -> StyleBoxFlat:
	var s := caja(bg, linea_color, 0, 0, 14, 6)
	s.border_width_bottom = 3
	s.corner_radius_top_left = E.RADIO_PEQUENO
	s.corner_radius_top_right = E.RADIO_PEQUENO
	return s


# --- Desplazamiento -------------------------------------------------------------------------

func _desplazamiento() -> void:
	for tipo in [&"HScrollBar", &"VScrollBar"]:
		var v: bool = tipo == &"VScrollBar"
		var pista := caja(Color(1, 1, 1, 0.02), Color.TRANSPARENT, 0, 4, 0, 0)
		var m := 4.0
		if v:
			pista.content_margin_left = m
			pista.content_margin_right = m
		else:
			pista.content_margin_top = m
			pista.content_margin_bottom = m
		var g := func(c: Color) -> StyleBoxFlat:
			var s := caja(c, Color.TRANSPARENT, 0, 4, 0, 0)
			if v:
				s.content_margin_left = 4
				s.content_margin_right = 4
			else:
				s.content_margin_top = 4
				s.content_margin_bottom = 4
			return s
		estilos(tipo, {"scroll": pista, "scroll_focus": pista.duplicate(),
			"grabber": g.call(Color("3a3f49")), "grabber_highlight": g.call(Color("5a606c")),
			"grabber_pressed": g.call(E.ACENTO)})
		var vac := ImageTexture.create_from_image(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8))
		iconos(tipo, {"increment": vac, "increment_highlight": vac, "increment_pressed": vac,
			"decrement": vac, "decrement_highlight": vac, "decrement_pressed": vac})
	estilos(&"ScrollContainer", {"panel": vacio(), "focus": vacio()})
	for tipo in [&"HSlider", &"VSlider"]:
		var v: bool = tipo == &"VSlider"
		var pista := caja(E.SUPERFICIE_3, Color.TRANSPARENT, 0, 3, 0, 0)
		var lleno := caja(E.ACENTO, Color.TRANSPARENT, 0, 3, 0, 0)
		for s in [pista, lleno]:
			if v:
				s.content_margin_left = 3
				s.content_margin_right = 3
			else:
				s.content_margin_top = 3
				s.content_margin_bottom = 3
		var lleno_h := lleno.duplicate()
		lleno_h.bg_color = E.ACENTO_CLARO
		estilos(tipo, {"slider": pista, "grabber_area": lleno, "grabber_area_highlight": lleno_h})
		iconos(tipo, {"grabber": icono(_svg_tirador(Color.WHITE, E.ACENTO)),
			"grabber_highlight": icono(_svg_tirador(Color.WHITE, E.ACENTO_CLARO)),
			"grabber_disabled": icono(_svg_tirador(E.TEXTO_DESACTIVADO, E.SUPERFICIE_3))})
	estilos(&"ProgressBar", {"background": caja(E.SUPERFICIE_2, E.BORDE, 1, E.RADIO_PEQUENO, 0, 2),
		"fill": caja(E.ACENTO, Color.TRANSPARENT, 0, E.RADIO_PEQUENO, 0, 2)})
	colores(&"ProgressBar", {"font_color": E.TEXTO, "font_outline_color": Color(0, 0, 0, 0.6)})
	constantes(&"ProgressBar", {"outline_size": 2})
	t.set_font_size(&"font_size", &"ProgressBar", E.TAM_TEXTO_PEQUENO)
	for tipo in [&"HSplitContainer", &"VSplitContainer", &"SplitContainer"]:
		estilos(tipo, {"split_bar_background": vacio()})
		constantes(tipo, {"separation": 12, "minimum_grab_thickness": 8})
	estilos(&"HSeparator", {"separator": linea(E.BORDE_2, 1, false)})
	estilos(&"VSeparator", {"separator": linea(E.BORDE_2, 1, true)})
	constantes(&"HSeparator", {"separation": 8})
	constantes(&"VSeparator", {"separation": 8})


# --- Paneles --------------------------------------------------------------------------------

func _paneles() -> void:
	# Panel y PanelContainer: tarjeta (como panel_primary de antes).
	estilos(&"Panel", {"panel": caja(Color("0d0f11"), Color("1a1b1d"), 2, E.RADIO, 8, 8)})
	estilos(&"PanelContainer", {"panel": caja(E.SUPERFICIE, E.BORDE, 1, E.RADIO, 8, 8)})


func _variantes_paneles() -> void:
	variante(E.PANEL_TARJETA, &"PanelContainer")
	estilos(E.PANEL_TARJETA, {"panel": caja(Color("0d0f11"), Color("1a1b1d"), 2, E.RADIO, 16, 14)})
	variante(E.PANEL_HUNDIDO, &"PanelContainer")
	estilos(E.PANEL_HUNDIDO, {"panel": caja(E.HUNDIDO, E.BORDE, 1, E.RADIO, 0, 0)})
	variante(E.PANEL_TRANSPARENTE, &"PanelContainer")
	estilos(E.PANEL_TRANSPARENTE, {"panel": vacio()})
	variante(E.BARRA_HERRAMIENTAS, &"PanelContainer")
	estilos(E.BARRA_HERRAMIENTAS, {"panel": caja(E.SUPERFICIE, E.BORDE, 1, E.RADIO, 8, 6)})
	variante(E.ZONA_SOLTAR, &"PanelContainer")
	var zona := caja(Color("12141a"), Color(E.ACENTO, 0.7), 2, E.RADIO, 12, 10)
	estilos(E.ZONA_SOLTAR, {"panel": zona})
	# La barra de arriba de las herramientas (con las pestañas): borde inferior.
	variante(E.BARRA_SUPERIOR, &"Panel")
	var barra := caja(Color("0d0f11"), Color("1a1b1d"), 0, 0, 0, 0)
	barra.border_width_bottom = 3
	estilos(E.BARRA_SUPERIOR, {"panel": barra})
	# Consola (salida del juego): fondo hundido y monoespaciada.
	variante(E.CONSOLA, &"TextEdit")
	estilos(E.CONSOLA, {"normal": caja(E.HUNDIDO, E.BORDE, 1, E.RADIO_PEQUENO, 10, 8),
		"read_only": caja(E.HUNDIDO, E.BORDE, 1, E.RADIO_PEQUENO, 10, 8)})
	colores(E.CONSOLA, {"font_readonly_color": Color("c8cbd1"), "font_color": Color("c8cbd1")})
	var mono := SystemFont.new()
	mono.font_names = PackedStringArray(["monospace", "DejaVu Sans Mono", "Consolas", "Menlo"])
	t.set_font(&"font", E.CONSOLA, mono)
	t.set_font_size(&"font_size", E.CONSOLA, E.TAM_TEXTO_PEQUENO)


# --- Textos ---------------------------------------------------------------------------------

func _textos() -> void:
	colores(&"Label", {"font_color": E.TEXTO, "font_shadow_color": Color.TRANSPARENT,
		"font_outline_color": Color.BLACK})
	estilos(&"Label", {"normal": vacio(), "focus": foco(E.RADIO_PEQUENO)})
	colores(&"RichTextLabel", {"default_color": E.TEXTO, "font_selected_color": Color.WHITE,
		"selection_color": Color(E.ACENTO, 0.45), "table_odd_row_bg": Color(1, 1, 1, 0.03),
		"table_even_row_bg": Color.TRANSPARENT, "table_border": E.BORDE_2})
	estilos(&"RichTextLabel", {"normal": vacio(), "focus": vacio()})
	for k in ["normal_font_size", "bold_font_size", "italics_font_size", "bold_italics_font_size", "mono_font_size"]:
		t.set_font_size(k, &"RichTextLabel", E.TAM_TEXTO)
	# Tooltips.
	estilos(&"TooltipPanel", {"panel": caja(Color("1a1d23"), E.BORDE_HOVER, 1, E.RADIO_PEQUENO, 10, 6)})
	colores(&"TooltipLabel", {"font_color": E.TEXTO, "font_shadow_color": Color.TRANSPARENT})
	t.set_font_size(&"font_size", &"TooltipLabel", E.TAM_TEXTO_PEQUENO)


func _variantes_textos() -> void:
	var tam := {E.TITULO_PORTADA: E.TAM_PORTADA, E.TITULO: E.TAM_TITULO, E.SUBTITULO: E.TAM_SUBTITULO,
		E.ENCABEZADO: E.TAM_ENCABEZADO, E.TEXTO_PEQUENO: E.TAM_TEXTO_PEQUENO}
	var col := {E.TITULO_PORTADA: Color.WHITE, E.TITULO: Color.WHITE, E.SUBTITULO: Color.WHITE,
		E.ENCABEZADO: E.TEXTO, E.TEXTO_SECUNDARIO: E.TEXTO_2, E.TEXTO_PEQUENO: E.TEXTO_2,
		E.TEXTO_ESTADO: E.INFO, E.TEXTO_ERROR: E.ERROR, E.TEXTO_EXITO: E.EXITO, E.TEXTO_AVISO: E.AVISO}
	for v in col:
		variante(v, &"Label")
		t.set_color(&"font_color", v, col[v])
		if tam.has(v):
			t.set_font_size(&"font_size", v, tam[v])


# --- Ventanas y diálogos --------------------------------------------------------------------

func _ventanas() -> void:
	var titulo := 38
	var marco := caja(Color("15181d"), E.BORDE_2, 1, 10, 0, 0)
	marco.expand_margin_left = 8
	marco.expand_margin_right = 8
	marco.expand_margin_bottom = 8
	marco.expand_margin_top = titulo
	marco.shadow_color = Color(0, 0, 0, 0.5)
	marco.shadow_size = 16
	var marco_off := marco.duplicate()
	marco_off.border_color = E.BORDE
	marco_off.shadow_size = 8
	estilos(&"Window", {"embedded_border": marco, "embedded_unfocused_border": marco_off})
	colores(&"Window", {"title_color": E.TEXTO})
	constantes(&"Window", {"title_height": titulo, "close_h_offset": 22, "close_v_offset": 22,
		"resize_margin": 6})
	t.set_font_size(&"title_font_size", &"Window", 17)
	estilos(&"AcceptDialog", {"panel": caja(Color("15181d"), Color.TRANSPARENT, 0, 0, 12, 10)})
	constantes(&"AcceptDialog", {"buttons_separation": 12})
	colores(&"FileDialog", {"folder_icon_color": Color("e8a33d"), "file_icon_color": E.TEXTO_2,
		"file_disabled_color": E.TEXTO_DESACTIVADO})
	estilos(&"PopupPanel", {"panel": caja(Color("15181d"), E.BORDE_2, 1, E.RADIO, 8, 8)})


func _menus() -> void:
	var panel := caja(Color("15181d"), E.BORDE_2, 1, E.RADIO, 6, 6)
	panel.shadow_color = Color(0, 0, 0, 0.45)
	panel.shadow_size = 10
	estilos(&"PopupMenu", {
		"panel": panel,
		"hover": caja(E.ACENTO_SELECCION, Color.TRANSPARENT, 0, E.RADIO_PEQUENO, 8, 4),
		"separator": linea(E.BORDE_2, 1, false),
		"labeled_separator_left": linea(E.BORDE_2, 1, false),
		"labeled_separator_right": linea(E.BORDE_2, 1, false),
	})
	colores(&"PopupMenu", {"font_color": E.TEXTO, "font_hover_color": Color.WHITE,
		"font_accelerator_color": E.TEXTO_3, "font_disabled_color": E.TEXTO_DESACTIVADO,
		"font_separator_color": E.TEXTO_2})
	constantes(&"PopupMenu", {"v_separation": 8, "h_separation": 8, "item_start_padding": 10,
		"item_end_padding": 12})


func _otros() -> void:
	estilos(&"MenuBar", {"normal": vacio(8, 4),
		"hover": caja(E.SUPERFICIE_3, Color.TRANSPARENT, 0, E.RADIO_PEQUENO, 8, 4),
		"pressed": caja(E.ACENTO_FONDO, Color.TRANSPARENT, 0, E.RADIO_PEQUENO, 8, 4),
		"disabled": vacio(8, 4)})
	colores_boton(&"MenuBar", E.TEXTO, Color.WHITE)
