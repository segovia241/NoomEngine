extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (enigmaberry).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null, source = null, move = null):
	if ((JS.truthy(move)) and ((JS.to_num(JS.getp(target.getMoveHitData(move), "typeMod")) > 0))):
		if target.eatItem():
			battle.heal(JS.div(target.baseMaxhp, 4))

func on_try_eat_item(battle, item = null, pokemon = null):
	if not (JS.truthy(battle.runEvent("TryHeal", pokemon, JS.NULL, battle.effect, JS.div(pokemon.baseMaxhp, 4)))):
		return false

func on_eat(battle):
	pass

