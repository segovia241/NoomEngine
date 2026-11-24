class_name SeccionEncuentros
extends SeccionDatos
## Datos > Encuentros: las tablas de encuentros (EncounterTable, res://data/encounters/) con los
## huecos de B2W2: hierba, hierba oscura, hierba que se mueve, surf, agua que burbujea y pesca,
## cada hueco con su especie, sus niveles y su probabilidad fija; la tasa de cada tipo; y en qué
## mapas (y estaciones) se usa cada tabla (docs/NOVA_DATOS.md). Las cuevas usan «Hierba» (en B2W2
## el suelo de la cueva es el mismo tipo de encuentro).

var mapas: ProyectoMapas
var _mapas_tabla: VBoxContainer


func usar_proyecto(p: ProyectoDatos) -> void:
	mapas = ProyectoMapas.abrir(p.raiz_abs) if p != null else null
	super.usar_proyecto(p)


func _ids() -> PackedStringArray:
	return proyecto.ids_en(ProyectoDatos.DIR_ENCUENTROS)


static func ruta_de(id: String) -> String:
	return ProyectoDatos.DIR_ENCUENTROS.path_join(id + ".tres")


func _texto_fila(id: String) -> String:
	var d: EncuentrosDoc = docs.get(id, null)
	return "%s  (%s)" % [d.title, id] if d != null and not d.title.is_empty() else id


func _abrir_doc(id: String) -> Object:
	return EncuentrosDoc.abrir(ruta_de(id), mapas)


func _crear_doc(id: String) -> Object:
	var limpio := ProyectoDatos.id_valido(id)
	if limpio.is_empty():
		var vacio := EncuentrosDoc.new()
		vacio.error = "El id de la tabla está vacío"
		return vacio
	var d := EncuentrosDoc.crear(ruta_de(limpio), mapas)
	if d.error.is_empty():
		d.title = id.strip_edges()
		d.activar("grass", 12)
	return d


func _id_de_doc(d: Object, _id: String) -> String:
	return (d as EncuentrosDoc).ruta_res.get_file().get_basename()


func _construir_formulario(doc: Object) -> void:
	var d: EncuentrosDoc = doc
	fila("Título", campo_texto(d.title, func(t: String) -> void:
		d.title = t
		marcar_cambio()))
	fila("Origen (B2W2)", campo_texto(d.source, func(t: String) -> void:
		d.source = t
		marcar_cambio(), "zona de pokebw2 de la que sale"))

	encabezado("Mapas")
	_mapas_tabla = VBoxContainer.new()
	formulario.add_child(_mapas_tabla)
	_pintar_mapas(d)
	var asignar := HBoxContainer.new()
	var op_mapas: Array = []
	for e in mapas.mapas:
		op_mapas.append([e.ruta_res.trim_prefix("res://"), e.ruta_res])
	var elegir_mapa := campo_opciones(op_mapas, "", func(_v: Variant) -> void: pass)
	elegir_mapa.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	asignar.add_child(elegir_mapa)
	var op_est: Array = [["Todo el año", -1]]
	for i in EncuentrosDoc.ESTACIONES.size():
		op_est.append([EncuentrosDoc.ESTACIONES[i], i])
	var elegir_est := campo_opciones(op_est, -1, func(_v: Variant) -> void: pass)
	asignar.add_child(elegir_est)
	var usar := NovaEstilo.boton("Usar en el mapa", NovaEstilo.BOTON_SECUNDARIO)
	usar.tooltip_text = "Pone esta tabla en el mapa (guarda la escena del mapa)"
	usar.pressed.connect(func() -> void:
		if elegir_mapa.selected < 0:
			return
		if not FileAccess.file_exists(mapas.a_abs(d.ruta_res)):
			_mensaje("Guarda la tabla antes de usarla en un mapa", true)
			return
		var m := String(elegir_mapa.get_item_metadata(elegir_mapa.selected))
		var est := int(elegir_est.get_item_metadata(elegir_est.selected))
		var err := EncuentrosDoc.asignar_a_mapa(mapas, m, d.ruta_res, est)
		_mensaje("Tabla puesta en %s" % m.get_file() if err == OK else "No se pudo cambiar %s (%s)" % [m.get_file(), error_string(err)], err != OK)
		_pintar_mapas(d))
	asignar.add_child(usar)
	formulario.add_child(asignar)

	for tipo in EncuentrosDoc.TIPOS:
		_tipo(d, tipo)


