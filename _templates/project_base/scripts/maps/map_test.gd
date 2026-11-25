@tool
extends RpgMap
## Escena base del RPG de Nova (MapTest de PokeDestiny ampliado). Muestra el sistema de
## movimiento y colisiones portado de Pokémon Esmeralda (addons/nova_rpg):
##   - Flechas: andar (girar en el sitio si cambias de dirección parado). B: correr.
##   - A: hablar / usar Surf frente al agua. Select: subir o bajar de la bici.
##   - El Bicicletero cambia la bici registrada entre la de carreras y la acrobática.
##   - Seguidores: los Pokémon del equipo con PS (cuántos: DEBUG > Flags > followers) y el
##     Acompañante, que se une al hablarle (como los aliados de B2W2).
##   - NPC con scripts .pks (script_file = res://scripts/maps/map_test.pks; docs/SCRIPTING.md):
##     Joven Teo (combate de entrenador), Lucario (combate salvaje; desaparece al vencerlo o
##     capturarlo), la Profesora (regala un Pokémon una vez), la Meteoróloga (cambia el clima) y el
##     Contador (vars y switch) y la Criadora (un Charmander a 1 punto del nivel 35: setmonexpleft). Los combates que piden los scripts los empieza
##     _on_battle_requested, como los de la hierba.
##   - Un NPC Pokémon lleva el metadato «overworld_species» (p. ej. "lucario"): su gráfico de mapa.
##   - La Tendera (pokemart: tienda con COMPRAR / VENDER) y dos Poké Balls en el suelo (finditem).
##   - Start: menú con la POKéDEX, la MOCHILA, el PC, GUARDAR, la simulación de batalla (vuelve al mismo sitio al terminar)
##     y DEBUG (añadir objetos a la mochila y Pokémon al equipo).

const BATTLE_SCENE := "res://scenes/battle/battle_scene.tscn"
## Música de los combates salvajes: empieza con el encuentro, no al abrir el combate (B2W2).
const WILD_BATTLE_MUSIC := "res://data/music/battle_wild.tres"
## Música de los combates contra entrenadores (SEQ_BGM_VS_TRAINER): empieza al hablarle (B2W2).
const TRAINER_BATTLE_MUSIC := "res://data/music/battle_trainer.tres"
## Cañas de pescar (en B2W2 solo hay una; aquí cualquiera pesca en la tabla del mapa).
const RODS: Array[StringName] = [&"oldrod", &"goodrod", &"superrod"]
## Aspectos del jugador (PlayerData.appearance 0 y 1).
const BOY_GRAPHICS := "res://data/characters/player_normal.tres"
const GIRL_GRAPHICS := "res://data/characters/player_girl.tres"
const MENU_POKEDEX := "POKéDEX"
const MENU_POKEMON := "POKéMON"
const MENU_BAG := "MOCHILA"
const MENU_PC := "PC"
const MENU_BATTLE := "SIMULACIÓN DE BATALLA"
const MENU_SAVE := "GUARDAR"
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
	battle_requested.connect(_on_battle_requested)
	start_menu_items = PackedStringArray([MENU_POKEDEX, MENU_POKEMON, MENU_BAG, MENU_PC, MENU_SAVE, MENU_BATTLE, MENU_OPTIONS, MENU_DEBUG, MENU_EXIT])
	start_menu_selected.connect(_on_start_menu_selected)
	GameState.restore_player(self)
	# Aspecto elegido en la nueva partida (PlayerData.appearance: 0 chico, 1 chica).
	if PlayerData.current.appearance == 1:
		player.graphics_normal = load(GIRL_GRAPHICS)
		if player.graphics != null and player.graphics.texture == (load(BOY_GRAPHICS) as RpgObjectGraphics).texture:
			player.set_graphics_id(player.graphics_normal)
	# Pantallas que abren los scripts (pokemart y el PC del Centro: special(ShowPokemonStorageSystemPC)).
	# Funciones estáticas, no lambdas: una lambda de este script guardada en un static var de NovaScript
	# hace que Godot 4.7 libere dos veces su memoria al cerrar el juego (GDScriptLanguage::finish ->
	# «double free or corruption», código 134).
	NovaScript.register_screen("shop", ShopScreen.open_for_script)
	NovaScript.register_screen("pc", StorageScreen.open_for_script)
	NovaScript.register_screen("teachmove", AprenderMovimiento.open_for_script)
	NovaScript.register_screen("starter", EleccionInicial.open_for_script)
	# Los NPC Pokémon (metadato overworld_species) con su gráfico de mapa.
	for o in objects:
		if o.has_meta("overworld_species"):
			var g := OverworldSprites.graphics(String(o.get_meta("overworld_species")))
			if g != null:
				o.set_graphics(g)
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
		MENU_POKEMON:
			_pause_for(PartyScreen.open_overlay(self))
		MENU_PC:
			_pause_for(StorageScreen.open_overlay(self))
		MENU_SAVE:
			_pause_for(SaveScreen.open_overlay(self))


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
	var salvajes: Array[PartyPokemon] = []
	for p in info["pokemon"]:
		var pk := PartyPokemon.create(String(p["species"]), int(p["level"]))
		if pk == null:
			push_error("map_test: especie desconocida «%s»" % p["species"])
			continue
		if not String(p.get("item", "")).is_empty() and String(p.get("item", "")) != "none":
			pk.item = StringName(p["item"])
		salvajes.append(pk)
		sets.append(pk.to_showdown_set())
	battle.wild_team = "\n\n".join(sets)
	battle.wild_party = salvajes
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
		if _last_coords != Vector2i(-999, -999):
			PlayerData.current.count_step()
		if _last_coords != Vector2i(-999, -999) and PlayerData.current.step_repel():
			show_message("Se ha acabado el efecto del repelente.")
		_last_coords = player.current_coords


