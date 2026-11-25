extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (falseswipe).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damage(battle, damage = null, target = null, source = null, effect = null):
	if (damage >= JS.to_num(target.hp)):
		return (target.hp - 1)

