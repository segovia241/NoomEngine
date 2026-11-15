class_name PSModGen4Moves
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen4/moves.ts.

static var Moves: Dictionary = {
	"acupressure": {"inherit": true, "flags": {"snatch": 1, "metronome": 1}, "onHit": JSFunction.new(PSModGen4Moves._acupressure_onHit_1, true)},
	"aromatherapy": {"inherit": true, "onHit": JSFunction.new(PSModGen4Moves._aromatherapy_onHit_2, true)},
	"aquaring": {"inherit": true, "flags": {"metronome": 1}, "condition": {"inherit": true, "onResidualOrder": 10, "onResidualSubOrder": 2}},
	"assist": {"inherit": true, "onHit": JSFunction.new(PSModGen4Moves._assist_onHit_3, true)},
	"beatup": {"inherit": true, "basePower": 10, "basePowerCallback": JSFunction.new(PSModGen4Moves._beatup_basePowerCallback_4, true), "onModifyMove": JSFunction.new(PSModGen4Moves._beatup_onModifyMove_5, true), "condition": {"duration": 1, "onModifyAtkPriority": -101, "onModifyAtk": JSFunction.new(PSModGen4Moves._beatup_onModifyAtk_6, true), "onFoeModifyDefPriority": -101, "onFoeModifyDef": JSFunction.new(PSModGen4Moves._beatup_onFoeModifyDef_7, true)}},
	"bide": {"inherit": true, "condition": {"inherit": true, "onAfterSetStatus": JSFunction.new(PSModGen4Moves._bide_onAfterSetStatus_8, true), "onBeforeMove": JSFunction.new(PSModGen4Moves._bide_onBeforeMove_9, true)}},
	"bind": {"inherit": true, "accuracy": 75},
	"bonerush": {"inherit": true, "accuracy": 80},
	"bravebird": {"inherit": true, "recoil": [1, 3]},
	"bulletseed": {"inherit": true, "basePower": 10},
	"camouflage": {"inherit": true, "onHit": JSFunction.new(PSModGen4Moves._camouflage_onHit_10, true)},
	"chatter": {"inherit": true, "secondary": {"chance": 31, "volatileStatus": "confusion"}},
	"clamp": {"inherit": true, "accuracy": 75, "pp": 10},
	"conversion": {"inherit": true, "flags": {"metronome": 1}, "onHit": JSFunction.new(PSModGen4Moves._conversion_onHit_11, true)},
	"conversion2": {"inherit": true, "onHit": JSFunction.new(PSModGen4Moves._conversion2_onHit_12, true)},
	"copycat": {"inherit": true, "onHit": JSFunction.new(PSModGen4Moves._copycat_onHit_13, true)},
	"cottonspore": {"inherit": true, "accuracy": 85},
	"covet": {"inherit": true, "basePower": 40},
	"crabhammer": {"inherit": true, "accuracy": 85},
	"crushgrip": {"inherit": true, "basePowerCallback": JSFunction.new(PSModGen4Moves._crushgrip_basePowerCallback_14, true)},
	"curse": {"inherit": true, "flags": {"metronome": 1}, "onModifyMove": JSFunction.new(PSModGen4Moves._curse_onModifyMove_15, true), "condition": {"inherit": true, "onResidualOrder": 10, "onResidualSubOrder": 8}, "type": "???"},
	"defog": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "bypasssub": 1, "metronome": 1}},
	"detect": {"inherit": true, "priority": 3},
	"disable": {"inherit": true, "accuracy": 80, "flags": {"protect": 1, "mirror": 1, "bypasssub": 1, "metronome": 1}, "condition": {"inherit": true, "duration": null, "durationCallback": JSFunction.new(PSModGen4Moves._disable_durationCallback_16, true), "onStart": JSFunction.new(PSModGen4Moves._disable_onStart_17, true), "onResidualOrder": 10, "onResidualSubOrder": 13}},
	"doomdesire": {"inherit": true, "accuracy": 85, "basePower": 120, "onTry": JSFunction.new(PSModGen4Moves._doomdesire_onTry_18, true)},
	"doubleedge": {"inherit": true, "recoil": [1, 3]},
	"drainpunch": {"inherit": true, "basePower": 60, "pp": 5},
	"dreameater": {"inherit": true, "onTryImmunity": JSFunction.new(PSModGen4Moves._dreameater_onTryImmunity_19, true)},
	"embargo": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "metronome": 1}, "onTryHit": JSFunction.new(PSModGen4Moves._embargo_onTryHit_20, true), "condition": {"inherit": true, "onResidualOrder": 10, "onResidualSubOrder": 18}},
	"encore": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "bypasssub": 1, "metronome": 1, "failencore": 1}, "volatileStatus": "encore", "condition": {"inherit": true, "duration": null, "durationCallback": JSFunction.new(PSModGen4Moves._encore_durationCallback_21, true), "onStart": JSFunction.new(PSModGen4Moves._encore_onStart_22, true), "onResidualOrder": 10, "onResidualSubOrder": 14}},
	"endeavor": {"inherit": true, "onTry": JSFunction.new(PSModGen4Moves._endeavor_onTry_23, true)},
	"endure": {"inherit": true, "condition": {"inherit": true, "onDamage": JSFunction.new(PSModGen4Moves._endure_onDamage_24, true)}},
	"extremespeed": {"inherit": true, "priority": 1},
	"fakeout": {"inherit": true, "priority": 1},
	"feint": {"inherit": true, "basePower": 50, "onTry": JSFunction.new(PSModGen4Moves._feint_onTry_25, true)},
	"firespin": {"inherit": true, "accuracy": 70, "basePower": 15},
	"flail": {"inherit": true, "basePowerCallback": JSFunction.new(PSModGen4Moves._flail_basePowerCallback_26, true)},
	"flareblitz": {"inherit": true, "recoil": [1, 3]},
	"fling": {"inherit": true, "onPrepareHit": JSFunction.new(PSModGen4Moves._fling_onPrepareHit_27, true)},
	"focuspunch": {"inherit": true, "priorityChargeCallback": null, "beforeTurnCallback": JSFunction.new(PSModGen4Moves._focuspunch_beforeTurnCallback_28, true), "beforeMoveCallback": null, "onTry": JSFunction.new(PSModGen4Moves._focuspunch_onTry_29, true)},
	"foresight": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "bypasssub": 1, "metronome": 1}},
	"furycutter": {"inherit": true, "basePower": 10, "condition": {"inherit": true, "onRestart": JSFunction.new(PSModGen4Moves._furycutter_onRestart_30, true)}},
	"futuresight": {"inherit": true, "accuracy": 90, "basePower": 80, "pp": 15, "onTry": JSFunction.new(PSModGen4Moves._futuresight_onTry_31, true)},
	"gigadrain": {"inherit": true, "basePower": 60},
	"glare": {"inherit": true, "accuracy": 75},
	"gravity": {"inherit": true, "condition": {"inherit": true, "onFieldResidualOrder": 9, "onFieldResidualSubOrder": null}},
	"growth": {"inherit": true, "onModifyMove": null, "boosts": {"spa": 1}},
	"haze": {"inherit": true, "onHitField": JSFunction.new(PSModGen4Moves._haze_onHitField_32, true)},
	"healbell": {"inherit": true, "onHit": JSFunction.new(PSModGen4Moves._healbell_onHit_33, true)},
	"healblock": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "metronome": 1}, "condition": {"inherit": true, "onResidualOrder": 10, "onResidualSubOrder": 17, "onTryHeal": JSFunction.new(PSModGen4Moves._healblock_onTryHeal_34, true)}},
	"healingwish": {"inherit": true, "flags": {"heal": 1, "metronome": 1}, "onAfterMove": JSFunction.new(PSModGen4Moves._healingwish_onAfterMove_35, true), "condition": {"duration": 1, "onEntryHazardPriority": -1, "onEntryHazard": JSFunction.new(PSModGen4Moves._healingwish_onEntryHazard_36, true)}},
	"highjumpkick": {"inherit": true, "basePower": 100, "pp": 20, "onMoveFail": JSFunction.new(PSModGen4Moves._highjumpkick_onMoveFail_37, true)},
	"iciclespear": {"inherit": true, "basePower": 10},
	"imprison": {"inherit": true, "flags": {"bypasssub": 1, "metronome": 1}, "onTryHit": JSFunction.new(PSModGen4Moves._imprison_onTryHit_38, true)},
	"ingrain": {"inherit": true, "condition": {"inherit": true, "onResidualOrder": 10, "onResidualSubOrder": 1}},
	"jumpkick": {"inherit": true, "basePower": 85, "pp": 25, "onMoveFail": JSFunction.new(PSModGen4Moves._jumpkick_onMoveFail_39, true)},
	"knockoff": {"inherit": true, "onAfterHit": JSFunction.new(PSModGen4Moves._knockoff_onAfterHit_40, true)},
	"lastresort": {"inherit": true, "basePower": 130},
	"leechseed": {"inherit": true, "condition": {"inherit": true, "onResidualOrder": 10, "onResidualSubOrder": 5}},
	"lightscreen": {"inherit": true, "condition": {"inherit": true, "onAnyModifyDamage": null, "onAnyModifyDamagePhase1": JSFunction.new(PSModGen4Moves._lightscreen_onAnyModifyDamagePhase1_41, true), "onSideResidualOrder": 2, "onSideResidualSubOrder": null}},
	"lockon": {"inherit": true, "condition": {"inherit": true, "noCopy": false}},
	"luckychant": {"inherit": true, "flags": {"metronome": 1}, "condition": {"inherit": true, "onSideResidualOrder": 6, "onSideResidualSubOrder": null}},
	"lunardance": {"inherit": true, "flags": {"heal": 1, "metronome": 1}, "onAfterMove": JSFunction.new(PSModGen4Moves._lunardance_onAfterMove_42, true), "condition": {"duration": 1, "onStart": JSFunction.new(PSModGen4Moves._lunardance_onStart_43, true), "onEntryHazardPriority": -1, "onEntryHazard": JSFunction.new(PSModGen4Moves._lunardance_onEntryHazard_44, true)}},
	"magiccoat": {"inherit": true, "condition": {"inherit": true, "onTryHit": JSFunction.new(PSModGen4Moves._magiccoat_onTryHit_45, true), "onAllyTryHitSide": null}},
	"magmastorm": {"inherit": true, "accuracy": 70},
	"magnetrise": {"inherit": true, "flags": {"gravity": 1, "metronome": 1}, "volatileStatus": "magnetrise", "condition": {"inherit": true, "onStart": JSFunction.new(PSModGen4Moves._magnetrise_onStart_46, true), "onResidualOrder": 10, "onResidualSubOrder": 16}},
	"mefirst": {"inherit": true, "condition": {"inherit": true, "onBasePower": null, "onModifyDamagePhase2": JSFunction.new(PSModGen4Moves._mefirst_onModifyDamagePhase2_47, true)}},
	"metalburst": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "metronome": 1}},
	"metronome": {"inherit": true, "flags": {"noassist": 1, "failcopycat": 1, "nosleeptalk": 1, "failmimic": 1}, "onHit": JSFunction.new(PSModGen4Moves._metronome_onHit_48, true)},
	"mimic": {"inherit": true, "flags": {"protect": 1, "allyanim": 1, "noassist": 1, "failcopycat": 1, "failencore": 1, "failinstruct": 1, "failmimic": 1}, "onHit": JSFunction.new(PSModGen4Moves._mimic_onHit_49, true)},
	"minimize": {"inherit": true, "boosts": {"evasion": 1}},
	"miracleeye": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "bypasssub": 1, "metronome": 1}},
	"mirrormove": {"inherit": true, "onTryHit": null, "onHit": JSFunction.new(PSModGen4Moves._mirrormove_onHit_50, true), "target": "self"},
	"mist": {"inherit": true, "condition": {"inherit": true, "onSideResidualOrder": 3, "onSideResidualSubOrder": null}},
	"moonlight": {"inherit": true, "onHit": JSFunction.new(PSModGen4Moves._moonlight_onHit_51, true)},
	"morningsun": {"inherit": true, "onHit": JSFunction.new(PSModGen4Moves._morningsun_onHit_52, true)},
	"mudsport": {"inherit": true, "condition": {"inherit": true, "noCopy": false, "onAnyBasePowerPriority": 3, "onAnyBasePower": JSFunction.new(PSModGen4Moves._mudsport_onAnyBasePower_53, true)}},
	"naturepower": {"inherit": true, "flags": {"metronome": 1}, "onHit": JSFunction.new(PSModGen4Moves._naturepower_onHit_54, true)},
	"nightmare": {"inherit": true, "condition": {"inherit": true, "onResidualOrder": 10, "onResidualSubOrder": 7}},
	"odorsleuth": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "bypasssub": 1, "metronome": 1}},
	"outrage": {"inherit": true, "pp": 15},
	"payback": {"inherit": true, "basePowerCallback": JSFunction.new(PSModGen4Moves._payback_basePowerCallback_55, true)},
	"payday": {"inherit": true, "onHit": JSFunction.new(PSModGen4Moves._payday_onHit_56, true)},
	"perishsong": {"inherit": true, "condition": {"inherit": true, "onResidualOrder": 12}},
	"petaldance": {"inherit": true, "basePower": 90, "pp": 20},
	"poisongas": {"inherit": true, "accuracy": 55, "target": "normal"},
	"powertrick": {"inherit": true, "flags": {"metronome": 1}},
	"protect": {"inherit": true, "priority": 3, "condition": {"inherit": true, "onTryHit": JSFunction.new(PSModGen4Moves._protect_onTryHit_57, true)}},
	"psychup": {"inherit": true, "flags": {"snatch": 1, "bypasssub": 1, "metronome": 1}},
	"pursuit": {"inherit": true, "condition": {"inherit": true, "onFoeBeforeSwitchOut": JSFunction.new(PSModGen4Moves._pursuit_onFoeBeforeSwitchOut_58, true)}},
	"rapidspin": {"inherit": true, "self": {"onHit": JSFunction.new(PSModGen4Moves._rapidspin_onHit_59, true)}},
	"recycle": {"inherit": true, "flags": {"metronome": 1}},
	"reflect": {"inherit": true, "condition": {"inherit": true, "onAnyModifyDamage": null, "onAnyModifyDamagePhase1": JSFunction.new(PSModGen4Moves._reflect_onAnyModifyDamagePhase1_60, true), "onSideResidualOrder": 1, "onSideResidualSubOrder": null}},
	"reversal": {"inherit": true, "basePowerCallback": JSFunction.new(PSModGen4Moves._reversal_basePowerCallback_61, true)},
	"roar": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "sound": 1, "bypasssub": 1, "metronome": 1}},
	"rockblast": {"inherit": true, "accuracy": 80},
	"safeguard": {"inherit": true, "condition": {"inherit": true, "onSideResidualOrder": 4, "onSideResidualSubOrder": null}},
	"sandtomb": {"inherit": true, "accuracy": 70, "basePower": 15},
	"scaryface": {"inherit": true, "accuracy": 90},
	"secretpower": {"inherit": true, "secondary": {"chance": 30, "status": "par"}},
	"sketch": {"inherit": true, "flags": {"bypasssub": 1, "allyanim": 1, "failencore": 1, "noassist": 1, "failcopycat": 1, "failinstruct": 1, "failmimic": 1, "nosketch": 1}, "onHit": JSFunction.new(PSModGen4Moves._sketch_onHit_62, true)},
	"sleeptalk": {"inherit": true, "onTryHit": JSFunction.new(PSModGen4Moves._sleeptalk_onTryHit_63, true)},
	"snatch": {"inherit": true, "flags": {"bypasssub": 1, "noassist": 1, "failcopycat": 1}, "condition": {"inherit": true, "onAnyPrepareHit": JSFunction.new(PSModGen4Moves._snatch_onAnyPrepareHit_64, true)}},
	"snore": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "sound": 1, "metronome": 1}},
	"spikes": {"inherit": true, "flags": {"metronome": 1, "mustpressure": 1}, "condition": {"inherit": true, "onSwitchIn": null, "onEntryHazardPriority": 2, "onEntryHazard": JSFunction.new(PSModGen4Moves._spikes_onEntryHazard_65, true)}},
	"spite": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "bypasssub": 1, "metronome": 1}},
	"stealthrock": {"inherit": true, "flags": {"metronome": 1, "mustpressure": 1}, "condition": {"inherit": true, "onSwitchIn": null, "onEntryHazardPriority": 1, "onEntryHazard": JSFunction.new(PSModGen4Moves._stealthrock_onEntryHazard_66, true)}},
	"struggle": {"inherit": true, "flags": {"contact": 1, "protect": 1, "failencore": 1, "failmefirst": 1, "noassist": 1, "failcopycat": 1, "failinstruct": 1, "failmimic": 1, "nosketch": 1}, "onModifyMove": JSFunction.new(PSModGen4Moves._struggle_onModifyMove_67, true)},
	"substitute": {"inherit": true, "condition": {"inherit": true, "onTryPrimaryHit": JSFunction.new(PSModGen4Moves._substitute_onTryPrimaryHit_68, true)}},
	"suckerpunch": {"inherit": true, "onTry": JSFunction.new(PSModGen4Moves._suckerpunch_onTry_69, true)},
	"swallow": {"inherit": true, "onTry": JSFunction.new(PSModGen4Moves._swallow_onTry_70, true)},
	"synthesis": {"inherit": true, "onHit": JSFunction.new(PSModGen4Moves._synthesis_onHit_71, true)},
	"tackle": {"inherit": true, "accuracy": 95, "basePower": 35},
	"tailglow": {"inherit": true, "boosts": {"spa": 2}},
	"tailwind": {"inherit": true, "condition": {"inherit": true, "duration": 3, "durationCallback": JSFunction.new(PSModGen4Moves._tailwind_durationCallback_72, true), "onModifySpe": JSFunction.new(PSModGen4Moves._tailwind_onModifySpe_73, true), "onSideResidualOrder": 5, "onSideResidualSubOrder": null}},
	"taunt": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "bypasssub": 1, "metronome": 1}, "condition": {"inherit": true, "duration": null, "durationCallback": JSFunction.new(PSModGen4Moves._taunt_durationCallback_74, true), "onStart": JSFunction.new(PSModGen4Moves._taunt_onStart_75, true), "onResidualOrder": 10, "onResidualSubOrder": 15, "onDisableMove": JSFunction.new(PSModGen4Moves._taunt_onDisableMove_76, true), "onBeforeMovePriority": 5, "onBeforeMove": JSFunction.new(PSModGen4Moves._taunt_onBeforeMove_77, true)}},
	"thrash": {"inherit": true, "basePower": 90, "pp": 20},
	"torment": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "bypasssub": 1, "metronome": 1}},
	"toxic": {"inherit": true, "accuracy": 85},
	"toxicspikes": {"inherit": true, "flags": {"metronome": 1, "mustpressure": 1}, "condition": {"inherit": true, "onSwitchIn": null, "onEntryHazardPriority": 3, "onEntryHazard": JSFunction.new(PSModGen4Moves._toxicspikes_onEntryHazard_78, true)}},
	"transform": {"inherit": true, "flags": {"bypasssub": 1, "metronome": 1, "failencore": 1}},
	"trickroom": {"inherit": true, "condition": {"inherit": true, "onFieldResidualOrder": 13, "onFieldResidualSubOrder": null}},
	"uproar": {"inherit": true, "basePower": 50, "condition": {"inherit": true, "duration": null, "durationCallback": JSFunction.new(PSModGen4Moves._uproar_durationCallback_79, true), "onResidualOrder": 10, "onResidualSubOrder": 11}},
	"volttackle": {"inherit": true, "recoil": [1, 3]},
	"watersport": {"inherit": true, "condition": {"inherit": true, "noCopy": false, "onAnyBasePowerPriority": 3, "onAnyBasePower": JSFunction.new(PSModGen4Moves._watersport_onAnyBasePower_80, true)}},
	"whirlpool": {"inherit": true, "accuracy": 70, "basePower": 15},
	"whirlwind": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "bypasssub": 1, "metronome": 1}},
	"wish": {"inherit": true, "flags": {"heal": 1, "metronome": 1}, "slotCondition": "Wish", "condition": {"duration": 2, "onResidualOrder": 7, "onEnd": JSFunction.new(PSModGen4Moves._wish_onEnd_81, true)}},
	"woodhammer": {"inherit": true, "recoil": [1, 3]},
	"wrap": {"inherit": true, "accuracy": 85},
	"wringout": {"inherit": true, "basePowerCallback": JSFunction.new(PSModGen4Moves._wringout_basePowerCallback_82, true)},
	"yawn": {"inherit": true, "condition": {"inherit": true, "onResidualOrder": 10, "onResidualSubOrder": 19}},
}

