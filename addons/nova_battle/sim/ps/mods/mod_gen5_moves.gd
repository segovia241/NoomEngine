class_name PSModGen5Moves
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen5/moves.ts.

static var Moves: Dictionary = {
	"absorb": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "metronome": 1}},
	"acidarmor": {"inherit": true, "pp": 40},
	"aircutter": {"inherit": true, "basePower": 55},
	"airslash": {"inherit": true, "pp": 20},
	"aromatherapy": {"inherit": true, "onHit": JSFunction.new(PSModGen5Moves._aromatherapy_onHit_1, true)},
	"assurance": {"inherit": true, "basePower": 50},
	"aurasphere": {"inherit": true, "basePower": 90},
	"autotomize": {"inherit": true, "volatileStatus": "autotomize", "onHit": null, "condition": {"noCopy": true, "onStart": JSFunction.new(PSModGen5Moves._autotomize_onStart_2, true), "onRestart": JSFunction.new(PSModGen5Moves._autotomize_onRestart_3, true), "onModifyWeightPriority": 2, "onModifyWeight": JSFunction.new(PSModGen5Moves._autotomize_onModifyWeight_4, true)}},
	"barrier": {"inherit": true, "pp": 30},
	"bestow": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "noassist": 1, "failcopycat": 1}},
	"blizzard": {"inherit": true, "basePower": 120},
	"block": {"inherit": true, "flags": {"protect": 1, "reflectable": 1, "mirror": 1, "metronome": 1}},
	"bodyslam": {"inherit": true, "flags": {"contact": 1, "protect": 1, "mirror": 1, "nonsky": 1, "metronome": 1}},
	"bounce": {"inherit": true, "flags": {"contact": 1, "charge": 1, "protect": 1, "mirror": 1, "gravity": 1, "distance": 1, "metronome": 1, "nosleeptalk": 1}},
	"bubble": {"inherit": true, "basePower": 20},
	"bugbuzz": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "sound": 1, "metronome": 1}},
	"camouflage": {"inherit": true, "onHit": JSFunction.new(PSModGen5Moves._camouflage_onHit_5, true)},
	"charm": {"inherit": true, "type": "Normal"},
	"chatter": {"inherit": true, "basePower": 60, "onModifyMove": JSFunction.new(PSModGen5Moves._chatter_onModifyMove_6, true), "secondary": {"chance": 10, "volatileStatus": "confusion"}, "flags": {"protect": 1, "sound": 1, "distance": 1, "noassist": 1, "failcopycat": 1, "failmefirst": 1, "nosleeptalk": 1, "failmimic": 1, "nosketch": 1}},
	"conversion": {"inherit": true, "onHit": JSFunction.new(PSModGen5Moves._conversion_onHit_7, true)},
	"copycat": {"inherit": true, "onHit": JSFunction.new(PSModGen5Moves._copycat_onHit_8, true)},
	"cottonspore": {"inherit": true, "onTryHit": null, "target": "normal"},
	"covet": {"inherit": true, "pp": 40},
	"crabhammer": {"inherit": true, "basePower": 90},
	"defog": {"inherit": true, "onHit": JSFunction.new(PSModGen5Moves._defog_onHit_9, true)},
	"dig": {"inherit": true, "flags": {"contact": 1, "charge": 1, "protect": 1, "mirror": 1, "nonsky": 1, "metronome": 1, "nosleeptalk": 1}},
	"dive": {"inherit": true, "flags": {"contact": 1, "charge": 1, "protect": 1, "mirror": 1, "nonsky": 1, "metronome": 1, "nosleeptalk": 1}},
	"dracometeor": {"inherit": true, "basePower": 140},
	"dragonpulse": {"inherit": true, "basePower": 90},
	"drainpunch": {"inherit": true, "flags": {"contact": 1, "protect": 1, "mirror": 1, "punch": 1, "metronome": 1}},
	"dragonrush": {"inherit": true, "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1}},
	"dreameater": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "metronome": 1}},
	"echoedvoice": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "sound": 1, "metronome": 1}},
	"electroball": {"inherit": true, "basePowerCallback": JSFunction.new(PSModGen5Moves._electroball_basePowerCallback_10, true)},
	"energyball": {"inherit": true, "basePower": 80},
	"extrasensory": {"inherit": true, "pp": 30},
	"feint": {"inherit": true, "flags": {"noassist": 1, "failcopycat": 1}},
	"finalgambit": {"inherit": true, "flags": {"contact": 1, "protect": 1, "metronome": 1}},
	"fireblast": {"inherit": true, "basePower": 120},
	"firepledge": {"inherit": true, "basePower": 50, "basePowerCallback": JSFunction.new(PSModGen5Moves._firepledge_basePowerCallback_11, true)},
	"flamethrower": {"inherit": true, "basePower": 95},
	"fly": {"inherit": true, "flags": {"contact": 1, "charge": 1, "protect": 1, "mirror": 1, "gravity": 1, "distance": 1, "metronome": 1}},
	"followme": {"inherit": true, "priority": 3},
	"frostbreath": {"inherit": true, "basePower": 40},
	"furycutter": {"inherit": true, "basePower": 20, "condition": {"inherit": true, "onRestart": JSFunction.new(PSModGen5Moves._furycutter_onRestart_12, true)}},
	"futuresight": {"inherit": true, "basePower": 100, "onTry": JSFunction.new(PSModGen5Moves._futuresight_onTry_13, true)},
	"gigadrain": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "metronome": 1}},
	"glare": {"inherit": true, "accuracy": 90},
	"grasswhistle": {"inherit": true, "flags": {"protect": 1, "reflectable": 1, "mirror": 1, "sound": 1, "metronome": 1}},
	"grasspledge": {"inherit": true, "basePower": 50, "basePowerCallback": JSFunction.new(PSModGen5Moves._grasspledge_basePowerCallback_14, true)},
	"growl": {"inherit": true, "flags": {"protect": 1, "reflectable": 1, "mirror": 1, "sound": 1, "metronome": 1}},
	"growth": {"inherit": true, "pp": 40},
	"gunkshot": {"inherit": true, "accuracy": 70},
	"gyroball": {"inherit": true, "basePowerCallback": JSFunction.new(PSModGen5Moves._gyroball_basePowerCallback_15, true)},
	"healbell": {"inherit": true, "flags": {"snatch": 1, "sound": 1, "metronome": 1}, "onHit": JSFunction.new(PSModGen5Moves._healbell_onHit_16, true)},
	"healpulse": {"inherit": true, "onHit": JSFunction.new(PSModGen5Moves._healpulse_onHit_17, true)},
	"heatcrash": {"inherit": true, "flags": {"contact": 1, "protect": 1, "mirror": 1, "nonsky": 1, "metronome": 1}},
	"heatwave": {"inherit": true, "basePower": 100},
	"hex": {"inherit": true, "basePower": 50},
	"hiddenpower": {"inherit": true, "basePower": 0, "basePowerCallback": JSFunction.new(PSModGen5Moves._hiddenpower_basePowerCallback_18, true)},
	"hiddenpowerbug": {"inherit": true, "basePower": 70},
	"hiddenpowerdark": {"inherit": true, "basePower": 70},
	"hiddenpowerdragon": {"inherit": true, "basePower": 70},
	"hiddenpowerelectric": {"inherit": true, "basePower": 70},
	"hiddenpowerfighting": {"inherit": true, "basePower": 70},
	"hiddenpowerfire": {"inherit": true, "basePower": 70},
	"hiddenpowerflying": {"inherit": true, "basePower": 70},
	"hiddenpowerghost": {"inherit": true, "basePower": 70},
	"hiddenpowergrass": {"inherit": true, "basePower": 70},
	"hiddenpowerground": {"inherit": true, "basePower": 70},
	"hiddenpowerice": {"inherit": true, "basePower": 70},
	"hiddenpowerpoison": {"inherit": true, "basePower": 70},
	"hiddenpowerpsychic": {"inherit": true, "basePower": 70},
	"hiddenpowerrock": {"inherit": true, "basePower": 70},
	"hiddenpowersteel": {"inherit": true, "basePower": 70},
	"hiddenpowerwater": {"inherit": true, "basePower": 70},
	"hornleech": {"inherit": true, "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1}},
	"hurricane": {"inherit": true, "basePower": 120},
	"hydropump": {"inherit": true, "basePower": 120},
	"hypervoice": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "sound": 1, "metronome": 1}},
	"icebeam": {"inherit": true, "basePower": 95},
	"incinerate": {"inherit": true, "basePower": 30, "onHit": JSFunction.new(PSModGen5Moves._incinerate_onHit_19, true)},
	"knockoff": {"inherit": true, "basePower": 20, "onBasePower": null},
	"leafstorm": {"inherit": true, "basePower": 140},
	"leechlife": {"inherit": true, "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1}},
	"lick": {"inherit": true, "basePower": 20},
	"lightscreen": {"inherit": true, "condition": {"inherit": true, "onAnyModifyDamage": JSFunction.new(PSModGen5Moves._lightscreen_onAnyModifyDamage_20, true)}},
	"lowsweep": {"inherit": true, "basePower": 60},
	"magiccoat": {"inherit": true, "condition": {"inherit": true, "onAllyTryHitSide": JSFunction.new(PSModGen5Moves._magiccoat_onAllyTryHitSide_21, true)}},
	"magicroom": {"inherit": true, "priority": -7},
	"magmastorm": {"inherit": true, "basePower": 120},
	"meanlook": {"inherit": true, "flags": {"protect": 1, "reflectable": 1, "mirror": 1, "metronome": 1}},
	"megadrain": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "metronome": 1}},
	"metalsound": {"inherit": true, "flags": {"protect": 1, "reflectable": 1, "mirror": 1, "sound": 1, "metronome": 1}},
	"meteormash": {"inherit": true, "accuracy": 85, "basePower": 100},
	"minimize": {"inherit": true, "pp": 20, "condition": {"inherit": true, "onAccuracy": null}},
	"moonlight": {"inherit": true, "type": "Normal"},
	"muddywater": {"inherit": true, "basePower": 95},
	"mudsport": {"inherit": true, "pseudoWeather": null, "volatileStatus": "mudsport", "condition": {"noCopy": true, "onStart": JSFunction.new(PSModGen5Moves._mudsport_onStart_22, true), "onAnyBasePowerPriority": 1, "onAnyBasePower": JSFunction.new(PSModGen5Moves._mudsport_onAnyBasePower_23, true)}},
	"naturepower": {"inherit": true, "onTryHit": null, "onHit": JSFunction.new(PSModGen5Moves._naturepower_onHit_24, true), "target": "self"},
	"overheat": {"inherit": true, "basePower": 140},
	"perishsong": {"inherit": true, "flags": {"sound": 1, "distance": 1, "metronome": 1}},
	"pinmissile": {"inherit": true, "accuracy": 85, "basePower": 14},
	"poisonfang": {"inherit": true, "secondary": {"chance": 30, "status": "tox"}},
	"poisongas": {"inherit": true, "accuracy": 80},
	"poisonpowder": {"inherit": true, "onTryHit": null},
	"powergem": {"inherit": true, "basePower": 70},
	"psychoshift": {"inherit": true, "accuracy": 90},
	"psychup": {"inherit": true, "onHit": JSFunction.new(PSModGen5Moves._psychup_onHit_25, true)},
	"psywave": {"inherit": true, "accuracy": 80},
	"quickguard": {"inherit": true, "stallingMove": true, "onTry": JSFunction.new(PSModGen5Moves._quickguard_onTry_26, true), "onHitSide": JSFunction.new(PSModGen5Moves._quickguard_onHitSide_27, true), "condition": {"inherit": true, "onTryHit": JSFunction.new(PSModGen5Moves._quickguard_onTryHit_28, true)}},
	"ragepowder": {"inherit": true, "priority": 3, "flags": {"noassist": 1, "failcopycat": 1}, "condition": {"inherit": true, "onFoeRedirectTarget": JSFunction.new(PSModGen5Moves._ragepowder_onFoeRedirectTarget_29, true)}},
	"reflect": {"inherit": true, "condition": {"inherit": true, "onAnyModifyDamage": JSFunction.new(PSModGen5Moves._reflect_onAnyModifyDamage_30, true)}},
	"relicsong": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "sound": 1}},
	"roar": {"inherit": true, "accuracy": 100, "flags": {"protect": 1, "reflectable": 1, "mirror": 1, "sound": 1, "bypasssub": 1, "metronome": 1}},
	"rocktomb": {"inherit": true, "accuracy": 80, "basePower": 50, "pp": 10},
	"round": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "sound": 1, "metronome": 1}},
	"sacredsword": {"inherit": true, "pp": 20},
	"scald": {"inherit": true, "thawsTarget": false},
	"screech": {"inherit": true, "flags": {"protect": 1, "reflectable": 1, "mirror": 1, "sound": 1, "metronome": 1}},
	"secretpower": {"inherit": true, "secondary": {"chance": 30, "boosts": {"accuracy": -1}}},
	"shadowforce": {"inherit": true, "flags": {"contact": 1, "charge": 1, "mirror": 1, "metronome": 1, "nosleeptalk": 1}},
	"sing": {"inherit": true, "flags": {"protect": 1, "reflectable": 1, "mirror": 1, "sound": 1, "metronome": 1}},
	"skullbash": {"inherit": true, "basePower": 100, "pp": 15},
	"skydrop": {"inherit": true, "flags": {"contact": 1, "charge": 1, "protect": 1, "mirror": 1, "gravity": 1, "distance": 1, "metronome": 1, "nosleeptalk": 1}, "onTryHit": JSFunction.new(PSModGen5Moves._skydrop_onTryHit_31, true)},
	"sleeppowder": {"inherit": true, "onTryHit": null},
	"smellingsalts": {"inherit": true, "basePower": 60},
	"smog": {"inherit": true, "basePower": 20},
	"snarl": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "sound": 1}},
	"snore": {"inherit": true, "basePower": 40, "flags": {"protect": 1, "mirror": 1, "sound": 1}},
	"soak": {"inherit": true, "onHit": JSFunction.new(PSModGen5Moves._soak_onHit_32, true)},
	"spore": {"inherit": true, "onTryHit": null},
	"stormthrow": {"inherit": true, "basePower": 40},
	"stringshot": {"inherit": true, "boosts": {"spe": -1}},
	"strugglebug": {"inherit": true, "basePower": 30},
	"stunspore": {"inherit": true, "onTryHit": null},
	"substitute": {"inherit": true, "condition": {"inherit": true, "onTryPrimaryHit": JSFunction.new(PSModGen5Moves._substitute_onTryPrimaryHit_33, true)}},
	"submission": {"inherit": true, "pp": 25},
	"supersonic": {"inherit": true, "flags": {"protect": 1, "reflectable": 1, "mirror": 1, "sound": 1, "metronome": 1}},
	"surf": {"inherit": true, "basePower": 95},
	"sweetkiss": {"inherit": true, "type": "Normal"},
	"sweetscent": {"inherit": true, "boosts": {"evasion": -1}},
	"swordsdance": {"inherit": true, "pp": 30},
	"synchronoise": {"inherit": true, "basePower": 70, "pp": 15},
	"tailwind": {"inherit": true, "pp": 30},
	"technoblast": {"inherit": true, "basePower": 85},
	"thief": {"inherit": true, "basePower": 40, "pp": 10},
	"thunder": {"inherit": true, "basePower": 120},
	"thunderbolt": {"inherit": true, "basePower": 95},
	"toxic": {"inherit": true, "onPrepareHit": null},
	"uproar": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "sound": 1, "metronome": 1, "nosleeptalk": 1}},
	"vinewhip": {"inherit": true, "basePower": 35, "pp": 15},
	"wakeupslap": {"inherit": true, "basePower": 60},
	"waterpledge": {"inherit": true, "basePower": 50, "basePowerCallback": JSFunction.new(PSModGen5Moves._waterpledge_basePowerCallback_34, true)},
	"watersport": {"inherit": true, "pseudoWeather": null, "volatileStatus": "watersport", "condition": {"noCopy": true, "onStart": JSFunction.new(PSModGen5Moves._watersport_onStart_35, true), "onAnyBasePowerPriority": 1, "onAnyBasePower": JSFunction.new(PSModGen5Moves._watersport_onAnyBasePower_36, true)}},
	"whirlwind": {"inherit": true, "accuracy": 100, "flags": {"protect": 1, "reflectable": 1, "mirror": 1, "bypasssub": 1, "metronome": 1}},
	"wideguard": {"inherit": true, "stallingMove": true, "onTry": JSFunction.new(PSModGen5Moves._wideguard_onTry_37, true), "onHitSide": JSFunction.new(PSModGen5Moves._wideguard_onHitSide_38, true)},
	"willowisp": {"inherit": true, "accuracy": 75},
	"wonderroom": {"inherit": true, "priority": -7},
}

