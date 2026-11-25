extends Control
## Simulación de batalla del RPG base: un combate individual con equipos aleatorios
## (gen9randombattle) contra la IA, jugado con el motor nativo de Showdown (addons/nova_battle,
## PSBattleRunner). Se abre desde el menú de Start del mapa y, al terminar, vuelve al mapa
## (GameState guarda dónde estaba el jugador).
##
## Controles: arriba/abajo eligen, A confirma, B vuelve atrás. Los mensajes avanzan solos o con A.
##
## Secuencia de un ataque (pokeemerald BattleScript_HitFromAtkAnimation, Essentials
## pbHitAndHPLossAnimation y B2W2 btlv_scu): «¡X usó Y!» -> cámara al atacante y embestida ->
## cámara al objetivo -> golpe (sonido según eficacia + parpadeo) a la vez que baja la barra de PS
## -> la cámara vuelve -> «¡Un golpe crítico!» -> «¡Es supereficaz!». Al debilitarse: grito más
## grave, sonido, se hunde bajo su suelo, el cuadro de PS se va -> «¡X se debilitó!».
## Cada paso espera al anterior: el registro de Showdown se convierte en una cola de pasos
## (mensajes y animaciones) que _run_queue() ejecuta de uno en uno.
##
## El escenario (fondo, suelos, música y cámara) es un BattleStage dibujado por BattleStageView:
## `stage` en el inspector, o GameState.battle_stage_id desde el mapa, o el del nodo Stage, o
## `stage_id`.
##
## Todo lo visual son nodos de la escena (scenes/battle/battle_scene.tscn), editables con el
## editor de Godot: se mueven, se cambian sus estilos y textos sin tocar código.
##   Stage/World/PlayerSpot y FoeSpot   dónde van el suelo y el Pokémon de cada lado
##   %FoeHud, %PlayerHud                cuadros de PS con los gráficos de B2W2
##                                      (scenes/battle/battle_hud_foe.tscn y battle_hud_player.tscn)
##   %BottomBar                         franja de abajo
##   %MessageBox/%MessageLabel          caja de mensajes
##   %CommandPanel/%CommandItems        acciones y movimientos
##   %PartyPanel/%PartyItems            elegir Pokémon del equipo

## Animaciones comunes de Essentials por estado (GameData::Status#animation).
const STATUS_ANIMS := {"brn": "burn", "par": "paralysis", "psn": "poison", "tox": "toxic", "slp": "sleep",
	"frz": "frozen"}
const WEATHER_ANIMS := {"RainDance": "rain", "SunnyDay": "sun", "Sandstorm": "sandstorm", "Hail": "hail",
	"Snow": "snow", "Snowscape": "snow", "PrimordialSea": "heavy_rain", "DesolateLand": "harsh_sun",
	"DeltaStream": "strong_winds"}
const TERRAIN_ANIMS := {"Electric Terrain": "electric_terrain", "Grassy Terrain": "grassy_terrain",
	"Misty Terrain": "misty_terrain", "Psychic Terrain": "psychic_terrain"}
## Sufijo de la elección de Showdown por mecánica ("move 1 mega").
const MECHANIC_CHOICE := {"mega": "mega", "megax": "megax", "megay": "megay", "ultra": "ultra",
	"zmove": "zmove", "dynamax": "dynamax", "tera": "terastallize"}

## Experiencia ganada por un Pokémon de la partida (party_index en PlayerData.party).
signal exp_gained(party_index: int, amount: int, participant: bool)
## Un Pokémon de la partida sube de nivel.
signal leveled_up(party_index: int, new_level: int)
## Un Pokémon de la partida evoluciona en mitad del combate (flag battle_evolution).
signal evolved_in_battle(party_index: int, species: String)
## Mecánica disponible: la ofrece el combate en la petición del turno (lista de tipos).
signal mechanic_available(kinds: Array)
## El jugador activa o desactiva la mecánica en el menú de movimientos.
signal mechanic_toggled(kind: String, active: bool)
## Una mecánica ocurre en el combate (de cualquier lado): "mega", "primal", "ultra", "zmove",
## "dynamax", "tera". info: {name, species, ...}.
signal mechanic_triggered(kind: String, side: String, slot: int, info: Dictionary)
## Se activó la habilidad de un Pokémon (ventana de habilidad de B2W2): lado ("p1"/"p2"), puesto,
## nombre y habilidad (en español si se conoce).
signal ability_shown(side: String, slot: int, pokemon: String, ability: String)
## El jugador ha ganado el combate (antes de los mensajes del final).
signal battle_won
## Se ha atrapado un Pokémon salvaje (ya está en el equipo o en el PC; `where`: "party", "pc" o "").
signal pokemon_caught(pokemon: PartyPokemon, where: String)
## Respuesta a una pregunta de sí o no (_ask_yes_no).
signal _choice_made(yes: bool)
const STATUS_NAMES := {"brn": "QUE", "par": "PAR", "slp": "DOR", "frz": "CON", "psn": "ENV", "tox": "ENV"}
const STATUS_TEXT := {"brn": "se ha quemado", "par": "está paralizado", "slp": "se ha dormido",
	"frz": "se ha congelado", "psn": "ha sido envenenado", "tox": "ha sido gravemente envenenado"}
const STAT_NAMES := {"atk": "Ataque", "def": "Defensa", "spa": "At. Esp.", "spd": "Def. Esp.",
	"spe": "Velocidad", "accuracy": "Precisión", "evasion": "Evasión"}

enum Mode { LOADING, MESSAGES, MAIN, MOVES, PARTY, END, BAG, TARGET, PARTY_SCREEN, CHOICE }
const WIN_WILD_MUSIC := "res://data/music/battle_win_wild.tres"
const WIN_TRAINER_MUSIC := "res://data/music/battle_win_trainer.tres"
## Multiplicador del dinero perdido por número de medallas (pokebw2 LOST_MONEY_MULTIPLIERS).
const LOST_MONEY_MULTIPLIERS := [2, 4, 6, 9, 12, 16, 20, 25, 30]

## Escena a la que volver si no la indica GameState (p. ej. al abrirla con F6).
@export_file("*.tscn") var fallback_scene: String = "res://scenes/maps/map_test.tscn"
## Semilla del combate ("" = aleatoria).
@export var battle_seed: String = ""
## Escenario del combate. Vacío: el de GameState.battle_stage_id o, si no, `stage_id`.
@export var stage: BattleStage
## Escenario por defecto (id en res://data/battle_stages/).
@export var stage_id: String = "field"
## Formato de Showdown del combate. Las mecánicas dependen de la generación: gen6/gen7
## Megaevolución (y Movimientos Z en gen7), gen8 Dinamax, gen9 Teracristalización.
@export var battle_format := "gen9randombattle"

@export_group("Experiencia")
## Reglas de experiencia (por defecto las de las últimas generaciones). `enabled` la activa o
## desactiva en este combate; la propiedad del proyecto nova_rpg/battle/exp_gain, en todo el juego.
@export var exp_rules: ExpRules
## Subida de nivel como B2W2 (BattleClient_ScExpGain de pokebw2): la barra se llena con
## `sound_exp`, al llenarse suena `sound_exp_full`, nivel y PS nuevos, el efecto
## `level_up_animation` sobre el Pokémon, «¡X subió al nivel N!» con la fanfarria `sound_level_up`
## (la música se pausa), A o B (o `level_up_wait_frames`), la ventana con lo que sube cada
## característica (%LevelUpWindow), A o B, los valores nuevos, A o B, se cierra y aprende sus
## movimientos. Sonidos de pokebw2: tools/battle/build_level_up_sounds.py.
## Fanfarria de la subida de nivel (SEQ_ME_LVUP).
@export var sound_level_up: AudioStream
## Sonido de la barra de experiencia mientras se llena (SEQ_SE_EXP; se corta al parar).
@export var sound_exp: AudioStream
## Sonido de la barra llena (SEQ_SE_EXPMAX).
@export var sound_exp_full: AudioStream
## Efecto sobre el Pokémon al subir de nivel (animación común; "" = ninguno). Sin su sonido.
@export var level_up_animation := "level_up"
## Fotogramas que espera tras el mensaje antes de abrir la ventana de estadísticas si no se pulsa
## A o B (B2W2: 80).
@export var level_up_wait_frames := 80
## Ventana de estadísticas si la escena no tiene %LevelUpWindow.
@export var level_up_window_scene: PackedScene

@export_group("Mecánicas")
## Qué mecánicas se ofrecen al jugador (si el combate las permite).
@export var allow_mega := true
@export var allow_ultra_burst := true
@export var allow_zmove := true
@export var allow_dynamax := true
@export var allow_tera := true
## POKéMON (y los cambios forzados) abren la lista del equipo de B2W2 (PartyScreen en modo COMBATE);
## si no, la lista sencilla del panel de abajo.
@export var use_party_screen := true
## Segundos de los fundidos de esa lista (b_plist_main.c: 6 fotogramas).
@export var party_screen_fade := 6.0 / 60.0
## Objeto clave de cada mecánica cuando su flag está en modo normal (MecanicasCombate: 0 no, 1
## normal, 2 forzada; DEBUG > Combate o `setvar(VAR_MECANICA_*)` en los .pks). Los `allow_*` de
## arriba la quitan en esta escena pase lo que pase.
@export var key_items: Dictionary = {"mega": "megaring", "ultra": "zring", "zmove": "zring",
	"dynamax": "dynamaxband", "tera": "teraorb"}
## Iconos del cuadro de PS tras la mecánica.
@export var icon_mega: Texture2D
## Transición de la megaevolución (scenes/battle/mega_evolution_effect.tscn); vacía = la animación
## de Essentials «mega_evolution».
@export var mega_effect_scene: PackedScene
## Presentación del entrenador antes de megaevolucionar (scenes/battle/mega_cutin.tscn) y lo que dice
## (una página por texto). Vacía = sin presentación («¡X reacciona a la Megapiedra!»).
@export var mega_cutin_scene: PackedScene
@export var mega_call_texts: PackedStringArray = ["¡Presta atención a la llamada de mi corazón, Piedra Activadora!",
	"Trasciende la evolución... ¡Mega Evolución!"]
## Transición del Dinamax y del Gigamax (scenes/battle/dynamax_effect.tscn): recoger en la Ball, energía
## roja, la Ball gigante, nubes eléctricas y el aura mientras dura. Vacía = solo crece (set_dynamax).
@export var dynamax_effect_scene: PackedScene
## Presentación del entrenador antes de dinamizar (scenes/battle/dynamax_cutin.tscn, la franja de la
## mega en rojo) y lo que dice (una página por texto, cada una espera a A). Vacía = sin presentación.
@export var dynamax_cutin_scene: PackedScene
@export var dynamax_call_texts: PackedStringArray = ["¡La Maximuñequera está reuniendo la energía Dinamax!",
	"¡Vuelve y regresa a lo grande! ¡Dinamax!"]
## Lo que dice antes del Gigamax (vacía = la de `dynamax_call_texts`).
@export var gigamax_call_texts: PackedStringArray = ["¡La Maximuñequera está reuniendo la energía Dinamax!",
	"¡Despliega tu verdadero poder! ¡Gigamax!"]
@export var icon_primal_groudon: Texture2D
@export var icon_primal_kyogre: Texture2D

@export_group("Secuencia")
## Fotogramas que se queda un mensaje antes de pasar solo (A lo adelanta).
@export var message_frames := 50
## Pausa tras «¡X usó Y!» antes de la animación (segundos).
@export var move_message_time := 0.35
## Tono del grito al debilitarse si la especie no tiene grito propio (Essentials: 75 %).
@export var faint_cry_pitch := 0.75
## Espera máxima al grito antes de caer (segundos).
@export var faint_cry_max_time := 1.2

@export_group("Sonidos")
## Golpe normal, supereficaz y poco eficaz (Essentials: Battle damage normal/super/weak).
@export var sound_hit_normal: AudioStream
@export var sound_hit_super: AudioStream
@export var sound_hit_weak: AudioStream
@export var sound_faint: AudioStream
@export var sound_recall: AudioStream
@export var sound_flee: AudioStream
@export var sound_stat_up: AudioStream
@export var sound_stat_down: AudioStream
@export var sound_heal: AudioStream
## Gritos de los Pokémon al salir y al debilitarse (res://audio/cries/<id>.ogg).
@export var play_cries := true

@export_group("Habilidades")
## Ventana de habilidad de B2W2 al activarse una (nodos %PlayerAbility y %FoeAbility, escenas
## scenes/battle/battle_ability_popup.tscn). Salen con las líneas «-ability» del simulador y con
## las que dicen «[from] ability: …» (Sequía al poner el sol, Intimidación al bajar el Ataque...).
@export var show_ability_popups := true
## Nombres de habilidad propios (id o nombre de Showdown -> texto); si no, data/text/abilities_es.json.
@export var ability_names: Dictionary = {}

@export_group("Clima")
## Mensajes del clima por id de Showdown. Al empezar, después de su animación de B2W2
## (BattleClient_ScWeatherStart, sWeatherStartTable de btl_client.c: «The sunlight turned harsh!»,
## «It started to rain!», «A sandstorm kicked up!», «It started to hail!»).
@export var weather_start_texts: Dictionary = {
	"SunnyDay": "¡El sol pega fuerte!", "RainDance": "¡Ha empezado a llover!",
	"Sandstorm": "¡Se ha desatado una tormenta de arena!", "Hail": "¡Ha empezado a granizar!",
	"Snow": "¡Ha empezado a nevar!", "Snowscape": "¡Ha empezado a nevar!",
	"DesolateLand": "¡El sol que hace ahora es realmente abrasador!", "PrimordialSea": "¡Ha empezado a diluviar!",
	"DeltaStream": "¡Las misteriosas turbulencias protegen a los Pokémon de tipo Volador!"}
## Al acabar (BattleClient_ScWeatherEnd: «The sunlight faded.», «The rain stopped.», «The sandstorm
## subsided.», «The hail stopped.»).
@export var weather_end_texts: Dictionary = {
	"SunnyDay": "El sol vuelve a brillar como siempre.", "RainDance": "Ha dejado de llover.",
	"Sandstorm": "La tormenta de arena ha amainado.", "Hail": "Ha dejado de granizar.",
	"Snow": "Ha dejado de nevar.", "Snowscape": "Ha dejado de nevar.",
	"DesolateLand": "El sol vuelve a brillar como siempre.", "PrimordialSea": "Ha dejado de llover.",
	"DeltaStream": "Las misteriosas turbulencias han amainado."}
## Daño del clima al final del turno, con el nombre (ServerControl_WeatherDamage: «{0} is buffeted
## by the sandstorm!», «{0} is buffeted by the hail!», con sus variantes salvaje y enemigo).
@export var weather_damage_texts: Dictionary = {
	"Sandstorm": "¡La tormenta de arena zarandea a %s!", "Hail": "¡El granizo golpea a %s!"}
## B2W2 (ServerControl_TurnCheckWeather) no dice nada ni repite la animación en los turnos en que
## el clima sigue: solo el daño y el final. Con esto, como desde Gen 6: la animación y el mensaje
## de `weather_upkeep_texts` al final de cada turno.
@export var weather_upkeep_messages := false
@export var weather_upkeep_texts: Dictionary = {
	"SunnyDay": "El sol pega fuerte.", "RainDance": "Sigue lloviendo.",
	"Sandstorm": "La tormenta de arena arrecia.", "Hail": "Sigue granizando.",
	"Snow": "Sigue nevando.", "Snowscape": "Sigue nevando.",
	"DesolateLand": "El sol es realmente abrasador.", "PrimordialSea": "La lluvia está siendo muy intensa.",
	"DeltaStream": "El aire está lleno de turbulencias."}
## Bucle Aire / Aclimatación al salir (HandlerAirLockMemberIn: «The effects of weather disappeared.»).
@export var weather_suppressed_text := "Los efectos del tiempo atmosférico han desaparecido."

@export_group("Presentación")
enum Encounter { TRAINER, WILD }
## «No! There's no running from a Trainer battle!» (pokebw2 res/text/system/0019.txt, 76).
const NO_RUNNING_TEXT := "¡No! ¡No puedes huir de un combate contra un Entrenador!"
## Salvaje: un solo Pokémon rival que aparece en silueta («¡Un X salvaje apareció!»). Entrenador:
## «quiere luchar» y saca a su Pokémon con la Poké Ball.
@export var encounter: Encounter = Encounter.TRAINER
@export var trainer_name := "El rival"
## Equipo del entrenador (texto de equipo de Showdown; "" = uno aleatorio del formato).
@export_multiline var trainer_team := ""
## Pokémon salvajes (texto de equipo de Showdown; vacío = aleatorios del formato: uno, o dos en dobles).
@export_multiline var wild_team := ""
## Los mismos Pokémon salvajes como PartyPokemon (opcional; los que crean los encuentros). Si
## `wild_team` está vacío, el equipo sale de ellos; al capturar uno se guarda ese mismo (con sus IVs,
## naturaleza y personalidad) y no uno rehecho desde el combate.
var wild_party: Array[PartyPokemon] = []
@export var wild_intro_text := "¡Un %s salvaje apareció!"
@export var wild_intro_text_many := "¡Aparecieron %s salvajes!"
@export var trainer_intro_text := "¡%s quiere luchar!"
@export var trainer_send_out_text := "¡%s envió a %s!"
@export var player_send_out_text := "¡Adelante, %s!"
## Fotogramas de los mensajes de la presentación (B2W2: 80).
@export var intro_message_frames := 80
## Negro del rival salvaje al aparecer (B2W2: 12 de 16).
@export_range(0.0, 1.0, 0.05) var intro_silhouette := 0.75
## Cuándo recupera el color (B2W2: tras el giro de cámara de 20 fotogramas) y en cuánto (12).
@export var intro_reveal_delay := 0.33
@export var intro_reveal_time := 0.2
## Cámara al lado del jugador (B2W2: 32 fotogramas) y espera del lanzamiento (34).
@export var intro_player_camera_time := 0.53
@export var intro_throw_delay := 0.57
## Pausa tras salir el Pokémon del jugador.
@export var intro_after_send_out := 0.25
## Separación entre Pokémon que salen a la vez (dobles; Essentials: 10 fotogramas a 20 fps).
@export var send_out_stagger := 0.5
## Sprite de combate del rival (BattleTrainerSprite: res://graphics/battle/trainers/front/<sprite>;
## lo pone TrainerData.sprite). Vacío = sin sprite, solo sus mensajes.
@export var trainer_sprite := ""
## Espalda del jugador que lanza la Poké Ball (graphics/battle/trainers/back/<sprite>). Vacío = la
## de PlayerData.appearance: pkmn_trainer_nate (chico) o pkmn_trainer_rosa (chica).
@export var player_trainer_sprite := ""
## Los sprites de entrenador son de píxel ×1 de la DS, como los animados de los Pokémon.
@export var trainer_sprite_scale := 2.0
## Dónde se ponen sus pies respecto a los del Pokémon de su lado.
@export var player_trainer_offset := Vector2(-64, 56)
@export var foe_trainer_offset := Vector2(0, -6)
## Cuánto se aparta el rival al sacar a su Pokémon (B2W2: McssMoveXY 9, 1, -0x1000, 0x1000 en 20
## fotogramas, una unidad del mundo a la izquierda y otra arriba).
@export var foe_trainer_leave := Vector2(-30, -30)
## Segundo entrenador rival (trainerbattle_two_trainers; el multi de B2W2, puestos 11 y 13): su
## nombre, sprite y frase al perder. Vacío = uno solo.
@export var trainer2_name := ""
@export var trainer2_sprite := ""
@export_multiline var trainer2_lose_text := ""
## Al vencerle, el rival vuelve a entrar con su frase (efecto BTLV_EFFECT_FIRST + 63): pose quieta,
## entra deslizándose `foe_trainer_win_slide` píxeles en 16 fotogramas mientras aparece.
@export var foe_trainer_win_slide := Vector2(60, 0)
@export var sound_throw: AudioStream

