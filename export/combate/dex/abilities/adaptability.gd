extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (adaptability).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_stab(battle, stab = null, source = null, target = null, move = null):
	if ((JS.getp(move, "forceSTAB")) or (source.hasType(JS.getp(move, "type")))):
		if JS.seq(stab, 2):
			return 2.25
		return 2

