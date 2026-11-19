@tool
extends RpgMap
## Escena base del RPG de Nova (MapTest de PokeDestiny ampliado). Muestra el sistema de
## movimiento y colisiones portado de Pokémon Esmeralda (addons/nova_rpg):
##   - Flechas: andar (girar en el sitio si cambias de dirección parado). B: correr.
##   - A: hablar / usar Surf frente al agua. Select: subir o bajar de la bici.
##   - El Bicicletero cambia la bici registrada entre la de carreras y la acrobática.
##   - Seguidores: los Pokémon del equipo con PS (cuántos: DEBUG > Flags > followers) y el
##     Acompañante, que se une al hablarle (como los aliados de B2W2).
##   - Entrenador (Joven Teo): al hablarle dice su frase y lucha; vencido, ya no vuelve a luchar.
##   - Pokémon (Lucario): al hablarle grita y empieza un combate salvaje contra él.
##   NPC de combate: metadatos del ObjectEvent en la escena (inspector > Metadata), ver
##   _on_object_interacted:
##     wild_species, wild_level                    un Pokémon salvaje (su gráfico de mapa sale solo)
##     trainer_name, trainer_team (texto de Showdown), trainer_prize, trainer_lose, trainer_after
##                                                 un entrenador; `message` es lo que dice antes
##   - Start: menú con la POKéDEX, la MOCHILA, la simulación de batalla (vuelve al mismo sitio al terminar)
##     y DEBUG (añadir objetos a la mochila y Pokémon al equipo).

const BATTLE_SCENE := "res://scenes/battle/battle_scene.tscn"
## Música de los combates salvajes: empieza con el encuentro, no al abrir el combate (B2W2).
const WILD_BATTLE_MUSIC := "res://data/music/battle_wild.tres"
## Música de los combates contra entrenadores (SEQ_BGM_VS_TRAINER): empieza al hablarle (B2W2).
const TRAINER_BATTLE_MUSIC := "res://data/music/battle_trainer.tres"
## Cañas de pescar (en B2W2 solo hay una; aquí cualquiera pesca en la tabla del mapa).
const RODS: Array[StringName] = [&"oldrod", &"goodrod", &"superrod"]
const MENU_POKEDEX := "POKéDEX"
const MENU_BAG := "MOCHILA"
const MENU_PC := "PC"
const MENU_BATTLE := "SIMULACIÓN DE BATALLA"
const MENU_OPTIONS := "OPCIONES"
const MENU_DEBUG := "DEBUG"
const MENU_EXIT := "SALIR"

var _overlay_open := false
var _last_coords := Vector2i(-999, -999)


## Con el mapa en marcha (al cargarlo o al llegar andando por una conexión). No en _ready: un mapa
## precargado como vecino pasa por _ready dormido y sin jugador.
func _on_map_ready() -> void:
	object_interacted.connect(_on_object_interacted)
	wild_encounter.connect(_on_wild_encounter)
	start_menu_items = PackedStringArray([MENU_POKEDEX, MENU_BAG, MENU_PC, MENU_BATTLE, MENU_OPTIONS, MENU_DEBUG, MENU_EXIT])
	start_menu_selected.connect(_on_start_menu_selected)
	GameState.restore_player(self)
	# Los Pokémon del mapa (wild_species) con su gráfico; los entrenadores vencidos, con su frase
	# de después.
	for o in objects:
		if o.has_meta("wild_species"):
			var g := OverworldSprites.graphics(String(o.get_meta("wild_species")))
			if g != null:
				o.set_graphics(g)
		if o.has_meta("trainer_name") and _trainer_defeated(o):
			o.message = String(o.get_meta("trainer_after", ""))
	# La Cuerda Huida lleva a la entrada de este mapa.
	PlayerData.current.escape_scene = scene_file_path
	PlayerData.current.escape_coords = player.current_coords
	# Se prepara la escena de combate (y el motor que usa) en segundo plano mientras se juega,
	# para que entrar al combate desde el menú sea inmediato.
	ResourceLoader.load_threaded_request(BATTLE_SCENE)


