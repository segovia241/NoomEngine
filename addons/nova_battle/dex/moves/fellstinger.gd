extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (fellstinger).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_after_move_secondary_self(battle, pokemon = null, target = null, move = null):
	if ((((not (target)) or (target.fainted))) or ((JS.to_num(target.hp) <= 0))):
		battle.boost({"atk": 3}, pokemon, pokemon, move)

