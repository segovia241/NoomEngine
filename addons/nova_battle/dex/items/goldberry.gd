extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (goldberry).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_residual(battle, pokemon = null):
	if (JS.to_num(pokemon.hp) < JS.div(pokemon.maxhp, 2)):
		pokemon.eatItem()

func on_try_eat_item(battle, item = null, pokemon = null):
	if not (JS.truthy(battle.runEvent("TryHeal", pokemon, JS.NULL, battle.effect, 30))):
		return false

func on_eat(battle, pokemon = null):
	battle.heal(30)

