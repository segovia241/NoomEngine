extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (ejectpack).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_after_boost(battle, boost = null, pokemon = null):
	if ((JS.truthy(JS.getp(battle.effectState, "eject"))) or (JS.seq((null if JS.nullish(battle.activeMove) else JS.getp(battle.activeMove, "id")), "partingshot"))):
		return null
	var i = null
	for _k1 in JS.keys(boost):
		i = _k1
		if (JS.to_num(JS.getp(boost, i)) < 0):
			JS.setp(battle.effectState, "eject", true)
			break

func on_any_switch_in(battle):
	if not (JS.truthy(JS.getp(battle.effectState, "eject"))):
		return null
	JS.call_method((JS.getp(battle.effectState, "target")), "useItem", [])
	JS.del(battle.effectState, "eject")

func on_any_after_mega(battle):
	if not (JS.truthy(JS.getp(battle.effectState, "eject"))):
		return null
	JS.call_method((JS.getp(battle.effectState, "target")), "useItem", [])
	JS.del(battle.effectState, "eject")

func on_any_after_move(battle):
	if not (JS.truthy(JS.getp(battle.effectState, "eject"))):
		return null
	JS.call_method((JS.getp(battle.effectState, "target")), "useItem", [])
	JS.del(battle.effectState, "eject")

func on_residual(battle, pokemon = null):
	if not (JS.truthy(JS.getp(battle.effectState, "eject"))):
		return null
	JS.call_method((JS.getp(battle.effectState, "target")), "useItem", [])
	JS.del(battle.effectState, "eject")

func on_use_item(battle, item = null, pokemon = null):
	if not (JS.truthy(battle.canSwitch(pokemon.side))):
		return false
	if ((JS.truthy(JS.getp(pokemon.volatiles, "commanding"))) or (JS.truthy(JS.getp(pokemon.volatiles, "commanded")))):
		return false
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var active = _it1[_i2]
		_i2 += 1
		if JS.seq(active.switchFlag, true):
			return false
	return true

func on_use(battle, pokemon = null):
	pokemon.switchFlag = true

func on_end(battle):
	JS.del(battle.effectState, "eject")

