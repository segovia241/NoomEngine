class_name SelectorScript3D
extends VBoxContainer
## Elegir el script .pks de un NPC, un cartel o una casilla disparadora en el editor de mapas 3D: el
## archivo (el del mapa, scripts/maps3d/<zona>.pks, u otro del proyecto), la etiqueta («script <Nombre>»),
## **Nueva etiqueta** (la añade al .pks con un mensaje de ejemplo y la elige) y **Editar script…** (el
## texto del .pks en Nova, con la comprobación del compilador). Sin etiqueta: el NPC dice su mensaje.

signal cambiado(script_pks: String, etiqueta: String)

var raiz_abs := ""
var zona := ""
## «npc», «cartel» o «casilla»: el ejemplo de Nueva etiqueta.
var tipo := "npc"
var base_nombre := "Script"
var lista_archivo: OptionButton
var lista_etiqueta: OptionButton
var boton_nueva: Button
var boton_editar: Button
var dialogo: DialogoScriptPks
var _archivos: PackedStringArray = PackedStringArray()
var _etiquetas: PackedStringArray = PackedStringArray()
var _script := ""
var _etiqueta := ""
var _llenando := false


func _init() -> void:
	lista_archivo = OptionButton.new()
	lista_archivo.fit_to_longest_item = false
	lista_archivo.tooltip_text = "El archivo .pks (el del mapa: scripts/maps3d/<zona>.pks)"
	lista_archivo.item_selected.connect(func(i: int) -> void:
		if _llenando:
			return
		_script = "" if i == 0 else _archivos[i - 1]
		_etiqueta = ""
		_llenar()
		cambiado.emit(_script, _etiqueta))
	add_child(NovaFilaCampo.crear("Script", lista_archivo, 90))
	lista_etiqueta = OptionButton.new()
	lista_etiqueta.fit_to_longest_item = false
	lista_etiqueta.tooltip_text = "La etiqueta que corre (script <Nombre> del .pks); ninguna: dice su mensaje"
	lista_etiqueta.item_selected.connect(func(i: int) -> void:
		if _llenando:
			return
		_etiqueta = "" if i == 0 else _etiquetas[i - 1]
		cambiado.emit(_script, _etiqueta))
	add_child(NovaFilaCampo.crear("Etiqueta", lista_etiqueta, 90))
	var fila := HBoxContainer.new()
	add_child(fila)
	boton_nueva = NovaEstilo.boton("Nueva etiqueta")
	boton_nueva.tooltip_text = "Añade al .pks una etiqueta con un mensaje de ejemplo y la elige"
	boton_nueva.pressed.connect(nueva_etiqueta)
	fila.add_child(boton_nueva)
	boton_editar = NovaEstilo.boton("Editar script…")
	boton_editar.tooltip_text = "Abre el .pks para escribirlo (con la comprobación del compilador)"
	boton_editar.pressed.connect(func() -> void: dialogo.abrir(raiz_abs, ruta()))
	fila.add_child(boton_editar)
	dialogo = DialogoScriptPks.new()
	dialogo.guardado.connect(func() -> void: _llenar())
	add_child(dialogo)


## El .pks en uso (el del mapa si no hay otro).
func ruta() -> String:
	return _script if not _script.is_empty() else ScriptsPks3D.del_mapa(zona)


func poner(raiz: String, zona_mapa: String, script_pks: String, etiqueta: String) -> void:
	raiz_abs = raiz
	zona = zona_mapa
	_script = script_pks
	_etiqueta = etiqueta
	_llenar()


func _llenar() -> void:
	_llenando = true
	_archivos = ScriptsPks3D.archivos(raiz_abs)
	_archivos.erase(ScriptsPks3D.del_mapa(zona))
	lista_archivo.clear()
	lista_archivo.add_item("El del mapa (%s.pks)" % zona)
	for a in _archivos:
		lista_archivo.add_item(a.trim_prefix("res://"))
	lista_archivo.select(0 if _script.is_empty() or _script == ScriptsPks3D.del_mapa(zona) else _archivos.find(_script) + 1)
	_etiquetas = ScriptsPks3D.etiquetas(raiz_abs, ruta())
	lista_etiqueta.clear()
	lista_etiqueta.add_item("(ninguna: dice su mensaje)")
	for e in _etiquetas:
		lista_etiqueta.add_item(e)
	lista_etiqueta.select(_etiquetas.find(_etiqueta) + 1)
	_llenando = false


## Añade una etiqueta nueva al .pks y la elige (emite cambiado).
func nueva_etiqueta() -> String:
	var e := ScriptsPks3D.nueva_etiqueta(raiz_abs, ruta(), "%s_%s" % [zona.to_pascal_case(), base_nombre], tipo)
	_etiqueta = e
	_llenar()
	cambiado.emit(_script, _etiqueta)
	return e