static func _aromatherapy_onHit_1(battle, target = null, source = null):
	battle.add("-activate", source, "move: Aromatherapy")
	var allies = ([] + JS.iter(target.side.pokemon) + JS.iter(((null if JS.nullish(target.side.allySide) else target.side.allySide.pokemon) if JS.truthy((null if JS.nullish(target.side.allySide) else target.side.allySide.pokemon)) else [])))
	var _it1 = allies
	var _i2 = 0
	while _i2 < _it1.size():
		var ally = _it1[_i2]
		_i2 += 1
		ally.cureStatus()

static func _autotomize_onStart_2(battle, pokemon = null):
	if (JS.to_num(JS.getp(pokemon.species, "weighthg")) > 1):
		JS.setp(battle.effectState, "multiplier", 1)
		battle.add("-start", pokemon, "Autotomize")

static func _autotomize_onRestart_3(battle, pokemon = null):
	if ((JS.getp(pokemon.species, "weighthg") - ((JS.to_num(JS.getp(battle.effectState, "multiplier")) * 1000))) > 1):
		JS.setp(battle.effectState, "multiplier", JS.to_num(JS.getp(battle.effectState, "multiplier")) + 1)
		battle.add("-start", pokemon, "Autotomize")

static func _autotomize_onModifyWeight_4(battle, weighthg = null, pokemon = null):
	if JS.truthy(JS.getp(battle.effectState, "multiplier")):
		weighthg = weighthg - (JS.to_num(JS.getp(battle.effectState, "multiplier")) * 1000)
		if (weighthg < 1):
			weighthg = 1
		return weighthg

