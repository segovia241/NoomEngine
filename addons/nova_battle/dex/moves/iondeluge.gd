extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (iondeluge).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_field_start(battle, target = null, source = null, sourceEffect = null):
	battle.add("-fieldactivate", "move: Ion Deluge")
	battle.hint(("Normal-type moves become Electric-type after using " + JS.string(sourceEffect) + "."))

func condition__on_modify_type(battle, move = null):
	if (JS.getp(move, "type") == "Normal"):
		JS.setp(move, "type", "Electric")
		battle.debug((JS.getp(move, "name") + "'s type changed to Electric"))

