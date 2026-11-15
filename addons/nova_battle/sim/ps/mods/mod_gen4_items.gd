class_name PSModGen4Items
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen4/items.ts.

static var Items: Dictionary = {
	"adamantorb": {"inherit": true, "onBasePower": JSFunction.new(PSModGen4Items._adamantorb_onBasePower_1, true)},
	"bigroot": {"inherit": true, "onTryHeal": JSFunction.new(PSModGen4Items._bigroot_onTryHeal_2, true)},
	"blacksludge": {"inherit": true, "onResidualOrder": 10, "onResidualSubOrder": 4},
	"brightpowder": {"inherit": true, "onModifyAccuracyPriority": 5, "onModifyAccuracy": JSFunction.new(PSModGen4Items._brightpowder_onModifyAccuracy_3, true)},
	"choiceband": {"inherit": true, "onStart": null, "onModifyMove": null, "onAfterMove": JSFunction.new(PSModGen4Items._choiceband_onAfterMove_4, true)},
	"choicescarf": {"inherit": true, "onStart": null, "onModifyMove": null, "onAfterMove": JSFunction.new(PSModGen4Items._choicescarf_onAfterMove_5, true)},
	"choicespecs": {"inherit": true, "onStart": null, "onModifyMove": null, "onAfterMove": JSFunction.new(PSModGen4Items._choicespecs_onAfterMove_6, true)},
	"chopleberry": {"inherit": true, "onSourceModifyDamage": JSFunction.new(PSModGen4Items._chopleberry_onSourceModifyDamage_7, true)},
	"custapberry": {"inherit": true, "onFractionalPriority": null, "onBeforeTurn": JSFunction.new(PSModGen4Items._custapberry_onBeforeTurn_8, true), "onCustap": JSFunction.new(PSModGen4Items._custapberry_onCustap_9, true)},
	"deepseascale": {"inherit": true, "onModifySpD": JSFunction.new(PSModGen4Items._deepseascale_onModifySpD_10, true)},
	"deepseatooth": {"inherit": true, "onModifySpA": JSFunction.new(PSModGen4Items._deepseatooth_onModifySpA_11, true)},
	"dracoplate": {"inherit": true, "onTakeItem": true},
	"dreadplate": {"inherit": true, "onTakeItem": true},
	"earthplate": {"inherit": true, "onTakeItem": true},
	"fastball": {"inherit": true, "isNonstandard": JS.NULL},
	"fistplate": {"inherit": true, "onTakeItem": true},
	"flameorb": {"inherit": true, "onResidualOrder": 10, "onResidualSubOrder": 20},
	"flameplate": {"inherit": true, "onTakeItem": true},
	"focussash": {"inherit": true, "onDamage": null, "onTryHit": JSFunction.new(PSModGen4Items._focussash_onTryHit_12, true), "condition": {"duration": 1, "onDamage": JSFunction.new(PSModGen4Items._focussash_onDamage_13, true), "onAfterMoveSecondary": JSFunction.new(PSModGen4Items._focussash_onAfterMoveSecondary_14, true)}},
	"fullincense": {"inherit": true, "onFractionalPriorityPriority": 1, "onFractionalPriority": -0.2},
	"griseousorb": {"inherit": true, "onBasePower": JSFunction.new(PSModGen4Items._griseousorb_onBasePower_15, true), "onTakeItem": false, "onSetAbility": false},
	"heavyball": {"inherit": true, "isNonstandard": JS.NULL},
	"icicleplate": {"inherit": true, "onTakeItem": true},
	"insectplate": {"inherit": true, "onTakeItem": true},
	"ironball": {"inherit": true, "onEffectiveness": null},
	"ironplate": {"inherit": true, "onTakeItem": true},
	"kingsrock": {"inherit": true, "onModifyMove": JSFunction.new(PSModGen4Items._kingsrock_onModifyMove_16, true)},
	"laggingtail": {"inherit": true, "onFractionalPriorityPriority": 1, "onFractionalPriority": -0.2},
	"laxincense": {"inherit": true, "onModifyAccuracyPriority": 5, "onModifyAccuracy": JSFunction.new(PSModGen4Items._laxincense_onModifyAccuracy_17, true)},
	"leftovers": {"inherit": true, "onResidualOrder": 10, "onResidualSubOrder": 4},
	"levelball": {"inherit": true, "isNonstandard": JS.NULL},
	"lifeorb": {"inherit": true, "onModifyDamage": null, "onAfterMoveSecondarySelf": null, "onBasePower": JSFunction.new(PSModGen4Items._lifeorb_onBasePower_18, true), "onModifyDamagePhase2": JSFunction.new(PSModGen4Items._lifeorb_onModifyDamagePhase2_19, true), "condition": {"duration": 1, "onAfterMoveSecondarySelf": JSFunction.new(PSModGen4Items._lifeorb_onAfterMoveSecondarySelf_20, true)}},
	"lightball": {"inherit": true, "onModifyAtk": null, "onModifySpA": null, "onBasePower": JSFunction.new(PSModGen4Items._lightball_onBasePower_21, true)},
	"loveball": {"inherit": true, "isNonstandard": JS.NULL},
	"luckypunch": {"inherit": true, "onModifyCritRatio": JSFunction.new(PSModGen4Items._luckypunch_onModifyCritRatio_22, true)},
	"lureball": {"inherit": true, "isNonstandard": JS.NULL},
	"lustrousorb": {"inherit": true, "onBasePower": JSFunction.new(PSModGen4Items._lustrousorb_onBasePower_23, true)},
	"meadowplate": {"inherit": true, "onTakeItem": true},
	"mentalherb": {"inherit": true, "fling": {"basePower": 10, "effect": JSFunction.new(PSModGen4Items._mentalherb_effect_24, true)}, "onUpdate": JSFunction.new(PSModGen4Items._mentalherb_onUpdate_25, true)},
	"metronome": {"inherit": true, "condition": {"inherit": true, "onTryMove": JSFunction.new(PSModGen4Items._metronome_onTryMove_26, true), "onModifyDamage": null, "onModifyDamagePhase2": JSFunction.new(PSModGen4Items._metronome_onModifyDamagePhase2_27, true)}},
	"micleberry": {"inherit": true, "condition": {"inherit": true, "onSourceModifyAccuracyPriority": 3, "onSourceModifyAccuracy": JSFunction.new(PSModGen4Items._micleberry_onSourceModifyAccuracy_28, true)}},
	"mindplate": {"inherit": true, "onTakeItem": true},
	"moonball": {"inherit": true, "isNonstandard": JS.NULL},
	"quickclaw": {"inherit": true, "onFractionalPriority": null, "onBeforeTurn": JSFunction.new(PSModGen4Items._quickclaw_onBeforeTurn_29, true), "onCustap": JSFunction.new(PSModGen4Items._quickclaw_onCustap_30, true)},
	"quickpowder": {"inherit": true, "onModifySpe": JSFunction.new(PSModGen4Items._quickpowder_onModifySpe_31, true)},
	"razorfang": {"inherit": true, "onModifyMove": JSFunction.new(PSModGen4Items._razorfang_onModifyMove_32, true)},
	"skyplate": {"inherit": true, "onTakeItem": true},
	"splashplate": {"inherit": true, "onTakeItem": true},
	"spookyplate": {"inherit": true, "onTakeItem": true},
	"sportball": {"inherit": true, "isNonstandard": JS.NULL},
	"stick": {"inherit": true, "onModifyCritRatio": JSFunction.new(PSModGen4Items._stick_onModifyCritRatio_33, true)},
	"stickybarb": {"inherit": true, "onResidualOrder": 10, "onResidualSubOrder": 20},
	"stoneplate": {"inherit": true, "onTakeItem": true},
	"thickclub": {"inherit": true, "onModifyAtk": JSFunction.new(PSModGen4Items._thickclub_onModifyAtk_34, true)},
	"toxicorb": {"inherit": true, "onResidualOrder": 10, "onResidualSubOrder": 20},
	"toxicplate": {"inherit": true, "onTakeItem": true},
	"whiteherb": {"inherit": true, "onAnySwitchInPriority": null},
	"widelens": {"inherit": true, "onSourceModifyAccuracyPriority": 4, "onSourceModifyAccuracy": JSFunction.new(PSModGen4Items._widelens_onSourceModifyAccuracy_35, true)},
	"zapplate": {"inherit": true, "onTakeItem": true},
	"zoomlens": {"inherit": true, "onSourceModifyAccuracyPriority": 4, "onSourceModifyAccuracy": JSFunction.new(PSModGen4Items._zoomlens_onSourceModifyAccuracy_36, true)},
}

