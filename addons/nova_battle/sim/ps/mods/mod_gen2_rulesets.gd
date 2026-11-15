class_name PSModGen2Rulesets
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen2/rulesets.ts.

static var Rulesets: Dictionary = {
	"obtainablemoves": {"inherit": true, "banlist": ["Kakuna + Poison Sting + Harden", "Kakuna + String Shot + Harden", "Beedrill + Poison Sting + Harden", "Beedrill + String Shot + Harden", "Nidoking + Fury Attack + Thrash", "Exeggutor + Poison Powder + Stomp", "Exeggutor + Sleep Powder + Stomp", "Exeggutor + Stun Spore + Stomp", "Eevee + Tackle + Growl", "Vaporeon + Tackle + Growl", "Jolteon + Tackle + Growl", "Jolteon + Focus Energy + Thunder Shock", "Flareon + Tackle + Growl", "Flareon + Focus Energy + Ember", "Rapidash + Pay Day + Growl", "Rapidash + Pay Day + Tail Whip", "Fearow + Pay Day + Peck", "Fearow + Pay Day + Mirror Move", "Magikarp + Dragon Rage + Tackle"]},
	"standard": {"effectType": "ValidatorRule", "name": "Standard", "ruleset": ["Standard AG", "Sleep Clause Mod", "Freeze Clause Mod", "Species Clause", "Nickname Clause", "OHKO Clause", "Evasion Items Clause", "Evasion Moves Clause"], "banlist": ["Hypnosis + Mean Look", "Hypnosis + Spider Web", "Lovely Kiss + Mean Look", "Lovely Kiss + Spider Web", "Sing + Mean Look", "Sing + Spider Web", "Sleep Powder + Mean Look", "Sleep Powder + Spider Web", "Spore + Mean Look", "Spore + Spider Web"]},
	"nc2000movelegality": {"effectType": "ValidatorRule", "name": "NC 2000 Move Legality", "desc": "Prevents Pokemon from having moves that would only be obtainable in Pok&eacute;mon Crystal.", "onValidateSet": JSFunction.new(PSModGen2Rulesets._nc2000movelegality_onValidateSet_1, true)},
}

