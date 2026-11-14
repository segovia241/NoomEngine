extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (speedswap).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null, source = null):
	var targetSpe = JS.getp(target.storedStats, "spe")
	JS.setp(target.storedStats, "spe", JS.getp(source.storedStats, "spe"))
	JS.setp(source.storedStats, "spe", targetSpe)
	battle.add("-activate", source, "move: Speed Swap", ("[of] " + JS.string(target)))

