@tool
extends RpgMap
## Escena base del RPG de Nova (MapTest de PokeDestiny ampliado). Muestra el sistema de
## movimiento y colisiones portado de Pokémon Esmeralda (addons/nova_rpg):
##   - Flechas: andar (girar en el sitio si cambias de dirección parado). B: correr.
##   - A: hablar / usar Surf frente al agua. Select: subir o bajar de la bici.
##   - El Bicicletero cambia la bici registrada entre la de carreras y la acrobática.


func _ready() -> void:
	super._ready()
	if Engine.is_editor_hint():
		return
	object_interacted.connect(_on_object_interacted)


func _on_object_interacted(obj: ObjectEvent) -> void:
	if obj.name == &"Bicicletero":
		if player.registered_bike == PlayerAvatar.BIKE_MACH:
			player.registered_bike = PlayerAvatar.BIKE_ACRO
			obj.message = "Te cambio la bici por la ACROBÁTICA.\n\nCon B haces el caballito; mantén B para saltar y pulsa B y una dirección a la vez para saltar de lado.\n\nPulsa Select para subirte o bajarte."
		else:
			player.registered_bike = PlayerAvatar.BIKE_MACH
			obj.message = "Te cambio la bici por la de CARRERAS.\n\nAcelera poco a poco hasta ir muy rápido.\n\nPulsa Select para subirte o bajarte."
