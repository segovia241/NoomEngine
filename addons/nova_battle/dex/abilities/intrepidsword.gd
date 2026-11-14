extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (intrepidsword).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	if pokemon.swordBoost:
		return null
	pokemon.swordBoost = true
	battle.boost({"atk": 1}, pokemon)