@export_group("Captura")
## La captura de B2W2 (pokebw2: ThrowBall y CheckBallCapture en btl_server_flow_sub.c, la fórmula en
## CaptureCalc; BattleClient_ScBallThrow en btl_client.c, los mensajes) con la animación de
## Essentials (PokeballThrowCapture). Al atraparlo: «¡Ya está!», fanfarria y música de victoria, la
## Pokédex, el mote (NameInputScreen) y al equipo o al PC; los scripts reciben B_OUTCOME_CAUGHT.
## Al usar la Ball (STD 0x21 de B2W2: «{jugador} used the {objeto}»).
@export var ball_used_text := "¡%s ha usado %s!"
## Según las sacudidas al escaparse (STD 0x3d-0x40 de B2W2: 0, 1, 2 y 3).
@export var capture_fail_texts: PackedStringArray = ["¡Oh, no! ¡El Pokémon se ha escapado!",
	"¡Vaya! ¡Parecía que lo habías atrapado!", "¡Arg! ¡Casi lo consigues!", "¡Qué pena! ¡Te ha faltado poco!"]
## STD 0x41 y 0x42 (este, solo si la especie no estaba capturada).
@export var caught_text := "¡Ya está! ¡%s atrapado!"
@export var dex_added_text := "Los datos de %s se han añadido a la Pokédex."
## Pregunta del mote y aviso de la caja (pokedex_nickname.c: PokedexDetail_Text_GiveNicknameCaught y
## TransferredSomeonesPc).
@export var ask_nickname := true
@export var nickname_question_text := "¿Quieres ponerle un mote a %s?"
@export var sent_to_pc_text := "¡%s se ha enviado a la %s del PC!"
@export var no_room_text := "¡No queda sitio para más Pokémon!"
@export var choice_yes_text := "Sí"
@export var choice_no_text := "No"
## Para la fórmula: hierba oscura (BTL_SETUP_FLAG_DARK_GRASS), pesca (Buceo Ball) y escenario oscuro
## a cualquier hora (cueva: Ocaso Ball). La noche sale de la hora real y la estación.
@export var dark_grass := false
## Combate en que no se pueden lanzar Poké Balls (BTL_SETUP_FLAG_NO_BALLS de B2W2: el aparato de
## Ghechis): la mochila lo dice y la Ball no se gasta. También si un script ha puesto la bandera
## `no_balls_flag` (setflag FLAG_NO_BALLS antes del combate del evento, clearflag después).
@export var no_balls := false
@export var no_balls_flag := "FLAG_NO_BALLS"
@export var fishing := false
@export var dark_place := false
## Sonidos de la animación (Essentials: Battle ball hit, ball drop, ball shake, catch click, jump to
## ball, critical catch throw) y la fanfarria al atraparlo (Battle capture success).
@export var sound_ball_hit: AudioStream
@export var sound_ball_drop: AudioStream
@export var sound_ball_shake: AudioStream
@export var sound_catch_click: AudioStream
@export var sound_jump_to_ball: AudioStream
@export var sound_critical_throw: AudioStream
@export var sound_capture: AudioStream

@export_group("Final del combate")
## Como B2W2 (BattleClient_ExitTrainerBattle / ExitWildBattleWin / ExitWildBattleLose de
## pokebw2): al acabar no se espera a ninguna tecla; salen los mensajes del final (cada uno avanza
## solo o con A) y se vuelve al mapa con un fundido a negro.
## Música de victoria contra salvajes (SEQ_BGM_WIN1): suena al debilitarse el último salvaje.
@export var win_wild_music: RpgMusicTrack
## Música de victoria contra entrenadores (SEQ_BGM_WIN2): suena con «¡Has vencido a…!».
@export var win_trainer_music: RpgMusicTrack
## Dinero que da el entrenador al perder (0 = nada); TrainerData.prize() lo calcula como B2W2
## (nivel de su último Pokémon × su dinero base × 4) y aquí se dobla con la Moneda Amuleto.
@export var prize_money := 0
## Lo que dice el entrenador al perder ("" = nada).
@export_multiline var trainer_lose_text := ""
@export var trainer_defeated_text := "¡Has vencido a %s!"
@export var prize_text := "¡%s ha ganado %d $ por la victoria!"
## Lo recogido con Día de Pago (STD 0x3b de B2W2).
@export var bonus_text := "¡%s ha recogido %d $!"
## Fotogramas que espera cada mensaje del final tras escribirse (B2W2: 80).
@export var end_message_frames := 80
@export var out_of_pokemon_text := "¡A %s no le quedan Pokémon que puedan luchar!"
@export var loss_wild_text := "%s dejó caer %d $ presa del pánico..."
@export var loss_trainer_text := "%s pagó %d $ al ganador..."
@export var blackout_text := "¡%s se ha desmayado!"
## Al perder, al último Centro Pokémon con el equipo curado (Blackout, como B2W2). Sin esto, vuelve
## al mismo sitio (los combates que se pueden perder sin más).
@export var blackout_on_loss := true
## Segundos del fundido a negro al salir (BtlMain_ProcExit: 16 pasos de brillo, uno por fotograma).
@export var exit_fade_time := 16.0 / 60.0
## Segundos en que baja la música al salir (GFL_SndBGMFadeOut(30)).
@export var exit_music_fade := 30.0 / 60.0
## Segundos del fundido desde negro del mapa al volver (FIELD_TRANSITION_FADE_BLACK: 8 fotogramas).
@export var return_fade_time := 8.0 / 60.0

@export_group("Carga")
## Si el combate no se precargó, «Cargando…» sale solo tras esperar estos segundos.
@export var loading_message_delay := 0.4
@export var loading_text := "Cargando el combate"

@export_group("Barra inferior")
## Mientras corren los mensajes del combate (después de elegir), la parte de abajo es solo la caja
## de mensajes a lo ancho, como en pokeemerald; al elegir acción o movimiento se vuelve a partir
## en mensaje + menú (la caja recupera el tamaño que tiene en el editor).
@export var compact_messages := true
@export var message_full_left := 0.0
@export var message_full_right := 640.0
## Ocultar también la franja oscura de abajo y su línea mientras salen mensajes.
@export var hide_bottom_bar_in_messages := false
@export var bottom_layout_time := 0.12
## Ocultar la caja de mensajes mientras se ven las animaciones (ataques, megaevolución...).
@export var hide_message_in_animations := true
@export var hide_message_after_frames := 3

@export_group("Menús")
## Botón del menú de acciones y movimientos (cuadrícula de 2×2): escena con setup(info).
@export var command_button_scene: PackedScene
## Menús solo de texto (acciones, movimientos, objetivos, sí / no) sobre el fondo de %CommandPanel,
## con la fuente de la caja de mensajes; sin las placas de la pantalla táctil de B2W2.
@export var text_menus := true
@export var text_menu_color := Color(0.82, 0.82, 0.86)
@export var text_menu_selected_color := Color(1, 1, 1)
@export var text_menu_disabled_color := Color(0.5, 0.5, 0.55)
## Marca delante de la opción elegida (la fuente de B2W2 no tiene «▶»).
@export var text_menu_mark := "> "
## Casilla de un movimiento (scenes/battle/battle_move_button.tscn: la de B2W2 con la paleta del tipo).
@export var move_button_scene: PackedScene
## Placas de los objetivos (dobles: rivales arriba, propios abajo) y de sí / no.
@export var target_foe_texture: Texture2D
@export var target_ally_texture: Texture2D
@export var choice_texture: Texture2D
## Icono de cada acción del menú principal.
@export var command_icons: Dictionary = {}
## Insignias de tipo (types_ico.png) para los movimientos, en el orden de BattleHud.type_order.
@export var type_icons: Texture2D
@export var menu_font_size := 13
@export var menu_text_color := Color(0.25, 0.25, 0.25)
@export var menu_disabled_color := Color(0.65, 0.65, 0.65)
## Marca de la opción elegida (y el hueco de las demás).
@export var cursor_mark := "▶ "
@export var cursor_blank := "   "

var runner: PSBattleRunner
## Fotograma en que empezó el paso de animación que corre (-1 si ninguno o si ya escribió un mensaje).
var _step_started := -1
## Los botones del menú abierto, en el orden de sus entradas.
var _menu_buttons: Array = []
## Filtro propio de mecánicas: func(kind: String, request: Dictionary) -> bool.
var mechanic_filter: Callable
## Mecánicas que se pueden usar este turno y la elegida (-1 = ninguna).
var mechanic_kinds: Array = []
var mechanic_index := -1
## La mochila en este combate (PS/estado/PP del equipo de la partida y uso de objetos).
var bridge: BattleBagBridge
var mode: Mode = Mode.LOADING:
	set(v):
		mode = v
		if is_node_ready():
			_apply_bottom_layout()
var _msg_rect := Vector2.ZERO
var _layout_tween: Tween
## Cola de pasos: String (mensaje que se espera) o Callable (animación; puede usar await).
var events: Array = []
var pending_request: Dictionary = {}
var request: Dictionary = {}
var cursor: int = 0
## Último movimiento elegido (o mirado) por cada Pokémon del jugador: al volver a LUCHAR el cursor
## sigue ahí, como gMoveSelectionCursor de pokeemerald.
var _move_cursor := {}
var _load_task := -1
var _intro_pending := true
var _cry_players: Array = []
var _intro_entries: Array = []
var _loading := false
var _load_waited := false
var _early_lines := PackedStringArray()
var forced_switch: bool = false
## Dobles y triples: el puesto (índice de request.active) para el que se está eligiendo, las
## elecciones ya hechas este turno (una por puesto, en orden; se mandan juntas con «, ») y los
## puestos que esperan elección (los debilitados y los que comandan, no: el simulador los pasa).
var choice_slot := 0
var _slot_choices: Array[Dictionary] = []
## El movimiento que espera a que se elija su objetivo (Mode.TARGET): {choice, target}.
var _pending_move: Dictionary = {}
## Nombre del Pokémon en cada posición del combate («p2a», «p1b»…), para el menú de objetivos.
var _pos_names := {}
var _queue_busy := false
var _a_pressed := false
## A o B pulsado desde el último _wait_button (ventana de subida de nivel).
var _button_pressed := false
var _exp_player: AudioStreamPlayer
var _me_player: AudioStreamPlayer
var _species := {}          # puesto -> especie (para el grito)
var _fx := {}               # puesto -> {"crit": bool, "eff": "super"/"weak"/""}, hasta su -damage
var _cam_away := false      # la cámara está fuera del encuadre normal por un ataque
var _move_tint := Color.WHITE
var _split := 0
## «-boost|<quién>» o «-unboost|<quién>» de la última línea si era un cambio de características: los
## siguientes seguidos del mismo Pokémon en el mismo sentido (Avivar, Paz Mental, Danza Dragón...)
## comparten el efecto y el encuadre de la cámara del primero y solo añaden su mensaje.
var _boost_group := ""
## Cambio de forma pendiente por puesto: Showdown escribe detailschange antes de -mega/-primal/
## -burst, pero en pantalla la animación va primero y la nueva forma aparece al final.
var _forme_pending := {}
## Dinamax: el efecto (DynamaxEffect, que se queda como aura) y la especie base de los Gigamax, por puesto.
var _dynamax_fx := {}
var _gmax_base := {}
## Clima en el campo (id de Showdown; "" sin clima): «-weather|none» no dice cuál acaba.
var _weather := ""
## Experiencia: quién está en el campo (al leer el registro), quién ha combatido contra cada
## rival (nombre -> {índice en la partida: true}) y especie/nivel de cada rival.
var _field := {"p1": "", "p2": ""}
var _participants := {}
var _foe_info := {}
## Pokémon de la partida que han subido de nivel y pueden evolucionar al terminar el combate.
var _pending_evolutions: Array[int] = []
var winner: String = ""
## Dinero del final como B2W2 (btl_main.c): el que recoge Día de Pago (AddBonusMoney) y si se
## dobla (SetMoneyDoubled: un Pokémon del jugador con la Moneda Amuleto o el Incienso Duplo salió).
var _bonus_money := 0
var _money_doubled := false
var _last_move_user := ""
const MAX_MONEY := 99999
const MONEY_DOUBLING_ITEMS: Array[StringName] = [&"amuletcoin", &"luckincense"]
var _foe_team_size := 0
var _foes_fainted := 0
var _finishing := false
## Por puesto ("p1a", "p2a", "p1b", "p2b", "p1c", "p2c"): nombre, nivel, hp, max, estado...
var active := {}
## El puesto del Pokémon del jugador al que se le da la experiencia / sube de nivel ahora.
var _exp_pos := "p1a"

@onready var view: BattleStageView = $Stage
@onready var _msg_label: Label = %MessageLabel
## Cuadros de PS por puesto (como active): en dobles y triples, uno por Pokémon (_build_huds).
var _panels := {}
@onready var _ability_popups := {"p1": get_node_or_null("%PlayerAbility"), "p2": get_node_or_null("%FoeAbility")}
## Última habilidad enseñada (para no repetirla en varias líneas del mismo efecto).
var _last_ability := ""
var _menu_panel: Control
var _menu_box: Control
var _prev_keys: int = 0


func _ready() -> void:
	RpgInput.ensure_actions()
	if exp_rules == null:
		exp_rules = ExpRules.new()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	view.player_side_size = side_size()
	view.foe_side_size = side_size()
	_say("")
	# Ya en el primer fotograma, la cámara en la pose de la presentación.
	if view != null and view.camera != null:
		view.camera.intro_pose()
	_start_battle.call_deferred()


# ---------------------------------------------------------------------------
# Interfaz
# ---------------------------------------------------------------------------

func _build_ui() -> void:
	if stage != null or not GameState.battle_stage_id.is_empty() or view.stage == null:
		view.stage = _pick_stage()
	_build_huds()
	for k in _panels:
		_panels[k].setup({})
	%CommandPanel.visible = false
	%PartyPanel.visible = false
	%ActionButton.setup("", false)
	%ActionButton.pressed.connect(func() -> void:
		if mode == Mode.MOVES:
			toggle_mechanic())
	_menu_panel = %CommandPanel
	_menu_box = %CommandItems
	_msg_rect = Vector2(%MessageBox.offset_left, %MessageBox.offset_right)
	# Un clic o toque en la caja de mensajes es como pulsar A.
	%MessageBox.mouse_filter = Control.MOUSE_FILTER_STOP
	%MessageBox.gui_input.connect(func(ev: InputEvent) -> void:
		if (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT) \
				or (ev is InputEventScreenTouch and ev.pressed):
			_a_pressed = true)
	# La caja de mensajes del combate de B2W2 (btlv_scu.c) va a ×2 en %MessageBox/Escala.
	var box: Control = %MessageBox
	var esc := box.get_node_or_null("Escala") as Control
	if esc != null:
		var fit := func() -> void: esc.size = box.size / esc.scale
		box.resized.connect(fit)
		fit.call()
	_apply_bottom_layout(true)


## Mensajes: solo la caja a lo ancho. Eligiendo: caja + menú, como en el editor.
func _apply_bottom_layout(instant := false) -> void:
	if _msg_rect == Vector2.ZERO:
		return
	var full := compact_messages and mode in [Mode.LOADING, Mode.MESSAGES, Mode.END]
	var box: Control = %MessageBox
	var target := Vector2(message_full_left, message_full_right) if full else _msg_rect
	var bar_alpha := 0.0 if full and hide_bottom_bar_in_messages else 1.0
	var bars: Array = [%BottomBar, get_node_or_null("Hud/BottomLine")]
	if full:
		%CommandPanel.visible = false
	if _layout_tween != null:
		_layout_tween.kill()
	if instant or bottom_layout_time <= 0.0 or not is_inside_tree():
		box.offset_left = target.x
		box.offset_right = target.y
		for b in bars:
			if b != null:
				b.modulate.a = bar_alpha
		return
	_layout_tween = create_tween().set_parallel()
	_layout_tween.tween_property(box, "offset_left", target.x, bottom_layout_time)
	_layout_tween.tween_property(box, "offset_right", target.y, bottom_layout_time)
	for b in bars:
		if b != null:
			_layout_tween.tween_property(b, "modulate:a", bar_alpha, bottom_layout_time)


func _pick_stage() -> BattleStage:
	if stage != null:
		return stage
	var s: BattleStage = null
	if not GameState.battle_stage_id.is_empty():
		s = BattleStage.load_id(GameState.battle_stage_id)
	if s == null:
		s = view.stage
	if s == null:
		s = BattleStage.load_id(stage_id)
	return s


## Habilidades que activa una línea del simulador: [[ident del dueño, habilidad], ...].
##   |-ability|p2a: Gyarados|Intimidate|boost                        -> Gyarados, Intimidate
##   |-weather|SunnyDay|[from] ability: Drought|[of] p1a: Groudon     -> Groudon, Drought
##   |-heal|p1a: X|100/100|[from] ability: Water Absorb              -> X (sin [of], el de la línea)
##   |-activate|p2a: X|ability: Sturdy                                -> X
##   |-ability|p1a: G|Intimidate|[from] ability: Trace|[of] p2a: Y    -> G, Trace; y G, Intimidate
func _abilities_in(p: PackedStringArray, line: String) -> Array:
	var out := []
	if line.contains("[silent]") or p.size() < 3:
		return out
	var from := ""
	var of := ""
	for i in range(2, p.size()):
		if p[i].begins_with("[from] ability: "):
			from = p[i].trim_prefix("[from] ability: ")
		elif p[i].begins_with("[of] "):
			of = p[i].trim_prefix("[of] ")
	var is_ident := func(s: String) -> bool: return s.length() > 4 and s[0] == "p" and s.contains(": ")
	if p[1] == "-ability":
		if from != "":
			out.append([p[2], from])
		if p.size() > 3:
			out.append([p[2], p[3]])
		return out
	if from != "":
		var owner := of if is_ident.call(of) else p[2]
		if is_ident.call(owner):
			out.append([owner, from])
		return out
	for i in range(3, p.size()):
		if p[i].begins_with("ability: ") and is_ident.call(p[2]):
			out.append([p[2], p[i].trim_prefix("ability: ")])
	return out


## La ventana de habilidad en la cola (B2W2 espera a que entre y destelle antes del efecto).
func _ability_popup(ident: String, ability: String) -> void:
	var key := ident + "|" + ability
	if key == _last_ability:
		return
	_last_ability = key
	var side := _side_of(ident)
	var slot := _slot_of(ident)
	var pokemon := _name_of(ident)
	var shown := String(ability_names.get(ability, ability_names.get(ability.to_lower(), ItemEffects.ability_name(ability))))
	_anim(func() -> void:
		ability_shown.emit(side, slot, pokemon, shown)
		var popup: BattleAbilityPopup = _ability_popups.get(side)
		if popup != null:
			await popup.show_ability(pokemon, shown))


