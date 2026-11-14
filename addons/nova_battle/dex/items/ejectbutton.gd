extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (ejectbutton).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_after_move_secondary(battle, target = null, source = null, move = null):
	if ((((((((((source) and ((not JS.seq(source, target))))) and (JS.truthy(target.hp)))) and (JS.truthy(move)))) and ((not (JS.getp(move, "category") == "Status"))))) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "futuremove"))))):
		if ((((((not (JS.truthy(battle.canSwitch(target.side)))) or (target.forceSwitchFlag))) or (target.beingCalledBack))) or (target.isSkyDropped())):
			return null
		if ((JS.truthy(JS.getp(target.volatiles, "commanding"))) or (JS.truthy(JS.getp(target.volatiles, "commanded")))):
			return null
		var _it1 = battle.getAllActive()
		var _i2 = 0
		while _i2 < _it1.size():
			var pokemon = _it1[_i2]
			_i2 += 1
			if JS.seq(pokemon.switchFlag, true):
				return null
		target.switchFlag = true
		if target.useItem():
			source.switchFlag = false
		else:
			target.switchFlag = false