static func _camouflage_onHit_5(battle, target = null):
	if not (target.setType("Ground")):
		return false
	battle.add("-start", target, "typechange", "Ground")

static func _chatter_onModifyMove_6(battle, move = null, pokemon = null):
	if (not (JS.getp(pokemon.species, "name") == "Chatot")):
		var _f1 = func(secondary = null):
			return JS.seq(JS.getp(secondary, "volatileStatus"), "confusion")
		var confusion = (null if JS.nullish(JS.getp(move, "secondaries")) else JS.call_method(JS.getp(move, "secondaries"), "find", [_f1]))
		if JS.truthy(confusion):
			JS.setp(confusion, "chance", 0)

static func _conversion_onHit_7(battle, target = null):
	var _f1 = func(moveSlot = null):
		var move = battle.dex.moves.get_(JS.getp(moveSlot, "id"))
		if (((not JS.seq(JS.getp(move, "id"), "conversion"))) and (not (target.hasType(JS.getp(move, "type"))))):
			return JS.getp(move, "type")
		return ""
	var _f2 = func(type = null):
		return type
	var possibleTypes = JS.filter(JS.map(target.moveSlots, _f1), _f2)
	if not (JS.truthy(possibleTypes.size())):
		return false
	var type_2 = battle.sample(possibleTypes)
	if not (target.setType(type_2)):
		return false
	battle.add("-start", target, "typechange", type_2)

