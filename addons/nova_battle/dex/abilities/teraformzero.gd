extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (teraformzero).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_after_terastallization(battle, pokemon = null):
	if (not (JS.getp(pokemon.baseSpecies, "name") == "Terapagos-Stellar")):
		return null
	if ((JS.truthy(battle.field.weather)) or (JS.truthy(battle.field.terrain))):
		battle.add("-ability", pokemon, "Teraform Zero")
		battle.field.clearWeather()
		battle.field.clearTerrain()

