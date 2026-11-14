extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (stompingtantrum).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null, target = null, move = null):
	if JS.seq(pokemon.moveLastTurnResult, false):
		battle.debug("doubling Stomping Tantrum BP due to previous move failure")
		return (JS.getp(move, "basePower") * 2)
	return JS.getp(move, "basePower")

