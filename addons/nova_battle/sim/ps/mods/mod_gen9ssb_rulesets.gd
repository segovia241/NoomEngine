class_name PSModGen9ssbRulesets
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen9ssb/rulesets.ts.

static var Rulesets: Dictionary = {
	"sleepclausemod": {"inherit": true, "onSetStatus": JSFunction.new(PSModGen9ssbRulesets._sleepclausemod_onSetStatus_1, true)},
}

static func _sleepclausemod_onSetStatus_1(battle, status = null, target = null, source = null):
	if (null if JS.nullish(source) else source.isAlly(target)):
		return null
	if JS.seq(JS.getp(status, "id"), "slp"):
		var _it1 = target.side.pokemon
		var _i2 = 0
		while _i2 < _it1.size():
			var pokemon = _it1[_i2]
			_i2 += 1
			if ((JS.truthy(pokemon.hp)) and (JS.seq(pokemon.status, "slp"))):
				if not (JS.truthy((null if JS.nullish(JS.getp(pokemon.statusState, "source")) else JS.call_method(JS.getp(pokemon.statusState, "source"), "isAlly", [pokemon])))):
					if source.hasAbility("ididitagain"):
						battle.add("-ability", source, "I Did It Again")
						return null
					battle.add("-message", "Sleep Clause Mod activated.")
					battle.hint("Sleep Clause Mod prevents players from putting more than one of their opponent's Pokémon to sleep at a time")
					return false

