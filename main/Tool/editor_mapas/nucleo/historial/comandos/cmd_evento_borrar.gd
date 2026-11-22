## Borrar uno o varios eventos (Supr). El jugador no se borra. Paquete 2A (CONTRATOS.md, 8.1).
class_name CmdEventoBorrar
extends CmdEventoBase

var rutas: PackedStringArray = []


## null si no queda ninguno que se pueda borrar (el jugador y los null no cuentan).
static func de(mapa: MapaDoc, eventos: Array[EventoDoc]) -> CmdEventoBorrar:
	var cmd := CmdEventoBorrar.new()
	for e in eventos:
		if e == null or e.clase == &"PlayerAvatar" or e.ruta in cmd.rutas or mapa.doc.nodo(e.ruta) == null:
			continue
		# Uno que cuelga de otro que también se borra va con él.
		var dentro := false
		for otra in cmd.rutas:
			dentro = dentro or e.ruta.begins_with(otra + "/")
		if not dentro:
			cmd.rutas.append(e.ruta)
	return cmd if not cmd.rutas.is_empty() else null


## Los local_id de los que se borran (la interfaz avisa: los scripts pueden nombrarlos).
func local_ids(mapa: MapaDoc) -> PackedInt32Array:
	var r := PackedInt32Array()
	for ruta in rutas:
		var e := mapa.evento_por_ruta(ruta)
		if e != null and e.clase == &"ObjectEvent" and int(e.valor(&"local_id")) != 0:
			r.append(int(e.valor(&"local_id")))
	return r


func nombre() -> String:
	return "Borrar %s" % (rutas[0].get_file() if rutas.size() == 1 else "%d eventos" % rutas.size())


func _aplicar(mapa: MapaDoc) -> void:
	for ruta in rutas:
		mapa.doc.quitar_nodo(ruta)