static func _copycat_onHit_8(battle, pokemon = null):
	if ((not (JS.truthy(battle.lastMove))) or (JS.truthy(JS.getp(JS.getp(battle.dex.moves.get_(JS.getp(battle.lastMove, "id")), "flags"), "failcopycat")))):
		return false
	battle.actions.useMove(JS.getp(battle.lastMove, "id"), pokemon)

static func _defog_onHit_9(battle, pokemon = null):
	if not (JS.truthy(JS.getp(pokemon.volatiles, "substitute"))):
		battle.boost({"evasion": -1})
	var sideConditions = ["reflect", "lightscreen", "safeguard", "mist", "spikes", "toxicspikes", "stealthrock"]
	var _it1 = sideConditions
	var _i2 = 0
	while _i2 < _it1.size():
		var condition = _it1[_i2]
		_i2 += 1
		if pokemon.side.removeSideCondition(condition):
			battle.add("-sideend", pokemon.side, JS.getp(battle.dex.conditions.get_(condition), "name"), "[from] move: Defog", ("[of] " + JS.string(pokemon)))

static func _electroball_basePowerCallback_10(battle, pokemon = null, target = null):
	var ratio = JS.floor_(JS.div(pokemon.getStat("spe"), JS.max_(1, target.getStat("spe"))))
	var bp = JS.getp([40, 60, 80, 120, 150], JS.min_(ratio, 4))
	battle.debug(("BP: " + JS.string(bp)))
	return bp