static func _acupressure_onHit_1(battle, target = null):
	if JS.truthy(JS.getp(target.volatiles, "substitute")):
		return false
	var stats = []
	var stat = null
	for _k1 in JS.keys(target.boosts):
		stat = _k1
		if (JS.to_num(JS.getp(target.boosts, stat)) < 6):
			stats.append(stat)
	if JS.truthy(stats.size()):
		var randomStat = battle.sample(stats)
		var boost = {}
		JS.setp(boost, randomStat, 2)
		battle.boost(boost)
	else:
		return false

static func _aromatherapy_onHit_2(battle, target = null, source = null):
	battle.add("-cureteam", source, "[from] move: Aromatherapy")
	var allies = ([] + JS.iter(target.side.pokemon) + JS.iter(((null if JS.nullish(target.side.allySide) else target.side.allySide.pokemon) if JS.truthy((null if JS.nullish(target.side.allySide) else target.side.allySide.pokemon)) else [])))
	var _it1 = allies
	var _i2 = 0
	while _i2 < _it1.size():
		var ally = _it1[_i2]
		_i2 += 1
		ally.clearStatus()

static func _assist_onHit_3(battle, target = null):
	var moves = []
	var _it1 = target.side.pokemon
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if JS.seq(pokemon, target):
			continue
		var _it3 = pokemon.moveSlots
		var _i4 = 0
		while _i4 < _it3.size():
			var moveSlot = _it3[_i4]
			_i4 += 1
			var moveid = JS.getp(moveSlot, "id")
			var move = battle.dex.moves.get_(moveid)
			if ((((JS.truthy(JS.getp(JS.getp(move, "flags"), "noassist"))) or (((JS.truthy(JS.getp(battle.field.pseudoWeather, "gravity"))) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "gravity"))))))) or (((JS.truthy(JS.getp(target.volatiles, "healblock"))) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "heal")))))):
				continue
			moves.append(moveid)
	var randomMove = ""
	if JS.truthy(moves.size()):
		randomMove = battle.sample(moves)
	if not (randomMove):
		return false
	battle.actions.useMove(randomMove, target)

