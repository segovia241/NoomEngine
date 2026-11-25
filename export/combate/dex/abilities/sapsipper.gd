extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (sapsipper).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and ((JS.getp(move, "type") == "Grass"))):
		if not (JS.truthy(battle.boost({"atk": 1}))):
			battle.add("-immune", target, "[from] ability: Sap Sipper")
		return JS.NULL

func on_ally_try_hit_side(battle, target = null, source = null, move = null):
	if ((JS.seq(source, JS.getp(battle.effectState, "target"))) or (not (target.isAlly(source)))):
		return null
	if (JS.getp(move, "type") == "Grass"):
		battle.boost({"atk": 1}, JS.getp(battle.effectState, "target"))

