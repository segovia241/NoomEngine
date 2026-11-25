extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (camouflage).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null):
	var newType = "Normal"
	if battle.field.isTerrain("electricterrain"):
		newType = "Electric"
	elif battle.field.isTerrain("grassyterrain"):
		newType = "Grass"
	elif battle.field.isTerrain("mistyterrain"):
		newType = "Fairy"
	elif battle.field.isTerrain("psychicterrain"):
		newType = "Psychic"
	if ((JS.seq(JS.join(target.getTypes()), newType)) or (not (target.setType(newType)))):
		return false
	battle.add("-start", target, "typechange", newType)

