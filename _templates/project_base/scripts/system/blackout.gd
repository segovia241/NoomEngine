class_name Blackout
extends RefCounted
## Perder un combate como en B2W2 (pokebw2 ov012/event_battle_lose.c, ov295/battle_lose_message.c,
## ov012/respawn_zone.c). La escena de combate lo llama al salir con la pantalla ya en negro
## (battle_scene._leave), después de los mensajes del dinero perdido:
##   1. BattleLoseMessage: sobre el negro aparece el texto «X volvió corriendo a un Centro Pokémon…»
##      (o «…a casa» si el sitio no tiene enfermera), espera a A o B y se va;
##   2. EventMapChangeBlackout: el equipo se cura y se cambia al sitio de reaparición
##      (PlayerData.respawn_*: el último Centro donde curó la enfermera con `setrespawn`, o la casa
##      al empezar; sin ninguno, DEFAULT_*), con el jugador en su casilla y mirando adonde miraba;
##   3. EventScriptCall_Start: en el Centro, la enfermera (respawn_nurse) dice su frase de después de
##      perder (el script 2001 de B2W2, global_2000 Script_2: CENTER_LABEL de SCRIPT_PATH). En casa,
##      HOME_LABEL si hay (la plantilla no tiene casa ni madre).
## El script que pidió el combate no sigue (NovaScript.pending se borra), como en pokeemerald.
## Vale igual para combates desde un mapa 2D, un mapa 3D (Mapa3DBW2) o un script.
## Los textos y el script se pueden cambiar en cada juego (son static var).

## Texto sobre negro (BattleLoseMessage_Text_ScurriedPokemonCenterProtecting / ScurriedBackHome…).
static var center_text := "{PLAYER} volvió corriendo a un\nCentro Pokémon para proteger a\nsus Pokémon agotados y\ndebilitados..."
static var home_text := "{PLAYER} volvió corriendo a\ncasa para proteger a sus\nPokémon agotados y\ndebilitados..."
## Script de la llegada (con la enfermera en VAR_LAST_TALKED).
static var script_path := "res://scripts/maps/pokecenter.pks"
static var center_label := "PokemonCenter_EventScript_TrasPerder"
static var home_label := ""
## Sitio si la partida no tiene ninguno (GetActualRespawnZoneIdx de B2W2 cae en el Centro de la Liga):
## el Centro Pokémon de la plantilla, delante de la enfermera.
static var default_scene := "res://scenes/maps/pokecenter.tscn"
static var default_coords := Vector2i(5, 5)
static var default_nurse := 1
## Fotogramas del fundido del texto (GFL_FadeSet de 16 pasos).
const FADE_FRAMES := 16
const TEXT_LAYER := 95

## Para las pruebas: la pantalla del texto mientras está y confirm() para pasarla.
static var screen: CanvasLayer
static var _confirmed := false


## Hace todo lo de después del negro y cambia de escena. `tree`: el árbol del juego.
static func run(tree: SceneTree) -> void:
	var pd := PlayerData.current
	if pd == null:
		return
	var scene := pd.respawn_scene
	var coords := pd.respawn_coords
	var facing := pd.respawn_facing
	var nurse := pd.respawn_nurse
	if scene.is_empty() or not ResourceLoader.exists(scene):
		scene = default_scene
		coords = default_coords
		facing = RpgConst.DIR_NORTH
		nurse = default_nurse
	await show_message(tree, center_text if nurse != 0 else home_text)
	# PokePartyRecoverAll del script de llegada: aquí siempre, también en casa o en un mapa 3D.
	pd.heal_party()
	# El sitio: lo coloca el mapa al llegar (GameState.restore_player en 2D, Campo3DBW2 en 3D).
	GameState.return_scene = scene if coords.x >= 0 and coords.y >= 0 else ""
	GameState.return_coords = coords
	GameState.return_facing = facing
	GameState.return_flags = 0
	# Llega como a un mapa nuevo (sus scripts de llegada corren) y sin el script del combate.
	NovaScript.pending = {}
	NovaScript.returning_from_battle = false
	RpgMapTravel.next_arrival_fade = -1.0
	var label := center_label if nurse != 0 else home_label
	NovaScript.arrival_script = {} if label.is_empty() else {"map": scene, "path": script_path, "label": label, "object": nurse}
	tree.change_scene_to_file(scene)


## BattleLoseMessage_Main: el texto en blanco sobre negro aparece (16 pasos), espera a A o B y se va.
static func show_message(tree: SceneTree, text: String) -> void:
	_confirmed = false
	screen = CanvasLayer.new()
	screen.name = "BlackoutMessage"
	screen.layer = TEXT_LAYER
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.add_child(bg)
	var label := Label.new()
	label.name = "Texto"
	if ResourceLoader.exists("res://themes/juego.tres"):
		label.theme = load("res://themes/juego.tres")
	label.add_theme_color_override("font_color", Color.WHITE)
	# La ventana de B2W2: casilla (2, 7) de 27×15 en la pantalla de 32×24.
	label.anchor_left = 2.0 / 32.0
	label.anchor_top = 7.0 / 24.0
	label.anchor_right = 29.0 / 32.0
	label.anchor_bottom = 22.0 / 24.0
	label.text = NovaScript.format_text(text)
	label.modulate.a = 0.0
	screen.add_child(label)
	tree.root.add_child(screen)
	for i in FADE_FRAMES:
		await tree.process_frame
		label.modulate.a = float(i + 1) / FADE_FRAMES
	while not _confirmed and not (Input.is_action_just_pressed(&"nova_a") or Input.is_action_just_pressed(&"nova_b")):
		await tree.process_frame
	for i in FADE_FRAMES:
		await tree.process_frame
		label.modulate.a = 1.0 - float(i + 1) / FADE_FRAMES
	screen.queue_free()
	screen = null


## Pasa el texto como si se pulsara A.
static func confirm() -> void:
	_confirmed = true