static func _firepledge_basePowerCallback_11(battle, target = null, source = null, move = null):
	if JS.includes(["grasspledge", "waterpledge"], JS.getp(move, "sourceEffect")):
		battle.add("-combine")
		return 150
	return 50

static func _furycutter_onRestart_12(battle):
	if (JS.to_num(JS.getp(battle.effectState, "multiplier")) < 8):
		JS.setp(battle.effectState, "multiplier", JS.lshift(JS.getp(battle.effectState, "multiplier"), 1))
	JS.setp(battle.effectState, "duration", 2)

static func _futuresight_onTry_13(battle, source = null, target = null):
	if not (JS.truthy(target.side.addSlotCondition(target, "futuremove"))):
		return false
	JS.assign(JS.getp(JS.getp(target.side.slotConditions, target.position), "futuremove"), {"duration": 3, "move": "futuresight", "source": source, "moveData": {"id": "futuresight", "name": "Future Sight", "accuracy": 100, "basePower": 100, "category": "Special", "priority": 0, "flags": {"metronome": 1, "futuremove": 1}, "ignoreImmunity": false, "effectType": "Move", "type": "Psychic"}})
	battle.add("-start", source, "move: Future Sight")
	return JS.NULL

static func _grasspledge_basePowerCallback_14(battle, target = null, source = null, move = null):
	if JS.includes(["waterpledge", "firepledge"], JS.getp(move, "sourceEffect")):
		battle.add("-combine")
		return 150
	return 50

