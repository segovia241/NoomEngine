extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (whiteherb).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func fling__effect(battle, pokemon = null):
	var activate = false
	var boosts = {}
	var i = null
	for _k1 in JS.keys(pokemon.boosts):
		i = _k1
		if (JS.to_num(JS.getp(pokemon.boosts, i)) < 0):
			activate = true
			JS.setp(boosts, i, 0)
	if activate:
		pokemon.setBoost(boosts)
		battle.add("-clearnegativeboost", pokemon, "[silent]")

func on_start(battle, pokemon = null):
	JS.setp(battle.effectState, "boosts", {})
	var ready = false
	var i = null
	for _k1 in JS.keys(pokemon.boosts):
		i = _k1
		if (JS.to_num(JS.getp(pokemon.boosts, i)) < 0):
			ready = true
			JS.setp(JS.getp(battle.effectState, "boosts"), i, 0)
	if ready:
		JS.call_method((JS.getp(battle.effectState, "target")), "useItem", [])
	JS.del(battle.effectState, "boosts")

func on_any_switch_in(battle):
	JS.call_fn((JS.getp((battle.effect), "onStart")), battle, [JS.getp(battle.effectState, "target")])

func on_any_after_mega(battle):
	JS.call_fn((JS.getp((battle.effect), "onStart")), battle, [JS.getp(battle.effectState, "target")])

func on_any_after_move(battle):
	JS.call_fn((JS.getp((battle.effect), "onStart")), battle, [JS.getp(battle.effectState, "target")])

func on_residual(battle, pokemon = null):
	JS.call_fn((JS.getp((battle.effect), "onStart")), battle, [pokemon])

func on_use(battle, pokemon = null):
	pokemon.setBoost(JS.getp(battle.effectState, "boosts"))
	battle.add("-clearnegativeboost", pokemon, "[silent]")

