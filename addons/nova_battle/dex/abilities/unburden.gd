extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (unburden).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_after_use_item(battle, item = null, pokemon = null):
	if (not JS.seq(pokemon, JS.getp(battle.effectState, "target"))):
		return null
	pokemon.addVolatile("unburden")

func on_take_item(battle, item = null, pokemon = null):
	pokemon.addVolatile("unburden")

func on_end(battle, pokemon = null):
	JS.call_method(pokemon, "removeVolatile", ["unburden"])

func condition__on_modify_spe(battle, spe = null, pokemon = null):
	if ((not (JS.truthy(pokemon.item))) and (not (pokemon.ignoringAbility()))):
		return battle.chainModify(2)

