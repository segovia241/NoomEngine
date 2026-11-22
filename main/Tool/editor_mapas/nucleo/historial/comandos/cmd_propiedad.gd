## Cambiar una propiedad (todo lo del inspector se deshace, también la cabecera y las conexiones;
## CONTRATOS.md, 8.1). id = PROPIEDAD: se funde con el siguiente si es del mismo objetivo y la
## misma propiedad (escribir en un campo de texto es una sola entrada).
##
## Objetivos: un EventoDoc, la CabeceraDoc del mapa o cualquier objeto con `mapa: MapaDoc`,
## `valor(prop)` y `poner(prop, valor)` y su sección (`seccion: TscnSeccion` o `sub_id` de un
## sub_resource, como ConexionDoc cuando 3B le dé poner). Las props «metadata/<clave>» van por
## metadata() / poner_metadata() (atributos personalizados, 8D).
##
## Deshacer no vuelve a escribir el valor viejo con TscnValor: devuelve la línea de la propiedad
## tal cual estaba (en su sitio, o quitada si no estaba) y la estructura del documento (los
## ext_resource que añadió un recurso), así el texto queda byte a byte como antes.
class_name CmdPropiedad
extends Comando

var objetivo: Object                  # EventoDoc, CabeceraDoc o ConexionDoc
var prop: StringName
var antes: Variant
var despues: Variant

var _hecho: bool = false
var _sec: TscnSeccion
var _estado_antes: Dictionary = {}
var _estado_despues: Dictionary = {}
var _estructura_antes: EventosInstantanea
var _estructura_despues: EventosInstantanea   # null si la estructura no cambió


func _init() -> void:
	id = Id.PROPIEDAD


## null si el objetivo no vale, la propiedad no se puede editar en él o el valor ya es ese.
static func de(obj: Object, p: StringName, valor: Variant) -> CmdPropiedad:
	if obj == null or not obj.has_method("valor") or not obj.has_method("poner"):
		push_error("CmdPropiedad.de: el objetivo no tiene valor() / poner()")
		return null
	if obj is EventoDoc and not (obj as EventoDoc).editable(p):
		return null
	var cmd := CmdPropiedad.new()
	cmd.objetivo = obj
	cmd.prop = p
	cmd.antes = cmd._leer()
	cmd.despues = valor
	if cmd._mapa() == null or cmd._seccion() == null:
		push_error("CmdPropiedad.de: «%s» no tiene mapa o sección" % p)
		return null
	if MapaDoc.iguales(cmd.antes, valor):
		return null
	return cmd


func hacer(mapa: MapaDoc) -> void:
	if not _hecho:
		_sec = _seccion()
		_estructura_antes = EventosInstantanea.de(mapa.doc)
		_estado_antes = EventosInstantanea.estado_prop(_sec, String(prop))
		_escribir(despues)
		_estado_despues = EventosInstantanea.estado_prop(_sec, String(prop))
		if not _estructura_antes.igual_a(mapa.doc):
			_estructura_despues = EventosInstantanea.de(mapa.doc)
		_hecho = true
		return
	if _estructura_despues != null:
		_estructura_despues.restaurar(mapa.doc)
	EventosInstantanea.restaurar_prop(_sec, String(prop), _estado_despues)
	_avisar(mapa)


func deshacer(mapa: MapaDoc) -> void:
	if not _hecho:
		return
	EventosInstantanea.restaurar_prop(_sec, String(prop), _estado_antes)
	if _estructura_despues != null:
		_estructura_antes.restaurar(mapa.doc)
	_avisar(mapa)


func nombre() -> String:
	var quien := ""
	if objetivo is EventoDoc:
		quien = " de " + (objetivo as EventoDoc).nombre
	elif objetivo is CabeceraDoc:
		quien = " del mapa"
	return "Cambiar %s%s" % [prop, quien]


## El siguiente cambio del mismo objetivo y propiedad (ya hecho): este se queda con su «después».
func fusionar(otro: Comando) -> bool:
	if not (otro is CmdPropiedad):
		return false
	var o := otro as CmdPropiedad
	if o.objetivo != objetivo or o.prop != prop or not o._hecho or not _hecho:
		return false
	despues = o.despues
	_estado_despues = o._estado_despues
	if o._estructura_despues != null:
		_estructura_despues = o._estructura_despues
	return true


func vacio() -> bool:
	return _hecho and _estado_antes == _estado_despues and _estructura_despues == null


# --- Interno -----------------------------------------------------------------------------------

func _es_metadata() -> bool:
	return String(prop).begins_with("metadata/")


func _leer() -> Variant:
	if _es_metadata():
		return (objetivo.call("metadata") as Dictionary).get(String(prop).trim_prefix("metadata/"))
	return objetivo.call("valor", prop)


func _escribir(v: Variant) -> void:
	if _es_metadata():
		objetivo.call("poner_metadata", String(prop).trim_prefix("metadata/"), v)
	else:
		objetivo.call("poner", prop, v)


func _mapa() -> MapaDoc:
	var m: Variant = objetivo.get("mapa")
	return m as MapaDoc if m is MapaDoc else null


## La sección donde vive la propiedad.
func _seccion() -> TscnSeccion:
	var m := _mapa()
	if objetivo is CabeceraDoc:
		if prop in CabeceraDoc.PROPIEDADES_JUGADOR:
			return m.jugador.seccion if m.jugador != null else null
		return m.doc.raiz()
	var s: Variant = objetivo.get("seccion")
	if s is TscnSeccion:
		return s
	var sub_id: Variant = objetivo.get("sub_id")
	if sub_id is String and m != null:
		return m.doc.sub(sub_id)
	return null


func _avisar(mapa: MapaDoc) -> void:
	if objetivo is EventoDoc:
		mapa.evento_cambiado.emit(objetivo, &"casilla" if prop == &"position" else prop)
	elif objetivo is CabeceraDoc:
		mapa.cabecera_cambiada.emit(prop)
	elif objetivo is ConexionDoc:
		mapa.conexiones_cambiadas.emit()