static func _adamantorb_onBasePower_1(battle, basePower = null, user = null, target = null, move = null):
	if ((((JS.truthy(move)) and ((JS.getp(user.species, "name") == "Dialga")))) and ((((JS.getp(move, "type") == "Steel")) or ((JS.getp(move, "type") == "Dragon"))))):
		return battle.chainModify(1.2)

static func _bigroot_onTryHeal_2(battle, damage = null, target = null, source = null, effect = null):
	var heals = ["drain", "leechseed", "ingrain", "aquaring"]
	if JS.includes(heals, JS.getp(effect, "id")):
		return JS.floor_((damage * 1.3))

static func _brightpowder_onModifyAccuracy_3(battle, accuracy = null):
	if (not (JS.type_of(accuracy) == "number")):
		return null
	battle.debug("brightpowder - decreasing accuracy")
	return (accuracy * 0.9)

static func _choiceband_onAfterMove_4(battle, pokemon = null):
	pokemon.addVolatile("choicelock")

static func _choicescarf_onAfterMove_5(battle, pokemon = null):
	pokemon.addVolatile("choicelock")

static func _choicespecs_onAfterMove_6(battle, pokemon = null):
	pokemon.addVolatile("choicelock")

static func _chopleberry_onSourceModifyDamage_7(battle, damage = null, source = null, target = null, move = null):
	if JS.getp(move, "causedCrashDamage"):
		return damage
	if (((JS.getp(move, "type") == "Fighting")) and ((JS.to_num(JS.getp(target.getMoveHitData(move), "typeMod")) > 0))):
		var hitSub = ((JS.truthy(JS.getp(target.volatiles, "substitute"))) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "bypasssub")))))
		if hitSub:
			return null
		if target.eatItem():
			battle.debug("-50% reduction")
			battle.add("-enditem", target, battle.effect, "[weaken]")
			return battle.chainModify(0.5)

