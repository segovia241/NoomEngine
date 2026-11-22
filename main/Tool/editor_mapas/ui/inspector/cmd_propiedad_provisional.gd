extends Comando
## Sustituto de CmdPropiedad (2A, CONTRATOS.md 8.1) mientras no esté: el inspector lo usa solo si no
## encuentra la clase global CmdPropiedad (InspectorEventos._crear_comando). Mismo comportamiento:
## id = PROPIEDAD, se funde con el siguiente del mismo objetivo y propiedad, y deshacer deja la
## sección del nodo con su texto de antes (si la propiedad no estaba, la quita).

var objetivo: Object
var prop: StringName
var antes: Variant
var despues: Variant

var _tenia: bool = false
var _crudo_antes: String = ""


## Uso: Provisional.new().preparar(evento, &"range_x", 2) (como CmdPropiedad.de).
func preparar(obj: Object, propiedad: StringName, valor: Variant) -> Comando:
	id = Comando.Id.PROPIEDAD
	objetivo = obj
	prop = propiedad
	antes = obj.call(&"valor", propiedad)
	despues = valor
	var sec: TscnSeccion = obj.get(&"seccion") if &"seccion" in obj else null
	if sec != null:
		_tenia = sec.tiene(propiedad)
		_crudo_antes = sec.crudo(propiedad)
	return self


func hacer(_mapa: MapaDoc) -> void:
	var sec: TscnSeccion = objetivo.get(&"seccion") if &"seccion" in objetivo else null
	if despues == null and sec != null:
		# null = quitar la línea (un recurso que se deja vacío), como hace Godot.
		sec.quitar(prop)
		_avisar()
		return
	objetivo.call(&"poner", prop, despues)


func _avisar() -> void:
	var m: MapaDoc = objetivo.get(&"mapa") if &"mapa" in objetivo else null
	if m != null and objetivo is EventoDoc:
		m.evento_cambiado.emit(objetivo, &"casilla" if prop == &"position" else prop)


func deshacer(_mapa: MapaDoc) -> void:
	var sec: TscnSeccion = objetivo.get(&"seccion") if &"seccion" in objetivo else null
	if sec == null:
		objetivo.call(&"poner", prop, antes)
		return
	if _tenia:
		sec.poner_crudo(prop, _crudo_antes)
	else:
		sec.quitar(prop)
	_avisar()


func nombre() -> String:
	var quien: String = str(objetivo.get(&"nombre")) if &"nombre" in objetivo else ""
	return "Cambiar %s%s" % [prop, (" de " + quien) if not quien.is_empty() else ""]


func fusionar(otro: Comando) -> bool:
	if otro.get_script() != get_script() or otro.get(&"objetivo") != objetivo or otro.get(&"prop") != prop:
		return false
	despues = otro.get(&"despues")
	return true


func vacio() -> bool:
	return MapaDoc.iguales(antes, despues)