static func _gyroball_basePowerCallback_15(battle, pokemon = null, target = null):
	var power = (JS.floor_(JS.div((25 * target.getStat("spe")), JS.max_(1, pokemon.getStat("spe")))) + 1)
	if (power > 150):
		power = 150
	battle.debug(("BP: " + JS.string(power)))
	return power

static func _healbell_onHit_16(battle, target = null, source = null):
	battle.add("-activate", source, "move: Heal Bell")
	var allies = ([] + JS.iter(target.side.pokemon) + JS.iter(((null if JS.nullish(target.side.allySide) else target.side.allySide.pokemon) if JS.truthy((null if JS.nullish(target.side.allySide) else target.side.allySide.pokemon)) else [])))
	var _it1 = allies
	var _i2 = 0
	while _i2 < _it1.size():
		var ally = _it1[_i2]
		_i2 += 1
		ally.cureStatus()

static func _healpulse_onHit_17(battle, target = null, source = null):
	var success = (not not (JS.truthy(battle.heal(JS.ceil_((target.baseMaxhp * 0.5))))))
	if ((success) and (not (target.isAlly(source)))):
		target.staleness = "external"
	return success

static func _hiddenpower_basePowerCallback_18(battle, pokemon = null):
	var bp = (pokemon.hpPower if JS.truthy(pokemon.hpPower) else 70)
	battle.debug(("BP: " + JS.string(bp)))
	return bp