static func _beatup_basePowerCallback_4(battle, pokemon = null, target = null, move = null):
	if not (JS.truthy((null if JS.nullish(JS.getp(move, "allies")) else JS.getp(JS.getp(move, "allies"), "length")))):
		return JS.NULL
	return 10

static func _beatup_onModifyMove_5(battle, move = null, pokemon = null):
	pokemon.addVolatile("beatup")
	JS.setp(move, "type", "???")
	JS.setp(move, "category", "Physical")
	var _f1 = func(ally = null):
		return ((not (ally.fainted)) and (not (JS.truthy(ally.status))))
	JS.setp(move, "allies", JS.filter(pokemon.side.pokemon, _f1))
	JS.setp(move, "multihit", JS.getp(move, "allies").size())

static func _beatup_onModifyAtk_6(battle, atk = null, pokemon = null, defender = null, move = null):
	if not (JS.call_method(battle.ruleTable, "has", ["beatupnicknamesmod"])):
		battle.add("-activate", pokemon, "move: Beat Up", ("[of] " + JS.getp(JS.getp(move, "allies"), 0).name))
	JS.setp(battle.event, "modifier", 1)
	return JS.getp(JS.getp(battle.dex.species.get_(JS.getp(JS.getp(move, "allies").pop_front().set_, "species")), "baseStats"), "atk")

