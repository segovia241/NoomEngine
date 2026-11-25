extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (guardsplit).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null, source = null):
	var newdef = JS.floor_(JS.div(((JS.getp(target.storedStats, "def") + JS.getp(source.storedStats, "def"))), 2))
	JS.setp(target.storedStats, "def", newdef)
	JS.setp(source.storedStats, "def", newdef)
	var newspd = JS.floor_(JS.div(((JS.getp(target.storedStats, "spd") + JS.getp(source.storedStats, "spd"))), 2))
	JS.setp(target.storedStats, "spd", newspd)
	JS.setp(source.storedStats, "spd", newspd)
	battle.add("-activate", source, "move: Guard Split", ("[of] " + JS.string(target)))

