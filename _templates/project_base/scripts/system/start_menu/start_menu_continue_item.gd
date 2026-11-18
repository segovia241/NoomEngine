class_name StartMenuContinueItem
extends StartMenuItem
## La opción CONTINUAR (scenes/system/start_menu/start_menu_continue_item.tscn): el panel grande
## de B2W2 con la partida guardada (pokebw2 res/text/system/start_menu.txt): nombre del jugador,
## tiempo de juego, Pokédex y medallas. Lee la partida de StartMenu.save_data.
##   %Label    CONTINUAR
##   %Name     nombre del jugador
##   %Time     «Tiempo: H:MM»       (texto: START_MENU_TIME)
##   %Pokedex  «Pokédex: N»         (texto: START_MENU_POKEDEX)
##   %Badges   «Medallas: N»        (texto: START_MENU_BADGES)


func refresh() -> void:
	super.refresh()
	var pd: PlayerData = menu.save_data if menu != null and "save_data" in menu else null
	_put("%Name", pd.player_name if pd != null else "")
	_put("%Time", tr("START_MENU_TIME") % (pd.play_time_text() if pd != null else "0:00"))
	_put("%Pokedex", tr("START_MENU_POKEDEX") % (pd.pokedex.seen_count() if pd != null else 0))
	_put("%Badges", tr("START_MENU_BADGES") % (pd.badges.size() if pd != null else 0))


func _put(node: String, text: String) -> void:
	var label := get_node_or_null(node) as Label
	if label != null:
		label.text = text
