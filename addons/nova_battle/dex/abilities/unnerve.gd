extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (unnerve).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	if JS.truthy(JS.getp(battle.effectState, "unnerved")):
		return null
	battle.add("-ability", pokemon, "Unnerve")
	JS.setp(battle.effectState, "unnerved", true)

func on_end(battle):
	JS.setp(battle.effectState, "unnerved", false)

func on_foe_try_eat_item(battle):
	return (not JS.truthy(JS.getp(battle.effectState, "unnerved")))