## Puesto de Essentials de un ident ("p1a: X" -> 0, "p2a" -> 1, "p1b" -> 2, "p2b" -> 3...).
func _slot_of(ident: String) -> int:
	if ident.length() < 2:
		return -1
	var side := 0 if ident.begins_with("p1") else 1
	var pos := 0
	if ident.length() > 2 and ident[2] >= "a" and ident[2] <= "c":
		pos = ident.unicode_at(2) - "a".unicode_at(0)
	return pos * 2 + side


## Los puestos del combate ("p1a", "p2a", "p1b"...), según side_size().
func _positions() -> Array:
	var out := []
	for i in side_size():
		var letter := char("a".unicode_at(0) + i)
		out.append("p1" + letter)
		out.append("p2" + letter)
	return out


## Puesto de un ident ("p1a: X" -> "p1a"; "p2: X" -> "p2a").
func _pos_of(ident: String) -> String:
	if ident.length() > 2 and ident[2] >= "a" and ident[2] <= "c":
		return ident.substr(0, 3)
	return ident.substr(0, 2) + "a"


## El puesto del jugador donde está el Pokémon de nombre `name` ("" si no está en el campo).
func _player_pos_of(name: String) -> String:
	for k in active:
		if String(k).begins_with("p1") and not active[k].is_empty() and active[k].get("name", "") == name:
			return k
	return ""


## Posiciones de los cuadros de PS de B2W2 (BtlvGauge_SetPos, btlv_gauge.c; píxeles de la DS) por
## posición de la vista: 0 / 1 en individuales; 2, 4 (jugador) y 3, 5 (rival) en dobles; 2, 4, 6 y
## 3, 5, 7 en triples.
const GAUGE_POS_BASE := [Vector2(216, 120), Vector2(44, 40), Vector2(216, 100), Vector2(48, 28), Vector2(220, 128), Vector2(44, 52)]
const GAUGE_POS_TRIPLE := [Vector2(216, 120), Vector2(44, 40), Vector2(216, 98), Vector2(48, 20), Vector2(220, 117), Vector2(44, 39), Vector2(224, 136), Vector2(40, 58)]


## Un cuadro de PS por puesto: los de la escena (%PlayerHud, %FoeHud) son los de individuales; en
## dobles y triples se colocan como en B2W2 (desplazados lo que difieren de los de individuales, ×2) y
## se añaden copias para los demás puestos.
func _build_huds() -> void:
	active.clear()
	_panels.clear()
	var base := {"p1": %PlayerHud as Control, "p2": %FoeHud as Control}
	var n := side_size()
	var shift := {"p1": Vector2.ZERO, "p2": Vector2.ZERO}
	var offsets := {}
	if n > 1:
		var table: Array = GAUGE_POS_TRIPLE if n == 3 else GAUGE_POS_BASE
		for i in n:
			for sd in ["p1", "p2"]:
				var single: Vector2 = GAUGE_POS_BASE[0 if sd == "p1" else 1]
				var view_pos: Vector2 = table[2 + i * 2 + (0 if sd == "p1" else 1)]
				offsets[sd + char("a".unicode_at(0) + i)] = (view_pos - single) * 2.0
		# Ninguno más arriba que el de individuales (el rival ya va pegado al borde de arriba).
		for k in offsets:
			var sd := String(k).substr(0, 2)
			shift[sd].y = maxf(shift[sd].y, -offsets[k].y) if sd == "p2" else shift[sd].y
	for k in _positions():
		var sd := String(k).substr(0, 2)
		var hud: Control = base[sd]
		if not String(k).ends_with("a"):
			hud = base[sd].duplicate() as Control
			hud.unique_name_in_owner = false
			hud.name = ("PlayerHud" if sd == "p1" else "FoeHud") + String(k).right(1).to_upper()
			base[sd].get_parent().add_child(hud)
		active[k] = {}
		_panels[k] = hud
	if n > 1:
		var start := {"p1": base["p1"].position, "p2": base["p2"].position}
		for k in _panels:
			var sd := String(k).substr(0, 2)
			var destino: Vector2 = start[sd] + offsets[k] + shift[sd]
			if _panels[k].has_method("set_base_position"):
				_panels[k].set_base_position(destino)
			else:
				_panels[k].position = destino


func _refresh_panel(pos: String) -> void:
	var a: Dictionary = active[pos]
	if a.is_empty():
		_panels[pos].setup({})
		return
	_panels[pos].setup({"name": a["name"], "level": a["level"], "hp": a["hp"], "max": a["max"],
		"status": a.get("status", ""), "gender": a.get("gender", ""), "exp": _exp_ratio(pos),
		"icon": a.get("icon", null), "tera": a.get("tera", ""), "types": a.get("types", [])})


## Tipos de una especie del registro ("Charizard-Mega-X") en inglés, como los da el Dex.
static func species_types(species: String) -> Array:
	var sp := BattleDex.get_species(BattleStageView.sprite_id(species))
	return Array(sp.get_type_names()) if sp != null else []


## Barra de experiencia del Pokémon del jugador (si es de la partida): 0..1 dentro de su nivel.
func _exp_ratio(pos: String) -> float:
	var p := _party_mon(String(active[pos].get("name", ""))) if pos.begins_with("p1") else null
	return p.exp_progress() if p != null else 0.0


## El Pokémon de la partida que está en el combate con ese nombre (o null si el equipo es aleatorio).
func _party_mon(name: String) -> PartyPokemon:
	if bridge == null or bridge.party.is_empty():
		return null
	var i := bridge.party_index_for_name(name)
	return bridge.party[i] if i >= 0 else null


func _say(text: String) -> void:
	_msg_label.text = text
	# Un paso que escribe su propio mensaje (captura, experiencia...) no oculta la caja.
	if not text.is_empty():
		_step_started = -1
	# Como B2W2: sin mensaje no se ve la caja (al elegir, la parte de abajo desaparece).
	%MessageBox.visible = not text.is_empty()


func _show_menu(entries: Array) -> void:
	# El equipo, lista en %PartyPanel. LUCHAR / MOCHILA / POKéMON / HUIR, los botones de
	# %MainCommands (colocados en la escena); movimientos, objetivos y sí / no, botones de la pantalla
	# táctil de B2W2 en la cuadrícula %CommandItems. El cursor de esquinas (%MenuCursor) rodea el elegido.
	var party := mode == Mode.PARTY
	var panel: Control = %PartyPanel if party else %CommandPanel
	if panel != _menu_panel:
		_menu_panel.visible = false
	_menu_panel = panel
	var main_box := get_node_or_null("%MainCommands") as Control
	var use_main := not text_menus and mode == Mode.MAIN and main_box != null and main_box.get_child_count() >= entries.size()
	var cur := get_node_or_null("%MenuCursor") as Control
	if cur != null and text_menus:
		cur.visible = false
	if main_box != null:
		main_box.visible = use_main
	_menu_box = %PartyItems if party else (main_box if use_main else %CommandItems)
	if not party:
		%CommandItems.visible = not use_main
	_menu_buttons = []
	if use_main:
		for i in entries.size():
			var b: Node = main_box.get_child(i)
			var info: Dictionary = entries[i].duplicate()
			info["selected"] = i == cursor
			b.setup(info)
			_connect_menu_button(b, i)
			_menu_buttons.append(b)
		_menu_panel.visible = true
		_point_menu_cursor()
		return
	for c in _menu_box.get_children():
		_menu_box.remove_child(c)
		c.queue_free()
	if not party and _menu_box is GridContainer:
		(_menu_box as GridContainer).columns = 1 if mode == Mode.CHOICE else 2
	for i in entries.size():
		var e: Dictionary = entries[i]
		if not party and text_menus:
			_menu_box.add_child(_text_menu_label(e, i))
			continue
		if party or command_button_scene == null:
			var l := Label.new()
			l.add_theme_font_size_override("font_size", menu_font_size)
			l.add_theme_color_override("font_color", menu_disabled_color if e.get("disabled", false) else menu_text_color)
			l.text = (cursor_mark if i == cursor else cursor_blank) + String(e["text"])
			_menu_box.add_child(l)
			continue
		var scene := move_button_scene if mode == Mode.MOVES and move_button_scene != null else command_button_scene
		var b: Node = scene.instantiate()
		_menu_box.add_child(b)
		var info := e.duplicate()
		info["selected"] = i == cursor
		if not info.has("icon"):
			info["icon"] = command_icons.get(String(e["text"]), null)
		if not info.has("texture"):
			match mode:
				Mode.TARGET:
					info["texture"] = target_foe_texture if i < side_size() else target_ally_texture
				Mode.CHOICE:
					info["texture"] = choice_texture
		b.setup(info)
		_connect_menu_button(b, i)
		_menu_buttons.append(b)
	_menu_panel.visible = true
	if not text_menus or party:
		_point_menu_cursor()


## Una opción de los menús de texto: la fuente y el material de %MessageLabel con el color de su
## estado; los movimientos llevan sus PP. Se elige también con un clic.
func _text_menu_label(e: Dictionary, i: int) -> Label:
	var l := Label.new()
	var src: Label = %MessageLabel
	l.add_theme_font_override("font", src.get_theme_font("font"))
	l.add_theme_font_size_override("font_size", src.get_theme_font_size("font_size"))
	var col := text_menu_disabled_color if e.get("disabled", false) else (text_menu_selected_color if i == cursor else text_menu_color)
	if src.material is ShaderMaterial:
		var m := (src.material as ShaderMaterial).duplicate() as ShaderMaterial
		m.set_shader_parameter("letra", col)
		l.material = m
	else:
		l.add_theme_color_override("font_color", col)
	var text := String(e["text"])
	if mode == Mode.MOVES and e.has("pp"):
		text += "  %d/%d" % [int(e["pp"]), int(e.get("maxpp", e["pp"]))]
	l.text = (text_menu_mark if i == cursor else " ".repeat(text_menu_mark.length())) + text
	l.mouse_filter = Control.MOUSE_FILTER_STOP
	l.gui_input.connect(func(ev: InputEvent) -> void:
		if (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT) \
				or (ev is InputEventScreenTouch and ev.pressed):
			_on_menu_button_pressed(i))
	_menu_buttons.append(l)
	return l


## Clic o toque en un botón del menú (como la pantalla táctil de B2W2): lo elige y lo confirma.
func _connect_menu_button(b: Node, i: int) -> void:
	if not b.has_signal("pressed"):
		return
	for c in b.get_signal_connection_list("pressed"):
		b.disconnect("pressed", c["callable"])
	b.connect("pressed", _on_menu_button_pressed.bind(i))


func _on_menu_button_pressed(i: int) -> void:
	if mode == Mode.CHOICE:
		cursor = i
		_choice_made.emit(i == 0)
		return
	if not mode in [Mode.MAIN, Mode.MOVES, Mode.TARGET]:
		return
	var entries := _current_entries()
	if i >= entries.size() or entries[i].get("disabled", false):
		return
	cursor = i
	_show_menu(entries)
	_menu_accept(entries)


## El cursor de esquinas alrededor del botón elegido (cuando la cuadrícula ya colocó los botones).
func _point_menu_cursor() -> void:
	var cur := get_node_or_null("%MenuCursor") as Control
	if cur == null:
		return
	cur.visible = cursor >= 0 and cursor < _menu_buttons.size()
	if not cur.visible:
		return
	await get_tree().process_frame
	if not is_instance_valid(cur) or cursor >= _menu_buttons.size() or not is_instance_valid(_menu_buttons[cursor]):
		return
	var b: Control = _menu_buttons[cursor]
	var r: Rect2 = b.cursor_rect if "cursor_rect" in b and (b.cursor_rect as Rect2).has_area() else Rect2(Vector2.ZERO, b.size)
	cur.point_to(Rect2(b.global_position - cur.global_position + r.position, r.size))


## Botón vecino en una dirección según dónde están en pantalla (el mando de LUCHAR, MOCHILA,
## POKéMON y HUIR no es una cuadrícula). -1 si no hay.
func _menu_neighbor(dir: Vector2) -> int:
	if cursor < 0 or cursor >= _menu_buttons.size():
		return -1
	var from: Vector2 = (_menu_buttons[cursor] as Control).get_global_rect().get_center()
	var best := -1
	var best_d := INF
	for i in _menu_buttons.size():
		if i == cursor:
			continue
		var d: Vector2 = (_menu_buttons[i] as Control).get_global_rect().get_center() - from
		var along := d.dot(dir)
		if along <= 1.0:
			continue
		var score := along + absf(d.dot(Vector2(dir.y, dir.x))) * 2.0
		if score < best_d:
			best_d = score
			best = i
	return best


## Insignia de tipo de un movimiento ("Fire") para su botón.
func _type_icon(type_name: String) -> Texture2D:
	if type_icons == null:
		return null
	var idx := (%PlayerHud as BattleHud).type_order.find(type_name)
	if idx < 0:
		return null
	var at := AtlasTexture.new()
	at.atlas = type_icons
	at.region = Rect2(0, idx * 13, 32, 13)
	return at


# ---------------------------------------------------------------------------
# Combate
# ---------------------------------------------------------------------------

## Empieza a preparar el combate (equipos y simulador, en un hilo). Se puede llamar antes de que la
## escena entre en el árbol: el mapa lo hace al empezar la transición de entrada, así el combate
## ya está listo cuando se destapa la pantalla. Si no se llama, lo hace _start_battle.
## La música ya empezó con el encuentro (RpgMusic): el escenario no pone la suya. Antes de añadir
## la escena al árbol.
func use_encounter_music() -> void:
	var stage_view := get_node_or_null("Stage")
	if stage_view != null:
		stage_view.autoplay_music = false


func begin_loading() -> void:
	if _load_task >= 0:
		return
	var seed := battle_seed
	if seed.is_empty():
		var r := RandomNumberGenerator.new()
		r.randomize()
		seed = "%d,%d,%d,%d" % [r.randi() & 0xFFFF, r.randi() & 0xFFFF, r.randi() & 0xFFFF, r.randi() & 0xFFFF]
	runner = PSBattleRunner.new()
	runner.update.connect(_on_lines)
	runner.request.connect(func(side: String, rq: Variant) -> void:
		if side == "p1" and rq is Dictionary:
			pending_request = rq)
	runner.choice_error.connect(_on_choice_error, CONNECT_DEFERRED)
	_loading = true
	_load_task = WorkerThreadPool.add_task(_init_battle.bind(seed, runner))


## Espera (una sola vez) a que termine la carga.
func _wait_load() -> void:
	if _load_task >= 0 and not _load_waited:
		WorkerThreadPool.wait_for_task_completion(_load_task)
		_load_waited = true


## Si la escena se quita mientras carga, espera al hilo antes de liberarse.
func _exit_tree() -> void:
	_wait_load()


## ¿Ya está preparado el combate?
func is_loaded() -> bool:
	return _load_task >= 0 and WorkerThreadPool.is_task_completed(_load_task)


func _start_battle() -> void:
	await get_tree().process_frame
	# La cámara, desde el primer fotograma, en la pose de la presentación: sin saltos.
	view.camera.intro_pose()
	begin_loading()
	# «Cargando…» solo si de verdad hay que esperar (si se precargó, no se ve nunca).
	var waited := 0.0
	var dots := 0
	while not WorkerThreadPool.is_task_completed(_load_task):
		waited += get_process_delta_time()
		if waited >= loading_message_delay:
			dots = (dots + 1) % 40
			_say(loading_text + ".".repeat(1 + dots / 10))
		await get_tree().process_frame
	_wait_load()
	# Las líneas del simulador que llegaron mientras cargaba, ya en el hilo principal.
	_loading = false
	var early := _early_lines
	_early_lines = PackedStringArray()
	_on_lines(early)
	view.camera.intro()
	mode = Mode.MESSAGES


func _init_battle(seed: String, r: PSBattleRunner) -> void:
	# (Hilo de carga) usa `r` y no `runner`, por si la escena se quita mientras tanto.
	# Si el simulador se está calentando en segundo plano (BattleWarmup, desde la pantalla de
	# título), se espera a que acabe en vez de cargar lo mismo a la vez.
	BattleWarmup.wait()
	# El equipo de la partida (PlayerData) si tiene Pokémon que puedan luchar; si no, uno aleatorio.
	var party := PlayerData.current.party
	var team := PackedStringArray()
	var indices := PackedInt32Array()
	for i in party.size():
		if not party[i].is_fainted() and team.size() < 6:
			team.append(party[i].to_showdown_set())
			indices.append(i)
	var foe_team := ""
	if encounter == Encounter.WILD:
		if wild_team.strip_edges().is_empty() and not wild_party.is_empty():
			var sets := PackedStringArray()
			for wp in wild_party:
				sets.append(wp.to_showdown_set())
			wild_team = "\n\n".join(sets)
		if not wild_team.strip_edges().is_empty():
			foe_team = wild_team
		else:
			# Salvaje: uno (o dos en dobles), los primeros de un equipo aleatorio del formato.
			var gen: Array = PSTeamsMod.Teams.generate(battle_format, {"seed": PSPRNG.new(seed)})
			if not gen.is_empty():
				foe_team = PSTeamsMod.Teams.pack(gen.slice(0, side_size()))
	elif not trainer_team.strip_edges().is_empty():
		foe_team = trainer_team
	r.start(battle_format, seed, {"p1": "\n\n".join(team), "p2": foe_team}, {"p1": "Tú", "p2": "Rival"})
	r.run_steps(2)   # >start y >player p1: ya existen los Pokémon del jugador
	_mecanicas_en_el_sim(r)
	bridge = BattleBagBridge.new(r, party if not team.is_empty() else ([] as Array[PartyPokemon]), indices)
	# Contra salvajes la mochila deja lanzar Poké Balls (y la Cuerda Huida); contra entrenadores no.
	bridge.wild = encounter == Encounter.WILD
	if bridge.wild:
		bridge.wild_party = wild_party
	bridge.no_balls = no_balls or (not no_balls_flag.is_empty() and NovaScript.get_flag(no_balls_flag))
	bridge.capture_context = {"dark_grass": dark_grass, "fishing": fishing, "dark_place": dark_place}
	if not team.is_empty():
		bridge.apply_party_state()
	var parts := seed.split(",")
	r.set_bot("p2", "%s,%s,%s,%s" % [parts[3], parts[2], parts[1], parts[0]])
	r.run()


## Las mecánicas activas (MecanicasCombate) en cualquier generación. El simulador de Showdown solo deja
## dinamizar en gen 8 (Side.canDynamaxNow): para el jugador se quita esa condición salvo que el flag del
## Dinamax esté en 0 (el objeto clave y la zona los filtra _mechanic_allowed). La Tera solo existe en
## gen 9 (Side.chooseMove la rechaza fuera), por eso los combates van en gen 9 por defecto; Mega,
## Ultraexplosión y Z no dependen de la generación. Showdown sigue decidiendo si el Pokémon puede.
func _mecanicas_en_el_sim(r: PSBattleRunner) -> void:
	var b: Variant = r.stream.battle if r.stream != null else null
	if b == null or b.p1 == null:
		return
	var side: Variant = b.p1
	# Fuera de gen 8 Showdown crea el lado con el Dinamax ya gastado (Side: dynamaxUsed = gen !== 8).
	side.dynamaxUsed = false
	side._dyn["canDynamaxNow"] = func() -> bool:
		if MecanicasCombate.modo("dynamax") == MecanicasCombate.Modo.NO:
			return false
		return not side.dynamaxUsed


