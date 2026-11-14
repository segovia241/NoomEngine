extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (trickroom).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__duration_callback(battle, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasAbility("persistent")):
		battle.add("-activate", source, "ability: Persistent", "[move] Trick Room")
		return 7
	return 5

func condition__on_field_start(battle, target = null, source = null):
	if (null if JS.nullish(source) else source.hasAbility("persistent")):
		battle.add("-fieldstart", "move: Trick Room", ("[of] " + JS.string(source)), "[persistent]")
	else:
		battle.add("-fieldstart", "move: Trick Room", ("[of] " + JS.string(source)))

func condition__on_field_restart(battle, target = null, source = null):
	battle.field.removePseudoWeather("trickroom")

func condition__on_field_end(battle):
	battle.add("-fieldend", "move: Trick Room")

