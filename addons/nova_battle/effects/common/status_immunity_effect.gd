class_name StatusImmunityEffect
extends BattleEffect
## Impide recibir ciertos estados (onSetStatus).
##   Immunity:  statuses [psn, tox]
##   Insomnia:  statuses [slp]
##   Limber:    statuses [par]

@export var statuses: PackedStringArray = PackedStringArray(["psn", "tox"])


func on_set_status(battle, status, target, _source, effect) -> Variant:
	if not statuses.has(JS.string(JS.getp(status, "id"))):
		return null
	# Solo se anuncia si el estado lo causa directamente un movimiento de estado.
	if effect != null and JS.getp(effect, "effectType") == "Move" and JS.truthy(JS.getp(effect, "status")):
		battle.add("-immune", target, "[from] ability: %s" % JS.getp(battle.effect, "name"))
	return false
