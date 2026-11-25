extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (wonderroom).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__duration_callback(battle, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasAbility("persistent")):
		battle.add("-activate", source, "ability: Persistent", "[move] Wonder Room")
		return 7
	return 5

func condition__on_modify_move(battle, move = null, source = null, target = null):
	if not (JS.getp(move, "overrideOffensiveStat")):
		return null
	var statAndBoosts = JS.getp(move, "overrideOffensiveStat")
	if not (JS.includes(["def", "spd"], statAndBoosts)):
		return null
	JS.setp(move, "overrideOffensiveStat", ("spd" if (statAndBoosts == "def") else "def"))
	battle.hint((JS.getp(move, "name") + " uses " + ("" if (statAndBoosts == "def") else "Sp. ") + "Def boosts when Wonder Room is active."))

func condition__on_field_start(battle, field = null, source = null):
	if (null if JS.nullish(source) else source.hasAbility("persistent")):
		battle.add("-fieldstart", "move: Wonder Room", ("[of] " + JS.string(source)), "[persistent]")
	else:
		battle.add("-fieldstart", "move: Wonder Room", ("[of] " + JS.string(source)))

func condition__on_field_restart(battle, target = null, source = null):
	battle.field.removePseudoWeather("wonderroom")

func condition__on_field_end(battle):
	battle.add("-fieldend", "move: Wonder Room")

