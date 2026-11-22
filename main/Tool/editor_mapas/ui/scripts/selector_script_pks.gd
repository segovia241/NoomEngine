class_name SelectorScriptPks
extends VBoxContainer
## Selector de script .pks + etiqueta, reutilizable (inspector de eventos y cabecera del mapa):
##
##   [Archivo   ▾ Del mapa (map_test.pks)    ]
##   [Etiqueta  ▾ MapTest_EventScript_Guia   ] [Nuevo…] [Abrir]
##   ⚠ La etiqueta «X» no está en map_test.pks.
##
## - Archivo: «Del mapa» (el script_file) u otro .pks del proyecto (entonces el valor es
##   «res://otro.pks:Etiqueta», como entiende RpgMap._run_label).
## - Etiqueta: los scripts del archivo, sacados con el compilador (PksEtiquetas); si el valor no
##   está, sale marcado y con su aviso debajo.
## - «Nuevo…»: diálogo con tipo (PNJ, cartel, disparador, objeto), etiqueta y mensaje; añade el
##   esqueleto al .pks (lo crea, y pone script_file si el mapa no tenía) y lo enlaza.
## - «Abrir»: el .pks en el editor de texto de Nova (PanelPks), en la línea de la etiqueta.
##
## Uso desde el inspector (2B), con deshacer:
##   var sel := SelectorScriptPks.new()
##   sel.aplicar = func(obj: Object, prop: StringName, v: Variant) -> void:
##       sesion.ejecutar(CmdPropiedad.de(obj, prop, v))
##   sel.configurar_evento(sesion.proyecto, evento)          # prop &"script_label"
##   fila.add_child(sel)
## En la cabecera del mapa: sel.configurar_mapa(proyecto, mapa) (script_file + map_scripts_label).

## Tras cambiar el valor (ya aplicado con `aplicar`): el script_label (o map_scripts_label).
signal cambiado(valor: String)
## Modo MAPA (o «Nuevo» en un mapa sin script_file): el script_file nuevo (ya aplicado).
signal archivo_cambiado(ruta: String)

enum Modo { EVENTO, MAPA }

const _Dialogo := preload("res://main/Tool/editor_mapas/ui/scripts/dialogo_nuevo_script.gd")
const _MARCA_AVISO := "⚠ "

var proyecto: ProyectoMapas
var mapa: MapaDoc
var evento: EventoDoc                # modo EVENTO (o null si se usa con configurar)
var prop: StringName = &"script_label"
var modo: Modo = Modo.EVENTO
var plantilla: int = PksEtiquetas.Plantilla.PNJ
var nodo: String = ""                # para la etiqueta propuesta (<Prefijo>_EventScript_<Nodo>)
## Cómo se pone una propiedad: func(objetivo: Object, prop: StringName, valor: Variant) -> void.
## Por defecto, objetivo.poner(prop, valor) (sin historial).
var aplicar: Callable = func(objetivo: Object, p: StringName, v: Variant) -> void: objetivo.call(&"poner", p, v)
## Cambios que van juntos («Nuevo…» en un mapa sin script_file: script_file + script_label), para
## que sean una sola entrada del historial: func(cambios: Array) -> void, cada cambio
## [objetivo, prop, valor]. Sin ella, cada uno va por `aplicar`. La pone la pestaña (INT).
var aplicar_grupo: Callable = Callable()

var opcion_archivo: OptionButton
var opcion_etiqueta: OptionButton
var boton_nuevo: Button
var boton_abrir: Button
var aviso: Label
var dialogo: ConfirmationDialog

var _valor: String = ""
var _rutas: PackedStringArray = []   # ruta de cada elemento de opcion_archivo («» = del mapa / ninguno)
var _poniendo: bool = false


func _init() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	opcion_archivo = OptionButton.new()
	opcion_archivo.tooltip_text = "El .pks del que sale la etiqueta"
	opcion_archivo.item_selected.connect(_al_elegir_archivo)
	add_child(NovaFilaCampo.crear("Archivo", opcion_archivo, 70))

	var fila := HBoxContainer.new()
	opcion_etiqueta = OptionButton.new()
	opcion_etiqueta.tooltip_text = "Script que se ejecuta"
	opcion_etiqueta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	opcion_etiqueta.item_selected.connect(_al_elegir_etiqueta)
	fila.add_child(opcion_etiqueta)
	boton_nuevo = Button.new()
	boton_nuevo.text = "Nuevo…"
	boton_nuevo.tooltip_text = "Añade un script nuevo al .pks (lo crea si hace falta) y lo enlaza"
	boton_nuevo.pressed.connect(abrir_dialogo_nuevo)
	fila.add_child(boton_nuevo)
	boton_abrir = Button.new()
	boton_abrir.text = "Abrir"
	boton_abrir.tooltip_text = "Abre el .pks en el editor de texto de Nova, en la etiqueta"
	boton_abrir.pressed.connect(abrir_script)
	fila.add_child(boton_abrir)
	add_child(NovaFilaCampo.crear("Etiqueta", fila, 70))

	aviso = Label.new()
	aviso.theme_type_variation = NovaEstilo.TEXTO_AVISO
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aviso.visible = false
	add_child(aviso)


