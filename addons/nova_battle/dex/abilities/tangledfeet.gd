extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (tangledfeet).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_accuracy(battle, accuracy = null, target = null):
	if (not (JS.type_of(accuracy) == "number")):
		return null
	if JS.truthy((null if JS.nullish(target) else JS.getp(target.volatiles, "confusion"))):
		battle.debug("Tangled Feet - decreasing accuracy")
		return battle.chainModify(0.5)