func _on_start_menu_selected(_index: int, label: String) -> void:
	match label:
		MENU_BATTLE:
			GameState.save_player(self)
			var scene := _battle_scene()
			# Transición de entrada de B2W2 según lo que pisa el jugador (EncounterEffects).
			set_physics_process(false)
			player.player_freeze()
			var fx := EncounterEffects.load_default().for_zone(EncounterEffects.zone_for(self))
			# El combate se prepara mientras se ve la transición: al destapar ya está listo.
			var battle := scene.instantiate()
			battle.encounter = battle.Encounter.WILD
			battle.begin_loading()
			EncounterTransition.play_into_scene(self, fx, battle)
		MENU_BAG:
			var bag := BagScreen.open_overlay(self, BagScreen.Mode.FIELD)
			_pause_for(bag)
			bag.field_action.connect(_on_field_item)
		MENU_OPTIONS:
			_pause_for(OptionsMenu.open_overlay(self))
		MENU_DEBUG:
			_pause_for(DebugMenu.open_overlay(self))
		MENU_POKEDEX:
			_pause_for(PokedexScreen.open_overlay(self))
		MENU_PC:
			_pause_for(StorageScreen.open_overlay(self))


## La escena de combate (precargada en segundo plano al llegar al mapa).
func _battle_scene() -> PackedScene:
	var st := ResourceLoader.load_threaded_get_status(BATTLE_SCENE)
	if st == ResourceLoader.THREAD_LOAD_LOADED or st == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		return ResourceLoader.load_threaded_get(BATTLE_SCENE)
	return load(BATTLE_SCENE)


## Encuentro salvaje (RpgEncounters): la música de combate empieza ya; la transición de B2W2 según
## el terreno (hierba, hierba oscura doble, agua, pesca, hierba que se mueve) y, debajo, el combate
## con esos Pokémon y su escenario.
func _on_wild_encounter(info: Dictionary) -> void:
	_start_wild_battle(info)


## Combate salvaje con `info` (como la señal wild_encounter: pokemon [{species, level}], zone,
## stage, double).
func _start_wild_battle(info: Dictionary) -> void:
	GameState.save_player(self)
	GameState.battle_stage_id = String(info.get("stage", ""))
	set_physics_process(false)
	if ResourceLoader.exists(WILD_BATTLE_MUSIC):
		RpgMusic.play(load(WILD_BATTLE_MUSIC), get_tree(), 0.0)
	var battle := _battle_scene().instantiate()
	battle.encounter = battle.Encounter.WILD
	var sets := PackedStringArray()
	for p in info["pokemon"]:
		sets.append(PartyPokemon.create(String(p["species"]), int(p["level"])).to_showdown_set())
	battle.wild_team = "\n\n".join(sets)
	if info.get("double", false):
		battle.battle_format = "gen9randomdoublesbattle"
	battle.use_encounter_music()
	battle.begin_loading()
	var fx := EncounterEffects.load_default().for_zone(String(info.get("zone", "grass")))
	EncounterTransition.play_into_scene(self, fx, battle)


## El mapa se para mientras hay una pantalla encima (mochila, debug).
func _pause_for(screen: Node) -> void:
	_overlay_open = true
	set_physics_process(false)
	player.player_freeze()
	# Algunas pantallas emiten `closed` con un valor (OptionsMenu: si se guardó).
	screen.closed.connect(func(_result: Variant = null) -> void:
		_overlay_open = false
		set_physics_process(true)
		# El equipo o el flag de seguidores pueden haber cambiado (mochila, DEBUG).
		if followers != null:
			followers.refresh()
		refresh_field_camera()
		refresh_post_fx()
		release_controls())


## Objetos de la mochila que actúan en el mapa.
func _on_field_item(item: GameItem, action: String) -> void:
	match action:
		"bicycle":
			if not player.try_toggle_bike():
				show_message("¡No puedes usar eso aquí!")
		"field_hook":
			if item.id in RODS:
				if not start_fishing():
					show_message("¡No hay agua delante para pescar!")
			else:
				show_message("%s: ¡Este no es momento de usar eso!" % item.name)
		"escape_rope":
			var pd := PlayerData.current
			if pd.escape_scene == scene_file_path:
				player.move_to_map_coords(pd.escape_coords.x, pd.escape_coords.y)
				player.object_event_turn(RpgConst.DIR_SOUTH)
			else:
				GameState.return_scene = pd.escape_scene
				GameState.return_coords = pd.escape_coords
				get_tree().change_scene_to_file(pd.escape_scene)
		_:
			show_message("%s: ¡Este no es momento de usar eso!" % item.name)


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if Engine.is_editor_hint() or player == null:
		return
	# Repelente: un paso por casilla nueva.
	if player.current_coords != _last_coords:
		if _last_coords != Vector2i(-999, -999) and PlayerData.current.step_repel():
			show_message("Se ha acabado el efecto del repelente.")
		_last_coords = player.current_coords