static func _custapberry_onBeforeTurn_8(battle, pokemon = null):
	if (((JS.to_num(pokemon.hp) <= JS.div(pokemon.maxhp, 4))) or ((((JS.to_num(pokemon.hp) <= JS.div(pokemon.maxhp, 2))) and (JS.seq(pokemon.ability, "gluttony"))))):
		var action = battle.queue.willMove(pokemon)
		if not (JS.truthy(action)):
			return null
		var _f1 = func(a = null):
			return (((((JS.getp(a, "choice") == "move")) and (JS.truthy(JS.getp(a, "move"))))) and ((not JS.seq(JS.getp(a, "pokemon"), pokemon))))
		var otherAction = JS.find(battle.queue.list, _f1)
		if not (JS.truthy(otherAction)):
			return null
		battle.queue.insertChoice({"choice": "event", "event": "Custap", "priority": (JS.getp(action, "priority") + 0.1), "pokemon": JS.getp(action, "pokemon"), "move": JS.getp(action, "move"), "targetLoc": JS.getp(action, "targetLoc")})

static func _custapberry_onCustap_9(battle, pokemon = null):
	var action = battle.queue.willMove(pokemon)
	battle.debug(("custap action: " + JS.string((null if JS.nullish(action) else JS.getp(action, "moveid")))))
	if ((JS.truthy(action)) and (pokemon.eatItem())):
		battle.queue.cancelAction(pokemon)
		battle.add("-activate", pokemon, "item: Custap Berry", "[consumed]")
		battle.runAction(action)

static func _deepseascale_onModifySpD_10(battle, spd = null, pokemon = null):
	if (JS.getp(pokemon.species, "name") == "Clamperl"):
		return battle.chainModify(2)

static func _deepseatooth_onModifySpA_11(battle, spa = null, pokemon = null):
	if (JS.getp(pokemon.species, "name") == "Clamperl"):
		return battle.chainModify(2)

static func _focussash_onTryHit_12(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and (JS.seq(target.hp, target.maxhp))):
		target.addVolatile("focussash")

