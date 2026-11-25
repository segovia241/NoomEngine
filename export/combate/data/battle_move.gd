class_name BattleMove
extends BattleEventEffect
## Movimiento (data/moves.ts). res://combate/dex_data/moves/<id>.tres
##
## Los efectos simples son datos: `secondaries` (probabilidad de quemar, bajar stats...),
## `self_effect`, `drain`, `recoil`, `heal`, `boosts`, `status`... Para lógica propia,
## script `extends BattleMove` (p. ej. dex/moves/acrobatics.gd con base_power_callback)
## y/o componentes en `effects`.

const TARGETS := "normal,any,adjacentAlly,adjacentAllyOrSelf,adjacentFoe,allAdjacent,allAdjacentFoes,allies,allySide,allyTeam,foeSide,all,randomNormal,scripted,self"

@export_group("Básico")
@export var type: BattleType
@export_enum("Physical", "Special", "Status") var category: String = "Status"
@export var base_power: int = 0
## 0 = nunca falla ("true" en Showdown), si no el porcentaje.
@export_range(0, 100) var accuracy: int = 100
@export var always_hits: bool = false
@export var pp: int = 5
## true: los PP Up no suben sus PP.
@export var no_pp_boosts: bool = false
@export_range(-7, 5) var priority: int = 0
@export_custom(PROPERTY_HINT_ENUM_SUGGESTION, TARGETS) var target: String = "normal"
## Banderas: contact, protect, mirror, sound, punch, bite, bullet, powder...
@export var flags: PackedStringArray = PackedStringArray()
@export var crit_ratio: int = 1

@export_group("Efectos")
@export var secondaries: Array[BattleSecondary] = []
## true si Showdown lo define como `secondary` (uno) en lugar de `secondaries`.
@export_storage var single_secondary: bool = false
## Efectos garantizados sobre el usuario (bloque `self`).
@export var self_effect: BattleSecondary
## Cambios de stats al objetivo (movimientos de estado como Growl).
@export var boosts: Dictionary[String, int] = {}
## Cambios de stats al usuario garantizados (selfBoost, p. ej. Clangorous Soul).
@export var self_boost: Dictionary[String, int] = {}
@export var status: String = ""
@export var volatile_status: String = ""
@export var side_condition: String = ""
@export var slot_condition: String = ""
@export var pseudo_weather: String = ""
@export var weather: String = ""
@export var terrain: String = ""
## Fracciones [numerador, denominador].
@export var drain: PackedInt32Array = PackedInt32Array()
@export var recoil: PackedInt32Array = PackedInt32Array()
@export var heal: PackedInt32Array = PackedInt32Array()
## Golpes: [n, n] fijo o [min, max]. Vacío = 1 golpe.
@export var multihit: PackedInt32Array = PackedInt32Array()
## "" | "true" (cambia) | "copyvolatile" (Baton Pass) | "shedtail".
@export var self_switch: String = ""
@export var force_switch: bool = false
## "" | "always" | "ifHit".
@export var selfdestruct: String = ""
## "" | "true" | "Ice" (Sheer Cold).
@export var ohko: String = ""
## Condición propia del movimiento (el volátil de Substitute, Protect...).
@export var condition: BattleCondition

@export_group("Z / Max")
@export var is_z: bool = false
## Cristal Z requerido (id) si es un movimiento Z exclusivo.
@export var z_crystal: String = ""
## 0 = la calcula Showdown a partir de la potencia.
@export var z_move_power: int = 0
## Efecto Z de los movimientos de estado ("heal", "clearnegativeboost", "crit2"...).
@export var z_move_effect: String = ""
@export var z_move_boosts: Dictionary[String, int] = {}
## true si el movimiento define datos Z explícitos (si no, Showdown los calcula).
@export_storage var has_z_move_data: bool = false
@export var is_max: bool = false
## Pokémon Gigamax del movimiento G-Max (vacío en los Max genéricos).
@export var max_pokemon: String = ""
## 0 = la calcula Showdown a partir de la potencia.
@export var max_move_power: int = 0


func get_type_name() -> String:
	return type.name if type != null else "???"


func has_flag(flag: String) -> bool:
	return flags.has(flag)


func is_status() -> bool:
	return category == "Status"


## PP máximos con 3 PP Ups (como Pokemon.baseMoveSlots).
func get_max_pp(pp_ups: int = 3) -> int:
	if no_pp_boosts:
		return pp
	return int(pp * (5 + pp_ups) / 5.0)


func get_effect_type() -> String:
	return "Move"
