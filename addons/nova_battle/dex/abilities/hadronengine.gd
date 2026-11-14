extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (hadronengine).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	if ((not (battle.field.setTerrain("electricterrain"))) and (battle.field.isTerrain("electricterrain"))):
		battle.add("-activate", pokemon, "ability: Hadron Engine")

func on_modify_sp_a(battle, atk = null, attacker = null, defender = null, move = null):
	if battle.field.isTerrain("electricterrain"):
		battle.debug("Hadron Engine boost")
		return battle.chainModify([5461, 4096])