static func _nc2000movelegality_onValidateSet_1(battle, set_ = null):
	var illegalCombos = {"arbok": {"crunch": "E"}, "sandslash": {"metalclaw": "E"}, "golduck": {"crosschop": "E"}, "marowak": {"swordsdance": "E"}, "electabuzz": {"crosschop": "E"}, "magmar": {"crosschop": "E"}, "jolteon": {"batonpass": "L"}, "vaporeon": {"batonpass": "L"}, "flareon": {"batonpass": "L"}, "espeon": {"batonpass": "L"}, "umbreon": {"batonpass": "L"}, "dragonite": {"extremespeed": "S"}, "meganium": {"swordsdance": "E"}, "typhlosion": {"submission": "E"}, "ariados": {"agility": "L"}, "yanma": {"wingattack": "L"}, "murkrow": {"skyattack": "E"}, "qwilfish": {"spikes": "L"}, "sneasel": {"metalclaw": "L"}, "ursaring": {"metalclaw": "E"}, "piloswine": {"amnesia": "L"}, "skarmory": {"skyattack": "E"}, "donphan": {"watergun": "E"}, "suicune": {"aurorabeam": "L"}, "dugtrio": {"triattack": "L"}, "magneton": {"triattack": "L"}, "cloyster": {"spikes": "L"}}
	var _f1 = func(move = null):
		return [JS.call_method(battle, "toID", [move]), []]
	var moveSources = JS.from_entries(JS.map(JS.getp(set_, "moves"), _f1))
	var species = JS.getp(battle, "dex").species.get_(JS.getp(set_, "species"))
	var _it2 = JS.getp(battle, "dex").species.getFullLearnset(JS.getp(species, "id"))
	var _i3 = 0
	while _i3 < _it2.size():
		var _t4 = _it2[_i3]
		var learnset = JS.getp(_t4, "learnset")
		_i3 += 1
		for _k5 in JS.keys(moveSources):
			var moveid = _k5
			JS.push(JS.getp(moveSources, moveid), JS.iter(((JS.getp(learnset, moveid) if JS.truthy(JS.getp(learnset, moveid)) else []))))
	var notUsableAsTM = ["icebeam", "flamethrower", "thunderbolt"]
	var legalityList = JS.getp(illegalCombos, JS.getp(species, "id"))
	var problems = []
	var _it6 = JS.map(JS.getp(set_, "moves"), JS.getp(battle, "toID"))
	var _i7 = 0
	while _i7 < _it6.size():
		var moveid_2 = _it6[_i7]
		_i7 += 1
		if not (JS.truthy(JS.getp(moveSources, moveid_2))):
			continue
		if JS.truthy(legalityList):
			var _f8 = func(x = null):
				return (not x.contains(JS.getp(legalityList, moveid_2)))
			var list = JS.filter(JS.getp(moveSources, moveid_2), _f8)
			if not (JS.truthy(list.size())):
				var _sw9 = JS.getp(legalityList, moveid_2)
				if JS.seq(_sw9, "L"):
					var _f10 = func(x_2 = null):
						return x_2.contains(JS.getp(legalityList, moveid_2))
					var _f11 = func(x_3 = null):
						return JS.str_slice(x_3, 2)
					var levels = JSSet.new(JS.map(JS.filter(JS.getp(moveSources, moveid_2), _f10), _f11))
					JS.push(problems, [(JS.getp(species, "name") + " can't learn " + JS.getp(JS.getp(battle, "dex").moves.get_(moveid_2), "name") + "."), ("(It learns " + JS.getp(JS.getp(battle, "dex").moves.get_(moveid_2), "name") + " in Pokémon Crystal at the following levels: " + JS.join(([] + JS.iter(levels)), ", ") + ")")])
				elif JS.seq(_sw9, "S"):
					JS.push(problems, [(JS.getp(species, "name") + " can't learn " + JS.getp(JS.getp(battle, "dex").moves.get_(moveid_2), "name") + "."), ("(It only learns " + JS.getp(JS.getp(battle, "dex").moves.get_(moveid_2), "name") + " in Pokémon Crystal via special in-game events.)")])
				elif JS.seq(_sw9, "E"):
					JS.push(problems, [(JS.getp(species, "name") + " can't learn " + JS.getp(JS.getp(battle, "dex").moves.get_(moveid_2), "name") + "."), ("(It only learns " + JS.getp(JS.getp(battle, "dex").moves.get_(moveid_2), "name") + " as an egg move in Pokémon Crystal.)")])
		var _it12 = notUsableAsTM
		var _i13 = 0
		while _i13 < _it12.size():
			var id = _it12[_i13]
			_i13 += 1
			var _f14 = func(x_4 = null):
				return (not x_4.contains("2T"))
			if ((((JS.seq(moveid_2, id)) and (JS.truthy(JS.getp(moveSources, id))))) and (not (JS.truthy(JS.filter(JS.getp(moveSources, id), _f14).size())))):
				problems.append((JS.getp(species, "name") + " can't learn " + JS.getp(JS.getp(battle, "dex").moves.get_(id), "name") + "."))
	var _f17 = func(x_5 = null):
		var _f15 = func(y = null):
			return JS.getp(JS.getp(battle, "dex").moves.get_(y), "name")
		var _f16 = func(z = null):
			return x_5.contains(z)
		return JS.some(JS.map(notUsableAsTM, _f15), _f16)
	if JS.some(problems, _f17):
		var _f18 = func(y_2 = null):
			return JS.getp(JS.getp(battle, "dex").moves.get_(y_2), "name")
		problems.append(("(" + JS.join(JS.map(notUsableAsTM, _f18), " / ") + " aren't learnable outside of Pokémon Crystal.)"))
	return problems

