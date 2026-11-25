extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (tailwind).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__duration_callback(battle, target = null, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasAbility("persistent")):
		battle.add("-activate", source, "ability: Persistent", "[move] Tailwind")
		return 6
	return 4

func condition__on_side_start(battle, side = null, source = null):
	if (null if JS.nullish(source) else source.hasAbility("persistent")):
		battle.add("-sidestart", side, "move: Tailwind", "[persistent]")
	else:
		battle.add("-sidestart", side, "move: Tailwind")

func condition__on_modify_spe(battle, spe = null, pokemon = null):
	return battle.chainModify(2)

func condition__on_side_end(battle, side = null):
	battle.add("-sideend", side, "move: Tailwind")