static func _incinerate_onHit_19(battle, pokemon = null, source = null):
	var item = pokemon.getItem()
	if ((JS.getp(item, "isBerry")) and (pokemon.takeItem(source))):
		battle.add("-enditem", pokemon, JS.getp(item, "name"), "[from] move: Incinerate")

static func _lightscreen_onAnyModifyDamage_20(battle, damage = null, source = null, target = null, move = null):
	if (((((not JS.seq(target, source))) and (JS.truthy(JS.call_method(JS.getp(battle.effectState, "target"), "hasAlly", [target]))))) and ((battle.getCategory(move) == "Special"))):
		if ((not (JS.getp(target.getMoveHitData(move), "crit"))) and (not (JS.getp(move, "infiltrates")))):
			battle.debug("Light Screen weaken")
			if (JS.to_num(battle.activePerHalf) > 1):
				return battle.chainModify([2703, 4096])
			return battle.chainModify(0.5)

static func _magiccoat_onAllyTryHitSide_21(battle, target = null, source = null, move = null):
	if ((((target.isAlly(source)) or (JS.getp(move, "hasBounced")))) or (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "reflectable"))))):
		return null
	var newMove = battle.dex.getActiveMove(JS.getp(move, "id"))
	JS.setp(newMove, "hasBounced", true)
	JS.setp(newMove, "pranksterBoosted", false)
	battle.actions.useMove(newMove, JS.getp(battle.effectState, "target"), {"target": source})
	JS.setp(move, "hasBounced", true)
	return JS.NULL

static func _mudsport_onStart_22(battle, pokemon = null):
	battle.add("-start", pokemon, "Mud Sport")

static func _mudsport_onAnyBasePower_23(battle, basePower = null, user = null, target = null, move = null):
	if (JS.getp(move, "type") == "Electric"):
		battle.debug("mud sport weaken")
		return battle.chainModify([1352, 4096])

static func _naturepower_onHit_24(battle, pokemon = null):
	battle.actions.useMove("earthquake", pokemon)

static func _psychup_onHit_25(battle, target = null, source = null):
	var i = null
	for _k1 in JS.keys(target.boosts):
		i = _k1
		JS.setp(source.boosts, i, JS.getp(target.boosts, i))
	battle.add("-copyboost", source, target, "[from] move: Psych Up")

static func _quickguard_onTry_26(battle, source = null):
	var _t1 = battle.queue.willAct()
	return (battle.runEvent("StallMove", source) if JS.truthy(_t1) else _t1)

static func _quickguard_onHitSide_27(battle, side = null, source = null):
	source.addVolatile("stall")

static func _quickguard_onTryHit_28(battle, target = null, source = null, move = null):
	if ((JS.seq(JS.getp(move, "id"), "feint")) or ((JS.to_num(JS.getp(battle.dex.moves.get_(JS.getp(move, "id")), "priority")) <= 0))):
		return null
	if battle.checkMoveBypassesProtect(move, source, target):
		return null
	battle.add("-activate", target, "Quick Guard")
	var lockedmove = source.getVolatile("lockedmove")
	if JS.truthy(lockedmove):
		if JS.seq(JS.getp(JS.getp(source.volatiles, "lockedmove"), "duration"), 2):
			JS.del(source.volatiles, "lockedmove")
	return JS.NULL

static func _ragepowder_onFoeRedirectTarget_29(battle, target = null, source = null, source2 = null, move = null):
	var ragePowderUser = JS.getp(battle.effectState, "target")
	if JS.truthy(JS.call_method(ragePowderUser, "isSkyDropped", [])):
		return null
	if battle.validTarget(ragePowderUser, source, JS.getp(move, "target")):
		if JS.getp(move, "smartTarget"):
			JS.setp(move, "smartTarget", false)
		battle.debug("Rage Powder redirected target of move")
		return ragePowderUser