static func _beatup_onFoeModifyDef_7(battle, def = null, pokemon = null):
	JS.setp(battle.event, "modifier", 1)
	return JS.getp(JS.getp(battle.dex.species.get_(JS.getp(pokemon.set_, "species")), "baseStats"), "def")

static func _bide_onAfterSetStatus_8(battle, status = null, pokemon = null):
	if ((JS.seq(JS.getp(status, "id"), "slp")) or (JS.seq(JS.getp(status, "id"), "frz"))):
		pokemon.removeVolatile("bide")

static func _bide_onBeforeMove_9(battle, pokemon = null, target = null, move = null):
	if JS.seq(JS.getp(battle.effectState, "duration"), 1):
		battle.add("-end", pokemon, "move: Bide")
		if not (JS.truthy(JS.getp(battle.effectState, "totalDamage"))):
			battle.add("-fail", pokemon)
			return false
		target = JS.getp(battle.effectState, "lastDamageSource")
		if not (target):
			battle.add("-fail", pokemon)
			return false
		if not (target.isActive):
			var possibleTarget = battle.getRandomTarget(pokemon, battle.dex.moves.get_("pound"))
			if not (possibleTarget):
				battle.add("-miss", pokemon)
				return false
			target = possibleTarget
		var moveData = {"id": "bide", "name": "Bide", "accuracy": true, "damage": (JS.to_num(JS.getp(battle.effectState, "totalDamage")) * 2), "category": "Physical", "priority": 1, "flags": {"contact": 1, "protect": 1}, "ignoreImmunity": true, "effectType": "Move", "type": "Normal"}
		battle.actions.tryMoveHit(target, pokemon, moveData)
		pokemon.removeVolatile("bide")
		return false
	battle.add("-activate", pokemon, "move: Bide")

static func _camouflage_onHit_10(battle, target = null):
	if ((target.hasType("Normal")) or (not (target.setType("Normal")))):
		return false
	battle.add("-start", target, "typechange", "Normal")

static func _conversion_onHit_11(battle, target = null):
	var _f1 = func(moveSlot = null):
		var move = battle.dex.moves.get_(JS.getp(moveSlot, "id"))
		if (((((not JS.seq(JS.getp(move, "id"), "conversion"))) and ((not JS.seq(JS.getp(move, "id"), "curse"))))) and (not (target.hasType(JS.getp(move, "type"))))):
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

static func _conversion2_onHit_12(battle, target = null, source = null):
	if not (JS.truthy(target.lastMoveUsed)):
		return false
	var possibleTypes = []
	var lastMoveUsed = target.lastMoveUsed
	var attackType = ("Normal" if JS.seq(JS.getp(lastMoveUsed, "id"), "struggle") else JS.getp(lastMoveUsed, "type"))
	var _it1 = battle.dex.types.names()
	var _i2 = 0
	while _i2 < _it1.size():
		var typeName = _it1[_i2]
		_i2 += 1
		if source.hasType(typeName):
			continue
		var typeCheck = JS.getp(JS.getp(battle.dex.types.get_(typeName), "damageTaken"), attackType)
		if ((JS.seq(typeCheck, 2)) or (JS.seq(typeCheck, 3))):
			possibleTypes.append(typeName)
	if not (JS.truthy(possibleTypes.size())):
		return false
	var randomType = battle.sample(possibleTypes)
	if not (source.setType(randomType)):
		return false
	battle.add("-start", source, "typechange", randomType)

static func _copycat_onHit_13(battle, pokemon = null):
	var move = battle.lastMove
	if not (JS.truthy(move)):
		return null
	if ((((JS.truthy(JS.getp(JS.getp(move, "flags"), "failcopycat"))) or (((JS.truthy(JS.getp(battle.field.pseudoWeather, "gravity"))) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "gravity"))))))) or (((JS.truthy(JS.getp(pokemon.volatiles, "healblock"))) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "heal")))))):
		return false
	battle.actions.useMove(JS.getp(move, "id"), pokemon)

static func _crushgrip_basePowerCallback_14(battle, pokemon = null, target = null):
	var bp = (JS.floor_(JS.div((target.hp * 120), target.maxhp)) + 1)
	battle.debug(("BP for " + JS.string(target.hp) + "/" + JS.string(target.maxhp) + " HP: " + JS.string(bp)))
	return bp

static func _curse_onModifyMove_15(battle, move = null, source = null, target = null):
	if not (source.hasType("Ghost")):
		JS.del(move, "volatileStatus")
		JS.del(move, "onHit")
		JS.setp(move, "self", {"boosts": {"atk": 1, "def": 1, "spe": -1}})
		JS.setp(move, "target", "self")
	elif JS.truthy((null if JS.nullish(target) else JS.getp(target.volatiles, "substitute"))):
		JS.del(move, "volatileStatus")
		JS.del(move, "onHit")

static func _disable_durationCallback_16(battle):
	return battle.random(4, 8)

static func _disable_onStart_17(battle, pokemon = null):
	if not (JS.truthy(battle.queue.willMove(pokemon))):
		JS.setp(battle.effectState, "duration", JS.to_num(JS.getp(battle.effectState, "duration")) + 1)
	if not (JS.truthy(pokemon.lastMove)):
		return false
	var _it1 = pokemon.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		if JS.seq(JS.getp(moveSlot, "id"), JS.getp(pokemon.lastMove, "id")):
			if not (JS.truthy(JS.getp(moveSlot, "pp"))):
				return false
			else:
				battle.add("-start", pokemon, "Disable", JS.getp(moveSlot, "move"))
				JS.setp(battle.effectState, "move", JS.getp(pokemon.lastMove, "id"))
				return null
	return false

static func _doomdesire_onTry_18(battle, source = null, target = null):
	if not (JS.truthy(target.side.addSlotCondition(target, "futuremove"))):
		return false
	var moveData = {"name": "Doom Desire", "basePower": 120, "category": "Special", "flags": {"metronome": 1, "futuremove": 1}, "willCrit": false, "type": "???"}
	var damage = battle.actions.getDamage(source, target, moveData, true)
	JS.assign(JS.getp(JS.getp(target.side.slotConditions, target.position), "futuremove"), {"duration": 3, "move": "doomdesire", "source": source, "moveData": {"id": "doomdesire", "name": "Doom Desire", "accuracy": 85, "basePower": 0, "damage": damage, "category": "Special", "flags": {"metronome": 1, "futuremove": 1}, "effectType": "Move", "type": "???"}})
	battle.add("-start", source, "Doom Desire")
	return JS.NULL

