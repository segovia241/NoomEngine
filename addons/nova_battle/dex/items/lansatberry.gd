extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (lansatberry).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_update(battle, pokemon = null):
	if (((pokemon.hp <= JS.div(pokemon.maxhp, 4))) or ((((((pokemon.hp <= JS.div(pokemon.maxhp, 2))) and (pokemon.hasAbility("gluttony")))) and (JS.truthy(JS.getp(pokemon.abilityState, "gluttony")))))):
		pokemon.eatItem()

func on_eat(battle, pokemon = null):
	pokemon.addVolatile("focusenergy")

