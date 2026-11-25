extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (bellydrum).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null):
	if (((((JS.to_num(target.hp) <= JS.div(target.maxhp, 2))) or ((JS.to_num(JS.getp(target.boosts, "atk")) >= 6)))) or (JS.seq(target.maxhp, 1))):
		return false
	battle.directDamage(JS.div(target.maxhp, 2))
	battle.boost({"atk": 12}, target)

