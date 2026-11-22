class_name EventosInstantanea
extends RefCounted
## Foto de la ESTRUCTURA de un TscnDocumento (qué secciones hay y en qué orden, las líneas en
## blanco que las separan y la cabecera [gd_scene], con su load_steps) para que los comandos de
## eventos (2A) se deshagan dejando el texto byte a byte como estaba.
##
## No guarda el contenido de las secciones: las secciones son objetos que se conservan (una
## borrada sigue viva en la foto y vuelve tal cual). Lo que cambia dentro de una sección
## existente (una propiedad) lo guarda `estado_prop` / `restaurar_prop`, propiedad a propiedad,
## y `normalizar` le quita la marca de modificada si ha vuelto a ser igual que su texto original.
##
## Por qué no una foto entera de todas las secciones: las capas (tile_map_data) y la raíz
## (metadata/nova_borde) se escriben al guardar desde el modelo vivo; volver a su texto de antes de
## un guardado las dejaría desfasadas. Solo se tocan el orden, las colas y la cabecera.
## Uso interno del paquete 2A (comandos de eventos y CmdPropiedad).

var _orden: Array[TscnSeccion] = []
var _colas: Array[String] = []
var _cab_atributos: Dictionary = {}
var _cab_original: String = ""
var _cab_modificada: bool = false
var _cab_cola: String = ""


static func de(doc: TscnDocumento) -> EventosInstantanea:
	var f := EventosInstantanea.new()
	f._orden = doc.secciones.duplicate()
	for s in doc.secciones:
		f._colas.append(s._cola)
	if not doc.secciones.is_empty():
		var c := doc.secciones[0]
		f._cab_atributos = c.atributos.duplicate()
		f._cab_original = c.original
		f._cab_modificada = c.modificada
		f._cab_cola = c._cola
	return f


## Misma lista de secciones (los mismos objetos, en el mismo orden) que el documento.
func igual_a(doc: TscnDocumento) -> bool:
	if doc.secciones.size() != _orden.size():
		return false
	for i in _orden.size():
		if doc.secciones[i] != _orden[i]:
			return false
	return true


func restaurar(doc: TscnDocumento) -> void:
	doc.secciones.assign(_orden)
	for i in _orden.size():
		_orden[i]._poner_cola(_colas[i])
	if not _orden.is_empty():
		var c := _orden[0]
		c.atributos = _cab_atributos.duplicate()
		c.original = _cab_original
		c.modificada = _cab_modificada
		c._cola = _cab_cola
	doc._estructura_cambiada = true


# --- Una propiedad de una sección ------------------------------------------------------------------

## {"tiene": bool, "crudo": String, "indice": int} de la propiedad clave.
static func estado_prop(sec: TscnSeccion, clave: String) -> Dictionary:
	for i in sec.propiedades.size():
		if sec.propiedades[i][0] == clave:
			return {"tiene": true, "crudo": sec.propiedades[i][1], "indice": i}
	return {"tiene": false, "crudo": "", "indice": -1}


## Deja la propiedad como en el estado (en su sitio: una que se quitó vuelve a su posición).
static func restaurar_prop(sec: TscnSeccion, clave: String, estado: Dictionary) -> void:
	var ahora := estado_prop(sec, clave)
	if ahora == estado:
		return
	if ahora["tiene"]:
		sec.propiedades.remove_at(ahora["indice"])
	if estado["tiene"]:
		var i := clampi(int(estado["indice"]), 0, sec.propiedades.size())
		sec.propiedades.insert(i, [clave, estado["crudo"]])
	sec.modificada = true
	normalizar(sec)


## Atributo de la cabecera de una sección (name, parent…): "" = no estaba.
static func restaurar_atributo(sec: TscnSeccion, nombre: String, crudo: String) -> void:
	if crudo.is_empty():
		sec.quitar_atributo(nombre)
	elif sec.atributos.get(nombre, "") != crudo:
		sec.atributos[nombre] = crudo
		sec.modificada = true


## Si la sección vuelve a decir lo mismo que su texto original, deja de estar modificada (y
## texto() vuelve a dar el original byte a byte).
static func normalizar(sec: TscnSeccion) -> void:
	if not sec.modificada or sec.original.is_empty():
		return
	var tmp := TscnDocumento.new()
	var trozos: Array[TscnSeccion] = []
	if not tmp._analizar(sec.original, trozos) or trozos.size() != 1:
		return
	var o := trozos[0]
	if o.cabecera == sec.cabecera and o.atributos == sec.atributos and o.propiedades == sec.propiedades:
		sec.modificada = false
