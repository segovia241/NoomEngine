@tool
extends RpgMap
## Escena base del RPG de Nova (MapTest de PokeDestiny ampliado). Muestra el sistema de
## movimiento y colisiones portado de Pokémon Esmeralda (addons/nova_rpg):
##   - Flechas: andar (girar en el sitio si cambias de dirección parado). B: correr.
##   - A: hablar / usar Surf frente al agua. Select: subir o bajar de la bici.
##   - El Bicicletero cambia la bici registrada entre la de carreras y la acrobática.
##   - Start: menú con la simulación de batalla (vuelve al mismo sitio al terminar).

const BATTLE_SCENE := "res://scenes/battle/battle_scene.tscn"
const MENU_BATTLE := "SIMULACIÓN DE BATALLA"
const MENU_EXIT := "SALIR"


func _ready() -> void:
	super._ready()
	if Engine.is_editor_hint():
		return
	object_interacted.connect(_on_object_interacted)
	start_menu_items = PackedStringArray([MENU_BATTLE, MENU_EXIT])
	start_menu_selected.connect(_on_start_menu_selected)
	GameState.restore_player(self)
	# Se prepara la escena de combate (y el motor que usa) en segundo plano mientras se juega,
	# para que entrar al combate desde el menú sea inmediato.
	ResourceLoader.load_threaded_request(BATTLE_SCENE)


func _on_start_menu_selected(_index: int, label: String) -> void:
	if label == MENU_BATTLE:
		GameState.save_player(self)
		var scene: PackedScene = ResourceLoader.load_threaded_get(BATTLE_SCENE)
		get_tree().change_scene_to_packed(scene)


func _on_object_interacted(obj: ObjectEvent) -> void:
	if obj.name == &"Bicicletero":
		if player.registered_bike == PlayerAvatar.BIKE_MACH:
			player.registered_bike = PlayerAvatar.BIKE_ACRO
			obj.message = "Te cambio la bici por la ACROBÁTICA.\n\nCon B haces el caballito; mantén B para saltar y pulsa B y una dirección a la vez para saltar de lado.\n\nPulsa Select para subirte o bajarte."
		else:
			player.registered_bike = PlayerAvatar.BIKE_MACH
			obj.message = "Te cambio la bici por la de CARRERAS.\n\nAcelera poco a poco hasta ir muy rápido.\n\nPulsa Select para subirte o bajarte."