func _on_lines(lines: PackedStringArray) -> void:
	if _loading:
		# Llegan del hilo de carga: se guardan y se leen al terminar, en el hilo principal.
		_early_lines.append_array(lines)
		return
	for line in lines:
		_parse_line(line)


func _side_of(ident: String) -> String:
	return ident.substr(0, 2)


func _name_of(ident: String) -> String:
	var i := ident.find(": ")
	return ident.substr(i + 2) if i >= 0 else ident


## Nombre en los mensajes: el rival, «X salvaje» o «X enemigo» (las variantes Wild/Foes de los
## mensajes de B2W2, res/text/system/0016.txt y 0018.txt).
func _who(ident: String) -> String:
	if _side_of(ident) != "p2":
		return _name_of(ident)
	return _name_of(ident) + (" salvaje" if encounter == Encounter.WILD else " enemigo")


## "123/300 par" -> [123, 300, "par"]; "0 fnt" -> [0, max, "fnt"]. Para el jugador, los
## porcentajes del registro se pasan a sus PS reales si se conocen.
func _parse_hp(text: String, pos: String, name: String = "") -> Array:
	var side := pos.substr(0, 2)
	var parts := text.split(" ")
	var status := parts[1] if parts.size() > 1 else ""
	if name.is_empty():
		name = String(active[pos].get("name", ""))
	var hp := 0
	var mx := int(active[pos].get("max", 1))
	if parts[0].contains("/"):
		hp = int(parts[0].split("/")[0])
		mx = int(parts[0].split("/")[1])
	else:
		hp = int(parts[0])
	if side == "p1" and real_max.has(name) and mx != real_max[name]:
		hp = roundi(float(hp) * real_max[name] / maxf(1.0, float(mx)))
		mx = real_max[name]
	return [hp, mx, status]


## Paso con animación y mensaje (la animación primero, luego el mensaje).
func _event(text: String, apply: Variant = null) -> void:
	if apply is Callable:
		events.append(apply)
	if not text.is_empty():
		events.append(text)


# ---------------------------------------------------------------------------
# Experiencia (ExpRules): participantes, reparto, subida de nivel
# ---------------------------------------------------------------------------

## El Pokémon del jugador que está en el campo ha combatido contra el rival que está en el campo.
func _mark_participation() -> void:
	if _field["p1"].is_empty() or _field["p2"].is_empty() or bridge == null:
		return
	var i := bridge.party_index_for_name(_field["p1"])
	if i < 0:
		return
	if not _participants.has(_field["p2"]):
		_participants[_field["p2"]] = {}
	_participants[_field["p2"]][i] = true


## Reparte la experiencia por derrotar a `foe_name` (paso de la cola, tras «se debilitó»).
func _award_exp(foe_name: String) -> void:
	if exp_rules == null or not exp_rules.is_active() or not _foe_info.has(foe_name):
		return
	if bridge == null or bridge.party.is_empty():
		return
	bridge.sync_to_party()   # quién está debilitado ahora
	var info: Dictionary = _foe_info[foe_name]
	var party: Array[PartyPokemon] = bridge.party
	var parts: Dictionary = _participants.get(foe_name, {})
	var alive_parts := 0
	for i in parts:
		if i < party.size() and not party[i].is_fainted():
			alive_parts += 1
	var others := false
	for i in party.size():
		var pk := party[i]
		if pk.is_fainted():
			continue
		var is_part := parts.has(i)
		var gain := exp_rules.exp_for(pk, info["species"], info["level"], is_part, alive_parts, true,
			PlayerData.current.bag)
		if gain <= 0 and not is_part:
			continue
		exp_rules.add_evs(pk, info["species"])
		if gain <= 0:
			continue
		_exp_pos = _player_pos_of(pk.display_name())
		var on_field := not _exp_pos.is_empty()
		if not on_field:
			_exp_pos = "p1a"
		var start := pk.exp_progress()
		var old_level := pk.level
		var levels := pk.add_exp(gain)
		exp_gained.emit(i, gain, is_part)
		if not is_part:
			others = true
		else:
			await _show("¡%s obtuvo %d puntos de experiencia!" % [pk.display_name(), gain])
		if on_field:
			# La barra se llena nivel a nivel; tras cada nivel, la subida (_level_up), y al final
			# hasta lo que sobra.
			for lv in range(old_level, pk.level):
				await _fill_exp(start, 1.0)
				start = 0.0
				await _level_up(i, pk, lv + 1, on_field)
			await _fill_exp(start, pk.exp_progress())
		else:
			for lv in range(old_level, pk.level):
				await _level_up(i, pk, lv + 1, false)
		if levels > 0:
			bridge.apply_level_up(i)
			if on_field:
				var s := bridge.sim_of(i)
				active[_exp_pos]["level"] = pk.level
				active[_exp_pos]["hp"] = int(s.hp) if s else pk.hp
				active[_exp_pos]["max"] = int(s.maxhp) if s else pk.max_hp()
				_panels[_exp_pos].set_level(pk.level, active[_exp_pos]["hp"], active[_exp_pos]["max"])
			await _check_level_evolution(i, pk, on_field)
	if others:
		await _show("¡Tus otros Pokémon también ganaron puntos de experiencia!")


## Tras subir de nivel: con el flag battle_evolution evoluciona ya (escena de evolución encima del
## combate y el Pokémon del simulador cambia de especie); si no, al terminar el combate.
func _check_level_evolution(i: int, pk: PartyPokemon, on_field: bool) -> void:
	var ctx := Evolutions.game_context({"in_battle": true, "party": bridge.party})
	if Evolutions.level_up_target(pk, ctx) == null:
		return
	if not GameFlags.is_on("battle_evolution"):
		if not _pending_evolutions.has(i):
			_pending_evolutions.append(i)
		return
	var evo := Evolutions.level_up_target(pk, ctx)
	var scene := EvolutionScene.open_overlay(self, pk, evo, ctx)
	var did: bool = await scene.finished
	if not did:
		return
	evolved_in_battle.emit(i, pk.species)
	var new_name := bridge.apply_evolution(i)
	if on_field:
		var s := bridge.sim_of(i)
		var slot := _slot_of(_exp_pos)
		_field["p1"] = new_name
		active[_exp_pos]["name"] = new_name
		active[_exp_pos]["types"] = species_types(pk.species)
		active[_exp_pos]["hp"] = int(s.hp) if s else pk.hp
		active[_exp_pos]["max"] = int(s.maxhp) if s else pk.max_hp()
		_species[slot] = pk.species
		view.set_battler(slot, pk.species, new_name)
		_refresh_panel(_exp_pos)


## Al terminar el combate: los contadores de evolución del combate (BattleBagBridge.
## record_battle_counters), las evoluciones por nivel pendientes (sin el flag battle_evolution) y las
## que dependen del combate (Evolutions.after_battle_target: golpes críticos, PS perdidos).
func _run_pending_evolutions() -> void:
	if bridge == null:
		return
	var counters := bridge.record_battle_counters()
	for i in counters:
		if not _pending_evolutions.has(i) and i < bridge.party.size() 				and Evolutions.after_battle_target(bridge.party[i], counters[i]) != null:
			_pending_evolutions.append(i)
	for i in _pending_evolutions:
		if i >= bridge.party.size():
			continue
		var pk := bridge.party[i]
		var ctx := Evolutions.game_context({"party": bridge.party})
		var evo := Evolutions.level_up_target(pk, ctx)
		if evo == null:
			evo = Evolutions.after_battle_target(pk, counters.get(i, {}), ctx)
		if evo == null or pk.is_fainted():   # los debilitados no evolucionan
			continue
		var scene := EvolutionScene.open_overlay(self, pk, evo, ctx)
		await scene.finished
	_pending_evolutions.clear()


## Un nivel más, como B2W2 (BattleClient_ScExpGain, EXP_SEQ_LEVEL_UP en adelante):
##   1. En el campo: nivel y PS nuevos en su cuadro (los PS suben lo que sube el máximo) y el efecto
##      de subida sobre el Pokémon (efecto 0x25d de B2W2; aquí `level_up_animation`).
##   2. «¡X subió al nivel N!» con la fanfarria (SEQ_ME_LVUP): la música se pausa hasta que acaba.
##   3. A o B (o `level_up_wait_frames`): la ventana con lo que ha subido cada característica.
##   4. A o B: los valores nuevos. 5. A o B: se cierra.
##   6. Los movimientos que aprende en ese nivel.
## Los que no están en el campo (Repartir Exp.) hacen lo mismo sin el cuadro ni el efecto.
func _level_up(i: int, pk: PartyPokemon, lv: int, on_field: bool) -> void:
	var before := _stats_at(pk, lv - 1)
	var after := _stats_at(pk, lv)
	if on_field:
		var mx := int(after["hp"])
		var hp := mini(mx, int(active[_exp_pos].get("hp", mx)) + mx - int(before["hp"]))
		active[_exp_pos]["level"] = lv
		active[_exp_pos]["hp"] = hp
		active[_exp_pos]["max"] = mx
		_panels[_exp_pos].set_level(lv, hp, mx)
		if not level_up_animation.is_empty():
			var anim := view.play_animation(level_up_animation, 0, -1, true)
			if anim != null:
				await anim.finished
	leveled_up.emit(i, lv)
	_say("¡%s subió al nivel %d!" % [pk.display_name(), lv])
	await _fanfare()
	await _wait_button(level_up_wait_frames)
	var win := _level_up_window()
	if win != null:
		var gains := {}
		for k in after:
			gains[k] = int(after[k]) - int(before[k])
		await win.show_gains(gains)
		await _wait_button()
		win.show_stats(after)
		await _wait_button()
		await win.close()
	# BattleClient_LearnMoveSeq: cada movimiento del nivel; con cuatro, olvidar uno (la ficha en modo
	# olvidar) o desistir (AprenderMovimiento).
	await AprenderMovimiento.aprender_varios(self, pk, Array(pk.moves_learned_at(lv)), _ui_aprender())


## Cómo se ven en el combate los mensajes de aprender un movimiento (AprenderMovimiento): la caja del
## combate, el Sí / No de su menú y la fanfarria (SEQ_ME_LVUP) tras «¡X aprendió Y!».
func _ui_aprender() -> Dictionary:
	return {
		"decir": func(t: String) -> void: await _show(t),
		"preguntar": func(t: String) -> bool: return await _ask_yes_no(t),
		"aprendido": func(t: String) -> void:
			_say(t)
			await _fanfare(),
	}


## Las características de `pk` a otro nivel (para lo que sube en cada nivel).
static func _stats_at(pk: PartyPokemon, lv: int) -> Dictionary:
	var saved := pk.level
	pk.level = lv
	var st := pk.stats()
	pk.level = saved
	return st


## La barra de experiencia del cuadro del jugador de `from` a `to` (0..1), como BtlvGauge: suena
## SEQ_SE_EXP mientras se mueve y se corta al parar; si se llena, SEQ_SE_EXPMAX (y se espera a que
## acabe, como B2W2 antes de la subida).
func _fill_exp(from: float, to: float) -> void:
	if to - from <= 0.0001:
		return
	if _exp_player == null:
		_exp_player = _make_player(&"SFX")
	if sound_exp != null:
		_exp_player.stream = sound_exp
		_exp_player.play()
	await _wait_tween(_panels[_exp_pos].animate_exp(from, to))
	_exp_player.stop()
	if to >= 1.0 and sound_exp_full != null:
		_exp_player.stream = sound_exp_full
		_exp_player.play()
		await _wait_player(_exp_player, 1.5)


## La fanfarria de la subida de nivel: pausa la música del combate, suena y espera a que acaben
## ella y el mensaje (A lo adelanta, la fanfarria no); luego la música sigue donde iba.
func _fanfare() -> void:
	if sound_level_up == null:
		await _wait_message()
		return
	if _me_player == null:
		_me_player = _make_player(&"Music")
	_pause_battle_music(true)
	_me_player.stream = sound_level_up
	_me_player.play()
	await _wait_message()
	await _wait_player(_me_player, 5.0)
	_pause_battle_music(false)


func _pause_battle_music(on: bool) -> void:
	if view != null and view.music_player != null:
		view.music_player.stream_paused = on
	var p := RpgMusic.active_player()
	if p != null:
		p.stream_paused = on


func _make_player(bus: StringName) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus
	add_child(p)
	return p


func _wait_player(p: AudioStreamPlayer, max_seconds: float) -> void:
	var limit := Time.get_ticks_msec() + int(max_seconds * 1000.0)
	while is_inside_tree() and p.playing and Time.get_ticks_msec() < limit:
		await get_tree().process_frame


## Espera a que se pulse A o B (o `max_frames` fotogramas, si es > 0).
func _wait_button(max_frames := -1) -> void:
	_button_pressed = false
	var t := 0
	while is_inside_tree() and not _button_pressed and (max_frames <= 0 or t < max_frames):
		await get_tree().physics_frame
		t += 1


## La ventana de subida de nivel: %LevelUpWindow de la escena o una de `level_up_window_scene`.
func _level_up_window() -> BattleLevelUpWindow:
	var win := get_node_or_null("%LevelUpWindow") as BattleLevelUpWindow
	if win == null and level_up_window_scene != null:
		win = level_up_window_scene.instantiate() as BattleLevelUpWindow
		win.name = "LevelUpWindow"
		win.unique_name_in_owner = true
		get_node("Hud").add_child(win)
		win.owner = self
	return win


## Mensaje dentro de un paso de la cola (espera como los demás).
func _show(text: String) -> void:
	_say(text)
	await _wait_message()


## Pone el cambio de forma pendiente del puesto aquí en la cola (tras la animación de la mecánica).
func _take_forme(slot: int) -> void:
	var swap: Variant = _forme_pending.get(slot)
	if swap is Callable:
		_forme_pending.erase(slot)
		_anim(swap)


## Presentación del entrenador antes de su megaevolución (MegaCutin), debajo de la caja de mensajes.
func _mega_cutin_in(scene: PackedScene = null) -> MegaCutin:
	var cut := (scene if scene != null else mega_cutin_scene).instantiate() as MegaCutin
	if cut == null:
		return null
	var hud: Node = %MessageBox.get_parent()
	hud.add_child(cut)
	hud.move_child(cut, %MessageBox.get_index())
	await cut.show_in()
	return cut


## Megaevolución, paso 1: oscurece todo menos el Pokémon (MegaEvolutionEffect de `mega_effect_scene`).
## null sin animaciones de combate o sin escena (entonces _mega_transform usa la animación de Essentials).
func _mega_begin(slot: int) -> MegaEvolutionEffect:
	if mega_effect_scene == null or not GameSettings.battle_animations() or view.world == null:
		return null
	var fx := mega_effect_scene.instantiate() as MegaEvolutionEffect
	if fx == null:
		return null
	view.world.add_child(fx)
	fx.setup(view, slot)
	await fx.darken()
	return fx


## Megaevolución, paso 2: envolver al Pokémon y cambiar su sprite (`swap`, el detailschange).
func _mega_transform(fx: Variant, slot: int, swap: Variant) -> void:
	var f: Callable = swap if swap is Callable else Callable()
	if fx is MegaEvolutionEffect and is_instance_valid(fx):
		await (fx as MegaEvolutionEffect).transform(f)
		return
	var p := view.play_animation("mega_evolution", slot)
	if p != null:
		await p.finished
	if f.is_valid():
		f.call()


## Dinamax / Gigamax («-start|…|Dynamax[|Gmax]»): la franja del entrenador con su frase (el jugador),
## la transición DynamaxEffect (recoger, energía, Ball gigante, sale gigante con nubes eléctricas), el
## mensaje y vuelve la luz; el efecto se queda como aura hasta el «-end». Sin animaciones de combate (o
## sin escena), crece sin transición.
func _dynamax_start(ident: String, gmax: bool) -> void:
	var side := _side_of(ident)
	var slot := _slot_of(ident)
	var name := _name_of(ident)
	# Gigamax: Showdown no manda detailschange; el sprite de «<Especie>-Gmax» (sin hoja propia, el de la
	# especie base) se pone aquí, y vuelve a la base al acabar.
	var swap := func() -> void:
		if not gmax:
			return
		var base := String(_species.get(slot, ""))
		if base.is_empty() or base.ends_with("-Gmax"):
			return
		_gmax_base[slot] = base
		view.set_battler(slot, base + "-Gmax", name)
	var texts := gigamax_call_texts if gmax and not gigamax_call_texts.is_empty() else dynamax_call_texts
	var animate := func() -> bool:
		return dynamax_effect_scene != null and GameSettings.battle_animations() and view.world != null
	if side == "p1" and dynamax_cutin_scene != null and not texts.is_empty():
		var cut := {}
		_anim(func() -> void:
			if animate.call():
				cut["node"] = await _mega_cutin_in(dynamax_cutin_scene))
		for call_text in texts:
			_msg_wait(String(call_text))
		_anim(func() -> void:
			var node: Variant = cut.get("node")
			if node is MegaCutin and is_instance_valid(node):
				await (node as MegaCutin).hide_out())
	var fx := {}
	_anim(func() -> void:
		var old: Variant = _dynamax_fx.get(slot)
		if old is DynamaxEffect and is_instance_valid(old):
			old.queue_free()
		if not animate.call():
			swap.call()
			await _wait_tween(view.set_dynamax(slot, true, GameSettings.battle_animations()))
			return
		var node := dynamax_effect_scene.instantiate() as DynamaxEffect
		view.world.add_child(node)
		node.setup(view, slot, gmax, _ball_of(side, name))
		fx["node"] = node
		_dynamax_fx[slot] = node
		await node.begin()
		await node.burst(swap)
		mechanic_triggered.emit("dynamax", side, slot, {"name": name, "gigantamax": gmax}))
	_msg(("¡%s se ha gigamaxizado!" if gmax else "¡%s se ha dinamizado!") % _who(ident))
	_anim(func() -> void:
		var node: Variant = fx.get("node")
		if node is DynamaxEffect and is_instance_valid(node):
			await (node as DynamaxEffect).settle()
		else:
			mechanic_triggered.emit("dynamax", side, slot, {"name": name, "gigantamax": gmax}))


## Fin del Dinamax («-end|…|Dynamax»: a los 3 turnos o al retirarse): encoge envuelto en energía roja,
## se van las nubes y vuelve a su forma (si era Gigamax).
func _dynamax_end(ident: String) -> void:
	var slot := _slot_of(ident)
	var name := _name_of(ident)
	var unswap := func() -> void:
		var base: Variant = _gmax_base.get(slot)
		_gmax_base.erase(slot)
		if base is String and view.has_battler(slot):
			view.set_battler(slot, base, name)
	_anim(func() -> void:
		var node: Variant = _dynamax_fx.get(slot)
		_dynamax_fx.erase(slot)
		if node is DynamaxEffect and is_instance_valid(node) and GameSettings.battle_animations():
			await (node as DynamaxEffect).shrink(unswap)
			return
		if node is DynamaxEffect and is_instance_valid(node):
			node.queue_free()
		unswap.call()
		await _wait_tween(view.set_dynamax(slot, false, GameSettings.battle_animations())))
	_msg("¡%s ha vuelto a su tamaño normal!" % _who(ident))


## Animación común de Essentials (res://data/battle/animations/<id>.json) en la cola. Si no
## existe, suena `fallback` (si hay).
func _common(id: String, slot: int, fallback: AudioStream = null, target: int = -1) -> void:
	_anim(func() -> void:
		var p := view.play_animation(id, slot, target)
		if p == null:
			_play(fallback)
			return
		await p.finished)


