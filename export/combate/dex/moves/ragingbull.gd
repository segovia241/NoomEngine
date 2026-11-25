extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (ragingbull).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, pokemon = null):
	pokemon.side.removeSideCondition("reflect")
	pokemon.side.removeSideCondition("lightscreen")
	pokemon.side.removeSideCondition("auroraveil")

func on_modify_type(battle, move = null, pokemon = null):
	var _sw1 = JS.getp(pokemon.species, "name")
	if JS.seq(_sw1, "Tauros-Paldea-Combat"):
		JS.setp(move, "type", "Fighting")
	elif JS.seq(_sw1, "Tauros-Paldea-Blaze"):
		JS.setp(move, "type", "Fire")
	elif JS.seq(_sw1, "Tauros-Paldea-Aqua"):
		JS.setp(move, "type", "Water")

