extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (magicroom).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__duration_callback(battle, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasAbility("persistent")):
		battle.add("-activate", source, "ability: Persistent", "[move] Magic Room")
		return 7
	return 5

func condition__on_field_start(battle, target = null, source = null):
	if (null if JS.nullish(source) else source.hasAbility("persistent")):
		battle.add("-fieldstart", "move: Magic Room", ("[of] " + JS.string(source)), "[persistent]")
	else:
		battle.add("-fieldstart", "move: Magic Room", ("[of] " + JS.string(source)))
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var mon = _it1[_i2]
		_i2 += 1
		battle.singleEvent("End", mon.getItem(), mon.itemState, mon)

func condition__on_field_restart(battle, target = null, source = null):
	battle.field.removePseudoWeather("magicroom")

func condition__on_field_end(battle):
	battle.add("-fieldend", "move: Magic Room", ("[of] " + JS.string(JS.getp(battle.effectState, "source"))))