func _on_object_interacted(obj: ObjectEvent) -> void:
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


## Combate pedido por un script (trainerbattle, dowildbattle: PksScriptContext.start_battle). El
## script se queda esperando y sigue al volver al mapa (NovaScript.resume_pending).
func _on_battle_requested(info: Dictionary) -> void:
	match String(info.get("kind", "")):
		"wild":
			_start_wild_battle({"pokemon": info.get("pokemon", []), "zone": EncounterEffects.zone_for(self),
				"stage": String(info.get("stage", "")), "double": bool(info.get("double", false))})
		"trainer":
			_start_trainer_battle(info)


## Combate contra un entrenador (EventTrainerBattleCall de B2W2): su música empieza de golpe, la
## transición de entrenador del terreno y debajo el combate con su equipo (info de
## PksCommands._trainer_battle: name, team, prize, lose_text, format).
func _start_trainer_battle(info: Dictionary) -> void:
	GameState.save_player(self)
	set_physics_process(false)
	player.player_freeze()
	# La de su clase (líderes, rival…: TrainerData.battle_track) o la de entrenador.
	var music: RpgMusicTrack = info.get("battle_music")
	if music == null and ResourceLoader.exists(TRAINER_BATTLE_MUSIC):
		music = load(TRAINER_BATTLE_MUSIC)
	if music != null:
		RpgMusic.play(music, get_tree(), 0.0)
	var battle := _battle_scene().instantiate()
	battle.encounter = battle.Encounter.TRAINER
	battle.trainer_name = String(info.get("name", ""))
	battle.trainer_team = String(info.get("team", ""))
	battle.prize_money = int(info.get("prize", 0))
	battle.trainer_lose_text = String(info.get("lose_text", ""))
	battle.trainer_sprite = String(info.get("sprite", ""))
	if info.get("win_music") != null:
		battle.win_trainer_music = info["win_music"]
	# trainerbattle_two_trainers: el segundo entrenador.
	var second: Dictionary = info.get("second", {})
	if not second.is_empty():
		battle.trainer2_name = String(second.get("name", ""))
		battle.trainer2_lose_text = String(second.get("lose_text", ""))
		battle.trainer2_sprite = String(second.get("sprite", ""))
	if not String(info.get("format", "")).is_empty():
		battle.battle_format = String(info["format"])
	battle.use_encounter_music()
	battle.begin_loading()
	var fx := EncounterEffects.load_default().for_zone(EncounterEffects.zone_for(self, true))
	EncounterTransition.play_into_scene(self, fx, battle)
