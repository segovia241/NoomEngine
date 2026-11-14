extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (snowcloak).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_immunity(battle, type = null, pokemon = null):
	if (type == "hail"):
		return false

func on_modify_accuracy(battle, accuracy = null):
	if (not (JS.type_of(accuracy) == "number")):
		return null
	if battle.field.isWeather(["hail", "snowscape"]):
		battle.debug("Snow Cloak - decreasing accuracy")
		return battle.chainModify([3277, 4096])