# --- Configurar -----------------------------------------------------------------------------

## Para un evento (ObjectEvent, RpgCoordEvent, RpgBgEvent…): edita su propiedad (script_label).
func configurar_evento(proy: ProyectoMapas, ev: EventoDoc, propiedad: StringName = &"script_label") -> void:
	_desconectar()
	proyecto = proy
	evento = ev
	mapa = ev.mapa
	prop = propiedad
	modo = Modo.EVENTO
	nodo = ev.nombre
	plantilla = plantilla_para(ev.clase)
	if mapa != null:
		mapa.evento_cambiado.connect(_al_cambiar_evento)
		mapa.cabecera_cambiada.connect(_al_cambiar_cabecera)
	_valor = str(ev.valor(prop)) if ev.valor(prop) != null else ""
	refrescar()


## Para la cabecera del mapa: archivo = script_file, etiqueta = map_scripts_label (los mapscripts).
func configurar_mapa(proy: ProyectoMapas, m: MapaDoc) -> void:
	_desconectar()
	proyecto = proy
	mapa = m
	evento = null
	modo = Modo.MAPA
	prop = &"map_scripts_label"
	plantilla = PksEtiquetas.Plantilla.MAPA
	nodo = ""
	mapa.cabecera_cambiada.connect(_al_cambiar_cabecera)
	_valor = str(mapa.cabecera.valor(prop))
	refrescar()


## Sin EventoDoc: solo el valor; los cambios llegan por la señal cambiado (aplicar no se llama
## para la etiqueta; sí para script_file si «Nuevo» lo crea).
func configurar(proy: ProyectoMapas, m: MapaDoc, valor_inicial: String, plantilla_nueva: int = PksEtiquetas.Plantilla.PNJ, nombre_nodo: String = "") -> void:
	_desconectar()
	proyecto = proy
	mapa = m
	evento = null
	modo = Modo.EVENTO
	plantilla = plantilla_nueva
	nodo = nombre_nodo
	if mapa != null:
		mapa.cabecera_cambiada.connect(_al_cambiar_cabecera)
	_valor = valor_inicial
	refrescar()


## La plantilla de «Nuevo» que toca a cada clase del motor.
static func plantilla_para(clase: StringName) -> int:
	match clase:
		&"RpgCoordEvent":
			return PksEtiquetas.Plantilla.DISPARADOR
		&"RpgBgEvent":
			return PksEtiquetas.Plantilla.CARTEL
		&"RpgMap":
			return PksEtiquetas.Plantilla.MAPA
	return PksEtiquetas.Plantilla.PNJ


func valor() -> String:
	return _valor


## Pone el valor que se ve (sin señal ni aplicar).
func poner_valor(v: String) -> void:
	_valor = v
	refrescar()


func script_file() -> String:
	return str(mapa.cabecera.valor(&"script_file")) if mapa != null else ""


## El .pks y la etiqueta del valor actual: {"ruta": String, "etiqueta": String}.
func destino() -> Dictionary:
	if modo == Modo.MAPA:
		return {"ruta": script_file(), "etiqueta": _valor}
	return PksEtiquetas.separar(_valor, script_file())


## El aviso que se ve («» si todo bien).
func aviso_actual() -> String:
	return aviso.text if aviso.visible else ""


# --- Pintar ---------------------------------------------------------------------------------

## Vuelve a leer los .pks (con caché: solo recompila si cambiaron) y rehace los desplegables.
func refrescar() -> void:
	if proyecto == null:
		return
	_poniendo = true
	var sf := script_file()
	var d := destino()
	opcion_archivo.clear()
	_rutas = PackedStringArray()
	if modo == Modo.MAPA:
		opcion_archivo.add_item("(ninguno)")
		_rutas.append("")
	else:
		opcion_archivo.add_item("Del mapa (%s)" % (sf.get_file() if not sf.is_empty() else "sin script_file"))
		_rutas.append(sf)
	var elegido := 0
	for r in proyecto.scripts_pks():
		if modo == Modo.EVENTO and r == sf:
			continue
		opcion_archivo.add_item(r.trim_prefix("res://"))
		_rutas.append(r)
		if r == d["ruta"] and (modo == Modo.MAPA or r != sf):
			elegido = _rutas.size() - 1
	if modo == Modo.EVENTO and not d["ruta"].is_empty() and not d["ruta"] in _rutas:
		opcion_archivo.add_item(_MARCA_AVISO + d["ruta"].trim_prefix("res://"))
		_rutas.append(d["ruta"])
		elegido = _rutas.size() - 1
	opcion_archivo.select(elegido)
	_rehacer_etiquetas(_rutas[elegido])
	_poniendo = false
	_poner_aviso()


