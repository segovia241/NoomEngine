extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (gluttony).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	JS.setp(pokemon.abilityState, "gluttony", true)

func on_damage(battle, item = null, pokemon = null):
	JS.setp(pokemon.abilityState, "gluttony", true)

