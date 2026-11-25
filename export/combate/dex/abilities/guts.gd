extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (guts).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_atk(battle, atk = null, pokemon = null):
	if JS.truthy(pokemon.status):
		return battle.chainModify(1.5)