func _rehacer_etiquetas(ruta: String) -> void:
	opcion_etiqueta.clear()
	var d := destino()
	opcion_etiqueta.add_item("(el primero del archivo)" if modo == Modo.MAPA else "(ninguno)")
	opcion_etiqueta.set_item_metadata(0, "")
	var elegido := 0
	if not ruta.is_empty():
		var pk := PksEtiquetas.de_archivo(proyecto, ruta)
		var tipos := [PksEtiquetas.Tipo.MAPSCRIPTS] if modo == Modo.MAPA else [PksEtiquetas.Tipo.SCRIPT, PksEtiquetas.Tipo.RAW]
		for e in pk.etiquetas(tipos):
			opcion_etiqueta.add_item(e)
			opcion_etiqueta.set_item_metadata(opcion_etiqueta.item_count - 1, e)
			if d["ruta"] == ruta and e == d["etiqueta"]:
				elegido = opcion_etiqueta.item_count - 1
	if elegido == 0 and not d["etiqueta"].is_empty():
		# El valor no está en la lista (otro archivo elegido, o la etiqueta no existe).
		var es_este: bool = d["ruta"] == ruta
		opcion_etiqueta.add_item((_MARCA_AVISO if es_este else "") + d["etiqueta"] + ("" if es_este else "  (de " + d["ruta"].get_file() + ")"))
		opcion_etiqueta.set_item_metadata(opcion_etiqueta.item_count - 1, null)
		elegido = opcion_etiqueta.item_count - 1
	opcion_etiqueta.select(elegido)


func _poner_aviso() -> void:
	var texto := ""
	var d := destino()
	if modo == Modo.MAPA:
		if not d["ruta"].is_empty():
			var pk := PksEtiquetas.de_archivo(proyecto, d["ruta"])
			if not pk.error.is_empty():
				texto = pk.error
			elif not d["etiqueta"].is_empty() and pk.tipo_de(d["etiqueta"]) != PksEtiquetas.Tipo.MAPSCRIPTS:
				texto = "«%s» no son unos mapscripts de %s." % [d["etiqueta"], d["ruta"].get_file()]
	elif not _valor.is_empty():
		var base := PksEtiquetas.de_archivo(proyecto, script_file()) if not script_file().is_empty() else PksEtiquetas.new()
		base.proyecto = proyecto
		if base.ruta_res.is_empty():
			base.ruta_res = script_file()
		texto = base.comprobar(_valor)
	aviso.text = _MARCA_AVISO + texto if not texto.is_empty() else ""
	aviso.visible = not texto.is_empty()
	boton_abrir.disabled = d["ruta"].is_empty() and _rutas_elegida().is_empty()


func _rutas_elegida() -> String:
	var i := opcion_archivo.selected
	return _rutas[i] if i >= 0 and i < _rutas.size() else ""


# --- Acciones -------------------------------------------------------------------------------

func _al_elegir_archivo(i: int) -> void:
	if _poniendo:
		return
	if modo == Modo.MAPA:
		_poner_propiedad(mapa.cabecera, &"script_file", _rutas[i])
		archivo_cambiado.emit(_rutas[i])
		refrescar()
		return
	_poniendo = true
	_rehacer_etiquetas(_rutas[i])
	_poniendo = false


func _al_elegir_etiqueta(i: int) -> void:
	if _poniendo:
		return
	var meta: Variant = opcion_etiqueta.get_item_metadata(i)
	if meta == null:
		return   # el valor que ya había (marcado)
	var etq := str(meta)
	if modo == Modo.MAPA:
		elegir(etq)
	else:
		elegir(PksEtiquetas.unir(_rutas_elegida(), etq, script_file()))


## Pone el valor (como si se eligiera en el desplegable): aplica y emite cambiado.
func elegir(v: String) -> void:
	_valor = v
	if modo == Modo.MAPA:
		_poner_propiedad(mapa.cabecera, prop, v)
	elif evento != null:
		_poner_propiedad(evento, prop, v)
	cambiado.emit(v)
	refrescar()


