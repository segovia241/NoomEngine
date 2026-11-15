class_name PSModGen1jpnRulesets
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen1jpn/rulesets.ts.

static var Rulesets: Dictionary = {
	"standard": {"effectType": "ValidatorRule", "name": "Standard", "ruleset": ["Standard AG", "Sleep Clause Mod", "Freeze Clause Mod", "Species Clause", "Nickname Clause", "OHKO Clause", "Evasion Moves Clause"], "banlist": ["Dig", "Fly"]},
	"nc1997movelegality": {"effectType": "ValidatorRule", "name": "NC 1997 Move Legality", "desc": "Bans move combinations on Pokémon that would only be obtainable in Pokémon Yellow.", "banlist": ["Nidoking + Fury Attack + Thrash", "Nidoking + Double Kick + Thrash", "Butterfree + Tackle + Harden", "Butterfree + String Shot + Harden", "Exeggutor + Poison Powder + Stomp", "Exeggutor + Sleep Powder + Stomp", "Exeggutor + Stun Spore + Stomp", "Eevee + Tackle + Growl", "Vaporeon + Tackle + Growl", "Jolteon + Tackle + Growl", "Jolteon + Focus Energy + Thunder Shock", "Flareon + Tackle + Growl", "Flareon + Focus Energy + Ember"], "onValidateSet": JSFunction.new(PSModGen1jpnRulesets._nc1997movelegality_onValidateSet_1, true)},
}

static func _nc1997movelegality_onValidateSet_1(battle, set_ = null):
	var rgb97Legality = {"charizard": {"fly": "illegal"}, "butterfree": {"confusion": 12, "poisonpowder": 15, "stunspore": 16, "sleeppowder": 17, "supersonic": 21, "psybeam": 34, "flash": "illegal", "gust": "illegal"}, "fearow": {"payday": "illegal"}, "pikachu": {"quickattack": 16, "tailwhip": "illegal", "slam": "illegal", "lightscreen": "illegal"}, "raichu": {"quickattack": 16, "tailwhip": "illegal", "slam": "illegal", "lightscreen": "illegal"}, "nidoranf": {"doublekick": 43}, "nidorina": {"doublekick": 43}, "nidoqueen": {"doublekick": 43}, "nidoranm": {"doublekick": 43}, "nidorino": {"doublekick": 43}, "nidoking": {"doublekick": 43}, "venonat": {"poisonpowder": 24, "supersonic": "illegal", "confusion": "illegal"}, "venomoth": {"poisonpowder": 24, "supersonic": "illegal"}, "diglett": {"cut": "illegal"}, "dugtrio": {"cut": "illegal"}, "psyduck": {"amnesia": "illegal"}, "golduck": {"amnesia": "illegal"}, "mankey": {"lowkick": "illegal", "screech": "illegal"}, "primeape": {"lowkick": "illegal", "screech": "illegal"}, "kadabra": {"kinesis": "illegal"}, "alakazam": {"kinesis": "illegal"}, "rapidash": {"payday": "illegal"}, "cubone": {"tailwhip": "illegal", "headbutt": "illegal"}, "marowak": {"tailwhip": "illegal", "headbutt": "illegal"}, "chansey": {"tailwhip": "illegal"}, "tangela": {"absorb": 29, "growth": 49, "vinewhip": "illegal"}, "scyther": {"wingattack": "illegal"}, "pinsir": {"bind": "illegal"}, "magikarp": {"dragonrage": "illegal"}, "eevee": {"quickattack": 27, "tailwhip": 31, "bite": 37, "growl": "illegal", "focusenergy": "illegal"}, "vaporeon": {"quickattack": 27, "tailwhip": 31, "watergun": 31, "bite": 37, "acidarmor": 42, "haze": 44, "mist": 48, "hydropump": 54, "growl": "illegal", "focusenergy": "illegal", "aurorabeam": "illegal"}, "jolteon": {"quickattack": 27, "tailwhip": 31, "thundershock": 31, "bite": 37, "doublekick": 42, "agility": 44, "pinmissile": 48, "growl": "illegal", "focusenergy": "illegal"}, "flareon": {"quickattack": 27, "tailwhip": 31, "ember": 31, "bite": 37, "leer": 42, "firespin": 44, "flamethrower": 54, "growl": "illegal", "focusenergy": "illegal", "smog": "illegal"}}
	var species = battle.dex.species.get_((JS.getp(set_, "species") if (JS.getp(set_, "species")) else JS.getp(set_, "name")))
	var legalityList = JS.getp(rgb97Legality, JS.getp(species, "id"))
	if not (JS.truthy(legalityList)):
		return null
	var problems = []
	if JS.truthy(JS.getp(set_, "moves")):
		var _it1 = JS.map(JS.getp(set_, "moves"), battle.toID)
		var _i2 = 0
		while _i2 < _it1.size():
			var moveid = _it1[_i2]
			_i2 += 1
			var legality = JS.getp(legalityList, moveid)
			if JS.truthy(legality):
				if JS.seq(legality, "illegal"):
					problems.append((JS.getp(set_, "species") + " can't learn " + JS.getp(battle.dex.moves.get_(moveid), "name") + " in 1997."))
				elif (JS.to_num(JS.getp(set_, "level")) < legality):
					problems.append((JS.getp(set_, "species") + " can't learn " + JS.getp(battle.dex.moves.get_(moveid), "name") + " before level " + JS.string(JS.getp(legalityList, moveid)) + " in 1997."))
	return problems

