class_name SeccionEntrenadores
extends SeccionDatos
## Datos > Entrenadores: los TrainerData de res://data/trainers/ (docs/NOVA_DATOS.md).
## Nombre, clase, sprite de B2W2, equipo (especie, nivel, movimientos, objeto, habilidad,
## naturaleza), IA y dificultad, premio, músicas, frases (antes, al perder, después) y dobles.

const NATURALEZAS: PackedStringArray = ["Hardy", "Lonely", "Brave", "Adamant", "Naughty", "Bold",
	"Docile", "Relaxed", "Impish", "Lax", "Timid", "Hasty", "Serious", "Jolly", "Naive", "Modest",
	"Mild", "Quiet", "Bashful", "Rash", "Calm", "Gentle", "Sassy", "Careful", "Quirky"]

var _equipo: Array[Dictionary] = []
var _caja_equipo: VBoxContainer
var _retrato: TextureRect
var _premio: Label
var _aviso: Label


func _ids() -> PackedStringArray:
	return proyecto.ids_en(ProyectoDatos.DIR_ENTRENADORES)


func _texto_fila(id: String) -> String:
	var d: EntrenadorDoc = docs.get(id, null)
	if d == null:
		return id
	var nombre := "%s %s" % [d.recurso.texto("trainer_class"), d.recurso.texto("trainer_name")]
	return "%s  (%s)" % [nombre.strip_edges(), id] if not nombre.strip_edges().is_empty() else id


func _abrir_doc(id: String) -> Object:
	return EntrenadorDoc.abrir(proyecto, id)


func _crear_doc(id: String) -> Object:
	var d := EntrenadorDoc.crear(proyecto, id)
	if d.error.is_empty():
		d.poner("trainer_name", id.capitalize())
		d.poner_equipo([{"especie": "Patrat", "nivel": 5, "movimientos": ["Tackle"]}])
	return d


func refrescar_lista() -> void:
	# Abre en memoria los que aún no lo están, para ver su nombre en la lista (son pocos y pequeños).
	if proyecto != null:
		for id in _ids():
			if not docs.has(id):
				docs[id] = EntrenadorDoc.abrir(proyecto, id)
	super.refrescar_lista()


func _construir_formulario(doc: Object) -> void:
	var d: EntrenadorDoc = doc
	var cambio := func(prop: String) -> Callable:
		return func(v: Variant) -> void:
			d.poner(prop, v)
			_al_cambiar(d)
	nota("En los scripts: %s, p. ej. trainerbattle_single(%s) usa las frases de aquí." % [d.constante(), d.constante()])

	encabezado("Entrenador")
	fila("Nombre", campo_texto(d.recurso.texto("trainer_name"), cambio.call("trainer_name")))
	fila("Clase (texto)", campo_texto(d.recurso.texto("trainer_class"), cambio.call("trainer_class"), "Joven, Dominguera…"))
	var clases := proyecto.clases_entrenador()
	var op_clases: Array = [["(ninguna)", ""]]
	var ids_clases := clases.keys()
	ids_clases.sort()
	for c: String in ids_clases:
		op_clases.append(["%s · %s" % [c, (clases[c] as Dictionary).get("name", "")], c])
	fila("Clase de B2W2", campo_opciones(op_clases, d.recurso.texto("class_id"), func(v: Variant) -> void:
		d.poner("class_id", String(v))
		_al_cambiar(d)
		_actualizar_retrato(d)))
	var op_sprites: Array = [["(el de su clase)", ""]]
	for s in proyecto.sprites_entrenador():
		op_sprites.append([s, s])
	fila("Sprite", campo_opciones(op_sprites, d.recurso.texto("sprite"), func(v: Variant) -> void:
		d.poner("sprite", String(v))
		_al_cambiar(d)
		_actualizar_retrato(d)))
	_retrato = TextureRect.new()
	_retrato.custom_minimum_size = Vector2(96, 96)
	_retrato.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_retrato.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_retrato.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fila("", _retrato)
	_actualizar_retrato(d)

	encabezado("Equipo")
	_equipo = d.equipo()
	_caja_equipo = VBoxContainer.new()
	_caja_equipo.add_theme_constant_override("separation", 6)
	formulario.add_child(_caja_equipo)
	var anadir := NovaEstilo.boton("Añadir Pokémon", NovaEstilo.BOTON_SECUNDARIO)
	anadir.pressed.connect(func() -> void:
		if _equipo.size() >= EquipoShowdown.MAX_POKEMON:
			return
		var p := EquipoShowdown.vacio()
		p["especie"] = "Patrat"
		_equipo.append(p)
		_escribir_equipo(d)
		_pintar_equipo(d))
	formulario.add_child(anadir)
	_pintar_equipo(d)

	encabezado("Combate")
	fila("Combate doble", _casilla(d.recurso.valor("double_battle") == true, cambio.call("double_battle")))
	fila("Formato", campo_texto(d.recurso.texto("battle_format"), cambio.call("battle_format"), "vacío = el de la escena (o dobles si está marcado)"))
	fila("Dificultad", campo_numero(d.recurso.entero("difficulty"), -1, 255, cambio.call("difficulty")))
	nota("Dificultad 0-255 (como en B2W2): IV = dificultad × 31 / 255 en los Pokémon sin IVs propios. -1 = IV 31.")
	var flags := d.recurso.entero("ai_flags")
	var rejilla := GridContainer.new()
	rejilla.columns = 3
	for i in TrainerData.AI_FLAGS.size():
		var bit := 1 << i
		var c := CheckBox.new()
		c.text = TrainerData.AI_FLAGS[i]
		c.button_pressed = flags & bit != 0
		c.toggled.connect(func(on: bool) -> void:
			var f := d.recurso.entero("ai_flags")
			d.poner("ai_flags", (f | bit) if on else (f & ~bit))
			_al_cambiar(d))
		rejilla.add_child(c)
	fila("IA", rejilla)

	encabezado("Premio")
	fila("Dinero base", campo_numero(d.recurso.entero("base_money"), 0, 999, cambio.call("base_money")))
	fila("Premio fijo", campo_numero(d.recurso.entero("prize_money"), 0, 999999, cambio.call("prize_money")))
	_premio = NovaEstilo.etiqueta("", NovaEstilo.TEXTO_SECUNDARIO)
	fila("Dará", _premio)

	encabezado("Música")
	var pistas: Array = [["(la de su clase)", ""]]
	for r in proyecto.pistas_musica():
		pistas.append([r.get_file().get_basename(), r])
	var nombres := {"encounter_music": "Te ha visto", "battle_music": "Combate", "victory_music": "Victoria"}
	for prop: String in EntrenadorDoc.MUSICAS:
		fila(nombres[prop], campo_opciones(pistas, d.musica(prop), func(v: Variant) -> void:
			d.poner_musica(prop, String(v))
			_al_cambiar(d)))

	encabezado("Frases")
	fila("Antes", campo_multilinea(d.recurso.texto("intro_text"), cambio.call("intro_text")))
	fila("Al perder", campo_multilinea(d.recurso.texto("lose_text"), cambio.call("lose_text")))
	fila("Después", campo_multilinea(d.recurso.texto("after_text"), cambio.call("after_text")))
	_aviso = NovaEstilo.etiqueta("", NovaEstilo.TEXTO_AVISO)
	formulario.add_child(_aviso)
	_al_cambiar(d, false)


