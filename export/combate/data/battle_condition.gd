class_name BattleCondition
extends BattleEventEffect
## Condición (data/conditions.ts): estados (brn, par...), clima, terreno, volátiles,
## condiciones de lado/campo. res://combate/dex_data/conditions/<id>.tres
##
## También se usa como sub-resource dentro de movimientos, habilidades y objetos
## (el `condition` de Showdown: el volátil de Substitute, el de Flash Fire...).

## Duración en turnos (0 = indefinida).
@export var duration: int = 0
## Máximo del contador (Protect/Stall: 729).
@export var counter_max: int = 0
## Tipo de efecto cuando es una condición embebida: "", "Weather", "Terrain"...
@export var effect_type: String = ""
## true si Baton Pass / Shed Tail no la copian.
@export var no_copy: bool = false


func get_effect_type() -> String:
	return effect_type if not effect_type.is_empty() else "Condition"
