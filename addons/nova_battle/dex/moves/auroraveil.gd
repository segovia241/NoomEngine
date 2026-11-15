extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (auroraveil).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try(battle):
	return battle.field.isWeather(["hail", "snowscape"])

func condition__duration_callback(battle, target = null, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasItem("lightclay")):
		return 8
	return 5

func condition__on_any_modify_damage(battle, damage = null, source = null, target = null, move = null):
	if (((not JS.seq(target, source))) and (JS.truthy(JS.call_method(JS.getp(battle.effectState, "target"), "hasAlly", [target])))):
		if ((((JS.truthy(target.side.getSideCondition("reflect"))) and ((battle.getCategory(move) == "Physical")))) or (((JS.truthy(target.side.getSideCondition("lightscreen"))) and ((battle.getCategory(move) == "Special"))))):
			return null
		if ((not (JS.getp(target.getMoveHitData(move), "crit"))) and (not (JS.getp(move, "infiltrates")))):
			battle.debug("Aurora Veil weaken")
			if (JS.to_num(battle.activePerHalf) > 1):
				return battle.chainModify([2732, 4096])
			return battle.chainModify(0.5)

func condition__on_side_start(battle, side = null):
	battle.add("-sidestart", side, "move: Aurora Veil")

func condition__on_side_end(battle, side = null):
	battle.add("-sideend", side, "move: Aurora Veil")