func _casilla(valor: bool, al_cambiar: Callable) -> CheckBox:
	var c := CheckBox.new()
	c.button_pressed = valor
	c.toggled.connect(al_cambiar)
	return c


func _al_cambiar(d: EntrenadorDoc, marcar := true) -> void:
	if _premio != null:
		_premio.text = "%d ₽" % d.premio()
	if _aviso != null:
		_aviso.text = d.validar()
	if marcar:
		marcar_cambio()
		titulo_form.text = _texto_fila(actual)


func _actualizar_retrato(d: EntrenadorDoc) -> void:
	if _retrato != null:
		_retrato.texture = proyecto.retrato_entrenador(d.sprite_efectivo())


func _escribir_equipo(d: EntrenadorDoc) -> void:
	d.poner_equipo(_equipo)
	_al_cambiar(d)


## Una tarjeta por Pokémon: especie, nivel, objeto, habilidad, naturaleza y cuatro movimientos.
func _pintar_equipo(d: EntrenadorDoc) -> void:
	for c in _caja_equipo.get_children():
		_caja_equipo.remove_child(c)
		c.queue_free()
	for i in _equipo.size():
		var p: Dictionary = _equipo[i]
		var tarjeta := PanelContainer.new()
		tarjeta.theme_type_variation = NovaEstilo.PANEL_TARJETA
		_caja_equipo.add_child(tarjeta)
		var v := VBoxContainer.new()
		tarjeta.add_child(v)
		var arriba := HBoxContainer.new()
		v.add_child(arriba)
		arriba.add_child(NovaEstilo.etiqueta("%d" % (i + 1), NovaEstilo.ENCABEZADO))
		var poner := func(clave: String) -> Callable:
			return func(valor: Variant) -> void:
				p[clave] = valor
				_escribir_equipo(d)
		arriba.add_child(SelectorDex.crear("species", String(p["especie"]), "(especie)", poner.call("especie")))
		arriba.add_child(NovaEstilo.etiqueta("Nv.", NovaEstilo.TEXTO_SECUNDARIO))
		arriba.add_child(campo_numero(int(p["nivel"]) if int(p["nivel"]) > 0 else 100, 1, 100, poner.call("nivel")))
		arriba.add_child(SelectorDex.crear("items", String(p["objeto"]), "(sin objeto)", poner.call("objeto")))
		var quitar := NovaEstilo.boton("Quitar", NovaEstilo.BOTON_PELIGRO)
		quitar.pressed.connect(func() -> void:
			_equipo.remove_at(i)
			_escribir_equipo(d)
			_pintar_equipo(d))
		arriba.add_child(quitar)
		var medio := HBoxContainer.new()
		v.add_child(medio)
		medio.add_child(NovaEstilo.etiqueta("Habilidad", NovaEstilo.TEXTO_SECUNDARIO))
		medio.add_child(SelectorDex.crear("abilities", String(p["habilidad"]), "(la normal)", poner.call("habilidad")))
		medio.add_child(NovaEstilo.etiqueta("Naturaleza", NovaEstilo.TEXTO_SECUNDARIO))
		var op_nat: Array = [["(al azar)", ""]]
		for n in NATURALEZAS:
			op_nat.append([n, n])
		medio.add_child(campo_opciones(op_nat, String(p["naturaleza"]), poner.call("naturaleza")))
		var movs := HBoxContainer.new()
		v.add_child(movs)
		for m in EquipoShowdown.MAX_MOVIMIENTOS:
			var lista_movs: Array = p["movimientos"]
			var actual_mov := String(lista_movs[m]) if m < lista_movs.size() else ""
			movs.add_child(SelectorDex.crear("moves", actual_mov, "—", func(valor: String) -> void:
				var l: Array = p["movimientos"]
				while l.size() <= m:
					l.append("")
				l[m] = valor
				p["movimientos"] = l.filter(func(x: Variant) -> bool: return not String(x).is_empty())
				_escribir_equipo(d)))