## Efecto de B2W2 (Bw2EffectPlayer: clima al empezar, subida/bajada de características) con las
## partículas, sonidos y fundidos de pokebw2; si el proyecto no lo tiene, la animación común de
## Essentials del mismo nombre.
func _bw2_effect(id: String, slot: int, fallback: AudioStream = null) -> void:
	_anim(func() -> void:
		var p := view.play_bw2_effect(id, slot)
		if p != null:
			await p.finished
			return
		var a := view.play_animation(id, slot, 1 if WEATHER_ANIMS.values().has(id) else -1)
		if a == null:
			_play(fallback)
			return
		await a.finished)


## Pokémon activos por lado según el formato (dobles 2, triples 3).
func side_size() -> int:
	if battle_format.contains("triples"):
		return 3
	if battle_format.contains("doubles"):
		return 2
	return 1


## Pone a un Pokémon en su puesto (sin animación ni cuadro de PS).
func _place(e: Dictionary) -> void:
	var slot: int = e["slot"]
	var hp: Array = e["hp"]
	_species[slot] = e["species"]
	view.shiny_slots[slot] = e["shiny"]
	active[e["pos"]] = {"name": e["name"], "level": e["level"], "hp": hp[0], "max": hp[1], "status": hp[2],
		"gender": e["gender"], "types": species_types(e["species"])}
	view.set_battler(slot, e["species"], e["name"])


## Presentación del combate, como BtlvScu_EncountWildSingle / EncountTrainerSingle de B2W2:
## el rival (salvaje: en silueta mientras la cámara se abre, recupera el color y grita; entrenador:
## «quiere luchar» y saca a su Pokémon), su mensaje y su cuadro de PS; luego la cámara va al lado
## del jugador, «¡Adelante, X!», la Poké Ball vuela, sale el Pokémon, la cámara vuelve y su cuadro.
func _play_intro() -> void:
	var foes: Array = _intro_entries.filter(func(e: Dictionary) -> bool: return e["side"] == "p2")
	var mine: Array = _intro_entries.filter(func(e: Dictionary) -> bool: return e["side"] == "p1")
	_intro_entries = []
	var wild := encounter == Encounter.WILD
	_say("")
	for e in foes:
		_place(e)
		if wild:
			view.set_silhouette(e["slot"], intro_silhouette)
		else:
			view.get_battler(e["slot"]).visible = false
	view.camera.intro()
	if wild:
		# B2W2: la cámara gira de vuelta (20 fotogramas), el rival recupera el color (12) y grita;
		# el mensaje espera a la cámara y a los gritos (Wait EFFVM_WAIT_CAMERA / WAIT_CRY).
		await _wait_time(intro_reveal_delay)
		var cry_end := 0.0
		for e in foes:
			view.reveal(e["slot"], intro_reveal_time)
			cry_end = maxf(cry_end, _cry(e["slot"]))
		await view.camera.wait()
		await _wait_cries(cry_end)
		var names: Array = foes.map(func(e: Dictionary) -> String: return e["name"])
		_say((wild_intro_text % names[0]) if names.size() == 1 else (wild_intro_text_many % " y ".join(names)))
		await _wait_message(intro_message_frames)
	else:
		# BTLV_EFFECT_FIRST + 6 (0x237): el rival en negro mientras la cámara se abre, recupera el
		# color y hace su animación de aparecer (McssPlayAnim 9, 0).
		# Con dos entrenadores (BtlvScu_StepTwoTrainersAppear), cada uno detrás de su Pokémon.
		var trs: Array[BattleTrainerSprite] = []
		for i in _foe_trainer_count():
			var s := _add_trainer(trainer_sprite if i == 0 else trainer2_sprite, false, 0, Vector2.ZERO)
			if s != null:
				s.position = _foe_trainer_spot(i, foes)
				s.modulate = Color.BLACK
				trs.append(s)
		if not trs.is_empty():
			await _wait_time(intro_reveal_delay)
			for s in trs:
				create_tween().tween_property(s, "modulate", Color.WHITE, intro_reveal_time)
		await view.camera.wait()
		for s in trs:
			s.play(BattleTrainerSprite.SEQ_APPEAR, false)
		_say(trainer_intro_text % _foe_trainer_names())
		await _wait_message(intro_message_frames)
		for s in trs:
			await s.wait_finished()   # + 7 (0x238): Wait EFFVM_WAIT_TRAINER_ANIM
		if _foe_trainer_count() == 2 and foes.size() >= 2:
			# Cada uno saca al suyo (trainerbattle_two_trainers alterna los equipos).
			_say(trainer_send_out_text % [trainer_name, foes[0]["name"]] + "\n"
				+ trainer_send_out_text % [trainer2_name, foes[1]["name"]])
		else:
			_say(trainer_send_out_text % [trainer_name, " y ".join(foes.map(func(e: Dictionary) -> String: return e["name"]))])
		for s in trs:
			_foe_trainer_leave(s)
		await _wait_cries(await _send_out_all(foes, false))
		await _wait_message(intro_message_frames / 2)
	for e in foes:
		_refresh_panel(e["pos"])
	_say("")
	# El jugador: la cámara va a su lado mientras lanza la Poké Ball.
	for e in mine:
		_place(e)
		view.get_battler(e["slot"]).visible = false
	if not mine.is_empty():
		view.camera.focus(mine[0]["slot"], -1.0, intro_player_camera_time)
		# BTLV_EFFECT_FIRST + 1 (0x232) lo pone y + 3 (0x234) lanza: McssPlayAnim 8, 1 y a los 34
		# fotogramas (intro_throw_delay) sale la Poké Ball.
		var me := _add_trainer(_player_back_sprite(), true, mine[0]["slot"], player_trainer_offset)
		_say(player_send_out_text % " y ".join(mine.map(func(e: Dictionary) -> String: return e["name"])))
		if me != null:
			me.play(BattleTrainerSprite.SEQ_THROW, false)
		await _wait_time(intro_throw_delay)
		if me != null:
			_player_trainer_leave(me)
		await _wait_cries(await _send_out_all(mine, true))
		await _wait_time(intro_after_send_out)
		view.camera.reset()
		await view.camera.wait()
		for e in mine:
			_refresh_panel(e["pos"])
		await _wait_time(intro_after_send_out)


const PLAYER_BACK_SPRITES: Array[String] = ["pkmn_trainer_nate", "pkmn_trainer_rosa"]


## Pone el sprite de un entrenador (BtlvMcss_AddTrainer) con los pies junto a los del Pokémon de
## `slot`; el jugador delante de todo y el rival detrás de su Pokémon. null si no hay sprite.
func _add_trainer(sprite: String, back: bool, slot: int, offset: Vector2) -> BattleTrainerSprite:
	var s := BattleTrainerSprite.create(sprite, back)
	if s == null:
		return null
	s.scale = Vector2.ONE * trainer_sprite_scale
	s.position = view.slot_position(slot) + offset
	s.z_index = BattleStageView.BATTLER_Z + (20 if back else -10)
	view.world.add_child(s)
	view.add_shadow(s, back)   # MCSS le dibuja la sombra como a los Pokémon
	return s


## Cuántos entrenadores rivales se ven: 2 con trainer2_name (trainerbattle_two_trainers).
func _foe_trainer_count() -> int:
	return 2 if not trainer2_name.is_empty() else 1


func _foe_trainer_names() -> String:
	return trainer_name if trainer2_name.is_empty() else "%s y %s" % [trainer_name, trainer2_name]


## Dónde van los pies del entrenador rival `i`: detrás de su Pokémon; uno solo en un doble, entre
## los dos (el puesto 9 de B2W2).
func _foe_trainer_spot(i: int, foes: Array) -> Vector2:
	var slots: Array = foes.map(func(e: Dictionary) -> int: return e["slot"])
	if slots.is_empty():
		slots = [1]
	var at: Vector2
	if _foe_trainer_count() == 2 and slots.size() >= 2:
		at = view.slot_position(slots[i])
	elif slots.size() >= 2:
		at = (view.slot_position(slots[0]) + view.slot_position(slots[1])) / 2.0
	else:
		at = view.slot_position(slots[0])
	return at + foe_trainer_offset


## Puestos del rival en este combate (para colocar a sus entrenadores al final, ya sin Pokémon).
func _foe_slots() -> Array:
	var out := []
	for i in side_size():
		out.append({"slot": 1 + 2 * i})
	return out


## BTLV_EFFECT_FIRST + 63 (0x270), al vencerle (BattleClient_ExitTrainerBattle): el entrenador en
## su pose quieta (BtlvMcss_SetAnimation 9, 1) entra deslizándose en 16 fotogramas mientras aparece
## (TrainerMove 9, 1 y McssAlpha 9, 1, 31, 16). Devuelve el sprite (null si no hay).
func _foe_trainer_enter(i: int) -> BattleTrainerSprite:
	var s := _add_trainer(trainer_sprite if i == 0 else trainer2_sprite, false, 0, Vector2.ZERO)
	if s == null:
		return null
	s.set_sequence(1)
	var spot := _foe_trainer_spot(i, _foe_slots())
	s.position = spot - foe_trainer_win_slide
	s.modulate.a = 0.0
	view.camera.reset()
	var tw := create_tween().set_parallel()
	tw.tween_property(s, "position", spot, 16 / 60.0)
	tw.tween_property(s, "modulate:a", 1.0, 16 / 60.0)
	await _wait_tween(tw)
	return s


## BTLV_EFFECT_FIRST + 64 (0x271): el primero de dos se aparta para que entre el otro (McssMoveXY 9,
## 1, -0x2000 y McssAlpha 9 hasta 8 de 31 en 16 fotogramas; DeleteMcss 9).
func _foe_trainer_exit(s: BattleTrainerSprite) -> void:
	if s == null:
		return
	var tw := create_tween().set_parallel()
	tw.tween_property(s, "position", s.position - foe_trainer_win_slide, 16 / 60.0)
	tw.tween_property(s, "modulate:a", 8 / 31.0, 16 / 60.0)
	await _wait_tween(tw)
	s.queue_free()


func _player_back_sprite() -> String:
	if not player_trainer_sprite.is_empty():
		return player_trainer_sprite
	var pd := PlayerData.current
	return PLAYER_BACK_SPRITES[1] if pd != null and pd.appearance == 1 else PLAYER_BACK_SPRITES[0]


## BTLV_EFFECT_FIRST + 8 (0x239): a los 6 fotogramas de lanzar, el rival se aparta y se desvanece
## en 20 (McssMoveXY 9 y McssAlpha 9 hasta 2 de 31) y se quita (DeleteMcss 9).
func _foe_trainer_leave(s: BattleTrainerSprite) -> void:
	var tw := create_tween().set_parallel()
	tw.tween_property(s, "position", s.position + foe_trainer_leave, 20 / 60.0).set_delay(6 / 60.0)
	tw.tween_property(s, "modulate:a", 2 / 31.0, 20 / 60.0).set_delay(6 / 60.0)
	tw.chain().tween_callback(s.queue_free)


## BTLV_EFFECT_FIRST + 3: 30 fotogramas después de lanzar, el jugador se oscurece y se desvanece en
## 16 (McssPalFade 8, 0, 16 y McssAlpha 8 hasta 1 de 31) y se quita (DeleteMcss 8).
func _player_trainer_leave(s: BattleTrainerSprite) -> void:
	var tw := create_tween()
	tw.tween_property(s, "modulate", Color(0, 0, 0, 1 / 31.0), 16 / 60.0).set_delay(30 / 60.0)
	tw.tween_callback(s.queue_free)


## Saca a varios a la vez, escalonados medio segundo (Essentials: 10 fotogramas por orden), y
## grita cada uno al salir. Devuelve lo que falta de grito cuando sale el último.
func _send_out_all(list: Array, thrown: bool) -> float:
	var cry_until := [0.0]   # (las lambdas copian los locales: va en un array)
	var start := Time.get_ticks_msec()
	for i in list.size():
		var e: Dictionary = list[i]
		var last := i == list.size() - 1
		var job := func() -> void:
			await view.send_out(e["slot"], thrown, _play, sound_throw if thrown else null, sound_recall,
				i * send_out_stagger, e.get("ball", BallBurst.DEFAULT_BALL))
			var cry_len := _cry(e["slot"])
			cry_until[0] = maxf(cry_until[0], (Time.get_ticks_msec() - start) / 1000.0 + cry_len)
		if last:
			await job.call()
		else:
			job.call()
	return cry_until[0] - (Time.get_ticks_msec() - start) / 1000.0


func _msg(text: String) -> void:
	events.append(text)


func _anim(step: Callable) -> void:
	events.append(step)


## Mensaje que no pasa solo: espera a que el jugador pulse A (o haga clic en la caja de mensajes).
func _msg_wait(text: String) -> void:
	_anim(func() -> void:
		_say(text)
		_a_pressed = false
		while not _a_pressed and is_inside_tree():
			await get_tree().physics_frame)


func _play(stream: AudioStream, pitch := 1.0) -> void:
	if stream == null:
		return
	var sfx: AudioStreamPlayer = %Sfx
	sfx.stream = stream
	sfx.pitch_scale = pitch
	sfx.play()


## Grito de la especie del puesto. Devuelve cuánto dura (0 si no hay).
func _cry(slot: int, fainting := false) -> float:
	if not play_cries:
		return 0.0
	var species: String = _species.get(slot, "")
	var stream := BattleStageView.species_cry(species, fainting)
	if stream == null:
		return 0.0
	var own_faint := fainting and BattleStageView.species_cry(species, false) != stream
	var pitch := faint_cry_pitch if fainting and not own_faint else 1.0
	var cry: AudioStreamPlayer = %Cry
	if cry.playing:
		# Varios a la vez (dobles): otro reproductor, que se borra al acabar.
		var extra := AudioStreamPlayer.new()
		extra.bus = cry.bus
		extra.volume_db = cry.volume_db
		add_child(extra)
		extra.finished.connect(extra.queue_free)
		cry = extra
	cry.stream = stream
	cry.pitch_scale = pitch
	cry.play()
	_cry_players.append(cry)
	return stream.get_length() / pitch


## Espera a que acaben los gritos que suenan (con tope: su duración + 1 s, por si el audio no avanza).
func _wait_cries(max_time: float) -> void:
	var limit := Time.get_ticks_msec() + int((max_time + 1.0) * 1000.0)
	while is_inside_tree() and Time.get_ticks_msec() < limit:
		_cry_players = _cry_players.filter(func(p) -> bool:
			return is_instance_valid(p) and p.playing)
		if _cry_players.is_empty():
			return
		await get_tree().process_frame


## Espera a un Tween (o nada si es null o ya acabó).
func _wait_tween(tw: Tween) -> void:
	if tw != null and tw.is_valid() and tw.is_running():
		await tw.finished


func _wait_time(seconds: float) -> void:
	if seconds > 0.0 and is_inside_tree():
		await get_tree().create_timer(seconds).timeout


## Tras el golpe (o al empezar otra cosa), la cámara vuelve al encuadre normal.
func _cam_back() -> void:
	if _cam_away:
		_cam_away = false
		_anim(func() -> void: view.camera.reset())


## Mensajes de crítico/eficacia que no llegaron a tener su -damage (sustituto, etc.).
func _flush_fx() -> void:
	for slot in _fx.keys():
		_fx_messages(_fx[slot])
	_fx.clear()


func _fx_messages(fx: Dictionary) -> void:
	if fx.get("crit", false):
		_msg("¡Un golpe crítico!")
	match fx.get("eff", ""):
		"super": _msg("¡Es supereficaz!")
		"weak": _msg("Es poco eficaz...")


func _fx_of(slot: int) -> Dictionary:
	if not _fx.has(slot):
		_fx[slot] = {"crit": false, "eff": ""}
	return _fx[slot]


## PS de un lado a partir del registro, con la barra animada. Devuelve el Tween de la barra.
func _animate_hp(pos: String, hp_text: String) -> Tween:
	if active[pos].is_empty():
		return null
	var hp := _parse_hp(hp_text, pos)
	active[pos]["hp"] = hp[0]
	active[pos]["max"] = hp[1]
	if hp[2] != "fnt" and hp[2] != active[pos].get("status", ""):
		active[pos]["status"] = hp[2]
		_panels[pos].set_status(hp[2])
	return _panels[pos].animate_hp(float(hp[0]), float(hp[1]))


