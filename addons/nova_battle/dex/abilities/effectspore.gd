extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (effectspore).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damaging_hit(battle, damage = null, target = null, source = null, move = null):
	if ((battle.checkMoveMakesContact(move, source, target)) and (source.runStatusImmunity("powder"))):
		var r = battle.random(100)
		if (r < 11):
			source.trySetStatus("slp", target)
		elif (r < 21):
			source.trySetStatus("par", target)
		elif (r < 30):
			source.trySetStatus("psn", target)

