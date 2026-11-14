extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (snatch).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, pokemon = null):
	battle.add("-singleturn", pokemon, "Snatch")

func condition__on_any_prepare_hit(battle, source = null, target = null, move = null):
	var snatchUser = JS.getp(battle.effectState, "source")
	if JS.truthy(JS.call_method(snatchUser, "isSkyDropped", [])):
		return null
	if ((((((((not (JS.truthy(move))) or (JS.getp(move, "isZ")))) or (JS.getp(move, "isMax")))) or (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "snatch")))))) or ((JS.getp(move, "sourceEffect") == "snatch"))):
		return null
	JS.call_method(snatchUser, "removeVolatile", ["snatch"])
	battle.add("-activate", snatchUser, "move: Snatch", ("[of] " + JS.string(source)))
	battle.actions.useMove(JS.getp(move, "id"), snatchUser)
	return JS.NULL