func _on_object_interacted(obj: ObjectEvent) -> void:
	if obj.has_meta("wild_species"):
		# Diferido: sin `message`, el mapa suelta los controles justo después de esta señal.
		_wild_npc.call_deferred(obj)
		return
	if obj.has_meta("trainer_name"):
		if not _trainer_defeated(obj):
			# Tras su frase (`message`, que enseña el mapa), el combate.
			message_finished.connect(_start_trainer_battle.bind(obj), CONNECT_ONE_SHOT)
		return
	# NPC acompañante (pair_sys de B2W2): se une al hablarle y se queda al volver a hablarle.
	if obj.name == &"Acompañante" and followers != null:
		if followers.npc == obj:
			obj.message = "Me quedo por aquí. ¡Hasta luego!"
			followers.pair_end(RpgConst.MOVEMENT_TYPE_FACE_DOWN)
		elif followers.pair_set(obj, true):
			obj.message = "¡Te acompaño! Te seguiré también si cambias de mapa."
		return
	if obj.is_follower() and obj.has_meta("pokemon"):
		return
	if obj.name == &"Bicicletero":
		if player.registered_bike == PlayerAvatar.BIKE_MACH:
			player.registered_bike = PlayerAvatar.BIKE_ACRO
			obj.message = "Te cambio la bici por la ACROBÁTICA.\n\nCon B haces el caballito; mantén B para saltar y pulsa B y una dirección a la vez para saltar de lado.\n\nPulsa Select para subirte o bajarte."
		else:
			player.registered_bike = PlayerAvatar.BIKE_MACH
			obj.message = "Te cambio la bici por la de CARRERAS.\n\nAcelera poco a poco hasta ir muy rápido.\n\nPulsa Select para subirte o bajarte."


## Pokémon del mapa (como los fijos de B2W2: EventWildBattleCall_CreateStatic): grita y, al acabar
## el grito, combate salvaje contra él con la transición del terreno.
func _wild_npc(obj: ObjectEvent) -> void:
	player_controls_locked = true
	player.player_freeze()
	var species := String(obj.get_meta("wild_species"))
	var cry := BattleStageView.species_cry(species, false)
	if cry != null:
		var p := AudioStreamPlayer.new()
		p.bus = &"Cries"
		p.stream = cry
		add_child(p)
		p.play()
		await p.finished
		p.queue_free()
	_start_wild_battle({"pokemon": [{"species": species, "level": int(obj.get_meta("wild_level", 5))}],
		"zone": EncounterEffects.zone_for(self), "stage": ""})


func _trainer_flag(obj: ObjectEvent) -> String:
	return "trainer_defeated:%s:%s" % [scene_file_path.get_file().get_basename(), obj.name]


func _trainer_defeated(obj: ObjectEvent) -> bool:
	var pd := PlayerData.current
	return pd != null and bool(pd.flags.get(_trainer_flag(obj), false))


## Combate contra un entrenador del mapa (EventTrainerBattleCall de B2W2): su música empieza de
## golpe, la transición de entrenador del terreno y debajo el combate con su equipo. Si se le
## vence, queda marcado en la partida (PlayerData.flags) y ya solo dice `trainer_after`.
func _start_trainer_battle(obj: ObjectEvent) -> void:
	if not is_instance_valid(obj):
		return
	GameState.save_player(self)
	set_physics_process(false)
	player.player_freeze()
	if ResourceLoader.exists(TRAINER_BATTLE_MUSIC):
		RpgMusic.play(load(TRAINER_BATTLE_MUSIC), get_tree(), 0.0)
	var battle := _battle_scene().instantiate()
	battle.encounter = battle.Encounter.TRAINER
	battle.trainer_name = String(obj.get_meta("trainer_name"))
	battle.trainer_team = String(obj.get_meta("trainer_team", ""))
	battle.prize_money = int(obj.get_meta("trainer_prize", 0))
	battle.trainer_lose_text = String(obj.get_meta("trainer_lose", ""))
	var flag := _trainer_flag(obj)
	battle.battle_won.connect(func() -> void:
		if PlayerData.current != null:
			PlayerData.current.flags[flag] = true)
	battle.use_encounter_music()
	battle.begin_loading()
	var fx := EncounterEffects.load_default().for_zone(EncounterEffects.zone_for(self, true))
	EncounterTransition.play_into_scene(self, fx, battle)