static func _dreameater_onTryImmunity_19(battle, target = null):
	return ((JS.seq(target.status, "slp")) and (not (JS.truthy(JS.getp(target.volatiles, "substitute")))))

static func _embargo_onTryHit_20(battle, pokemon = null):
	if ((JS.seq(pokemon.ability, "multitype")) or (JS.seq(pokemon.item, "griseousorb"))):
		return false

static func _encore_durationCallback_21(battle):
	return battle.random(4, 9)

static func _encore_onStart_22(battle, target = null, source = null):
	var moveSlot = (target.getMoveData(JS.getp(target.lastMove, "id")) if JS.truthy(target.lastMove) else JS.NULL)
	if ((((((JS.is_null(target.lastMove)) or (JS.truthy(JS.getp(JS.getp(target.lastMove, "flags"), "failencore"))))) or (not (JS.truthy(moveSlot))))) or ((JS.to_num(JS.getp(moveSlot, "pp")) <= 0))):
		return false
	JS.setp(battle.effectState, "move", JS.getp(target.lastMove, "id"))
	battle.add("-start", target, "Encore")
	if JS.seq(JS.getp(battle.effectState, "move"), "pursuit"):
		target.addVolatile("pursuit", target, battle.dex.getActiveMove("pursuit"))

static func _endeavor_onTry_23(battle, pokemon = null, target = null):
	if (JS.to_num(pokemon.hp) >= JS.to_num(target.hp)):
		battle.add("-fail", pokemon)
		return JS.NULL

