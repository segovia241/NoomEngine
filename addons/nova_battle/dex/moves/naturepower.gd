extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (naturepower).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null, pokemon = null):
	var move = "triattack"
	if battle.field.isTerrain("electricterrain"):
		move = "thunderbolt"
	elif battle.field.isTerrain("grassyterrain"):
		move = "energyball"
	elif battle.field.isTerrain("mistyterrain"):
		move = "moonblast"
	elif battle.field.isTerrain("psychicterrain"):
		move = "psychic"
	battle.actions.useMove(move, pokemon, {"target": target})
	return JS.NULL