static func _focussash_onDamage_13(battle, damage = null, target = null, source = null, effect = null):
	if ((((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Move")) and ((damage >= JS.to_num(target.hp)))):
		JS.setp(battle.effectState, "activated", true)
		return (target.hp - 1)

static func _focussash_onAfterMoveSecondary_14(battle, target = null):
	if JS.truthy(JS.getp(battle.effectState, "activated")):
		target.useItem()
	target.removeVolatile("focussash")

static func _griseousorb_onBasePower_15(battle, basePower = null, user = null, target = null, move = null):
	if ((JS.seq(JS.getp(user.species, "num"), 487)) and ((((JS.getp(move, "type") == "Ghost")) or ((JS.getp(move, "type") == "Dragon"))))):
		return battle.chainModify(1.2)

static func _kingsrock_onModifyMove_16(battle, move = null):
	var affectedByKingsRock = ["aerialace", "aeroblast", "aircutter", "airslash", "aquajet", "aquatail", "armthrust", "assurance", "attackorder", "aurasphere", "avalanche", "barrage", "beatup", "bide", "bind", "blastburn", "bonerush", "bonemerang", "bounce", "bravebird", "brickbreak", "brine", "bugbite", "bulletpunch", "bulletseed", "chargebeam", "clamp", "closecombat", "cometpunch", "crabhammer", "crosschop", "crosspoison", "crushgrip", "cut", "darkpulse", "dig", "discharge", "dive", "doublehit", "doublekick", "doubleslap", "doubleedge", "dracometeor", "dragonbreath", "dragonclaw", "dragonpulse", "dragonrage", "dragonrush", "drainpunch", "drillpeck", "earthpower", "earthquake", "eggbomb", "endeavor", "eruption", "explosion", "extremespeed", "falseswipe", "feintattack", "firefang", "firespin", "flail", "flashcannon", "fly", "forcepalm", "frenzyplant", "frustration", "furyattack", "furycutter", "furyswipes", "gigaimpact", "grassknot", "gunkshot", "gust", "gyroball", "hammerarm", "headsmash", "hiddenpower", "highjumpkick", "hornattack", "hydrocannon", "hydropump", "hyperbeam", "iceball", "icefang", "iceshard", "iciclespear", "ironhead", "judgment", "jumpkick", "karatechop", "lastresort", "lavaplume", "leafblade", "leafstorm", "lowkick", "machpunch", "magicalleaf", "magmastorm", "magnetbomb", "magnitude", "megakick", "megapunch", "megahorn", "meteormash", "mirrorshot", "mudbomb", "mudshot", "muddywater", "nightshade", "nightslash", "ominouswind", "outrage", "overheat", "payday", "payback", "peck", "petaldance", "pinmissile", "pluck", "poisonjab", "poisontail", "pound", "powergem", "powerwhip", "psychoboost", "psychocut", "psywave", "punishment", "quickattack", "rage", "rapidspin", "razorleaf", "razorwind", "return", "revenge", "reversal", "roaroftime", "rockblast", "rockclimb", "rockthrow", "rockwrecker", "rollingkick", "rollout", "sandtomb", "scratch", "seedbomb", "seedflare", "seismictoss", "selfdestruct", "shadowclaw", "shadowforce", "shadowpunch", "shadowsneak", "shockwave", "signalbeam", "silverwind", "skullbash", "skyattack", "skyuppercut", "slam", "slash", "snore", "solarbeam", "sonicboom", "spacialrend", "spikecannon", "spitup", "steelwing", "stoneedge", "strength", "struggle", "submission", "suckerpunch", "surf", "swift", "tackle", "takedown", "thrash", "thunderfang", "triplekick", "trumpcard", "twister", "uturn", "uproar", "vacuumwave", "visegrip", "vinewhip", "vitalthrow", "volttackle", "wakeupslap", "watergun", "waterpulse", "waterfall", "weatherball", "whirlpool", "wingattack", "woodhammer", "wrap", "wringout", "xscissor", "zenheadbutt"]
	if JS.includes(affectedByKingsRock, JS.getp(move, "id")):
		if not (JS.truthy(JS.getp(move, "secondaries"))):
			JS.setp(move, "secondaries", [])
		JS.getp(move, "secondaries").append({"chance": 10, "volatileStatus": "flinch"})

static func _laxincense_onModifyAccuracy_17(battle, accuracy = null):
	if (not (JS.type_of(accuracy) == "number")):
		return null
	battle.debug("lax incense - decreasing accuracy")
	return (accuracy * 0.9)

static func _lifeorb_onBasePower_18(battle, basePower = null, user = null, target = null):
	if not (JS.truthy(JS.getp(target.volatiles, "substitute"))):
		user.addVolatile("lifeorb")
	return basePower

static func _lifeorb_onModifyDamagePhase2_19(battle, damage = null, source = null, target = null, move = null):
	if not (JS.truthy(JS.getp(JS.getp(move, "flags"), "futuremove"))):
		return (damage * 1.3)

static func _lifeorb_onAfterMoveSecondarySelf_20(battle, source = null, target = null, move = null):
	if ((((null if JS.nullish(move) else JS.getp(move, "effectType")) == "Move")) and (JS.truthy((null if JS.nullish(source) else JS.getp(source.volatiles, "lifeorb"))))):
		battle.damage(JS.div(source.baseMaxhp, 10), source, source, battle.dex.items.get_("lifeorb"))
		source.removeVolatile("lifeorb")

static func _lightball_onBasePower_21(battle, basePower = null, pokemon = null):
	if (JS.getp(pokemon.species, "name") == "Pikachu"):
		return battle.chainModify(2)

static func _luckypunch_onModifyCritRatio_22(battle, critRatio = null, user = null):
	if (JS.getp(user.species, "name") == "Chansey"):
		return (critRatio + 2)

static func _lustrousorb_onBasePower_23(battle, basePower = null, user = null, target = null, move = null):
	if ((((JS.truthy(move)) and ((JS.getp(user.species, "name") == "Palkia")))) and ((((JS.getp(move, "type") == "Water")) or ((JS.getp(move, "type") == "Dragon"))))):
		return battle.chainModify(1.2)

static func _mentalherb_effect_24(battle, pokemon = null):
	if pokemon.removeVolatile("attract"):
		battle.add("-end", pokemon, "move: Attract", "[from] item: Mental Herb")

static func _mentalherb_onUpdate_25(battle, pokemon = null):
	if ((JS.truthy(JS.getp(pokemon.volatiles, "attract"))) and (pokemon.useItem())):
		pokemon.removeVolatile("attract")
		battle.add("-end", pokemon, "move: Attract", "[from] item: Mental Herb")

static func _metronome_onTryMove_26(battle, pokemon = null, target = null, move = null):
	if not (pokemon.hasItem("metronome")):
		pokemon.removeVolatile("metronome")
		return null
	if ((JS.seq(JS.getp(battle.effectState, "lastMove"), JS.getp(move, "id"))) and (pokemon.moveLastTurnResult)):
		JS.setp(battle.effectState, "numConsecutive", JS.to_num(JS.getp(battle.effectState, "numConsecutive")) + 1)
	else:
		JS.setp(battle.effectState, "numConsecutive", 0)
	JS.setp(battle.effectState, "lastMove", JS.getp(move, "id"))

static func _metronome_onModifyDamagePhase2_27(battle, damage = null, source = null, target = null, move = null):
	return (damage * ((1 + (JS.div(JS.getp(battle.effectState, "numConsecutive"), 10)))))

static func _micleberry_onSourceModifyAccuracy_28(battle, accuracy = null, target = null, source = null):
	battle.add("-enditem", source, "Micle Berry")
	source.removeVolatile("micleberry")
	if (JS.type_of(accuracy) == "number"):
		return (accuracy * 1.2)

static func _quickclaw_onBeforeTurn_29(battle, pokemon = null):
	if battle.randomChance(1, 5):
		var action = battle.queue.willMove(pokemon)
		if not (JS.truthy(action)):
			return null
		var _f1 = func(a = null):
			return (((((JS.getp(a, "choice") == "move")) and (JS.truthy(JS.getp(a, "move"))))) and ((not JS.seq(JS.getp(a, "pokemon"), pokemon))))
		var otherAction = JS.find(battle.queue.list, _f1)
		if not (JS.truthy(otherAction)):
			return null
		battle.queue.insertChoice({"choice": "event", "event": "Custap", "priority": (JS.getp(action, "priority") + 0.1), "pokemon": JS.getp(action, "pokemon"), "move": JS.getp(action, "move"), "targetLoc": JS.getp(action, "targetLoc")})

static func _quickclaw_onCustap_30(battle, pokemon = null):
	var action = battle.queue.willMove(pokemon)
	if JS.truthy(action):
		battle.queue.cancelAction(pokemon)
		battle.add("-activate", pokemon, "item: Quick Claw")
		battle.runAction(action)

static func _quickpowder_onModifySpe_31(battle, spe = null, pokemon = null):
	if (JS.getp(pokemon.species, "name") == "Ditto"):
		return battle.chainModify(2)

static func _razorfang_onModifyMove_32(battle, move = null):
	var affectedByRazorFang = ["aerialace", "aeroblast", "aircutter", "airslash", "aquajet", "aquatail", "armthrust", "assurance", "attackorder", "aurasphere", "avalanche", "barrage", "beatup", "bide", "bind", "blastburn", "bonerush", "bonemerang", "bounce", "bravebird", "brickbreak", "brine", "bugbite", "bulletpunch", "bulletseed", "chargebeam", "clamp", "closecombat", "cometpunch", "crabhammer", "crosschop", "crosspoison", "crushgrip", "cut", "darkpulse", "dig", "discharge", "dive", "doublehit", "doublekick", "doubleslap", "doubleedge", "dracometeor", "dragonbreath", "dragonclaw", "dragonpulse", "dragonrage", "dragonrush", "drainpunch", "drillpeck", "earthpower", "earthquake", "eggbomb", "endeavor", "eruption", "explosion", "extremespeed", "falseswipe", "feintattack", "firefang", "firespin", "flail", "flashcannon", "fly", "forcepalm", "frenzyplant", "frustration", "furyattack", "furycutter", "furyswipes", "gigaimpact", "grassknot", "gunkshot", "gust", "gyroball", "hammerarm", "headsmash", "hiddenpower", "highjumpkick", "hornattack", "hydrocannon", "hydropump", "hyperbeam", "iceball", "icefang", "iceshard", "iciclespear", "ironhead", "judgment", "jumpkick", "karatechop", "lastresort", "lavaplume", "leafblade", "leafstorm", "lowkick", "machpunch", "magicalleaf", "magmastorm", "magnetbomb", "magnitude", "megakick", "megapunch", "megahorn", "meteormash", "mirrorshot", "mudbomb", "mudshot", "muddywater", "nightshade", "nightslash", "ominouswind", "outrage", "overheat", "payday", "payback", "peck", "petaldance", "pinmissile", "pluck", "poisonjab", "poisontail", "pound", "powergem", "powerwhip", "psychoboost", "psychocut", "psywave", "punishment", "quickattack", "rage", "rapidspin", "razorleaf", "razorwind", "return", "revenge", "reversal", "roaroftime", "rockblast", "rockclimb", "rockthrow", "rockwrecker", "rollingkick", "rollout", "sandtomb", "scratch", "seedbomb", "seedflare", "seismictoss", "selfdestruct", "shadowclaw", "shadowforce", "shadowpunch", "shadowsneak", "shockwave", "signalbeam", "silverwind", "skullbash", "skyattack", "skyuppercut", "slam", "slash", "snore", "solarbeam", "sonicboom", "spacialrend", "spikecannon", "spitup", "steelwing", "stoneedge", "strength", "struggle", "submission", "suckerpunch", "surf", "swift", "tackle", "takedown", "thrash", "thunderfang", "triplekick", "trumpcard", "twister", "uturn", "uproar", "vacuumwave", "visegrip", "vinewhip", "vitalthrow", "volttackle", "wakeupslap", "watergun", "waterpulse", "waterfall", "weatherball", "whirlpool", "wingattack", "woodhammer", "wrap", "wringout", "xscissor", "zenheadbutt"]
	if JS.includes(affectedByRazorFang, JS.getp(move, "id")):
		if not (JS.truthy(JS.getp(move, "secondaries"))):
			JS.setp(move, "secondaries", [])
		JS.getp(move, "secondaries").append({"chance": 10, "volatileStatus": "flinch"})

static func _stick_onModifyCritRatio_33(battle, critRatio = null, user = null):
	if JS.seq(JS.getp(user.species, "id"), "farfetchd"):
		return (critRatio + 2)

static func _thickclub_onModifyAtk_34(battle, atk = null, pokemon = null):
	if (((JS.getp(pokemon.species, "name") == "Cubone")) or ((JS.getp(pokemon.species, "name") == "Marowak"))):
		return battle.chainModify(2)

static func _widelens_onSourceModifyAccuracy_35(battle, accuracy = null):
	if (JS.type_of(accuracy) == "number"):
		return (accuracy * 1.1)

static func _zoomlens_onSourceModifyAccuracy_36(battle, accuracy = null, target = null):
	if (((JS.type_of(accuracy) == "number")) and (not (JS.truthy(battle.queue.willMove(target))))):
		battle.debug("Zoom Lens boosting accuracy")
		return (accuracy * 1.2)