static func _endure_onDamage_24(battle, damage = null, target = null, source = null, effect = null):
	if ((((((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Move")) and (not (JS.truthy((null if JS.nullish(effect) else JS.getp(JS.getp(effect, "flags"), "futuremove"))))))) and ((damage >= JS.to_num(target.hp)))):
		battle.add("-activate", target, "move: Endure")
		return (target.hp - 1)

static func _feint_onTry_25(battle, source = null, target = null):
	if not (JS.truthy(JS.getp(target.volatiles, "protect"))):
		battle.add("-fail", source)
		return JS.NULL

static func _flail_basePowerCallback_26(battle, pokemon = null):
	var ratio = JS.max_(JS.floor_(JS.div((pokemon.hp * 64), pokemon.maxhp)), 1)
	var bp = null
	if (ratio < 2):
		bp = 200
	elif (ratio < 6):
		bp = 150
	elif (ratio < 13):
		bp = 100
	elif (ratio < 22):
		bp = 80
	elif (ratio < 43):
		bp = 40
	else:
		bp = 20
	battle.debug(("BP: " + JS.string(bp)))
	return bp

static func _fling_onPrepareHit_27(battle, target = null, source = null, move = null):
	if source.ignoringItem(true):
		return false
	var item = source.getItem()
	if not (JS.truthy(battle.singleEvent("TakeItem", item, source.itemState, source, source, move, item))):
		return false
	if not (JS.truthy(JS.getp(item, "fling"))):
		return false
	JS.setp(move, "basePower", JS.getp(JS.getp(item, "fling"), "basePower"))
	battle.debug(("BP: " + JS.string(JS.getp(move, "basePower"))))
	if JS.getp(item, "isBerry"):
		var _f1 = func(foe = null):
			if JS.truthy(battle.singleEvent("Eat", item, source.itemState, foe, source, move)):
				battle.runEvent("EatItem", foe, source, move, item)
				if JS.seq(JS.getp(item, "id"), "leppaberry"):
					foe.staleness = "external"
			if JS.truthy(JS.getp(item, "onEat")):
				foe.ateBerry = true
		JS.setp(move, "onHit", _f1)
	elif JS.truthy(JS.getp(JS.getp(item, "fling"), "effect")):
		JS.setp(move, "onHit", JS.getp(JS.getp(item, "fling"), "effect"))
	else:
		if not (JS.truthy(JS.getp(move, "secondaries"))):
			JS.setp(move, "secondaries", [])
		if JS.getp(JS.getp(item, "fling"), "status"):
			JS.getp(move, "secondaries").append({"status": JS.getp(JS.getp(item, "fling"), "status")})
		elif JS.getp(JS.getp(item, "fling"), "volatileStatus"):
			JS.getp(move, "secondaries").append({"volatileStatus": JS.getp(JS.getp(item, "fling"), "volatileStatus")})
	source.addVolatile("fling")

static func _focuspunch_beforeTurnCallback_28(battle, pokemon = null):
	pokemon.addVolatile("focuspunch")

static func _focuspunch_onTry_29(battle, pokemon = null):
	if JS.truthy((null if JS.nullish(JS.getp(pokemon.volatiles, "focuspunch")) else JS.getp(JS.getp(pokemon.volatiles, "focuspunch"), "lostFocus"))):
		battle.attrLastMove("[still]")
		battle.add("cant", pokemon, "Focus Punch", "Focus Punch")
		return JS.NULL

static func _furycutter_onRestart_30(battle):
	if (JS.to_num(JS.getp(battle.effectState, "multiplier")) < 16):
		JS.setp(battle.effectState, "multiplier", JS.lshift(JS.getp(battle.effectState, "multiplier"), 1))
	JS.setp(battle.effectState, "duration", 2)

static func _futuresight_onTry_31(battle, source = null, target = null):
	if not (JS.truthy(target.side.addSlotCondition(target, "futuremove"))):
		return false
	var moveData = {"name": "Future Sight", "basePower": 80, "category": "Special", "flags": {"metronome": 1, "futuremove": 1}, "willCrit": false, "type": "???"}
	var damage = battle.actions.getDamage(source, target, moveData, true)
	JS.assign(JS.getp(JS.getp(target.side.slotConditions, target.position), "futuremove"), {"duration": 3, "move": "futuresight", "source": source, "moveData": {"id": "futuresight", "name": "Future Sight", "accuracy": 90, "basePower": 0, "damage": damage, "category": "Special", "flags": {"metronome": 1, "futuremove": 1}, "effectType": "Move", "type": "???"}})
	battle.add("-start", source, "Future Sight")
	return JS.NULL

static func _haze_onHitField_32(battle):
	battle.add("-clearallboost")
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		pokemon.clearBoosts()
		pokemon.removeVolatile("focusenergy")

static func _healbell_onHit_33(battle, target = null, source = null):
	battle.add("-activate", source, "move: Heal Bell")
	var allies = ([] + JS.iter(target.side.pokemon) + JS.iter(((null if JS.nullish(target.side.allySide) else target.side.allySide.pokemon) if JS.truthy((null if JS.nullish(target.side.allySide) else target.side.allySide.pokemon)) else [])))
	var _it1 = allies
	var _i2 = 0
	while _i2 < _it1.size():
		var ally = _it1[_i2]
		_i2 += 1
		if ((ally.hasAbility("soundproof")) and (not (battle.suppressingAbility(ally)))):
			if ally.isActive:
				battle.add("-immune", ally, "[from] ability: Soundproof")
			continue
		ally.cureStatus(true)

static func _healblock_onTryHeal_34(battle, damage = null, pokemon = null, source = null, effect = null):
	if ((JS.truthy(effect)) and (((((JS.seq(JS.getp(effect, "id"), "drain")) or (JS.seq(JS.getp(effect, "id"), "leechseed")))) or (JS.seq(JS.getp(effect, "id"), "wish"))))):
		return false

static func _healingwish_onAfterMove_35(battle, pokemon = null):
	pokemon.switchFlag = true

static func _healingwish_onEntryHazard_36(battle, target = null):
	if (JS.to_num(target.hp) > 0):
		target.heal(target.maxhp)
		target.clearStatus()
		battle.add("-heal", target, target.getHealth, "[from] move: Healing Wish")
		target.side.removeSlotCondition(target, "healingwish")
		target.lastMove = battle.lastMove
	else:
		target.switchFlag = true

static func _highjumpkick_onMoveFail_37(battle, target = null, source = null, move = null):
	JS.setp(move, "causedCrashDamage", true)
	var damage = battle.actions.getDamage(source, target, move, true)
	if not (JS.truthy(damage)):
		damage = target.maxhp
	battle.damage(JS.call_fn(battle.clampIntRange, battle, [JS.div(damage, 2), 1, JS.floor_(JS.div(target.maxhp, 2))]), source, source, move)

static func _imprison_onTryHit_38(battle, pokemon = null):
	var _it1 = pokemon.foes()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		var _it3 = pokemon.moves
		var _i4 = 0
		while _i4 < _it3.size():
			var move = _it3[_i4]
			_i4 += 1
			if JS.includes(target.moves, move):
				return null
	return false

static func _jumpkick_onMoveFail_39(battle, target = null, source = null, move = null):
	JS.setp(move, "causedCrashDamage", true)
	var damage = battle.actions.getDamage(source, target, move, true)
	if not (JS.truthy(damage)):
		damage = target.maxhp
	battle.damage(JS.call_fn(battle.clampIntRange, battle, [JS.div(damage, 2), 1, JS.floor_(JS.div(target.maxhp, 2))]), source, source, move)

static func _knockoff_onAfterHit_40(battle, target = null, source = null, move = null):
	if not (JS.truthy(target.item)):
		return null
	var item = target.getItem()
	if JS.truthy(battle.runEvent("TakeItem", target, source, move, item)):
		target.item = ""
		target.itemKnockedOff = true
		battle.add("-enditem", target, JS.getp(item, "name"), "[from] move: Knock Off", ("[of] " + JS.string(source)))
		if JS.seq(battle.gen, 4):
			battle.hint("In Gen 4, Knock Off makes the Pokémon unable to obtain a new item.", true)

static func _lightscreen_onAnyModifyDamagePhase1_41(battle, damage = null, source = null, target = null, move = null):
	if (((((not JS.seq(target, source))) and (JS.truthy(JS.call_method(JS.getp(battle.effectState, "target"), "hasAlly", [target]))))) and ((battle.getCategory(move) == "Special"))):
		if ((not (JS.getp(target.getMoveHitData(move), "crit"))) and (not (JS.getp(move, "infiltrates")))):
			battle.debug("Light Screen weaken")
			if (target.alliesAndSelf().size() > 1):
				return battle.chainModify(2, 3)
			return battle.chainModify(0.5)

static func _lunardance_onAfterMove_42(battle, pokemon = null):
	pokemon.switchFlag = true

static func _lunardance_onStart_43(battle, target = null):
	battle.debug(("Lunar Dance started on " + JS.string(target.getSlot())))

static func _lunardance_onEntryHazard_44(battle, target = null):
	if (not JS.seq(target.getSlot(), JS.getp(battle.effectState, "sourceSlot"))):
		return null
	if (JS.to_num(target.hp) > 0):
		target.heal(target.maxhp)
		target.clearStatus()
		var _it1 = target.moveSlots
		var _i2 = 0
		while _i2 < _it1.size():
			var moveSlot = _it1[_i2]
			_i2 += 1
			JS.setp(moveSlot, "pp", JS.getp(moveSlot, "maxpp"))
		battle.add("-heal", target, target.getHealth, "[from] move: Lunar Dance")
		target.side.removeSlotCondition(target, "lunardance")
		target.lastMove = battle.lastMove
	else:
		target.switchFlag = true

static func _magiccoat_onTryHit_45(battle, target = null, source = null, move = null):
	if ((((JS.seq(target, source)) or (JS.getp(move, "hasBounced")))) or (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "reflectable"))))):
		return null
	target.removeVolatile("magiccoat")
	var newMove = battle.dex.getActiveMove(JS.getp(move, "id"))
	JS.setp(newMove, "hasBounced", true)
	battle.actions.useMove(newMove, target, {"target": source})
	return JS.NULL

static func _magnetrise_onStart_46(battle, target = null):
	if ((JS.truthy(JS.getp(target.volatiles, "ingrain"))) or (JS.seq(target.ability, "levitate"))):
		return false
	battle.add("-start", target, "Magnet Rise")

static func _mefirst_onModifyDamagePhase2_47(battle, damage = null):
	return (damage * 1.5)

static func _metronome_onHit_48(battle, pokemon = null):
	var _f5 = func(move = null):
		var _t1 = (((not (JS.getp(move, "isNonstandard"))) or ((JS.getp(move, "isNonstandard") == "Unobtainable"))))
		var _t2 = (JS.getp(JS.getp(move, "flags"), "metronome") if (_t1) else _t1)
		var _t3 = ((((not (JS.includes([2, 4], battle.gen))) or (not (JS.includes(pokemon.moves, JS.getp(move, "id")))))) if JS.truthy(_t2) else _t2)
		var _t4 = ((not ((JS.truthy(JS.getp(battle.field.pseudoWeather, "gravity"))) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "gravity"))))) if (_t3) else _t3)
		return (((not ((JS.truthy(JS.getp(pokemon.volatiles, "healblock"))) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "heal"))))) if (_t4) else _t4))
	var moves = JS.filter(battle.dex.moves.all(), _f5)
	var randomMove = ""
	if JS.truthy(moves.size()):
		var _f6 = func(a = null, b = null):
			return (JS.getp(a, "num") - JS.getp(b, "num"))
		JS.sort(moves, _f6)
		randomMove = JS.getp(battle.sample(moves), "id")
	if not (randomMove):
		return false
	battle.actions.useMove(randomMove, pokemon)

static func _mimic_onHit_49(battle, target = null, source = null):
	if ((((source.transformed) or (not (JS.truthy(target.lastMove))))) or (JS.truthy(JS.getp(target.volatiles, "substitute")))):
		return false
	if ((JS.truthy(JS.getp(JS.getp(target.lastMove, "flags"), "failmimic"))) or (JS.includes(source.moves, JS.getp(target.lastMove, "id")))):
		return false
	var mimicIndex = JS.index_of(source.moves, "mimic")
	if (mimicIndex < 0):
		return false
	var move = battle.dex.moves.get_(JS.getp(target.lastMove, "id"))
	JS.setp(source.moveSlots, mimicIndex, {"move": JS.getp(move, "name"), "id": JS.getp(move, "id"), "pp": JS.min_(5, JS.getp(move, "pp")), "maxpp": battle.calculatePP(move, (JS.getp(source.ppUps, mimicIndex) if JS.truthy(JS.getp(source.ppUps, mimicIndex)) else 0)), "disabled": false, "used": false, "virtual": true})
	battle.add("-activate", source, "move: Mimic", JS.getp(move, "name"))

