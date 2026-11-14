extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (scrappy).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_move(battle, move = null):
	if not (JS.truthy(JS.getp(move, "ignoreImmunity"))):
		JS.setp(move, "ignoreImmunity", {})
	if (not JS.seq(JS.getp(move, "ignoreImmunity"), true)):
		JS.setp(JS.getp(move, "ignoreImmunity"), "Fighting", true)
		JS.setp(JS.getp(move, "ignoreImmunity"), "Normal", true)

func on_try_boost(battle, boost = null, target = null, source = null, effect = null):
	if (((JS.getp(effect, "name") == "Intimidate")) and (JS.truthy(JS.getp(boost, "atk")))):
		JS.del(boost, "atk")
		battle.add("-fail", target, "unboost", "atk", "[from] ability: Scrappy", ("[of] " + JS.string(target)))

