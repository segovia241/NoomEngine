extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (imposter).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_switch_in(battle, pokemon = null):
	var target = JS.getp(pokemon.side.foe.active, ((pokemon.side.foe.active.size() - 1) - pokemon.position))
	if target:
		pokemon.transformInto(target, battle.dex.abilities.get_("imposter"))

