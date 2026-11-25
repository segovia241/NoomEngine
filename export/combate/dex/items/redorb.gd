extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (redorb).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_switch_in(battle, pokemon = null):
	if ((((pokemon.isActive) and ((JS.getp(pokemon.baseSpecies, "name") == "Groudon")))) and (not (pokemon.transformed))):
		pokemon.formeChange("Groudon-Primal", battle.effect, true)

func on_take_item(battle, item = null, source = null):
	if (JS.getp(source.baseSpecies, "baseSpecies") == "Groudon"):
		return false
	return true