func _parse_line(line: String) -> void:
	var p := line.split("|")
	if p.size() < 2:
		return
	# |split|<lado>: la línea siguiente es la privada (PS exactos) y la de después la pública
	# (en %). Se usa la privada y se salta la pública, para no procesar dos veces lo mismo.
	if p[1] == "split":
		_split = 2
		return
	if _split > 0:
		_split -= 1
		if _split == 0:
			return
	if p[1] != "-boost" and p[1] != "-unboost":
		_boost_group = ""
	if show_ability_popups:
		if p[1] in ["move", "switch", "drag", "turn", "upkeep", "faint", "cant"]:
			_last_ability = ""
		for ab in _abilities_in(p, line):
			_ability_popup(ab[0], ab[1])
	match p[1]:
		"switch", "drag":
			_flush_fx()
			_cam_back()
			var side := _side_of(p[2])
			var pos := _pos_of(p[2])
			var name := _name_of(p[2])
			if side == "p1":
				_note_amulet_coin(name)
			var details := p[3].split(", ")
			var species := details[0]
			var slot := _slot_of(p[2])
			_pos_names[p[2].substr(0, 3)] = name
			var level := 100
			var gender := ""
			for d in details:
				if d == "M" or d == "F":
					gender = d
				if d.begins_with("L"):
					level = int(d.substr(1))
			var hp := _parse_hp(p[4], pos, name)
			var text := (player_send_out_text % name) if side == "p1" else (trainer_send_out_text % [trainer_name, name])
			_field[side] = name
			if side == "p2":
				_foe_info[name] = {"species": species, "level": level}
				# Pokédex: el rival queda visto (con su sexo y si es variocolor).
				if PlayerData.current != null:
					PlayerData.current.pokedex.register_seen(species, gender, details.has("shiny"))
			_mark_participation()
			var entry := {"side": side, "pos": pos, "slot": slot, "species": species, "name": name, "level": level, "hp": hp,
				"gender": gender, "shiny": details.has("shiny"), "ball": _ball_of(side, name)}
			# Los que salen antes del primer turno van a la presentación (_play_intro), como en B2W2.
			if _intro_pending:
				if _intro_entries.is_empty():
					_anim(_play_intro)
				_intro_entries.append(entry)
				return
			var thrown := side == "p1"
			var from_ball := thrown or encounter != Encounter.WILD
			_anim(func() -> void:
				# Si había otro Pokémon en el puesto, se retira primero.
				if view.has_battler(slot):
					_play(sound_recall)
					var old := view.get_battler(slot)
					var tw := create_tween()
					tw.tween_property(old, "modulate:a", 0.0, 0.25)
					_panels[pos].hide_box()
					await _wait_tween(tw)
				_place(entry)
				# «¡Adelante, X!» y sale de su Poké Ball (el jugador la lanza; el entrenador rival la
				# abre en su sitio), como en la presentación.
				_say(text)
				if from_ball:
					await _wait_cries(await _send_out_all([entry], thrown))
				else:
					_cry(slot)
				_refresh_panel(pos)
				await _wait_message(message_frames / 2))
		"move":
			_flush_fx()
			_cam_back()
			_last_move_user = p[2]
			var user := _slot_of(p[2])
			var target := _slot_of(p[4]) if p.size() > 4 and p[4].length() > 2 else -1
			var spread := false
			var still := false
			for part in p:
				spread = spread or part.begins_with("[spread]")
				still = still or part == "[still]"
			var move_id := BattleStageView.sprite_id(p[3])
			var mv := BattleDex.get_move(move_id)
			var cat: String = mv.category if mv != null else ""
			var cam: Dictionary = BattleCamera.move_camera(move_id)
			var tint := BattleStageView.HIT_TINT_PHYSICAL if cat == "Physical" else (BattleStageView.HIT_TINT_SPECIAL if cat == "Special" else Color.WHITE)
			var text := "¡%s usó %s!" % [_who(p[2]), ItemEffects.move_name(BattleStageView.sprite_id(p[3]))]
			_anim(func() -> void:
				_move_tint = tint
				_say(text)
				await _wait_time(move_message_time)
				if still:
					return
				# B2W2: encuadres del movimiento (data/battle/move_camera.json) con su frenado,
				# embestida si es físico, temblor si lo tiene, y vuelta al normal antes del golpe.
				view.camera.move_shots(user, target if not spread else -1, cam.get("shots", []))
				await view.camera.wait()
				if cat == "Physical":
					await _wait_tween(view.lunge(user, target))
				for sh in cam.get("shakes", []):
					view.camera.shake(int(sh[0]) == 1, float(sh[1]), int(sh[2]), int(sh[3]), mini(int(sh[4]), 6))
				view.camera.reset_b2w2()
				await view.camera.wait())
		"-crit":
			_fx_of(_slot_of(p[2]))["crit"] = true
		"-supereffective":
			_fx_of(_slot_of(p[2]))["eff"] = "super"
		"-resisted":
			_fx_of(_slot_of(p[2]))["eff"] = "weak"
		"-damage":
			var side := _side_of(p[2])
			var pos := _pos_of(p[2])
			var slot := _slot_of(p[2])
			var hp_text := p[3]
			var residual := line.contains("[from]")
			# Daño de estado al final del turno: primero su animación (psn, tox, brn...).
			if residual:
				var from := line.get_slice("[from] ", 1).get_slice("|", 0).strip_edges()
				if STATUS_ANIMS.has(from):
					_common(STATUS_ANIMS[from], slot)
				elif from.contains("Leech Seed"):
					_common("leech_seed", slot)
				elif weather_damage_texts.has(from):
					# B2W2 (ServerControl_WeatherDamage): primero el mensaje, luego el golpe y la barra.
					_msg(String(weather_damage_texts[from]) % _who(p[2]))
			var fx: Dictionary = {} if residual else _fx.get(slot, {})
			if not residual:
				_fx.erase(slot)
			_anim(func() -> void:
				var hit_tw: Tween = null
				if not residual:
					var eff: String = fx.get("eff", "")
					_play(sound_hit_super if eff == "super" else (sound_hit_weak if eff == "weak" else sound_hit_normal))
					hit_tw = view.hit(slot, _move_tint)
				else:
					hit_tw = view.hit(slot, Color.WHITE, 2, 0.16)
				var bar_tw := _animate_hp(pos, hp_text)
				await _wait_tween(hit_tw)
				await _wait_tween(bar_tw))
			if not residual:
				_cam_back()
				_fx_messages(fx)
		"-heal", "-sethp":
			var side := _side_of(p[2])
			var pos := _pos_of(p[2])
			var slot := _slot_of(p[2])
			var hp_text := p[3]
			if line.contains("[silent]"):
				# Sin animación (p. ej. los PS del Dinamax: ×1,5 + 0,05 × nivel Dinamax, y al acabar).
				# Los PS máximos del jugador cambian: los de la línea privada son los reales.
				if side == "p1" and hp_text.split(" ")[0].contains("/"):
					real_max[_name_of(p[2])] = int(hp_text.split(" ")[0].split("/")[1])
			elif p[1] == "-heal":
				_common("use_item" if line.contains("[from] item:") else "health_up", slot, sound_heal)
			_anim(func() -> void: await _wait_tween(_animate_hp(pos, hp_text)))
		"-immune":
			_flush_fx()
			_msg("No afecta a %s…" % _who(p[2]))
		"-miss":
			_msg("¡El ataque de %s falló!" % _who(p[2]))
		"-fail":
			_msg("¡Pero falló!")
		"cant":
			var reason := p[3] if p.size() > 3 else ""
			if STATUS_ANIMS.has(reason):
				_common(STATUS_ANIMS[reason], _slot_of(p[2]))
			match reason:
				"par": _msg("¡%s está paralizado! ¡No se puede mover!" % _who(p[2]))
				"slp": _msg("%s está dormido como un tronco." % _who(p[2]))
				"frz": _msg("¡%s está congelado!" % _who(p[2]))
				_: _msg("¡%s no puede moverse!" % _who(p[2]))
		"faint":
			_flush_fx()
			_cam_back()
			var side := _side_of(p[2])
			var pos := _pos_of(p[2])
			var slot := _slot_of(p[2])
			_anim(func() -> void:
				# pokeemerald BattleScript_FaintTarget: grito, pausa, cae; B2W2: además se va el cuadro.
				var cry_time := _cry(slot, true)
				await _wait_time(minf(cry_time, faint_cry_max_time))
				_play(sound_faint)
				_panels[pos].hide_box()
				await _wait_tween(view.faint(slot))
				active[pos] = {})
			_msg("¡%s se debilitó!" % _who(p[2]))
			var fainted_name := _name_of(p[2])
			if side == "p1":
				_field["p1"] = ""
			else:
				_field["p2"] = ""
				_foes_fainted += 1
				# B2W2 (ServerControl_HandleExp): contra salvajes, la música de victoria suena al
				# debilitarse el último, antes de la experiencia.
				if encounter == Encounter.WILD and _foes_fainted >= _foe_team_size and _foe_team_size > 0:
					_anim(func() -> void: _play_bgm(_win_music(true)))
				_anim(func() -> void: await _award_exp(fainted_name))
		"-status":
			var side := _side_of(p[2])
			var pos := _pos_of(p[2])
			var st := p[3]
			if STATUS_ANIMS.has(st):
				_common(STATUS_ANIMS[st], _slot_of(p[2]))
			_event("¡%s %s!" % [_who(p[2]), STATUS_TEXT.get(st, st)], func() -> void:
				if not active[pos].is_empty():
					active[pos]["status"] = st
					_panels[pos].set_status(st))
		"-curestatus":
			var side := _side_of(p[2])
			var pos := _pos_of(p[2])
			_anim(func() -> void:
				if not active[pos].is_empty():
					active[pos]["status"] = ""
					_panels[pos].set_status(""))
		"-boost", "-unboost":
			var amount := int(p[4]) if p.size() > 4 else 1
			var up := p[1] == "-boost"
			var word := ("subió" if amount < 2 else "subió mucho") if up else ("bajó" if amount < 2 else "bajó mucho")
			# En B2W2 cada característica pide su efecto (SC_STAT_UP_EFFECT en ServerDisplay_StatChange),
			# y el efecto acerca la cámara y la devuelve: con dos seguidas se veían dos acercamientos. Aquí
			# un solo efecto (un encuadre) por grupo de subidas o bajadas seguidas, y luego sus mensajes.
			var group := "%s|%s" % [p[1], p[2]]
			if group != _boost_group:
				_boost_group = group
				_bw2_effect("stat_up" if up else "stat_down", _slot_of(p[2]), sound_stat_up if up else sound_stat_down)
			_msg("¡%s de %s %s!" % [STAT_NAMES.get(p[3], p[3]), _who(p[2]), word])
		"-terastallize":
			var side := _side_of(p[2])
			var pos := _pos_of(p[2])
			var slot := _slot_of(p[2])
			var tera_type := p[3]
			if side == "p1":
				MecanicasCombate.usada("tera")   # modo normal: se gasta la carga del Teraorbe
			_common("rainbow_t", slot)
			_anim(func() -> void:
				active[pos]["tera"] = tera_type
				active[pos]["types"] = [tera_type]
				_panels[pos].set_tera(ItemEffects.TYPE_NAMES.get(tera_type, tera_type))
				_panels[pos].set_types([tera_type])
				mechanic_triggered.emit("tera", side, slot, {"name": _name_of(p[2]), "type": tera_type}))
			_msg("¡%s se ha teracristalizado en tipo %s!" % [_who(p[2]), ItemEffects.TYPE_NAMES.get(tera_type, tera_type)])
		"-mega":
			var side := _side_of(p[2])
			var pos := _pos_of(p[2])
			var slot := _slot_of(p[2])
			var species := p[3] if p.size() > 3 else ""
			# Transición (MegaEvolutionEffect): se oscurece todo, sale el mensaje, las partículas
			# envuelven al Pokémon y debajo de la luz cambia a la forma mega; la luz vuelve al final.
			var swap: Variant = _forme_pending.get(slot)
			if swap is Callable:
				_forme_pending.erase(slot)
			var fx := {}
			if side == "p1" and mega_cutin_scene != null and not mega_call_texts.is_empty():
				# El jugador: entra su retrato (MegaCutin) y dice la frase; al acabar, la transición.
				var cut := {}
				_anim(func() -> void: cut["node"] = await _mega_cutin_in())
				for call_text in mega_call_texts:
					_msg_wait(String(call_text))
				_anim(func() -> void:
					var node: Variant = cut.get("node")
					if node is MegaCutin and is_instance_valid(node):
						await (node as MegaCutin).hide_out())
				_anim(func() -> void: fx["node"] = await _mega_begin(slot))
			else:
				_anim(func() -> void: fx["node"] = await _mega_begin(slot))
				_msg("¡%s reacciona a la Megapiedra!" % _who(p[2]))
			_anim(func() -> void: await _mega_transform(fx.get("node"), slot, swap))
			_anim(func() -> void:
				active[pos]["icon"] = icon_mega
				_panels[pos].set_mechanic_icon(icon_mega)
				mechanic_triggered.emit("mega", side, slot, {"name": _name_of(p[2]), "species": species}))
			_msg("¡%s ha megaevolucionado!" % _who(p[2]))
			_anim(func() -> void:
				var node: Variant = fx.get("node")
				if node is MegaEvolutionEffect and is_instance_valid(node):
					await (node as MegaEvolutionEffect).restore())
		"-primal":
			var side := _side_of(p[2])
			var pos := _pos_of(p[2])
			var slot := _slot_of(p[2])
			var ident := p[2]
			# La especie se mira al reproducir (al salir al campo aún no está en _species).
			var is_kyogre := func() -> bool:
				return String(_species.get(slot, "")).to_lower().contains("kyogre") or ident.to_lower().contains("kyogre")
			_anim(func() -> void:
				var pl := view.play_animation("primal_kyogre" if is_kyogre.call() else "primal_groudon", slot)
				if pl != null:
					await pl.finished)
			_take_forme(slot)
			_anim(func() -> void:
				var icon := icon_primal_kyogre if is_kyogre.call() else icon_primal_groudon
				active[pos]["icon"] = icon
				_panels[pos].set_mechanic_icon(icon)
				mechanic_triggered.emit("primal", side, slot, {"name": _name_of(ident)}))
			_msg("¡Regresión Primigenia de %s! ¡Ha recuperado su apariencia primitiva!" % _who(ident))
		"-burst":
			var side := _side_of(p[2])
			var pos := _pos_of(p[2])
			var slot := _slot_of(p[2])
			_msg("¡Una luz deslumbrante emana de %s!" % _who(p[2]))
			_common("ultra_burst", slot)
			_take_forme(slot)
			_anim(func() -> void: mechanic_triggered.emit("ultra", side, slot, {"name": _name_of(p[2])}))
			_msg("¡%s ha recuperado su verdadera forma con la Ultraexplosión!" % _who(p[2]))
		"-zpower":
			var side := _side_of(p[2])
			var pos := _pos_of(p[2])
			var slot := _slot_of(p[2])
			_common("zpower", slot)
			_anim(func() -> void: mechanic_triggered.emit("zmove", side, slot, {"name": _name_of(p[2])}))
			_msg("¡%s se rodea de su poder Z!" % _who(p[2]))
		"detailschange", "-formechange":
			# Cambio de forma (Mega, Primigenia, Ultra, Gigamax...): el sprite de la nueva especie.
			var slot := _slot_of(p[2])
			var new_species := p[3].split(", ")[0]
			var name := _name_of(p[2])
			var swap := func() -> void:
				_species[slot] = new_species
				var sd := ("p1" if slot % 2 == 0 else "p2") + char("a".unicode_at(0) + slot / 2)
				if not active[sd].is_empty() and active[sd].get("tera", "") == "":
					active[sd]["types"] = species_types(new_species)
					_panels[sd].set_types(active[sd]["types"])
				var gmax := new_species.ends_with("-Gmax")
				view.set_battler(slot, new_species, name)
				if gmax or bool(view.get_meta("dynamax_%d" % slot, false)):
					view.set_dynamax(slot, true, false)
			_forme_pending[slot] = swap
			_anim(func() -> void:
				# Si una -mega/-primal/-burst lo ha recogido, ya no está aquí.
				if _forme_pending.get(slot) == swap:
					_forme_pending.erase(slot)
					swap.call())
		"-start":
			var slot := _slot_of(p[2])
			var side := _side_of(p[2])
			var pos := _pos_of(p[2])
			var what := p[3] if p.size() > 3 else ""
			if what == "Dynamax":
				_dynamax_start(p[2], p.size() > 4 and p[4] == "Gmax")
			elif what == "confusion":
				_common("confusion", slot)
				_msg("¡%s se encuentra confuso!" % _who(p[2]))
			elif what.contains("Leech Seed"):
				_common("leech_seed", slot)
			elif what.contains("Attract"):
				_common("attract", slot)
		"-end":
			var slot := _slot_of(p[2])
			if p.size() > 3 and p[3] == "Dynamax":
				_dynamax_end(p[2])
		"-activate":
			var slot := _slot_of(p[2])
			var what := p[3] if p.size() > 3 else ""
			if what == "confusion":
				_common("confusion", slot)
				_msg("¡%s está confuso!" % _who(p[2]))
			elif what.contains("Protect") or what.contains("Detect"):
				_common("protect", slot)
		"-singleturn":
			if p.size() > 3 and (p[3].contains("Protect") or p[3].contains("Detect")):
				_common("protect", _slot_of(p[2]))
		"-enditem":
			if line.contains("[eat]"):
				_common("eat_berry", _slot_of(p[2]))
		"-ability":
			# Bucle Aire / Aclimatación al salir: la ventana de habilidad y el mensaje de B2W2.
			if p.size() > 3 and p[3] in ["Air Lock", "Cloud Nine"] and not weather_suppressed_text.is_empty():
				_msg(weather_suppressed_text)
		"-weather":
			# B2W2: al empezar, la animación y su mensaje (BattleClient_ScWeatherStart); en los
			# turnos que sigue («[upkeep]»), nada (ServerControl_TurnCheckWeather solo hace el daño);
			# al acabar, su mensaje (BattleClient_ScWeatherEnd). Un clima que sustituye a otro no
			# dice que el anterior acaba, como ServerControl_ChangeWeatherCore.
			var w := p[2]
			if w == "none":
				var ended := _weather
				_weather = ""
				if weather_end_texts.has(ended):
					_msg(String(weather_end_texts[ended]))
			elif line.contains("[upkeep]"):
				_weather = w
				if weather_upkeep_messages:
					if WEATHER_ANIMS.has(w):
						_bw2_effect(WEATHER_ANIMS[w], 0)
					if weather_upkeep_texts.has(w):
						_msg(String(weather_upkeep_texts[w]))
			else:
				_weather = w
				if WEATHER_ANIMS.has(w):
					_bw2_effect(WEATHER_ANIMS[w], 0)
				if weather_start_texts.has(w):
					_msg(String(weather_start_texts[w]))
		"-fieldactivate":
			# Día de Pago (HandlerPayDay): nivel de quien lo usa × 5, de cualquier lado.
			if p[2].trim_prefix("move: ") == "Pay Day" and not _last_move_user.is_empty():
				var lv := int(active.get(_pos_of(_last_move_user), {}).get("level", 0))
				_bonus_money = mini(_bonus_money + lv * 5, MAX_MONEY)
		"-fieldstart":
			var t := p[2].trim_prefix("move: ")
			if TERRAIN_ANIMS.has(t):
				_common(TERRAIN_ANIMS[t], 0, null, 1)
		"teamsize":
			if p.size() > 3 and p[2] == "p2":
				_foe_team_size = int(p[3])
		"turn", "upkeep":
			_intro_pending = false
			_flush_fx()
			_cam_back()
			_mark_participation()
		"win":
			_flush_fx()
			_cam_back()
			winner = p[2]
			# Los mensajes del final (B2W2) los pone _finish_battle al vaciarse la cola.
		"tie":
			_flush_fx()
			_cam_back()
			winner = "-"
			_msg("¡El combate contra %s ha terminado en empate!" % (trainer_name if encounter != Encounter.WILD else "el Pokémon salvaje"))


# ---------------------------------------------------------------------------
# Bucle
# ---------------------------------------------------------------------------

func _physics_process(_delta: float) -> void:
	# Mientras corre una animación (ataque, megaevolución...) la caja de mensajes se oculta para que se
	# vea entera; solo si dura más de `hide_message_after_frames` (los pasos instantáneos no parpadean).
	if hide_message_in_animations and _step_started >= 0 and mode in [Mode.MESSAGES, Mode.END] \
			and Engine.get_physics_frames() - _step_started >= hide_message_after_frames:
		%MessageBox.visible = false
	var held := RpgInput.read_held()
	var keys := held & ~_prev_keys
	_prev_keys = held
	match mode:
		Mode.MESSAGES:
			if keys & (RpgInput.A | RpgInput.B):
				_button_pressed = true
			_update_messages(keys)
		Mode.MAIN, Mode.MOVES, Mode.PARTY, Mode.TARGET:
			_update_menu(keys)
		Mode.END:
			# Los mensajes del final avanzan solos o con A (_wait_message); no se espera ninguna tecla.
			if keys & RpgInput.A:
				_a_pressed = true
		Mode.CHOICE:
			if keys & (RpgInput.UP | RpgInput.DOWN | RpgInput.LEFT | RpgInput.RIGHT):
				cursor = 1 - cursor
				_show_menu(_choice_entries())
			elif keys & RpgInput.A:
				_choice_made.emit(cursor == 0)
			elif keys & RpgInput.B:
				_choice_made.emit(false)


## Ejecuta la cola de pasos y, al vaciarse, abre el menú que pida el combate.
func _update_messages(keys: int) -> void:
	if keys & RpgInput.A:
		_a_pressed = true
	if _queue_busy:
		return
	if not events.is_empty():
		_run_queue()
		return
	if not winner.is_empty():
		_finish_battle()
		return
	if not pending_request.is_empty() and not pending_request.has("wait"):
		request = pending_request
		pending_request = {}
		_sync_player_hp()
		forced_switch = request.has("forceSwitch")
		_start_choices()


## Los pasos de uno en uno: cada animación se espera entera y cada mensaje se queda
## message_frames fotogramas (o hasta pulsar A).
func _run_queue() -> void:
	_queue_busy = true
	while not events.is_empty() and is_inside_tree():
		var e: Variant = events.pop_front()
		if e is Callable:
			_step_started = Engine.get_physics_frames()
			await (e as Callable).call()
			_step_started = -1
		elif e is String and not (e as String).is_empty():
			_say(e)
			await _wait_message()
	_queue_busy = false


