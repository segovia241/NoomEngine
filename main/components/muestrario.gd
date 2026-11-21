extends Control
## Muestrario del estilo de Nova: un ejemplo de cada control y de cada variante del tema
## (docs/ESTILO_NOVA.md). Lo usan las capturas (tools/ui/capture_nova_ui.gd) y la prueba
## tests/test_nova_theme.gd; sirve también para ver de un vistazo cómo queda un cambio en el tema.


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.047, 0.051, 0.059)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	add_child(margin)
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 24)
	margin.add_child(cols)

	# Columna 1: textos y botones.
	var c1 := _column(cols)
	c1.add_child(_label("Título", &"Titulo"))
	c1.add_child(_label("Subtítulo de sección", &"Subtitulo"))
	c1.add_child(_label("Texto normal de una etiqueta."))
	c1.add_child(_label("Texto secundario, para ayudas y rutas.", &"TextoSecundario"))
	c1.add_child(_label("Aviso: algo salió mal.", &"TextoError"))
	c1.add_child(_label("Hecho: todo bien.", &"TextoExito"))
	for v in [&"", &"BotonPrimario", &"BotonSecundario", &"BotonPeligro", &"BotonPlano"]:
		var b := Button.new()
		b.text = "Botón " + (String(v) if v != &"" else "normal")
		b.theme_type_variation = v
		c1.add_child(b)
	var dis := Button.new()
	dis.text = "Botón desactivado"
	dis.disabled = true
	c1.add_child(dis)
	var tog := Button.new()
	tog.text = "Botón conmutable (pulsado)"
	tog.toggle_mode = true
	tog.button_pressed = true
	c1.add_child(tog)
	var icons := HBoxContainer.new()
	for t in ["▶", "■", "⟳"]:
		var ib := Button.new()
		ib.text = t
		ib.theme_type_variation = &"BotonIcono"
		icons.add_child(ib)
	var mb := MenuButton.new()
	mb.text = "Menú ▾"
	mb.get_popup().add_item("Opción A")
	mb.get_popup().add_item("Opción B")
	icons.add_child(mb)
	var lb := LinkButton.new()
	lb.text = "Enlace"
	icons.add_child(lb)
	c1.add_child(icons)

	# Columna 2: campos.
	var c2 := _column(cols)
	c2.add_child(_label("Campos", &"Subtitulo"))
	var le := LineEdit.new()
	le.placeholder_text = "Escribe un nombre…"
	c2.add_child(le)
	var le2 := LineEdit.new()
	le2.text = "Solo lectura"
	le2.editable = false
	c2.add_child(le2)
	var opt := OptionButton.new()
	opt.name = "OpcionMuestra"
	for t in ["Ruta 1", "Pueblo Arcilla", "Gimnasio"]:
		opt.add_item(t)
	c2.add_child(opt)
	var sb := SpinBox.new()
	sb.max_value = 100
	sb.value = 42
	c2.add_child(sb)
	var cb := CheckBox.new()
	cb.text = "Casilla marcada"
	cb.button_pressed = true
	c2.add_child(cb)
	var cb2 := CheckBox.new()
	cb2.text = "Casilla"
	c2.add_child(cb2)
	var cbt := CheckButton.new()
	cbt.text = "Interruptor"
	cbt.button_pressed = true
	c2.add_child(cbt)
	var hs := HSlider.new()
	hs.value = 60
	c2.add_child(hs)
	var pb := ProgressBar.new()
	pb.value = 35
	c2.add_child(pb)
	var te := TextEdit.new()
	te.text = "TextEdit con varias líneas\nsegunda línea\ntercera línea"
	te.custom_minimum_size.y = 90
	c2.add_child(te)
	var cp := ColorPickerButton.new()
	cp.color = Color(0.85, 0.07, 0.18)
	cp.custom_minimum_size = Vector2(0, 32)
	c2.add_child(cp)
	c2.add_child(HSeparator.new())
	var rt := RichTextLabel.new()
	rt.bbcode_enabled = true
	rt.fit_content = true
	rt.text = "[b]RichTextLabel[/b] con [color=#f2133a]color[/color] y [i]cursiva[/i]."
	c2.add_child(rt)

	# Columna 3: listas, árbol y pestañas.
	var c3 := _column(cols)
	var card := PanelContainer.new()
	card.theme_type_variation = &"PanelTarjeta"
	var cv := VBoxContainer.new()
	cv.add_child(_label("PanelTarjeta", &"Subtitulo"))
	cv.add_child(_label("Agrupa controles relacionados.", &"TextoSecundario"))
	card.add_child(cv)
	c3.add_child(card)
	var bar := PanelContainer.new()
	bar.theme_type_variation = &"BarraHerramientas"
	var bh := HBoxContainer.new()
	for t in ["Nuevo", "Abrir", "Guardar"]:
		var b := Button.new()
		b.text = t
		bh.add_child(b)
	bar.add_child(bh)
	c3.add_child(bar)
	var il := ItemList.new()
	for t in ["Elemento 1", "Elemento 2", "Elemento 3", "Elemento 4"]:
		il.add_item(t)
	il.select(1)
	il.custom_minimum_size.y = 120
	c3.add_child(il)
	var tree := Tree.new()
	tree.custom_minimum_size.y = 140
	var root := tree.create_item()
	tree.hide_root = true
	for f in ["scenes", "data"]:
		var it := tree.create_item(root)
		it.set_text(0, f)
		for n in 2:
			tree.create_item(it).set_text(0, "%s_%d.tscn" % [f, n])
	c3.add_child(tree)
	var tc := TabContainer.new()
	tc.custom_minimum_size.y = 100
	for t in ["General", "Avanzado"]:
		var l := _label("Contenido de " + t)
		l.name = t
		tc.add_child(l)
	c3.add_child(tc)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size.y = 80
	var long := _label("Contenido largo\n".repeat(10))
	sc.add_child(long)
	c3.add_child(sc)


func _column(parent: Control) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 10)
	parent.add_child(v)
	return v


func _label(text: String, variation := &"") -> Label:
	var l := Label.new()
	l.text = text
	l.theme_type_variation = variation
	return l
