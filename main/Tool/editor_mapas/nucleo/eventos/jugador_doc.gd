class_name JugadorDoc
extends ObjetoDoc
## El PlayerAvatar del mapa (addons/nova_rpg/player_avatar.gd, extiende ObjectEvent): en el
## editor se mueve (su casilla); se enseñan su gráfico y su movimiento. map_allows_running y map_allows_cycling son suyos pero los
## enseña la cabecera (CabeceraDoc.PROPIEDADES_JUGADOR). No se borra, duplica ni copia.

const SCRIPT_JUGADOR := "res://addons/nova_rpg/player_avatar.gd"
const MOVIMIENTO_JUGADOR := 11        # MOVEMENT_TYPE_PLAYER (el de player_avatar.gd)


func nombre_tipo() -> String:
	return "Jugador"


func variante() -> Variante:
	return Variante.PNJ


func _crear_campos() -> Array[CampoEvento]:
	var base := super()
	return [
		base[0],                     # casilla
		base[1],                     # graphics (su sprite en el lienzo)
		CampoEvento.crear(&"movement_type", "Movimiento", CampoEvento.Tipo.ENUM, MOVIMIENTO_JUGADOR,
			"El del jugador es PLAYER (lo mueve el mando).").con_opciones(movimientos()),
		CampoEvento.crear(&"map_allows_running", "Se puede correr", CampoEvento.Tipo.BOOL, true,
			"En este mapa (lo edita la cabecera)."),
		CampoEvento.crear(&"map_allows_cycling", "Se puede ir en bici", CampoEvento.Tipo.BOOL, true,
			"En este mapa (lo edita la cabecera)."),
	]
