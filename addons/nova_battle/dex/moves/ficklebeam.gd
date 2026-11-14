extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (ficklebeam).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, pokemon = null):
	if battle.randomChance(3, 10):
		battle.attrLastMove("[anim] Fickle Beam All Out")
		battle.add("-activate", pokemon, "move: Fickle Beam")
		return battle.chainModify(2)

