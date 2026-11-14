extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (blacksludge).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_residual(battle, pokemon = null):
	if pokemon.hasType("Poison"):
		battle.heal(JS.div(pokemon.baseMaxhp, 16))
	else:
		battle.damage(JS.div(pokemon.baseMaxhp, 8))

