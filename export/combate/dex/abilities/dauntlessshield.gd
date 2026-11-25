extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (dauntlessshield).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	if pokemon.shieldBoost:
		return null
	pokemon.shieldBoost = true
	battle.boost({"def": 1}, pokemon)

