extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (cudchew).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_eat_item(battle, item = null, pokemon = null, source = null, effect = null):
	if ((JS.getp(item, "isBerry")) and (((not (JS.truthy(effect))) or (not (JS.includes(["bugbite", "pluck"], JS.getp(effect, "id"))))))):
		JS.setp(battle.effectState, "berry", item)
		JS.setp(battle.effectState, "counter", 2)
		if not (JS.truthy(battle.queue.peek())):
			JS.setp(battle.effectState, "counter", JS.to_num(JS.getp(battle.effectState, "counter")) - 1)

func on_residual(battle, pokemon = null):
	if ((not (JS.truthy(JS.getp(battle.effectState, "berry")))) or (not (JS.truthy(pokemon.hp)))):
		return null
	JS.setp(battle.effectState, "counter", JS.to_num(JS.getp(battle.effectState, "counter")) - 1)
	if (JS.to_num(JS.getp(battle.effectState, "counter")) <= 0):
		var item = JS.getp(battle.effectState, "berry")
		battle.add("-activate", pokemon, "ability: Cud Chew")
		battle.add("-enditem", pokemon, JS.getp(item, "name"), "[eat]")
		if JS.truthy(battle.singleEvent("Eat", item, JS.NULL, pokemon, JS.NULL, JS.NULL)):
			battle.runEvent("EatItem", pokemon, JS.NULL, JS.NULL, item)
		if JS.truthy(JS.getp(item, "onEat")):
			pokemon.ateBerry = true
		JS.del(battle.effectState, "berry")
		JS.del(battle.effectState, "counter")

