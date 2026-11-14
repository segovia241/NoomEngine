extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (guardianofalola).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func damage_callback(battle, pokemon = null, target = null):
	var hp75 = JS.floor_(JS.div((target.getUndynamaxedHP() * 3), 4))
	if ((((((((JS.truthy(JS.getp(target.volatiles, "protect"))) or (JS.truthy(JS.getp(target.volatiles, "banefulbunker"))))) or (JS.truthy(JS.getp(target.volatiles, "kingsshield"))))) or (JS.truthy(JS.getp(target.volatiles, "spikyshield"))))) or (JS.truthy(target.side.getSideCondition("matblock")))):
		battle.add("-zbroken", target)
		return JS.call_fn(battle.clampIntRange, battle, [JS.ceil_((JS.div(hp75, 4) - 0.5)), 1])
	return JS.call_fn(battle.clampIntRange, battle, [hp75, 1])

