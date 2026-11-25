extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (propellertail).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_move(battle, move = null):
	JS.setp(move, "tracksTarget", (not (JS.getp(move, "target") == "scripted")))