func _wait_message(frames: int = -1) -> void:
	_a_pressed = false
	var t := message_frames if frames < 0 else frames
	while t > 0 and not _a_pressed and is_inside_tree():
		await get_tree().physics_frame
		t -= 1


## El registro del combate da los PS en porcentaje; los reales del jugador vienen en su petición.
var real_max: Dictionary = {}   # nombre -> PS máximos reales


func _sync_player_hp() -> void:
	for mon in request.get("side", {}).get("pokemon", []):
		var d: Dictionary = mon
		var name := String(d.get("ident", "")).trim_prefix("p1: ")
		var cond := String(d.get("condition", "")).split(" ")
		if cond[0].contains("/"):
			real_max[name] = int(cond[0].split("/")[1])
			var mpos := _player_pos_of(name) if bool(d.get("active", false)) else ""
			if not mpos.is_empty():
				active[mpos]["hp"] = int(cond[0].split("/")[0])
				active[mpos]["max"] = real_max[name]
				_refresh_panel(mpos)


func _open_moves() -> void:
	mode = Mode.MOVES
	cursor = clampi(int(_move_cursor.get(slot_name(), 0)), 0, maxi(0, _move_entries().size() - 1))
	mechanic_kinds = _available_mechanics()
	mechanic_index = -1
	if not mechanic_kinds.is_empty():
		mechanic_available.emit(mechanic_kinds)
	_say("Elige un movimiento." + ("  (Select: %s)" % %ActionButton.names.get(mechanic_kinds[0], mechanic_kinds[0]) if not mechanic_kinds.is_empty() else ""))
	_show_menu(_move_entries())
	_refresh_action_button()


func _open_main() -> void:
	view.camera.reset()
	mode = Mode.MAIN
	_refresh_action_button()
	_say("¿Qué debería hacer %s?" % slot_name())
	_show_menu(_main_entries())


func _main_entries() -> Array:
	return [{"text": "LUCHAR"}, {"text": "MOCHILA"}, {"text": "POKéMON"}, {"text": "HUIR"}]


func _move_entries() -> Array:
	var out: Array = []
	var act := slot_request()
	var kind := current_mechanic()
	var moves: Array = act.get("moves", [])
	for i in moves.size():
		var d: Dictionary = moves[i]
		var pp := "PP %s/%s" % [d.get("pp", "-"), d.get("maxpp", "-")] if d.has("pp") else ""
		var mid := String(d.get("id", BattleStageView.sprite_id(String(d.get("move", "?")))))
		var mname := ItemEffects.move_name(mid)
		var mdata := BattleDex.get_move(mid)
		var mtype: String = mdata.get_type_name() if mdata != null else ""
		var disabled := bool(d.get("disabled", false))
		if kind == "zmove":
			# canZMove: un movimiento Z por movimiento (null si ese no tiene).
			var z: Array = act.get("canZMove", [])
			var zm: Variant = z[i] if i < z.size() else null
			disabled = zm == null
			mname = String(zm.get("move", mname)) if zm is Dictionary else mname
		elif kind == "dynamax" or is_dynamaxed():
			# Movimientos Max (Maxibarrera los de estado) o G-Max, con su nombre y su tipo.
			var mx: Array = act.get("maxMoves", {}).get("maxMoves", [])
			if i < mx.size():
				var max_id := String(mx[i].get("move", ""))
				mname = ItemEffects.move_name(max_id)
				var maxdata := BattleDex.get_move(max_id)
				if maxdata != null:
					mtype = maxdata.get_type_name()
				disabled = disabled or bool(mx[i].get("disabled", false))
		var e := {"text": mname, "detail": pp, "disabled": disabled, "icon": _type_icon(mtype), "type": mtype}
		if d.has("pp") and d.has("maxpp"):
			e["pp"] = int(d["pp"])
			e["maxpp"] = int(d["maxpp"])
		out.append(e)
	return out


# ---------------------------------------------------------------------------
# Mecánicas: Megaevolución, Ultraexplosión, Movimientos Z, Dinamax, Teracristalización
# ---------------------------------------------------------------------------

## ¿El Pokémon del puesto actual ya está dinamizado? Showdown no lo dice con un campo: manda
## `maxMoves` sin `canDynamax` (getMoveRequestData) mientras dura.
func is_dynamaxed() -> bool:
	var act := slot_request()
	return act.has("maxMoves") and not bool(act.get("canDynamax", false))


## Las mecánicas que ofrece la petición de este turno, filtradas por las reglas del juego.
func _available_mechanics() -> Array:
	var act := slot_request()
	var out: Array = []
	if act.get("canMegaEvo", false) and allow_mega: out.append("mega")
	if act.get("canMegaEvoX", false) and allow_mega: out.append("megax")
	if act.get("canMegaEvoY", false) and allow_mega: out.append("megay")
	if act.get("canUltraBurst", false) and allow_ultra_burst: out.append("ultra")
	if act.get("canZMove", null) is Array and allow_zmove: out.append("zmove")
	if act.get("canDynamax", false) and allow_dynamax: out.append("dynamax")
	if act.get("canTerastallize", null) and allow_tera: out.append("tera")
	# Un mismo Pokémon no combina Dinamax y Tera (Showdown nunca tuvo las dos en una generación):
	# dinamizado no teracristaliza y teracristalizado no se dinamiza.
	var mons: Array = request.get("side", {}).get("pokemon", [])
	var tera_ya: bool = choice_slot < mons.size() and mons[choice_slot] is Dictionary \
			and not String(mons[choice_slot].get("terastallized", "")).is_empty()
	if is_dynamaxed():
		out.erase("tera")
	if tera_ya:
		out.erase("dynamax")
	# Cada mecánica, una vez por lado: si otro Pokémon ya la eligió este turno, este no puede.
	var used := {}
	for c in _slot_choices:
		used[String(c.get("mechanic", ""))] = true
	return out.filter(func(k: String) -> bool:
		return _mechanic_allowed(k) and not used.has(String(MECHANIC_CHOICE[k])))


func _mechanic_allowed(kind: String) -> bool:
	# Flags de las mecánicas: modo, objeto clave, zona Dinamax y carga del Teraorbe.
	if not MecanicasCombate.permitida(kind, key_items):
		return false
	if mechanic_filter.is_valid() and not mechanic_filter.call(kind, request):
		return false
	return true


## La mecánica elegida para el próximo movimiento ("" = ninguna).
func current_mechanic() -> String:
	return mechanic_kinds[mechanic_index] if mechanic_index >= 0 and mechanic_index < mechanic_kinds.size() else ""


## Select en el menú de movimientos: ninguna -> primera -> segunda... -> ninguna.
func toggle_mechanic() -> void:
	if mechanic_kinds.is_empty():
		return
	var before := current_mechanic()
	mechanic_index += 1
	if mechanic_index >= mechanic_kinds.size():
		mechanic_index = -1
	_play(sound_stat_up if mechanic_index >= 0 else null)
	if not before.is_empty():
		mechanic_toggled.emit(before, false)
	if mechanic_index >= 0:
		mechanic_toggled.emit(current_mechanic(), true)
	_refresh_action_button()
	if mode == Mode.MOVES:
		_show_menu(_move_entries())


func _refresh_action_button() -> void:
	var btn: Node = %ActionButton
	var show_kind := ""
	if mode == Mode.MOVES and not mechanic_kinds.is_empty():
		show_kind = current_mechanic() if mechanic_index >= 0 else mechanic_kinds[0]
	btn.setup(show_kind, mechanic_index >= 0)


func _party_entries() -> Array:
	var out: Array = []
	for mon in request.get("side", {}).get("pokemon", []):
		var d: Dictionary = mon
		var name := String(d.get("details", "?")).split(",")[0]
		var cond := String(d.get("condition", ""))
		var fainted := cond.ends_with("fnt")
		var is_active := bool(d.get("active", false))
		var chosen := false
		for c in _slot_choices:
			chosen = chosen or String(c.get("choice", "")) == "switch %d" % (out.size() + 1)
		out.append({"text": "%s  %s%s" % [name, "debilitado" if fainted else cond.split(" ")[0], "  (en combate)" if is_active and not forced_switch else ""],
			"disabled": fainted or is_active or chosen})
	return out


func _open_party() -> void:
	view.camera.reset()
	if use_party_screen and ResourceLoader.exists(PartyScreen.ESCENA):
		_open_party_screen()
		return
	mode = Mode.PARTY
	_refresh_action_button()
	_say("Elige un Pokémon." if not forced_switch else "¿A quién vas a sacar?")
	_show_menu(_party_entries())


# ---------------------------------------------------------------------------
# La lista del equipo en combate (PartyScreen en modo COMBATE, como b_plist_main.c de B2W2)
# ---------------------------------------------------------------------------

## Los mensajes de BPlistMain_GetSwitchError (battle_party_list).
const SWITCH_FAINTED_TEXT := "¡A {nombre} no le quedan fuerzas para luchar!"
const SWITCH_IN_BATTLE_TEXT := "¡{nombre} ya está combatiendo!"
const SWITCH_CHOSEN_TEXT := "¡{nombre} ya ha sido elegido!"
const SWITCH_EGG_TEXT := "¡Un Huevo no puede combatir!"

## La lista que se abrió (o null).
var party_screen: PartyScreen


## El equipo en el orden del combate (request.side.pokemon: los que luchan primero), como
## PartyPokemon con los PS y el estado de ahora (copias: la lista no cambia el equipo de la partida).
func battle_party_list() -> Array:
	var out: Array = []
	var party: Array = PlayerData.current.party if PlayerData.current != null else []
	var usados := {}
	for mon in request.get("side", {}).get("pokemon", []):
		var d: Dictionary = mon
		var name := _name_of(String(d.get("ident", "")))
		var species := String(d.get("details", "")).split(",")[0]
		var base: PartyPokemon = null
		for i in party.size():
			var pk: PartyPokemon = party[i]
			if not usados.has(i) and (pk.display_name() == name or pk.species == species):
				base = pk
				usados[i] = true
				break
		var copia: PartyPokemon = PartyPokemon.from_dict(base.to_dict()) if base != null else PartyPokemon.create(species, 50)
		if copia == null:
			continue
		var cond := String(d.get("condition", "")).split(" ")
		var hp := cond[0].split("/")
		copia.hp = 0 if cond[0] == "0" or cond.has("fnt") else int(hp[0])
		copia.status = cond[1] if cond.size() > 1 and cond[1] != "fnt" else ""
		copia.set_meta("battle_active", bool(d.get("active", false)))
		out.append(copia)
	return out


## Por qué no puede salir el Pokémon `i` de la lista ("" = puede): BPlistMain_GetSwitchError.
func switch_error(p: PartyPokemon, i: int) -> String:
	if p.is_egg():
		return SWITCH_EGG_TEXT
	if p.hp <= 0:
		return SWITCH_FAINTED_TEXT
	if bool(p.get_meta("battle_active", false)):
		return SWITCH_IN_BATTLE_TEXT
	for c in _slot_choices:
		if String(c.get("choice", "")) == "switch %d" % (i + 1):
			return SWITCH_CHOSEN_TEXT
	return ""


func _open_party_screen() -> void:
	mode = Mode.PARTY_SCREEN
	_refresh_action_button()
	_menu_panel.visible = false
	var elegido := [false]
	party_screen = PartyScreen.open_overlay(self, PartyScreen.Modo.COMBATE, PlayerData.current, Callable(),
		PartyScreen.ESCENA, {
			"lista": battle_party_list(),
			"validar": switch_error,
			"puede_cancelar": not forced_switch,
			"texto_elegir": "Elige un Pokémon." if not forced_switch else "¿A quién vas a sacar?",
			# b_plist_main.c: la lista entra y sale con un fundido de 6 fotogramas (GFL_WipeSet 6, 1).
			"fundidos": [party_screen_fade, party_screen_fade, party_screen_fade, party_screen_fade],
		})
	party_screen.pokemon_elegido.connect(func(i: int) -> void:
		elegido[0] = true
		_party_choice = i)
	party_screen.closed.connect(func() -> void:
		party_screen = null
		if elegido[0]:
			mode = Mode.MESSAGES
			_slot_chosen("switch %d" % (_party_choice + 1))
		else:
			cursor = 2
			_open_main(), CONNECT_DEFERRED)


var _party_choice := -1


func _current_entries() -> Array:
	match mode:
		Mode.MAIN: return _main_entries()
		Mode.MOVES: return _move_entries()
		Mode.PARTY: return _party_entries()
		Mode.TARGET: return _target_entries()
	return []


func _update_menu(keys: int) -> void:
	var entries := _current_entries()
	if entries.is_empty():
		return
	var grid := mode != Mode.PARTY and (command_button_scene != null or text_menus)
	if grid and mode == Mode.MAIN and keys & (RpgInput.UP | RpgInput.DOWN | RpgInput.LEFT | RpgInput.RIGHT) \
			and _menu_box == get_node_or_null("%MainCommands"):
		var dir := Vector2.UP if keys & RpgInput.UP else (Vector2.DOWN if keys & RpgInput.DOWN else (Vector2.LEFT if keys & RpgInput.LEFT else Vector2.RIGHT))
		var n := _menu_neighbor(dir)
		if n >= 0:
			cursor = n
			_show_menu(entries)
	elif grid and keys & (RpgInput.UP | RpgInput.DOWN | RpgInput.LEFT | RpgInput.RIGHT):
		# Cuadrícula de 2×2: arriba/abajo cambian de fila, izquierda/derecha de columna.
		var c := cursor
		if keys & RpgInput.UP and c >= 2: c -= 2
		elif keys & RpgInput.DOWN and c + 2 < entries.size(): c += 2
		elif keys & RpgInput.LEFT and c % 2 == 1: c -= 1
		elif keys & RpgInput.RIGHT and c % 2 == 0 and c + 1 < entries.size(): c += 1
		if c != cursor:
			cursor = c
			_show_menu(entries)
	elif keys & RpgInput.UP:
		cursor = (cursor - 1 + entries.size()) % entries.size()
		_show_menu(entries)
	elif keys & RpgInput.DOWN:
		cursor = (cursor + 1) % entries.size()
		_show_menu(entries)
	elif keys & RpgInput.SELECT and mode == Mode.MOVES:
		toggle_mechanic()
	elif keys & RpgInput.B:
		if mode == Mode.TARGET:
			_pending_move = {}
			_open_moves()
		elif mode == Mode.MOVES or (mode == Mode.PARTY and not forced_switch):
			if mode == Mode.MOVES:
				_move_cursor[slot_name()] = cursor
			cursor = 0
			_open_main()
		elif mode == Mode.MAIN and not _slot_choices.is_empty():
			# Dobles: B en el menú del segundo vuelve a elegir para el anterior.
			choice_slot = int(_slot_choices.pop_back()["slot"])
			cursor = 0
			_open_main()
	elif keys & RpgInput.A:
		_menu_accept(entries)


## Confirma la entrada del cursor (A o un toque en su botón).
func _menu_accept(entries: Array) -> void:
	if entries[cursor].get("disabled", false):
		return
	match mode:
		Mode.MAIN:
			match cursor:
				0:
					_open_moves()
				1:
					_open_bag()
				2:
					_select_party()
				3:
					_select_run()
		Mode.MOVES:
			_move_cursor[slot_name()] = cursor
			var kind := current_mechanic()
			var mech := String(MECHANIC_CHOICE[kind]) if not kind.is_empty() else ""
			var target := _move_target(cursor, kind)
			mechanic_index = -1
			if side_size() > 1 and target in TARGET_CHOICES:
				_pending_move = {"move": cursor + 1, "mechanic": mech, "target": target}
				_open_targets()
			else:
				_slot_chosen("move %d" % (cursor + 1) + (" " + mech if not mech.is_empty() else ""), mech)
		Mode.TARGET:
			var loc := int(entries[cursor]["loc"])
			var mv := _pending_move
			_pending_move = {}
			var mech2 := String(mv["mechanic"])
			_slot_chosen("move %d %d" % [mv["move"], loc] + (" " + mech2 if not mech2.is_empty() else ""), mech2)
		Mode.PARTY:
			_slot_chosen("switch %d" % (cursor + 1))


## La mochila en modo combate. Si se usa un objeto, el jugador gasta el turno.
func _open_bag() -> void:
	mode = Mode.BAG
	_refresh_action_button()
	_menu_panel.visible = false
	var bag := BagScreen.open_overlay(self, BagScreen.Mode.BATTLE, PlayerData.current, bridge)
	var used := [false]
	bag.battle_item_used.connect(func(item: GameItem, result: Dictionary) -> void:
		used[0] = true
		if result.get("flee", false):
			_flee()
			return
		if result.get("deflected", false):
			# Contra un entrenador: la desvía (SC_BALL_THROW_TRAINER) y se gasta el turno.
			await _deflect_ball(item, result.get("target"))
			_slot_chosen("pass")
			return
		if result.has("capture"):
			# Si se escapa, el turno sigue (la Ball gastó la acción); si no, se acaba el combate.
			if not await _capture(item, result["capture"]):
				_menu_panel.visible = false
				mode = Mode.MESSAGES
				_slot_chosen("pass")
			return
		_menu_panel.visible = false
		mode = Mode.MESSAGES
		# Usar un objeto gasta la acción de este Pokémon; en dobles se sigue con el siguiente.
		_slot_chosen("pass"))
	bag.closed.connect(func() -> void:
		if not used[0]:
			cursor = 1
			_open_main())


# ---------------------------------------------------------------------------
# Elección por puesto (dobles y triples) y objetivos
# ---------------------------------------------------------------------------

## Al intentar cambiar a un Pokémon atrapado.
const TRAPPED_TEXT := "¡%s no puede cambiarse!"

## Los tipos de objetivo en los que hay que elegir a quién (Showdown: targetTypeChoices).
const TARGET_CHOICES := ["normal", "any", "adjacentAlly", "adjacentAllyOrSelf", "adjacentFoe"]


## La parte de la petición del puesto que se está eligiendo (moves, canTerastallize...).
func slot_request() -> Dictionary:
	var acts: Array = request.get("active", [])
	return acts[choice_slot] if choice_slot < acts.size() and acts[choice_slot] is Dictionary else {}


## El Pokémon del puesto que se está eligiendo (en la petición, los activos van primero).
func slot_name() -> String:
	var mons: Array = request.get("side", {}).get("pokemon", [])
	if choice_slot < mons.size():
		var ident := String(mons[choice_slot].get("ident", ""))
		if not ident.is_empty():
			return _name_of(ident)
		return String(mons[choice_slot].get("details", "")).split(",")[0]
	return String(active.get("p1a", {}).get("name", ""))


## ¿Hay que elegir para el puesto i? Con un cambio forzado, solo los que deben cambiar; si no, los
## que no están debilitados ni comandando (a esos los pasa el simulador).
func _slot_needs_choice(i: int) -> bool:
	if forced_switch:
		var fs: Array = request.get("forceSwitch", [])
		return i < fs.size() and bool(fs[i])
	var acts: Array = request.get("active", [])
	if i >= acts.size():
		return false
	var mons: Array = request.get("side", {}).get("pokemon", [])
	if i < mons.size() and String(mons[i].get("condition", "")).ends_with("fnt"):
		return false
	return not bool(acts[i].get("commanding", false))


