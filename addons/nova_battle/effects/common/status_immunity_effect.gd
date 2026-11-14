class_name StatusImmunityEffect
extends BattleEffect
## Impide recibir ciertos estados (onSetStatus).
##   Immunity:  statuses [psn, tox]
##   Insomnia:  statuses [slp]
##   Limber:    statuses [par]

@export var statuses: PackedStringArray = PackedStringArray(["psn", "tox"])


func on_set_status(battle, status, target, _source, effect) -> Variant:
	if not statuses.has(String(status.id)):
		return null
	# Solo se anuncia si el estado lo causa directamente un movimiento de estado.
	if effect != null and effect.get_effect_type() == "Move" and not String(effect.status).is_empty():
		battle.add("-immune", target, "[from] ability: %s" % battle.effect.name)
	return false