static func _reflect_onAnyModifyDamage_30(battle, damage = null, source = null, target = null, move = null):
	if (((((not JS.seq(target, source))) and (JS.truthy(JS.call_method(JS.getp(battle.effectState, "target"), "hasAlly", [target]))))) and ((battle.getCategory(move) == "Physical"))):
		if ((not (JS.getp(target.getMoveHitData(move), "crit"))) and (not (JS.getp(move, "infiltrates")))):
			battle.debug("Reflect weaken")
			if (JS.to_num(battle.activePerHalf) > 1):
				return battle.chainModify([2703, 4096])
			return battle.chainModify(0.5)

static func _skydrop_onTryHit_31(battle, target = null, source = null, move = null):
	if target.fainted:
		return false
	if source.removeVolatile(JS.getp(move, "id")):
		if (not JS.seq(target, JS.getp(JS.getp(source.volatiles, "twoturnmove"), "source"))):
			return false
		if target.hasType("Flying"):
			battle.add("-immune", target)
			battle.add("-end", target, "Sky Drop")
			return JS.NULL
	else:
		if ((JS.truthy(JS.getp(target.volatiles, "substitute"))) or (target.isAlly(source))):
			return false
		battle.add("-prepare", source, JS.getp(move, "name"), target)
		source.addVolatile("twoturnmove", target)
		return JS.NULL

static func _soak_onHit_32(battle, target = null):
	if not (target.setType("Water")):
		battle.add("-fail", target)
		return JS.NULL
	battle.add("-start", target, "typechange", "Water")

static func _substitute_onTryPrimaryHit_33(battle, target = null, source = null, move = null):
	if ((JS.seq(target, source)) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "bypasssub")))):
		return null
	var damage = battle.actions.getDamage(source, target, move)
	if ((not (JS.truthy(damage))) and ((not JS.seq(damage, 0)))):
		battle.add("-fail", source)
		battle.attrLastMove("[still]")
		return JS.NULL
	if (damage > JS.to_num(JS.getp(JS.getp(target.volatiles, "substitute"), "hp"))):
		damage = JS.getp(JS.getp(target.volatiles, "substitute"), "hp")
	JS.setp(JS.getp(target.volatiles, "substitute"), "hp", JS.to_num(JS.getp(JS.getp(target.volatiles, "substitute"), "hp")) - damage)
	source.lastDamage = damage
	if (JS.to_num(JS.getp(JS.getp(target.volatiles, "substitute"), "hp")) <= 0):
		if JS.getp(move, "ohko"):
			battle.add("-ohko")
		target.removeVolatile("substitute")
	else:
		battle.add("-activate", target, "Substitute", "[damage]")
	if JS.truthy(damage):
		battle.actions.applyRecoilDamage(damage, move, source)
	if JS.truthy(JS.getp(move, "drain")):
		battle.heal(JS.ceil_(JS.div((damage * JS.to_num(JS.getp(JS.getp(move, "drain"), 0))), JS.getp(JS.getp(move, "drain"), 1))), source, target, "drain")
	battle.singleEvent("AfterSubDamage", move, JS.NULL, target, source, move, damage)
	battle.runEvent("AfterSubDamage", target, source, move, damage)
	return battle.HIT_SUBSTITUTE

static func _waterpledge_basePowerCallback_34(battle, target = null, source = null, move = null):
	if JS.includes(["firepledge", "grasspledge"], JS.getp(move, "sourceEffect")):
		battle.add("-combine")
		return 150
	return 50

static func _watersport_onStart_35(battle, pokemon = null):
	battle.add("-start", pokemon, "move: Water Sport")

static func _watersport_onAnyBasePower_36(battle, basePower = null, user = null, target = null, move = null):
	if (JS.getp(move, "type") == "Fire"):
		battle.debug("water sport weaken")
		return battle.chainModify([1352, 4096])

static func _wideguard_onTry_37(battle, source = null):
	var _t1 = battle.queue.willAct()
	return (battle.runEvent("StallMove", source) if JS.truthy(_t1) else _t1)

static func _wideguard_onHitSide_38(battle, side = null, source = null):
	source.addVolatile("stall")

