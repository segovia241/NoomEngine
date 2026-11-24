class_name SeccionRegalos
extends SeccionDatos
## Datos > Regalos: los Pokémon que dan los scripts (`givemon`), con su especie, nivel y objeto
## (docs/NOVA_DATOS.md). Elegir el inicial aún no existe en la plantilla (docs/FALTA_FANGAME.md A,
## «Elegir el inicial»): cuando exista su estructura de datos, irá aquí.


func _init() -> void:
	super._init()
	# Los regalos se crean en los scripts (givemon), no aquí.
	_nombre_nuevo.hide()
	boton_nuevo.hide()


func usar_proyecto(p: ProyectoDatos) -> void:
	super.usar_proyecto(p)
	if p != null:
		for r in RegaloDoc.listar(p):
			docs[r.id] = r
		refrescar_lista()


func _ids() -> PackedStringArray:
	return PackedStringArray(docs.keys())


func _texto_fila(id: String) -> String:
	var r: RegaloDoc = docs.get(id, null)
	return "%s Nv. %d  (%s)" % [r.especie.capitalize(), r.nivel, id] if r != null else id


func _construir_formulario(doc: Object) -> void:
	var r: RegaloDoc = doc
	nota("En %s, línea %d. Se cambia solo la llamada givemon." % [r.script_res.trim_prefix("res://"), r.linea])
	var vista := NovaEstilo.etiqueta(r.llamada(), NovaEstilo.TEXTO_SECUNDARIO)
	var cambio := func() -> void:
		vista.text = r.llamada()
		marcar_cambio()
		titulo_form.text = _texto_fila(actual)
	fila("Especie", SelectorDex.crear("species", r.especie, "(especie)", func(nombre: String) -> void:
		r.especie = BattleTeamEditor.to_id(nombre)
		cambio.call()))
	fila("Nivel", campo_numero(r.nivel, 1, 100, func(v: int) -> void:
		r.nivel = v
		cambio.call()))
	var resumen := ObjetoJuegoDoc.resumen(proyecto)
	var op: Array = [["(ninguno)", ""]]
	var ids := PackedStringArray(resumen.keys())
	ids.sort()
	for id in ids:
		op.append(["%s (%s)" % [(resumen[id] as Dictionary)["name"], id], id])
	fila("Objeto", campo_opciones(op, r.objeto, func(v: Variant) -> void:
		r.objeto = String(v)
		cambio.call()))
	fila("Quedará", vista)
	encabezado("Inicial")
	nota("Elegir el inicial en la partida nueva aún no está en la plantilla: hoy el primer Pokémon es un givemon de un script (como estos).")
