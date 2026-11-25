extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (poltergeist).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try(battle, source = null, target = null):
	return (not not (JS.truthy(target.item)))

func on_try_hit(battle, target = null, source = null, move = null):
	battle.add("-activate", target, "move: Poltergeist", JS.getp(battle.dex.items.get_(target.item), "name"))

