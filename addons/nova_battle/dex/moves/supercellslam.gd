extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (supercellslam).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_move_fail(battle, target = null, source = null, move = null):
	battle.damage(JS.div(source.baseMaxhp, 2), source, source, battle.dex.conditions.get_("Supercell Slam"))

