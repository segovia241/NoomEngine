class_name BattleAbility
extends BattleEventEffect
## Habilidad (data/abilities.ts). res://combate/dex_data/abilities/<id>.tres
##
## Comportamiento: script propio (`extends BattleAbility`, p. ej. dex/abilities/technician.gd)
## y/o componentes en `effects` (p. ej. TypePowerModifierEffect para Blaze).

## Valoración de Showdown (-1 a 5), útil para IA.
@export var rating: float = 0.0
## Banderas: "breakable", "cantsuppress", "failroleplay", "noreceiver", "noentrain",
## "notrace", "failskillswap", "notransform".
@export var flags: PackedStringArray = PackedStringArray()
@export var suppress_weather: bool = false
## Condición (volátil) que crea la habilidad, p. ej. Flash Fire.
@export var condition: BattleCondition


func has_flag(flag: String) -> bool:
	return flags.has(flag)


func get_effect_type() -> String:
	return "Ability"
