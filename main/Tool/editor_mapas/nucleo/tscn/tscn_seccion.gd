class_name TscnSeccion
extends RefCounted
## Una sección de un .tscn / .tres: [gd_scene], [ext_resource], [sub_resource], [resource],
## [node], [connection] o [editable], con sus propiedades. Guarda su texto original; si nadie la
## cambia, texto() lo devuelve byte a byte. Si se cambia, se regenera con los atributos y las
## propiedades en su orden (y el resto de las secciones no se toca).

## Atributos de la cabecera que no son cadenas (van sin comillas en poner_atributo).
const ATRIBUTOS_SIN_COMILLAS := ["format", "load_steps", "unique_id", "instance", "parent_id_path",
	"owner_uid_path", "groups", "flags", "binds", "unbinds"]

var cabecera: String = ""        # «gd_scene», «gd_resource», «ext_resource», «sub_resource», «resource», «node», «connection», «editable»
var atributos: Dictionary = {}   # name, type, parent, instance, unique_id, id, path, uid… (texto crudo; orden conservado)
var propiedades: Array = []      # [[clave: String, texto_crudo: String], ...] en orden
var original: String = ""        # el texto tal cual (incluye las líneas en blanco que lo siguen)
var modificada: bool = false

## Las líneas en blanco del final de original (lo que la separa de la siguiente sección).
var _cola: String = ""


func valor(clave: String, defecto: Variant = null) -> Variant:
	var i := _indice(clave)
	if i < 0:
		return defecto
	return TscnValor.leer(propiedades[i][1])


func poner(clave: String, valor_nuevo: Variant) -> void:
	var i := _indice(clave)
	var texto_nuevo := TscnValor.escribir(valor_nuevo)
	if i >= 0:
		var viejo: String = propiedades[i][1]
		if viejo == texto_nuevo or TscnValor.iguales(TscnValor.leer(viejo), valor_nuevo):
			return
	poner_crudo(clave, texto_nuevo)


func crudo(clave: String) -> String:
	var i := _indice(clave)
	return propiedades[i][1] if i >= 0 else ""


func poner_crudo(clave: String, texto_crudo: String) -> void:
	if clave.is_empty():
		push_error("TscnSeccion.poner_crudo: clave vacía")
		return
	var i := _indice(clave)
	if i >= 0:
		if propiedades[i][1] == texto_crudo:
			return
		propiedades[i][1] = texto_crudo
	else:
		propiedades.append([clave, texto_crudo])
	modificada = true


func tiene(clave: String) -> bool:
	return _indice(clave) >= 0


func quitar(clave: String) -> void:
	var i := _indice(clave)
	if i >= 0:
		propiedades.remove_at(i)
		modificada = true


## Sin comillas: atributo("name") → "Vecina". "" si no está.
func atributo(nombre_attr: String) -> String:
	if not atributos.has(nombre_attr):
		return ""
	var crudo_attr: String = atributos[nombre_attr]
	if crudo_attr.begins_with('"'):
		var v: Variant = TscnValor.leer(crudo_attr)
		if typeof(v) == TYPE_STRING:
			return v
	return crudo_attr


## Las cadenas se ponen entre comillas; los de ATRIBUTOS_SIN_COMILLAS (unique_id, instance…), crudos.
func poner_atributo(nombre_attr: String, valor_attr: String) -> void:
	var crudo_attr := valor_attr if nombre_attr in ATRIBUTOS_SIN_COMILLAS else TscnValor.escribir(valor_attr)
	if atributos.get(nombre_attr, null) == crudo_attr:
		return
	atributos[nombre_attr] = crudo_attr
	modificada = true


func quitar_atributo(nombre_attr: String) -> void:
	if atributos.has(nombre_attr):
		atributos.erase(nombre_attr)
		modificada = true


## Solo nodos: «.» la raíz, «Objects/Vecina»…
func ruta() -> String:
	if not atributos.has("parent"):
		return "."
	var padre := atributo("parent")
	if padre == "." or padre.is_empty():
		return nombre()
	return padre + "/" + nombre()


func nombre() -> String:
	return atributo("name")


## type= o «» si es una instancia.
func tipo() -> String:
	return atributo("type")


## original si no se modificó; si no, regenerado (atributos en su orden).
func texto() -> String:
	if not modificada:
		return original
	return _cuerpo_regenerado() + _cola


func _cuerpo_regenerado() -> String:
	var partes := PackedStringArray([cabecera])
	for k in atributos:
		partes.append("%s=%s" % [k, atributos[k]])
	var s := "[" + " ".join(partes) + "]\n"
	for p in propiedades:
		if String(p[0]).is_empty():
			s += String(p[1]) + "\n"  # línea que no es «clave = valor»: tal cual
		else:
			s += "%s = %s\n" % [p[0], p[1]]
	return s


func _indice(clave: String) -> int:
	for i in propiedades.size():
		if propiedades[i][0] == clave:
			return i
	return -1


## Cambia las líneas en blanco que la separan de la siguiente (sin marcarla modificada).
func _poner_cola(cola: String) -> void:
	if cola == _cola:
		return
	original = original.substr(0, original.length() - _cola.length()) + cola
	_cola = cola


## Copia de la sección (para mover bloques sin compartir arrays).
func _copiar() -> TscnSeccion:
	var s := TscnSeccion.new()
	s.cabecera = cabecera
	s.atributos = atributos.duplicate()
	s.propiedades = propiedades.duplicate(true)
	s.original = original
	s.modificada = modificada
	s._cola = _cola
	return s
