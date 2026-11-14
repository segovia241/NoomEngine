extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (terrainpulse).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_type(battle, move = null, pokemon = null):
	if not (pokemon.isGrounded()):
		return null
	var _sw1 = battle.field.terrain
	if JS.seq(_sw1, "electricterrain"):
		JS.setp(move, "type", "Electric")
	elif JS.seq(_sw1, "grassyterrain"):
		JS.setp(move, "type", "Grass")
	elif JS.seq(_sw1, "mistyterrain"):
		JS.setp(move, "type", "Fairy")
	elif JS.seq(_sw1, "psychicterrain"):
		JS.setp(move, "type", "Psychic")

func on_modify_move(battle, move = null, pokemon = null):
	if ((JS.truthy(battle.field.terrain)) and (pokemon.isGrounded())):
		JS.setp(move, "basePower", JS.getp(move, "basePower") * 2)
		battle.debug("BP doubled in Terrain")

