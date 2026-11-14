extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (sandforce).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, attacker = null, defender = null, move = null):
	if battle.field.isWeather("sandstorm"):
		if (((((JS.getp(move, "type") == "Rock")) or ((JS.getp(move, "type") == "Ground")))) or ((JS.getp(move, "type") == "Steel"))):
			battle.debug("Sand Force boost")
			return battle.chainModify([5325, 4096])

func on_immunity(battle, type = null, pokemon = null):
	if (type == "sandstorm"):
		return false