static func _mirrormove_onHit_50(battle, pokemon = null):
	var lastAttackedBy = pokemon.getLastAttackedBy()
	if ((not (JS.truthy((null if JS.nullish(lastAttackedBy) else JS.getp(lastAttackedBy, "source").lastMove)))) or (not (JS.truthy(JS.getp(lastAttackedBy, "move"))))):
		return false
	var noMirror = ["acupressure", "aromatherapy", "assist", "chatter", "copycat", "counter", "curse", "doomdesire", "feint", "focuspunch", "futuresight", "gravity", "hail", "haze", "healbell", "helpinghand", "lightscreen", "luckychant", "magiccoat", "mefirst", "metronome", "mimic", "mirrorcoat", "mirrormove", "mist", "mudsport", "naturepower", "perishsong", "psychup", "raindance", "reflect", "roleplay", "safeguard", "sandstorm", "sketch", "sleeptalk", "snatch", "spikes", "spitup", "stealthrock", "struggle", "sunnyday", "tailwind", "toxicspikes", "transform", "watersport"]
	if ((JS.includes(noMirror, JS.getp(lastAttackedBy, "move"))) or (not (JS.getp(lastAttackedBy, "source").hasMove(JS.getp(lastAttackedBy, "move"))))):
		return false
	battle.actions.useMove(JS.getp(lastAttackedBy, "move"), pokemon)

static func _moonlight_onHit_51(battle, pokemon = null):
	if battle.field.isWeather(["sunnyday", "desolateland"]):
		battle.heal(JS.div((pokemon.maxhp * 2), 3))
	elif battle.field.isWeather(["raindance", "primordialsea", "sandstorm", "hail"]):
		battle.heal(JS.div(pokemon.baseMaxhp, 4))
	else:
		battle.heal(JS.div(pokemon.baseMaxhp, 2))

static func _morningsun_onHit_52(battle, pokemon = null):
	if battle.field.isWeather(["sunnyday", "desolateland"]):
		battle.heal(JS.div((pokemon.maxhp * 2), 3))
	elif battle.field.isWeather(["raindance", "primordialsea", "sandstorm", "hail"]):
		battle.heal(JS.div(pokemon.baseMaxhp, 4))
	else:
		battle.heal(JS.div(pokemon.baseMaxhp, 2))

static func _mudsport_onAnyBasePower_53(battle, basePower = null, user = null, target = null, move = null):
	if (JS.getp(move, "type") == "Electric"):
		battle.debug("Mud Sport weaken")
		return battle.chainModify(0.5)

static func _naturepower_onHit_54(battle, pokemon = null):
	battle.actions.useMove("triattack", pokemon)

static func _payback_basePowerCallback_55(battle, pokemon = null, target = null):
	if JS.truthy(battle.queue.willMove(target)):
		return 50
	battle.debug("BP doubled")
	return 100

static func _payday_onHit_56(battle):
	battle.add("-fieldactivate", "move: Pay Day")

static func _protect_onTryHit_57(battle, target = null, source = null, move = null):
	if battle.checkMoveBypassesProtect(move, source, target):
		return null
	battle.add("-activate", target, "Protect")
	var lockedmove = source.getVolatile("lockedmove")
	if JS.truthy(lockedmove):
		if (JS.to_num(JS.getp(JS.getp(source.volatiles, "lockedmove"), "trueDuration")) >= 2):
			JS.setp(JS.getp(source.volatiles, "lockedmove"), "duration", 2)
	return JS.NULL

static func _pursuit_onFoeBeforeSwitchOut_58(battle, pokemon = null):
	var source = JS.getp(battle.effectState, "source")
	battle.debug("Pursuit start")
	if ((((((((((JS.includes(["frz", "slp"], source.status)) or (((source.hasAbility("truant")) and (JS.truthy(JS.getp(source.volatiles, "truant"))))))) or (not (source.isAdjacent(pokemon))))) or (not (JS.truthy(source.hp))))) or (((JS.truthy(JS.getp(source.volatiles, "encore"))) and ((not JS.seq(JS.getp(JS.getp(source.volatiles, "encore"), "move"), "pursuit"))))))) or (not (battle.queue.cancelMove(source)))):
		return null
	if not (pokemon.pursuitActivated):
		battle.add("-activate", pokemon, "move: Pursuit")
		pokemon.pursuitActivated = true
	if ((source.canMegaEvo) or (source.canUltraBurst)):
		var _it1 = JS.iter(battle.queue.entries())
		var _i2 = 0
		while _i2 < _it1.size():
			var _t3 = _it1[_i2]
			var actionIndex = JS.getp(_t3, 0)
			var action = JS.getp(_t3, 1)
			_i2 += 1
			if ((JS.seq(JS.getp(action, "pokemon"), source)) and ((JS.getp(action, "choice") == "megaEvo"))):
				battle.actions.runMegaEvo(source)
				JS.splice(battle.queue.list, actionIndex, 1, [])
				break
	var move = battle.dex.getActiveMove("pursuit")
	source.deductPP(JS.getp(move, "id"))
	source.moveUsed(move, pokemon.position)
	if ((JS.truthy(battle.actions.useMove(move, source, {"target": pokemon, "sourceEffect": JS.getp(battle.effectState, "sourceEffect")}))) and (JS.getp(source.getItem(), "isChoice"))):
		source.addVolatile("choicelock")

static func _rapidspin_onHit_59(battle, pokemon = null):
	if pokemon.removeVolatile("leechseed"):
		battle.add("-end", pokemon, "Leech Seed", "[from] move: Rapid Spin", ("[of] " + JS.string(pokemon)))
	var sideConditions = ["spikes", "toxicspikes", "stealthrock", "stickyweb"]
	var _it1 = sideConditions
	var _i2 = 0
	while _i2 < _it1.size():
		var condition = _it1[_i2]
		_i2 += 1
		if pokemon.side.removeSideCondition(condition):
			battle.add("-sideend", pokemon.side, JS.getp(battle.dex.conditions.get_(condition), "name"), "[from] move: Rapid Spin", ("[of] " + JS.string(pokemon)))
	if JS.truthy(JS.getp(pokemon.volatiles, "partiallytrapped")):
		pokemon.removeVolatile("partiallytrapped")

static func _reflect_onAnyModifyDamagePhase1_60(battle, damage = null, source = null, target = null, move = null):
	if (((((not JS.seq(target, source))) and (JS.truthy(JS.call_method(JS.getp(battle.effectState, "target"), "hasAlly", [target]))))) and ((battle.getCategory(move) == "Physical"))):
		if ((not (JS.getp(target.getMoveHitData(move), "crit"))) and (not (JS.getp(move, "infiltrates")))):
			battle.debug("Reflect weaken")
			if (target.alliesAndSelf().size() > 1):
				return battle.chainModify(2, 3)
			return battle.chainModify(0.5)

static func _reversal_basePowerCallback_61(battle, pokemon = null):
	var ratio = JS.max_(JS.floor_(JS.div((pokemon.hp * 64), pokemon.maxhp)), 1)
	var bp = null
	if (ratio < 2):
		bp = 200
	elif (ratio < 6):
		bp = 150
	elif (ratio < 13):
		bp = 100
	elif (ratio < 22):
		bp = 80
	elif (ratio < 43):
		bp = 40
	else:
		bp = 20
	battle.debug(("BP: " + JS.string(bp)))
	return bp

static func _sketch_onHit_62(battle, target = null, source = null):
	if ((((source.transformed) or (not (JS.truthy(target.lastMove))))) or (JS.truthy(JS.getp(target.volatiles, "substitute")))):
		return false
	if ((JS.truthy(JS.getp(JS.getp(target.lastMove, "flags"), "nosketch"))) or (JS.includes(source.moves, JS.getp(target.lastMove, "id")))):
		return false
	var sketchIndex = JS.index_of(source.moves, "sketch")
	if (sketchIndex < 0):
		return false
	var move = battle.dex.moves.get_(JS.getp(target.lastMove, "id"))
	var sketchedMove = {"move": JS.getp(move, "name"), "id": JS.getp(move, "id"), "pp": JS.getp(move, "pp"), "maxpp": battle.calculatePP(move, (JS.getp(source.ppUps, sketchIndex) if JS.truthy(JS.getp(source.ppUps, sketchIndex)) else 0)), "disabled": false, "used": false}
	JS.setp(source.moveSlots, sketchIndex, sketchedMove)
	JS.setp(source.baseMoveSlots, sketchIndex, sketchedMove)
	battle.add("-activate", source, "move: Mimic", JS.getp(move, "name"))

