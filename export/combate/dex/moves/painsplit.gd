extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (painsplit).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null, pokemon = null):
	var targetHP = target.getUndynamaxedHP()
	var _t1 = JS.floor_(JS.div(((targetHP + pokemon.hp)), 2))
	var averagehp = (_t1 if JS.truthy(_t1) else 1)
	var targetChange = (targetHP - averagehp)
	target.sethp((target.hp - targetChange))
	battle.add("-sethp", target, target.getHealth, "[from] move: Pain Split", "[silent]")
	pokemon.sethp(averagehp)
	battle.add("-sethp", pokemon, pokemon.getHealth, "[from] move: Pain Split")

