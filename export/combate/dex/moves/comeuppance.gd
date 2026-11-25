extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (comeuppance).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func damage_callback(battle, pokemon = null):
	var lastDamagedBy = pokemon.getLastDamagedBy(true)
	if (not (lastDamagedBy == null)):
		var _t1 = ((JS.getp(lastDamagedBy, "damage") * 1.5))
		return (_t1 if JS.truthy(_t1) else 1)
	return 0

func on_try(battle, source = null):
	var lastDamagedBy = source.getLastDamagedBy(true)
	if not ((null if JS.nullish(lastDamagedBy) else JS.getp(lastDamagedBy, "thisTurn"))):
		return false

func on_modify_target(battle, targetRelayVar = null, source = null, target = null, move = null):
	var lastDamagedBy = source.getLastDamagedBy(true)
	if JS.truthy(lastDamagedBy):
		JS.setp(targetRelayVar, "target", battle.getAtSlot(JS.getp(lastDamagedBy, "slot")))

