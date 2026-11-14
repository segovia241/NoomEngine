extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (stickyhold).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_take_item(battle, item = null, pokemon = null, source = null):
	if not (JS.truthy(battle.activeMove)):
		JS.throw_error(JS.string("Battle.activeMove is null"))
		return null
	if ((not (JS.truthy(pokemon.hp))) or (JS.seq(pokemon.item, "stickybarb"))):
		return null
	if ((((source) and ((not JS.seq(source, pokemon))))) or (JS.seq(JS.getp(battle.activeMove, "id"), "knockoff"))):
		battle.add("-activate", pokemon, "ability: Sticky Hold")
		return false

