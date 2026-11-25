extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (opportunist).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_foe_after_boost(battle, boost = null, target = null, source = null, effect = null):
	if ((((null if JS.nullish(effect) else JS.getp(effect, "name")) == "Opportunist")) or (((null if JS.nullish(effect) else JS.getp(effect, "name")) == "Mirror Herb"))):
		return null
	if not (JS.truthy(JS.getp(battle.effectState, "boosts"))):
		JS.setp(battle.effectState, "boosts", {})
	var boostPlus = JS.getp(battle.effectState, "boosts")
	var i = null
	for _k1 in JS.keys(boost):
		i = _k1
		if (JS.to_num(JS.getp(boost, i)) > 0):
			JS.setp(boostPlus, i, JS.add(((JS.getp(boostPlus, i) if JS.truthy(JS.getp(boostPlus, i)) else 0)), JS.getp(boost, i)))

func on_any_switch_in(battle):
	if not (JS.truthy(JS.getp(battle.effectState, "boosts"))):
		return null
	battle.boost(JS.getp(battle.effectState, "boosts"), JS.getp(battle.effectState, "target"))
	JS.del(battle.effectState, "boosts")

func on_any_after_mega(battle):
	if not (JS.truthy(JS.getp(battle.effectState, "boosts"))):
		return null
	battle.boost(JS.getp(battle.effectState, "boosts"), JS.getp(battle.effectState, "target"))
	JS.del(battle.effectState, "boosts")

func on_any_after_terastallization(battle):
	if not (JS.truthy(JS.getp(battle.effectState, "boosts"))):
		return null
	battle.boost(JS.getp(battle.effectState, "boosts"), JS.getp(battle.effectState, "target"))
	JS.del(battle.effectState, "boosts")

func on_any_after_move(battle):
	if not (JS.truthy(JS.getp(battle.effectState, "boosts"))):
		return null
	battle.boost(JS.getp(battle.effectState, "boosts"), JS.getp(battle.effectState, "target"))
	JS.del(battle.effectState, "boosts")

func on_residual(battle, pokemon = null):
	if not (JS.truthy(JS.getp(battle.effectState, "boosts"))):
		return null
	battle.boost(JS.getp(battle.effectState, "boosts"), JS.getp(battle.effectState, "target"))
	JS.del(battle.effectState, "boosts")

func on_end(battle):
	JS.del(battle.effectState, "boosts")