## Lo que hace «Nuevo…» al aceptar: añade el esqueleto al .pks elegido (o al del mapa, que se crea
## en scripts/maps/<mapa>.pks y se pone en script_file si no tenía) y lo enlaza. etiqueta «» =
## la propuesta. OK o el Error de PksEtiquetas.anadir (con el aviso a la vista).
func crear_script(tipo: int, etiqueta: String = "", texto: String = "") -> Error:
	var sf := script_file()
	var ruta := ruta_para_nuevo()
	var pk := PksEtiquetas.de_archivo(proyecto, ruta)
	var etq := etiqueta.strip_edges() if not etiqueta.strip_edges().is_empty() else pk.etiqueta_propuesta(nodo, tipo, ruta)
	var err := pk.anadir(etq, tipo, texto, ruta)
	if err != OK:
		aviso.text = _MARCA_AVISO + pk.error
		aviso.visible = true
		return err
	var cambios: Array = []
	var nuevo_archivo := sf.is_empty() and mapa != null and (modo == Modo.MAPA or _rutas_elegida().is_empty())
	if nuevo_archivo:
		cambios.append([mapa.cabecera, &"script_file", ruta])
	var v := etq if modo == Modo.MAPA else PksEtiquetas.unir(ruta, etq, ruta if nuevo_archivo else sf)
	if modo == Modo.MAPA:
		cambios.append([mapa.cabecera, prop, v])
	elif evento != null:
		cambios.append([evento, prop, v])
	if aplicar_grupo.is_valid() and cambios.size() > 1:
		aplicar_grupo.call(cambios)
	else:
		for c: Array in cambios:
			_poner_propiedad(c[0], c[1], c[2])
	if nuevo_archivo:
		archivo_cambiado.emit(ruta)
	_valor = v
	cambiado.emit(v)
	refrescar()
	return OK


## El .pks donde «Nuevo» escribe: el elegido en «Archivo»; si es «Del mapa» y no tiene, el
## propuesto (scripts/maps/<mapa>.pks).
func ruta_para_nuevo() -> String:
	var r := _rutas_elegida()
	if r.is_empty():
		r = script_file()
	if r.is_empty() and mapa != null:
		r = PksEtiquetas.ruta_propuesta(mapa)
	return r


func abrir_dialogo_nuevo() -> void:
	if dialogo == null:
		dialogo = _Dialogo.new()
		dialogo.aceptado.connect(crear_script)
		add_child(dialogo)
	var ruta := ruta_para_nuevo()
	var pk := PksEtiquetas.de_archivo(proyecto, ruta)
	dialogo.preparar(pk, ruta, nodo, plantilla, modo == Modo.MAPA)
	dialogo.popup_centered()


## Abre el .pks del valor (o el elegido) en PanelPks, en la etiqueta. null si no hay archivo.
func abrir_script() -> PanelPks:
	var d := destino()
	var ruta: String = d["ruta"] if not d["ruta"].is_empty() else _rutas_elegida()
	if ruta.is_empty():
		aviso.text = _MARCA_AVISO + "No hay .pks: crea uno con «Nuevo…»."
		aviso.visible = true
		return null
	var panel := PanelPks.abrir_ventana(self, proyecto, ruta, d["etiqueta"] if d["ruta"] == ruta else "")
	if not panel.guardado.is_connected(_al_guardar):
		panel.guardado.connect(_al_guardar)
	return panel


func _al_guardar(_ruta: String) -> void:
	refrescar()


func _poner_propiedad(objetivo: Object, p: StringName, v: Variant) -> void:
	if aplicar.is_valid():
		aplicar.call(objetivo, p, v)


func _al_cambiar_evento(ev: EventoDoc, p: StringName) -> void:
	if ev == evento and p == prop:
		var v: Variant = ev.valor(prop)
		_valor = str(v) if v != null else ""
		refrescar()


func _al_cambiar_cabecera(p: StringName) -> void:
	if p == &"script_file" or (modo == Modo.MAPA and p == prop):
		if modo == Modo.MAPA:
			_valor = str(mapa.cabecera.valor(prop))
		refrescar()


func _desconectar() -> void:
	if mapa == null:
		return
	if mapa.evento_cambiado.is_connected(_al_cambiar_evento):
		mapa.evento_cambiado.disconnect(_al_cambiar_evento)
	if mapa.cabecera_cambiada.is_connected(_al_cambiar_cabecera):
		mapa.cabecera_cambiada.disconnect(_al_cambiar_cabecera)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		_desconectar()