func _pintar_mapas(d: EncuentrosDoc) -> void:
	for c in _mapas_tabla.get_children():
		_mapas_tabla.remove_child(c)
		c.queue_free()
	var n := 0
	for e in mapas.mapas:
		var t := EncuentrosDoc.tablas_de_mapa(mapas, e.ruta_res)
		var donde := PackedStringArray()
		if t["base"] == d.ruta_res:
			donde.append("todo el año")
		for i in 4:
			if t["estaciones"][i] == d.ruta_res and t["base"] != d.ruta_res:
				donde.append(EncuentrosDoc.ESTACIONES[i].to_lower())
		if donde.is_empty():
			continue
		n += 1
		var f := HBoxContainer.new()
		f.add_child(NovaEstilo.etiqueta("%s · %s" % [e.ruta_res.trim_prefix("res://"), ", ".join(donde)], NovaEstilo.TEXTO_SECUNDARIO))
		var quitar := NovaEstilo.boton("Quitar", NovaEstilo.BOTON_PLANO)
		quitar.tooltip_text = "El mapa deja de usar esta tabla (guarda la escena del mapa)"
		var ruta_mapa := e.ruta_res
		quitar.pressed.connect(func() -> void:
			if t["base"] == d.ruta_res:
				EncuentrosDoc.asignar_a_mapa(mapas, ruta_mapa, "", -1)
			for i in 4:
				if t["estaciones"][i] == d.ruta_res:
					EncuentrosDoc.asignar_a_mapa(mapas, ruta_mapa, "", i)
			_pintar_mapas(d))
		f.add_child(quitar)
		_mapas_tabla.add_child(f)
	if n == 0:
		_mapas_tabla.add_child(NovaEstilo.etiqueta("Ningún mapa usa esta tabla.", NovaEstilo.TEXTO_PEQUENO))


## Un tipo de encuentro: activo, tasa y sus huecos (especie, niveles y probabilidad).
func _tipo(d: EncuentrosDoc, tipo: String) -> void:
	encabezado(EncuentrosDoc.NOMBRES[tipo])
	var caja := VBoxContainer.new()
	var cabeza := HBoxContainer.new()
	formulario.add_child(cabeza)
	formulario.add_child(caja)
	var activo := CheckBox.new()
	activo.text = "Hay encuentros"
	activo.button_pressed = not d.huecos(tipo).is_empty()
	cabeza.add_child(activo)
	cabeza.add_child(NovaEstilo.etiqueta("Tasa", NovaEstilo.TEXTO_SECUNDARIO))
	var tasa := campo_numero(d.tasa(tipo), 0, 255, func(v: int) -> void:
		d.poner_tasa(tipo, v)
		marcar_cambio())
	tasa.tooltip_text = "Hierba y agua: la fila de ENCOUNT_RATE_CONFIGS de B2W2. Pesca: % de que pique."
	cabeza.add_child(tasa)
	var pintar := func() -> void:
		for c in caja.get_children():
			caja.remove_child(c)
			c.queue_free()
		tasa.set_value_no_signal(d.tasa(tipo))
		var l := d.huecos(tipo)
		if l.is_empty():
			return
		var rejilla := GridContainer.new()
		rejilla.columns = 5
		for t in ["Hueco", "%", "Especie", "Nivel mín.", "Nivel máx."]:
			rejilla.add_child(NovaEstilo.etiqueta(t, NovaEstilo.TEXTO_PEQUENO))
		var odds := EncuentrosDoc.probabilidades(tipo)
		for i in l.size():
			var h: Dictionary = l[i]
			rejilla.add_child(NovaEstilo.etiqueta("%d" % (i + 1), NovaEstilo.TEXTO_SECUNDARIO))
			rejilla.add_child(NovaEstilo.etiqueta("%d %%" % (odds[i] if i < odds.size() else 0), NovaEstilo.TEXTO_SECUNDARIO))
			var poner := func(clave: String, v: Variant) -> void:
				var nuevo: Dictionary = d.huecos(tipo)[i]
				nuevo[clave] = v
				d.poner_hueco(tipo, i, nuevo)
				marcar_cambio()
			var esp := SelectorDex.crear("species", String(h["species"]), "(vacío)", func(nombre: String) -> void:
				poner.call("species", BattleTeamEditor.to_id(nombre)))
			esp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			rejilla.add_child(esp)
			rejilla.add_child(campo_numero(int(h["min"]), 1, 100, func(v: int) -> void: poner.call("min", v)))
			rejilla.add_child(campo_numero(int(h["max"]), 1, 100, func(v: int) -> void: poner.call("max", v)))
		caja.add_child(rejilla)
	activo.toggled.connect(func(on: bool) -> void:
		if on:
			d.activar(tipo, EncuentrosDoc.n_huecos(tipo))
		else:
			d.quitar(tipo)
		marcar_cambio()
		pintar.call())
	pintar.call()