func _slot_count() -> int:
	return request.get("forceSwitch", []).size() if forced_switch else request.get("active", []).size()


## Empieza a elegir para la petición nueva desde el primer puesto que lo necesite.
func _start_choices() -> void:
	_slot_choices.clear()
	_pending_move = {}
	choice_slot = -1
	_next_slot()


## Pasa al siguiente puesto que espera elección o, si no queda ninguno, manda todo.
func _next_slot() -> void:
	var i := choice_slot + 1
	while i < _slot_count() and not _slot_needs_choice(i):
		i += 1
	if i >= _slot_count():
		var parts := PackedStringArray()
		for c in _slot_choices:
			parts.append(String(c["choice"]))
		_choose(", ".join(parts) if not parts.is_empty() else "default")
		return
	choice_slot = i
	cursor = 0
	if forced_switch:
		_open_party()
	else:
		_open_main()


## Lo elegido para el puesto actual; en singles se manda ya, en dobles se pasa al siguiente.
func _slot_chosen(choice: String, mechanic := "") -> void:
	_slot_choices.append({"slot": choice_slot, "choice": choice, "mechanic": mechanic})
	_next_slot()


## El tipo de objetivo del movimiento i del puesto actual (el del Movimiento Z o Dinamax si toca).
func _move_target(i: int, kind: String) -> String:
	var act := slot_request()
	var moves: Array = act.get("moves", [])
	var target := String(moves[i].get("target", "")) if i < moves.size() else ""
	if kind == "zmove":
		var z: Array = act.get("canZMove", [])
		if i < z.size() and z[i] is Dictionary:
			target = String(z[i].get("target", target))
	elif kind == "dynamax" or is_dynamaxed():
		var mx: Array = act.get("maxMoves", {}).get("maxMoves", [])
		if i < mx.size():
			target = String(mx[i].get("target", target))
	if target.is_empty():
		var mid := String(moves[i].get("id", "")) if i < moves.size() else ""
		var mdata := BattleDex.get_move(mid)
		if mdata != null:
			target = mdata.target
	return target


func _open_targets() -> void:
	mode = Mode.TARGET
	_refresh_action_button()
	var entries := _target_entries()
	cursor = 0
	for i in entries.size():
		if not entries[i].get("disabled", false):
			cursor = i
			break
	_say("¿A quién?")
	_show_menu(entries)


## Los objetivos, como en Showdown: arriba los rivales (posiciones 1, 2...), abajo los propios
## (−1, −2...; el propio puesto es −(puesto+1)). Los que no valen para el movimiento, desactivados.
func _target_entries() -> Array:
	var n := side_size()
	var target := String(_pending_move.get("target", "normal"))
	var me := choice_slot + 1
	var out: Array = []
	for k in n:
		var name := String(_pos_names.get("p2" + "abc"[k], ""))
		var ok := target in ["normal", "any", "adjacentFoe"] and (target == "any" or absi(k + 1 - me) <= 1)
		out.append({"text": name if not name.is_empty() else "—", "loc": k + 1, "disabled": not ok or name.is_empty()})
	for k in n:
		var loc := -(k + 1)
		var name := String(_pos_names.get("p1" + "abc"[k], ""))
		var is_self := k + 1 == me
		var ok := false
		match target:
			"normal", "any": ok = not is_self and (target == "any" or absi(k + 1 - me) <= 1)
			"adjacentAlly": ok = not is_self and absi(k + 1 - me) <= 1
			"adjacentAllyOrSelf": ok = is_self or absi(k + 1 - me) <= 1
		out.append({"text": name if not name.is_empty() else "—", "loc": loc, "disabled": not ok or name.is_empty()})
	return out


## El simulador rechazó la elección (no debería pasar): se vuelve a elegir en vez de quedarse sin
## menú esperando.
func _on_choice_error(side: String, message: String) -> void:
	if side != "p1" or request.is_empty() or mode == Mode.END:
		return
	push_warning("Combate: elección rechazada: " + message)
	if "Can't undo" in message or "Unknown error" in message:
		return
	_start_choices()


func _choose(choice: String) -> void:
	_menu_panel.visible = false
	_say("")
	mode = Mode.MESSAGES
	_refresh_action_button()
	# «pass» de quien usó un objeto: el simulador solo lo acepta para un debilitado, el puente de la
	# mochila lo deja pasar (BattleBagBridge.choose_with_pass).
	var parts := choice.split(", ")
	if bridge != null and parts.has("pass"):
		bridge.choose_with_pass(choice)
	else:
		runner.choose("p1", choice)


## POKéMON en el menú. Atrapado (Sombra Trampa, Bloqueo, Telaraña...): no puede cambiarse, se dice
## y se vuelve al menú (si no, el simulador rechazaría el cambio).
func _select_party() -> void:
	if bool(slot_request().get("trapped", false)):
		_menu_panel.visible = false
		mode = Mode.MESSAGES
		_refresh_action_button()
		await _show(TRAPPED_TEXT % slot_name())
		cursor = 2
		_open_main()
		return
	cursor = 0
	_open_party()


## HUIR en el menú (BattleClient_ActionSelectEscape, pokebw2 src/ov167/btl_client.c): contra un
## entrenador (BTL_RUN_MODE_NO_RUNNING) no se puede: el mensaje 0x4c y otra vez el menú, sin gastar
## el turno. Contra salvajes, BattleEscape (la fórmula de B2W2, Bola de Humo / Fuga y atrapamiento):
## atrapado, su mensaje y otra vez el menú; si falla, «¡No has podido escapar!» y se gasta el turno.
func _select_run() -> void:
	if encounter != Encounter.WILD:
		_menu_panel.visible = false
		mode = Mode.MESSAGES
		_refresh_action_button()
		await _show(NO_RUNNING_TEXT)
		cursor = 3
		_open_main()
		return
	if bridge == null:
		_flee()
		return
	var r := bridge.try_escape(maxi(choice_slot, 0), func(p: PSPokemon) -> String: return _who(String(p.toString())))
	_menu_panel.visible = false
	mode = Mode.MESSAGES
	_refresh_action_button()
	if r.has("popup_mon"):
		await _escape_popup(r["popup_mon"], String(r["popup_ability"]))
	match String(r["result"]):
		"escaped":
			_flee(String(r["message"]))
		"blocked":
			await _show(String(r["message"]))
			cursor = 3
			_open_main()
		_:
			await _show(String(r["message"]))
			_slot_chosen("pass")


## La ventana de habilidad antes del mensaje de huida (Fuga, Sombra Trampa, Trampa Arena, Imán).
func _escape_popup(mon: PSPokemon, ability: String) -> void:
	if not show_ability_popups:
		return
	var ident := String(mon.toString())
	var side := _side_of(ident)
	var pokemon := _name_of(ident)
	var shown := String(ability_names.get(ability, ItemEffects.ability_name(ability)))
	ability_shown.emit(side, _slot_of(ident), pokemon, shown)
	var popup: BattleAbilityPopup = _ability_popups.get(side)
	if popup != null:
		await popup.show_ability(pokemon, shown)


func _flee(text := BattleEscape.ESCAPED_TEXT) -> void:
	_menu_panel.visible = false
	events.clear()
	_play(sound_flee)
	winner = "-"
	NovaScript.battle_outcome = NovaScript.OUTCOME_RAN
	mode = Mode.END
	await _show(text)
	_leave()


# ---------------------------------------------------------------------------
# Captura
# ---------------------------------------------------------------------------

## Ball contra un entrenador (BattleClient_ScBallThrowTrainer de pokebw2): «¡X ha usado Poké Ball!»
## (0x21), el entrenador la desvía (BattleStageView.deflect_ball, efecto 0x23d) y el mensaje 0x43.
## La Ball no se gasta.
func _deflect_ball(item: GameItem, target: Variant) -> void:
	_menu_panel.visible = false
	mode = Mode.MESSAGES
	_refresh_action_button()
	_queue_busy = true
	var pd := PlayerData.current
	await _show(ball_used_text % [pd.player_name if pd != null else "Jugador", item.name])
	var slot := _slot_of(String(target.toString())) if target is PSPokemon else 1
	await view.deflect_ball(slot, item.id, _play, {"throw": sound_throw, "hit": sound_ball_hit})
	await _show(BattleBagBridge.BALL_DEFLECTED)
	_queue_busy = false


## Lanza la Ball (el resultado ya lo calculó BattleBagBridge.throw_ball): mensaje, animación y, si
## se escapa, el mensaje según las sacudidas (BattleClient_ScBallThrow). Si lo atrapa, termina el
## combate (_caught). Devuelve si lo ha atrapado.
func _capture(item: GameItem, cap: Dictionary) -> bool:
	_menu_panel.visible = false
	mode = Mode.MESSAGES
	_refresh_action_button()
	_queue_busy = true
	var pd := PlayerData.current
	var player: String = pd.player_name if pd != null else "Jugador"
	var target: PSPokemon = cap["target"]
	var ident := String(target.toString())
	var shakes := int(cap["shakes"])
	var caught := bool(cap["caught"])
	await _show(ball_used_text % [player, item.name])
	await view.capture(_slot_of(ident), item.id, shakes, caught, bool(cap.get("critical", false)), _play, {
		"throw": sound_throw, "critical_throw": sound_critical_throw, "hit": sound_ball_hit,
		"jump": sound_jump_to_ball, "drop": sound_ball_drop, "shake": sound_ball_shake,
		"click": sound_catch_click, "open": sound_recall})
	if not caught:
		if not capture_fail_texts.is_empty():
			await _show(capture_fail_texts[clampi(shakes, 0, capture_fail_texts.size() - 1)])
		_queue_busy = false
		return false
	await _caught(item, target, bool(cap.get("is_new", false)))
	return true


## Atrapado (BALL_THROW_SEQ_MSG y siguientes, y después lo de pokedex_nickname.c): «¡Ya está!» con
## la fanfarria, la música de victoria, «Los datos de X…» si es nuevo, el mote y al equipo o al PC.
func _caught(item: GameItem, target: PSPokemon, is_new: bool) -> void:
	_finishing = true
	mode = Mode.END
	NovaScript.battle_outcome = NovaScript.OUTCOME_CAUGHT
	var pos := String(target.toString()).substr(0, 3)
	if _panels.has(pos):
		_panels[pos].visible = false
	var mon_name := String(target.name)
	var pk := bridge.caught_pokemon(target, item.id)
	# BtlvEffect_PlayBgmNoPinch(0x518): la fanfarria con la música parada; luego SEQ_BGM_WIN1.
	if sound_capture != null:
		if _me_player == null:
			_me_player = _make_player(&"Music")
		_pause_battle_music(true)
		_me_player.stream = sound_capture
		_me_player.play()
	await _show_end(caught_text % mon_name)
	if _me_player != null and sound_capture != null:
		await _wait_player(_me_player, 8.0)
	_play_bgm(_win_music(true))
	if is_new:
		await _show_end(dex_added_text % mon_name)
	if ask_nickname and await _ask_yes_no(nickname_question_text % mon_name):
		var screen := NameInputScreen.open_pokemon(self, pk)
		var nick: String = await screen.finished
		var sp := pk.get_species()
		pk.nickname = "" if nick == (sp.name if sp != null else pk.species) else nick
	# Al equipo o, si está lleno, al primer hueco del PC desde la caja actual (PlayerData.receive,
	# que también la marca como capturada en la Pokédex).
	var pd := PlayerData.current
	var where := ""
	if pd != null:
		var box := pd.storage.first_free(pd.storage.current_box).x
		where = pd.receive(pk)
		if where == "pc":
			var box_name := pd.storage.box_name(box)
			if box_name.is_empty():
				box_name = NameInputScreen.default_box_name(box)
			await _show_end(sent_to_pc_text % [pk.display_name(), box_name])
	if where.is_empty():
		await _show_end(no_room_text)
	pokemon_caught.emit(pk, where)
	view.clear_capture_ball()
	_leave()


## Pregunta de sí o no en el menú del combate (cruceta para elegir, A acepta, B es «no»).
func _ask_yes_no(text: String) -> bool:
	_say(text)
	var prev := mode
	mode = Mode.CHOICE
	cursor = 0
	_show_menu(_choice_entries())
	var yes: bool = await _choice_made
	_menu_panel.visible = false
	mode = prev
	return yes


func _choice_entries() -> Array:
	return [{"text": choice_yes_text}, {"text": choice_no_text}]


## Contesta la pregunta de sí o no que esté abierta (para pruebas y scripts).
func answer_choice(yes: bool) -> void:
	if mode == Mode.CHOICE:
		_choice_made.emit(yes)


## El final de B2W2 según el resultado, sin esperar ninguna tecla (cada mensaje avanza solo o con A):
##   salvaje ganado (ExitWildBattleWin): nada más (la música de victoria ya suena desde que cayó);
##   entrenador ganado (ExitTrainerBattle): música de victoria, «¡Has vencido a X!», lo que dice al
##     perder y el premio («¡Y ha ganado N $ por la victoria!»);
##   perdido (ExitWildBattleLose / la derrota de ExitTrainerBattle): «¡A Y no le quedan Pokémon…!»,
##     el dinero perdido (dejado caer contra salvajes, pagado al ganador contra entrenadores) y
##     «¡Y se ha desmayado!».
## Luego se sale con el fundido de _leave().
func _finish_battle() -> void:
	if _finishing:
		return
	_finishing = true
	mode = Mode.END
	_menu_panel.visible = false
	var pd := PlayerData.current
	var player: String = pd.player_name if pd != null else "Jugador"
	var wild := encounter == Encounter.WILD
	# Para los scripts .pks que pidieron el combate (VAR_RESULT = B_OUTCOME_*).
	if winner == "Tú":
		NovaScript.battle_outcome = NovaScript.OUTCOME_WON
	elif winner == "Rival":
		NovaScript.battle_outcome = NovaScript.OUTCOME_LOST
	elif NovaScript.battle_outcome == 0:
		NovaScript.battle_outcome = NovaScript.OUTCOME_DREW
	if winner == "Tú":
		battle_won.emit()
		if not wild:
			_play_bgm(_win_music(false))
			await _show_end(trainer_defeated_text % _foe_trainer_names())
			# Cada uno entra con su frase (+ 63) y, si son dos, el primero se aparta (+ 64).
			var lose_texts := [trainer_lose_text, trainer2_lose_text]
			for i in _foe_trainer_count():
				var tr := await _foe_trainer_enter(i)
				if not String(lose_texts[i]).is_empty():
					await _show_end(lose_texts[i])
				if i + 1 < _foe_trainer_count():
					await _foe_trainer_exit(tr)
			# FixPrizeMoney: ×2 con la Moneda Amuleto.
			var prize := prize_money * (2 if _money_doubled else 1)
			if prize > 0:
				if pd != null:
					pd.add_money(prize)
				await _show_end(prize_text % [player, prize])
		# GetBonusMoney (ExitTrainerBattle y ExitWildBattleWin): lo de Día de Pago, ×2 con la Moneda.
		var bonus := bonus_money()
		if bonus > 0:
			if pd != null:
				pd.add_money(bonus)
			await _show_end(bonus_text % [player, bonus])
	elif winner == "Rival":
		await _show_end(out_of_pokemon_text % player)
		var loss := lost_money()
		if loss > 0:
			pd.add_money(-loss)
			await _show_end((loss_wild_text if wild else loss_trainer_text) % [player, loss])
		await _show_end(blackout_text % player)
	_leave()


## Lo recogido con Día de Pago (GetBonusMoney: ×2 con la Moneda Amuleto, hasta 99999).
func bonus_money() -> int:
	return mini(_bonus_money * (2 if _money_doubled else 1), MAX_MONEY)


## BTL_EVENT_MEMBER_IN de la Moneda Amuleto / el Incienso Duplo: al salir uno del jugador que la
## lleva, el dinero del final se dobla.
func _note_amulet_coin(name: String) -> void:
	var pk := _party_mon(name)
	if pk != null and pk.item in MONEY_DOUBLING_ITEMS:
		_money_doubled = true


## Un mensaje del final: B2W2 lo escribe y espera 80 fotogramas (BtlvScu_StartMsg con 0x50), o a
## que se pulse A. Aquí sale entero, así que se suma un fotograma por letra (lo que tardaría en
## escribirse).
func _show_end(text: String) -> void:
	_say(text)
	await _wait_message(end_message_frames + text.length())


## Dinero que se pierde al perder (pokebw2 CalcLossMoney / BtlCalc_GetLostMoney): nivel más alto del
## equipo × 4 × el multiplicador de las medallas, sin pasar de lo que se tiene.
func lost_money() -> int:
	var pd := PlayerData.current
	if pd == null:
		return 0
	var max_level := 1
	for pk in pd.party:
		max_level = maxi(max_level, pk.level)
	var mult: int = LOST_MONEY_MULTIPLIERS[mini(pd.badges.size(), LOST_MONEY_MULTIPLIERS.size() - 1)]
	return mini(max_level * 4 * mult, pd.money)


## Poké Ball de un Pokémon que sale (la suya si es del equipo; la normal si es del rival).
func _ball_of(side: String, name: String) -> StringName:
	if side == "p1":
		var pk := _party_mon(name)
		if pk != null and pk.poke_ball != &"":
			return pk.poke_ball
	return BallBurst.DEFAULT_BALL


func _win_music(wild: bool) -> RpgMusicTrack:
	var t := win_wild_music if wild else win_trainer_music
	if t == null:
		var path := WIN_WILD_MUSIC if wild else WIN_TRAINER_MUSIC
		t = load(path) if ResourceLoader.exists(path) else null
	return t


## Cambia la música del combate de golpe (SC_PLAY_BGM de B2W2), venga del mapa o del escenario.
func _play_bgm(track: RpgMusicTrack) -> void:
	if track == null:
		return
	view.stop_music()
	RpgMusic.play(track, get_tree(), 0.0)


var _leaving := false


## Vuelta al mapa como B2W2 (BtlMain_ProcExit y EventBattleCall): la música baja en 30 fotogramas y
## la pantalla se funde a negro en 16; ya en negro se cambia de escena y el mapa se aclara en 8
## (RpgMapTravel.next_arrival_fade) con su música.
func _leave() -> void:
	if _leaving:
		return
	_leaving = true
	mode = Mode.END
	if bridge != null and not bridge.sim_team.is_empty():
		bridge.sync_to_party()   # los PS, estados y PP se quedan como acabó el combate
	await _run_pending_evolutions()
	var music := RpgMusic.fade_out(exit_music_fade)
	var own := view.music_player
	var own_fade: Tween = null
	if own != null and own.playing:
		own_fade = create_tween()
		own_fade.tween_property(own, "volume_db", RpgMusic.SILENCE_DB, exit_music_fade)
	await _wait_tween(RpgMapTravel.fade(1.0, exit_fade_time))
	await _wait_tween(music)
	await _wait_tween(own_fade)
	view.stop_music()
	GameState.battle_stage_id = ""
	# Perdido: el texto sobre negro, curar y al último Centro Pokémon (Blackout; EventBattleLose).
	if winner == "Rival" and blackout_on_loss and PlayerData.current != null:
		await Blackout.run(get_tree())
		return
	RpgMapTravel.next_arrival_fade = return_fade_time
	# El mapa no repite sus scripts de llegada y retoma el script que pidió el combate.
	NovaScript.returning_from_battle = true
	var back := GameState.back_scene()
	get_tree().change_scene_to_file(back if not back.is_empty() else fallback_scene)