static func _sleeptalk_onTryHit_63(battle, pokemon = null):
	return ((not (JS.truthy(JS.getp(pokemon.volatiles, "choicelock")))) and (not (JS.truthy(JS.getp(pokemon.volatiles, "encore")))))

static func _snatch_onAnyPrepareHit_64(battle, source = null, target = null, move = null):
	var snatchUser = JS.getp(battle.effectState, "source")
	if JS.truthy(JS.call_method(snatchUser, "isSkyDropped", [])):
		return null
	if ((((((not (JS.truthy(move))) or (JS.getp(move, "isZ")))) or (JS.getp(move, "isMax")))) or (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "snatch"))))):
		return null
	JS.call_method(snatchUser, "removeVolatile", ["snatch"])
	battle.add("-activate", snatchUser, "move: Snatch", ("[of] " + JS.string(source)))
	var ppDrop = battle.runEvent("DeductPP", source, snatchUser, JS.getp(battle.effectState, "sourceEffect"))
	var extraPP = (ppDrop if (not JS.seq(ppDrop, true)) else 0)
	if (JS.to_num(extraPP) > 0):
		JS.call_method(snatchUser, "deductPP", [JS.getp(JS.getp(battle.effectState, "sourceEffect"), "id"), extraPP])
	battle.actions.useMove(JS.getp(move, "id"), snatchUser)
	return JS.NULL

static func _spikes_onEntryHazard_65(battle, pokemon = null):
	if ((not (pokemon.isGrounded())) or (pokemon.hasItem("heavydutyboots"))):
		return null
	var damageAmounts = [0, 3, 4, 6]
	battle.damage(JS.div((JS.to_num(JS.getp(damageAmounts, JS.getp(battle.effectState, "layers"))) * pokemon.maxhp), 24))

static func _stealthrock_onEntryHazard_66(battle, pokemon = null):
	if pokemon.hasItem("heavydutyboots"):
		return null
	var typeMod = JS.call_fn(battle.clampIntRange, battle, [pokemon.runEffectiveness(battle.dex.getActiveMove("stealthrock")), -6, 6])
	battle.damage(JS.div((pokemon.maxhp * JS.num(pow(2, typeMod))), 8))

static func _struggle_onModifyMove_67(battle, move = null):
	JS.setp(move, "type", "???")

static func _substitute_onTryPrimaryHit_68(battle, target = null, source = null, move = null):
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
		target.removeVolatile("substitute")
		target.addVolatile("substitutebroken")
		if JS.truthy(JS.getp(target.volatiles, "substitutebroken")):
			JS.setp(JS.getp(target.volatiles, "substitutebroken"), "move", JS.getp(move, "id"))
	else:
		battle.add("-activate", target, "Substitute", "[damage]")
	if JS.getp(move, "ohko"):
		battle.add("-ohko")
	if JS.truthy(damage):
		battle.actions.applyRecoilDamage(damage, move, source)
	if JS.truthy(JS.getp(move, "drain")):
		battle.heal(JS.ceil_(JS.div((damage * JS.to_num(JS.getp(JS.getp(move, "drain"), 0))), JS.getp(JS.getp(move, "drain"), 1))), source, target, "drain")
	battle.runEvent("AfterSubDamage", target, source, move, damage)
	return battle.HIT_SUBSTITUTE

static func _suckerpunch_onTry_69(battle, source = null, target = null):
	var action = battle.queue.willMove(target)
	if (((((not JS.seq((null if JS.nullish(action) else JS.getp(action, "choice")), "move"))) or ((JS.getp(JS.getp(action, "move"), "category") == "Status")))) or (JS.truthy(JS.getp(target.volatiles, "mustrecharge")))):
		battle.add("-fail", source)
		return JS.NULL

static func _swallow_onTry_70(battle, source = null):
	return (not not (JS.truthy(JS.getp(source.volatiles, "stockpile"))))

static func _synthesis_onHit_71(battle, pokemon = null):
	if battle.field.isWeather(["sunnyday", "desolateland"]):
		battle.heal(JS.div((pokemon.maxhp * 2), 3))
	elif battle.field.isWeather(["raindance", "primordialsea", "sandstorm", "hail"]):
		battle.heal(JS.div(pokemon.baseMaxhp, 4))
	else:
		battle.heal(JS.div(pokemon.baseMaxhp, 2))

static func _tailwind_durationCallback_72(battle, target = null, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasAbility("persistent")):
		battle.add("-activate", source, "ability: Persistent", "[move] Tailwind")
		return 5
	return 3

static func _tailwind_onModifySpe_73(battle, spe = null):
	return (spe * 2)

static func _taunt_durationCallback_74(battle):
	return battle.random(3, 6)

static func _taunt_onStart_75(battle, target = null):
	battle.add("-start", target, "move: Taunt")

static func _taunt_onDisableMove_76(battle, pokemon = null):
	var _it1 = pokemon.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		if (JS.getp(battle.dex.moves.get_(JS.getp(moveSlot, "id")), "category") == "Status"):
			pokemon.disableMove(JS.getp(moveSlot, "id"))

static func _taunt_onBeforeMove_77(battle, attacker = null, defender = null, move = null):
	if (JS.getp(move, "category") == "Status"):
		battle.add("cant", attacker, "move: Taunt", move)
		return false

static func _toxicspikes_onEntryHazard_78(battle, pokemon = null):
	if not (pokemon.isGrounded()):
		return null
	if pokemon.hasType("Poison"):
		battle.add("-sideend", pokemon.side, "move: Toxic Spikes", ("[of] " + JS.string(pokemon)))
		pokemon.side.removeSideCondition("toxicspikes")
	elif ((((JS.truthy(JS.getp(pokemon.volatiles, "substitute"))) or (pokemon.hasType("Steel")))) or (pokemon.hasAbility("magicguard"))):
		pass
	elif (JS.to_num(JS.getp(battle.effectState, "layers")) >= 2):
		pokemon.trySetStatus("tox", JS.getp(pokemon.side.foe.active, 0))
	else:
		pokemon.trySetStatus("psn", JS.getp(pokemon.side.foe.active, 0))

static func _uproar_durationCallback_79(battle):
	return battle.random(3, 7)

static func _watersport_onAnyBasePower_80(battle, basePower = null, user = null, target = null, move = null):
	if (JS.getp(move, "type") == "Fire"):
		battle.debug("Water Sport weaken")
		return battle.chainModify(0.5)

static func _wish_onEnd_81(battle, target = null):
	if not (target.fainted):
		var source = JS.getp(battle.effectState, "source")
		var damage = battle.heal(JS.div(target.baseMaxhp, 2), target, target)
		if JS.truthy(damage):
			battle.add("-heal", target, target.getHealth, "[from] move: Wish", ("[wisher] " + JS.string(JS.getp(source, "name"))))

static func _wringout_basePowerCallback_82(battle, pokemon = null, target = null):
	var bp = (JS.floor_(JS.div((target.hp * 120), target.maxhp)) + 1)
	battle.debug(("BP for " + JS.string(target.hp) + "/" + JS.string(target.maxhp) + " HP: " + JS.string(bp)))
	return bp

