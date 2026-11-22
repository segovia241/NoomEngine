class_name DisparadorDoc
extends EventoDoc
## Un RpgCoordEvent (addons/nova_rpg/rpg_coord_event.gd): un rectángulo de casillas (size, desde
## la del nodo) que corre un script al pisarlo, si trigger_var vale trigger_value (o está vacía) y
## done_flag no está puesto. (La fase 5 añade `weather`.)

const SCRIPT := "res://addons/nova_rpg/rpg_coord_event.gd"


func nombre_tipo() -> String:
	return "Disparador"


func rectangulo() -> Rect2i:
	return Rect2i(casilla(), tamano())


func _crear_campos() -> Array[CampoEvento]:
	return [
		_campo_casilla(),
		CampoEvento.crear(&"size", "Tamaño", CampoEvento.Tipo.TAMANO, Vector2i(1, 1), "Casillas que ocupa (ancho, alto)."),
		CampoEvento.crear(&"script_label", "Script", CampoEvento.Tipo.ETIQUETA_PKS, "",
			"Etiqueta del .pks del mapa (script_file) o «res://x.pks:Etiqueta»."),
		CampoEvento.crear(&"trigger_var", "Var", CampoEvento.Tipo.VAR, "", "Var que hace falta (vacía = siempre)."),
		CampoEvento.crear(&"trigger_value", "Valor", CampoEvento.Tipo.ENTERO, 0, "El que debe tener la var.").con_rango(-32768, 65535),
		CampoEvento.crear(&"done_flag", "Flag", CampoEvento.Tipo.FLAG, "", "Si está puesto, no salta (el script lo pone: una sola vez)."),
	]
