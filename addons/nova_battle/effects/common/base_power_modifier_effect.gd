class_name BasePowerModifierEffect
extends BattleEffect
## Multiplica la potencia de los movimientos del portador (onBasePower).
##   Charcoal: move_type "Fire", multiplier 1.2 (prioridad onBasePowerPriority 15)
##   Iron Fist: flag "punch", multiplier 1.2

@export var multiplier: float = 1.2
## Solo movimientos de este tipo (vacío = cualquiera).
@export var move_type: String = ""
## Solo movimientos con esta bandera (contact, punch, bite, sound...).
@export var move_flag: String = ""
## Solo esta categoría (Physical/Special; vacío = cualquiera).
@export_custom(PROPERTY_HINT_ENUM_SUGGESTION, "Physical,Special") var category: String = ""


func on_base_power(battle, _base_power: int, _user, _target, move) -> Variant:
	if not move_type.is_empty() and JS.string(JS.getp(move, "type")) != move_type:
		return null
	if not move_flag.is_empty() and not JS.truthy(JS.getp(JS.getp(move, "flags"), move_flag)):
		return null
	if not category.is_empty() and JS.getp(move, "category") != category:
		return null
	return battle.chainModify(multiplier)
