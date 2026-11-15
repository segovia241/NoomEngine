class_name PSModGen3Moves
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen3/moves.ts.

static var Moves: Dictionary = {
	"absorb": {"inherit": true, "pp": 20},
	"acid": {"inherit": true, "secondary": {"chance": 10, "boosts": {"def": -1}}},
	"ancientpower": {"inherit": true, "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1}},
	"assist": {"inherit": true, "flags": {"metronome": 1, "noassist": 1, "nosleeptalk": 1}},
	"astonish": {"inherit": true, "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1, "minimize": 1}},
	"beatup": {"inherit": true, "onModifyMove": JSFunction.new(PSModGen3Moves._beatup_onModifyMove_1, true), "condition": {"duration": 1, "onModifySpAPriority": -101, "onModifySpA": JSFunction.new(PSModGen3Moves._beatup_onModifySpA_2, true), "onFoeModifySpDPriority": -101, "onFoeModifySpD": JSFunction.new(PSModGen3Moves._beatup_onFoeModifySpD_3, true)}},
	"bide": {"inherit": true, "accuracy": 100, "priority": 0, "condition": {"inherit": true, "onAfterSetStatus": null, "onBeforeMove": JSFunction.new(PSModGen3Moves._bide_onBeforeMove_4, true)}},
	"blizzard": {"inherit": true, "onModifyMove": null},
	"brickbreak": {"inherit": true, "onTryHit": JSFunction.new(PSModGen3Moves._brickbreak_onTryHit_5, true)},
	"charge": {"inherit": true, "boosts": null},
	"conversion": {"inherit": true, "onHit": JSFunction.new(PSModGen3Moves._conversion_onHit_6, true)},
	"conversion2": {"inherit": true, "onHit": JSFunction.new(PSModGen3Moves._conversion2_onHit_7, true)},
	"counter": {"inherit": true, "condition": {"inherit": true, "onRedirectTarget": JSFunction.new(PSModGen3Moves._counter_onRedirectTarget_8, true), "onDamagingHit": null, "onDamagePriority": -101, "onDamage": JSFunction.new(PSModGen3Moves._counter_onDamage_9, true)}},
	"covet": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "noassist": 1}},
	"crunch": {"inherit": true, "secondary": {"chance": 20, "boosts": {"spd": -1}}},
	"dig": {"inherit": true, "basePower": 60},
	"disable": {"inherit": true, "accuracy": 55, "flags": {"protect": 1, "mirror": 1, "bypasssub": 1, "metronome": 1}, "condition": {"inherit": true, "durationCallback": JSFunction.new(PSModGen3Moves._disable_durationCallback_10, true), "onResidualOrder": null, "onResidualSubOrder": null}},
	"dive": {"inherit": true, "basePower": 60},
	"doomdesire": {"inherit": true, "onTry": JSFunction.new(PSModGen3Moves._doomdesire_onTry_11, true)},
	"encore": {"inherit": true, "volatileStatus": "encore", "condition": {"inherit": true, "durationCallback": JSFunction.new(PSModGen3Moves._encore_durationCallback_12, true)}},
	"extrasensory": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "metronome": 1, "minimize": 1}},
	"fakeout": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "metronome": 1}},
	"feintattack": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "metronome": 1}},
	"flail": {"inherit": true, "basePowerCallback": JSFunction.new(PSModGen3Moves._flail_basePowerCallback_13, true)},
	"flash": {"inherit": true, "accuracy": 70},
	"fly": {"inherit": true, "basePower": 70},
	"followme": {"inherit": true, "volatileStatus": null, "slotCondition": "followme", "condition": {"inherit": true, "onStart": JSFunction.new(PSModGen3Moves._followme_onStart_14, true), "onFoeRedirectTarget": JSFunction.new(PSModGen3Moves._followme_onFoeRedirectTarget_15, true)}},
	"foresight": {"inherit": true, "accuracy": 100},
	"furycutter": {"inherit": true, "onHit": JSFunction.new(PSModGen3Moves._furycutter_onHit_16, true)},
	"gigadrain": {"inherit": true, "pp": 5},
	"glare": {"inherit": true, "ignoreImmunity": false},
	"haze": {"inherit": true, "onHitField": JSFunction.new(PSModGen3Moves._haze_onHitField_17, true)},
	"hiddenpower": {"inherit": true, "category": "Physical", "onModifyMove": JSFunction.new(PSModGen3Moves._hiddenpower_onModifyMove_18, true)},
	"highjumpkick": {"inherit": true, "basePower": 85, "onMoveFail": JSFunction.new(PSModGen3Moves._highjumpkick_onMoveFail_19, true)},
	"hypnosis": {"inherit": true, "accuracy": 60},
	"jumpkick": {"inherit": true, "basePower": 70, "onMoveFail": JSFunction.new(PSModGen3Moves._jumpkick_onMoveFail_20, true)},
	"leafblade": {"inherit": true, "basePower": 70},
	"lockon": {"inherit": true, "accuracy": 100},
	"megadrain": {"inherit": true, "pp": 10},
	"memento": {"inherit": true, "accuracy": true},
	"mindreader": {"inherit": true, "accuracy": 100},
	"mimic": {"inherit": true, "flags": {"protect": 1, "bypasssub": 1, "allyanim": 1, "failencore": 1, "noassist": 1, "failmimic": 1}},
	"mirrorcoat": {"inherit": true, "condition": {"inherit": true, "onRedirectTarget": JSFunction.new(PSModGen3Moves._mirrorcoat_onRedirectTarget_21, true), "onDamagingHit": null, "onDamagePriority": -101, "onDamage": JSFunction.new(PSModGen3Moves._mirrorcoat_onDamage_22, true)}},
	"mirrormove": {"inherit": true, "flags": {"metronome": 1, "failencore": 1, "nosleeptalk": 1, "noassist": 1}, "onTryHit": null, "onHit": JSFunction.new(PSModGen3Moves._mirrormove_onHit_23, true), "target": "self"},
	"naturepower": {"inherit": true, "accuracy": 95, "onHit": JSFunction.new(PSModGen3Moves._naturepower_onHit_24, true)},
	"needlearm": {"inherit": true, "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1, "minimize": 1}},
	"nightmare": {"inherit": true, "accuracy": true},
	"odorsleuth": {"inherit": true, "accuracy": 100},
	"outrage": {"inherit": true, "basePower": 90},
	"overheat": {"inherit": true, "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1}},
	"petaldance": {"inherit": true, "basePower": 70},
	"pursuit": {"inherit": true, "beforeTurnCallback": JSFunction.new(PSModGen3Moves._pursuit_beforeTurnCallback_25, true), "condition": {"inherit": true, "onFoeBeforeSwitchOut": JSFunction.new(PSModGen3Moves._pursuit_onFoeBeforeSwitchOut_26, true)}},
	"recover": {"inherit": true, "pp": 20},
	"reversal": {"inherit": true, "basePowerCallback": JSFunction.new(PSModGen3Moves._reversal_basePowerCallback_27, true)},
	"rocksmash": {"inherit": true, "basePower": 20},
	"sketch": {"inherit": true, "flags": {"bypasssub": 1, "failencore": 1, "noassist": 1, "failmimic": 1, "nosketch": 1}},
	"sleeptalk": {"inherit": true, "onHit": JSFunction.new(PSModGen3Moves._sleeptalk_onHit_28, true)},
	"spite": {"inherit": true, "onHit": JSFunction.new(PSModGen3Moves._spite_onHit_29, true)},
	"stockpile": {"inherit": true, "pp": 10, "condition": {"noCopy": true, "onStart": JSFunction.new(PSModGen3Moves._stockpile_onStart_30, true), "onRestart": JSFunction.new(PSModGen3Moves._stockpile_onRestart_31, true), "onEnd": JSFunction.new(PSModGen3Moves._stockpile_onEnd_32, true)}},
	"struggle": {"inherit": true, "flags": {"contact": 1, "protect": 1, "noassist": 1, "failencore": 1, "failmimic": 1, "nosketch": 1}, "accuracy": 100, "recoil": [1, 4], "struggleRecoil": false},
	"surf": {"inherit": true, "target": "allAdjacentFoes"},
	"taunt": {"inherit": true, "flags": {"protect": 1, "bypasssub": 1, "metronome": 1}, "condition": {"inherit": true, "duration": 2, "durationCallback": null, "onEnd": JSFunction.new(PSModGen3Moves._taunt_onEnd_33, true), "onBeforeMovePriority": null}},
	"teeterdance": {"inherit": true, "flags": {"protect": 1, "metronome": 1}},
	"tickle": {"inherit": true, "flags": {"protect": 1, "reflectable": 1, "mirror": 1, "bypasssub": 1, "metronome": 1}},
	"uproar": {"inherit": true, "condition": {"inherit": true, "durationCallback": JSFunction.new(PSModGen3Moves._uproar_durationCallback_34, true)}},
	"vinewhip": {"inherit": true, "pp": 10},
	"volttackle": {"inherit": true, "secondary": null},
	"waterfall": {"inherit": true, "secondary": null},
	"weatherball": {"inherit": true, "onModifyMove": JSFunction.new(PSModGen3Moves._weatherball_onModifyMove_35, true)},
	"zapcannon": {"inherit": true, "basePower": 100},
}

static func _beatup_onModifyMove_1(battle, move = null, pokemon = null):
	pokemon.addVolatile("beatup")
	JS.setp(move, "type", "???")
	JS.setp(move, "category", "Special")
	var _f1 = func(ally = null):
		return ((not (ally.fainted)) and (not (JS.truthy(ally.status))))
	JS.setp(move, "allies", JS.filter(pokemon.side.pokemon, _f1))
	JS.setp(move, "multihit", JS.getp(move, "allies").size())

static func _beatup_onModifySpA_2(battle, atk = null, pokemon = null, defender = null, move = null):
	if not (JS.call_method(battle.ruleTable, "has", ["beatupnicknamesmod"])):
		battle.add("-activate", pokemon, "move: Beat Up", ("[of] " + JS.getp(JS.getp(move, "allies"), 0).name))
	JS.setp(battle.event, "modifier", 1)
	return JS.getp(JS.getp(battle.dex.species.get_(JS.getp(JS.getp(move, "allies").pop_front().set_, "species")), "baseStats"), "atk")

static func _beatup_onFoeModifySpD_3(battle, def = null, pokemon = null):
	JS.setp(battle.event, "modifier", 1)
	return JS.getp(JS.getp(battle.dex.species.get_(JS.getp(pokemon.set_, "species")), "baseStats"), "def")

static func _bide_onBeforeMove_4(battle, pokemon = null, target = null, move = null):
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
		var moveData = {"id": "bide", "name": "Bide", "accuracy": 100, "damage": (JS.to_num(JS.getp(battle.effectState, "totalDamage")) * 2), "category": "Physical", "priority": 0, "flags": {"contact": 1, "protect": 1}, "effectType": "Move", "type": "Normal"}
		battle.actions.tryMoveHit(target, pokemon, moveData)
		pokemon.removeVolatile("bide")
		return false
	battle.add("-activate", pokemon, "move: Bide")

static func _brickbreak_onTryHit_5(battle, target = null, source = null):
	var foe = source.side.foe
	foe.removeSideCondition("reflect")
	foe.removeSideCondition("lightscreen")

static func _conversion_onHit_6(battle, target = null):
	var _f1 = func(moveSlot = null):
		var move = battle.dex.moves.get_(JS.getp(moveSlot, "id"))
		if (((not JS.seq(JS.getp(move, "id"), "curse"))) and (not (target.hasType(JS.getp(move, "type"))))):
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

static func _conversion2_onHit_7(battle, target = null, source = null):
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
		var typeCheck = JS.getp(JS.getp(battle.dex.types.get_(typeName), "damageTaken"), attackType)
		if ((JS.seq(typeCheck, 2)) or (JS.seq(typeCheck, 3))):
			possibleTypes.append(typeName)
	if not (JS.truthy(possibleTypes.size())):
		return false
	var randomType = battle.sample(possibleTypes)
	if not (source.setType(randomType)):
		return false
	battle.add("-start", source, "typechange", randomType)

static func _counter_onRedirectTarget_8(battle, target = null, source = null, source2 = null):
	if (((not JS.seq(source, JS.getp(battle.effectState, "target")))) or (not (JS.truthy(JS.getp(battle.effectState, "slot"))))):
		return null
	return battle.getAtSlot(JS.getp(battle.effectState, "slot"))

static func _counter_onDamage_9(battle, damage = null, target = null, source = null, effect = null):
	if (((((JS.getp(effect, "effectType") == "Move")) and (not (source.isAlly(target))))) and ((((JS.getp(effect, "category") == "Physical")) or (JS.seq(JS.getp(effect, "id"), "hiddenpower"))))):
		JS.setp(battle.effectState, "slot", source.getSlot())
		JS.setp(battle.effectState, "damage", (2 * damage))

static func _disable_durationCallback_10(battle):
	return battle.random(2, 6)

static func _doomdesire_onTry_11(battle, source = null, target = null):
	if not (JS.truthy(target.side.addSlotCondition(target, "futuremove"))):
		return false
	var moveData = {"name": "Doom Desire", "basePower": 120, "category": "Physical", "flags": {"metronome": 1, "futuremove": 1}, "willCrit": false, "type": "???"}
	var damage = battle.actions.getDamage(source, target, moveData, true)
	JS.assign(JS.getp(JS.getp(target.side.slotConditions, target.position), "futuremove"), {"duration": 3, "move": "doomdesire", "source": source, "moveData": {"id": "doomdesire", "name": "Doom Desire", "accuracy": 85, "basePower": 0, "damage": damage, "category": "Physical", "flags": {"metronome": 1, "futuremove": 1}, "effectType": "Move", "type": "???"}})
	battle.add("-start", source, "Doom Desire")
	return JS.NULL

static func _encore_durationCallback_12(battle):
	return battle.random(3, 7)

static func _flail_basePowerCallback_13(battle, pokemon = null):
	var ratio = JS.max_(JS.floor_(JS.div((pokemon.hp * 48), pokemon.maxhp)), 1)
	var bp = null
	if (ratio < 2):
		bp = 200
	elif (ratio < 5):
		bp = 150
	elif (ratio < 10):
		bp = 100
	elif (ratio < 17):
		bp = 80
	elif (ratio < 33):
		bp = 40
	else:
		bp = 20
	battle.debug(("BP: " + JS.string(bp)))
	return bp

static func _followme_onStart_14(battle, target = null, source = null, effect = null):
	battle.add("-singleturn", target, "move: Follow Me")
	JS.setp(battle.effectState, "slot", target.getSlot())

static func _followme_onFoeRedirectTarget_15(battle, target = null, source = null, source2 = null, move = null):
	var userSlot = battle.getAtSlot(JS.getp(battle.effectState, "slot"))
	if battle.validTarget(userSlot, source, JS.getp(move, "target")):
		return userSlot

static func _furycutter_onHit_16(battle, target = null, source = null):
	source.addVolatile("furycutter")

static func _haze_onHitField_17(battle):
	battle.add("-clearallboost")
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		pokemon.clearBoosts()

static func _hiddenpower_onModifyMove_18(battle, move = null, pokemon = null):
	JS.setp(move, "type", (pokemon.hpType if (pokemon.hpType) else "Dark"))
	var specialTypes = ["Fire", "Water", "Grass", "Ice", "Electric", "Dark", "Psychic", "Dragon"]
	JS.setp(move, "category", ("Special" if JS.includes(specialTypes, JS.getp(move, "type")) else "Physical"))

static func _highjumpkick_onMoveFail_19(battle, target = null, source = null, move = null):
	if target.runImmunity("Fighting"):
		var damage = battle.actions.getDamage(source, target, move, true)
		if (not (JS.type_of(damage) == "number")):
			JS.throw_error(JS.error("HJK recoil failed", "Error"))
			return null
		battle.damage(JS.call_fn(battle.clampIntRange, battle, [JS.div(damage, 2), 1, JS.floor_(JS.div(target.maxhp, 2))]), source, source, move)

static func _jumpkick_onMoveFail_20(battle, target = null, source = null, move = null):
	if target.runImmunity("Fighting"):
		var damage = battle.actions.getDamage(source, target, move, true)
		if (not (JS.type_of(damage) == "number")):
			JS.throw_error(JS.error("Jump Kick didn't recoil", "Error"))
			return null
		battle.damage(JS.call_fn(battle.clampIntRange, battle, [JS.div(damage, 2), 1, JS.floor_(JS.div(target.maxhp, 2))]), source, source, move)

static func _mirrorcoat_onRedirectTarget_21(battle, target = null, source = null, source2 = null):
	if (((not JS.seq(source, JS.getp(battle.effectState, "target")))) or (not (JS.truthy(JS.getp(battle.effectState, "slot"))))):
		return null
	return battle.getAtSlot(JS.getp(battle.effectState, "slot"))

static func _mirrorcoat_onDamage_22(battle, damage = null, target = null, source = null, effect = null):
	if (((((((JS.getp(effect, "effectType") == "Move")) and (not (source.isAlly(target))))) and ((JS.getp(effect, "category") == "Special")))) and ((not JS.seq(JS.getp(effect, "id"), "hiddenpower")))):
		JS.setp(battle.effectState, "slot", source.getSlot())
		JS.setp(battle.effectState, "damage", (2 * damage))

static func _mirrormove_onHit_23(battle, pokemon = null):
	var noMirror = ["assist", "curse", "doomdesire", "focuspunch", "futuresight", "magiccoat", "metronome", "mimic", "mirrormove", "naturepower", "psychup", "roleplay", "sketch", "sleeptalk", "spikes", "spitup", "taunt", "teeterdance", "transform"]
	var lastAttackedBy = pokemon.getLastAttackedBy()
	if ((not (JS.truthy((null if JS.nullish(lastAttackedBy) else JS.getp(lastAttackedBy, "source").lastMove)))) or (not (JS.truthy(JS.getp(lastAttackedBy, "move"))))):
		return false
	if ((JS.includes(noMirror, JS.getp(lastAttackedBy, "move"))) or (not (JS.getp(lastAttackedBy, "source").hasMove(JS.getp(lastAttackedBy, "move"))))):
		return false
	battle.actions.useMove(JS.getp(lastAttackedBy, "move"), pokemon)

static func _naturepower_onHit_24(battle, target = null):
	battle.actions.useMove("swift", target)

static func _pursuit_beforeTurnCallback_25(battle, pokemon = null, target = null):
	pokemon.addVolatile("pursuit", pokemon, battle.dex.getActiveMove("pursuit"))
	JS.setp(JS.getp(pokemon.volatiles, "pursuit"), "targetLoc", pokemon.getLocOf(target))

static func _pursuit_onFoeBeforeSwitchOut_26(battle, pokemon = null):
	var source = JS.getp(battle.effectState, "source")
	battle.debug("Pursuit start")
	if (((((((((((((not JS.seq(JS.getp(battle.effectState, "targetLoc"), source.getLocOf(pokemon)))) or (JS.includes(["frz", "slp"], source.status)))) or (((source.hasAbility("truant")) and (JS.truthy(JS.getp(source.volatiles, "truant"))))))) or (not (source.isAdjacent(pokemon))))) or (not (JS.truthy(source.hp))))) or (((JS.truthy(JS.getp(source.volatiles, "encore"))) and ((not JS.seq(JS.getp(JS.getp(source.volatiles, "encore"), "move"), "pursuit"))))))) or (not (battle.queue.cancelMove(source)))):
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

static func _reversal_basePowerCallback_27(battle, pokemon = null):
	var ratio = JS.max_(JS.floor_(JS.div((pokemon.hp * 48), pokemon.maxhp)), 1)
	var bp = null
	if (ratio < 2):
		bp = 200
	elif (ratio < 5):
		bp = 150
	elif (ratio < 10):
		bp = 100
	elif (ratio < 17):
		bp = 80
	elif (ratio < 33):
		bp = 40
	else:
		bp = 20
	battle.debug(("BP: " + JS.string(bp)))
	return bp

static func _sleeptalk_onHit_28(battle, pokemon = null):
	var moves = []
	var _it1 = pokemon.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		var moveid = JS.getp(moveSlot, "id")
		var pp = JS.getp(moveSlot, "pp")
		var move = battle.dex.moves.get_(moveid)
		if ((((JS.truthy(moveid)) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "nosleeptalk")))))) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "charge"))))):
			moves.append({"move": moveid, "pp": pp})
	if not (JS.truthy(moves.size())):
		return false
	var randomMove = battle.sample(moves)
	if not (JS.truthy(JS.getp(randomMove, "pp"))):
		battle.add("cant", pokemon, "nopp", JS.getp(randomMove, "move"))
		return null
	battle.actions.useMove(JS.getp(randomMove, "move"), pokemon)

static func _spite_onHit_29(battle, target = null):
	var roll = battle.random(2, 6)
	if ((JS.truthy(target.lastMove)) and (JS.truthy(target.deductPP(JS.getp(target.lastMove, "id"), roll)))):
		battle.add("-activate", target, "move: Spite", JS.getp(target.lastMove, "id"), roll)
		return null
	return false

static func _stockpile_onStart_30(battle, target = null):
	JS.setp(battle.effectState, "layers", 1)
	battle.add("-start", target, ("stockpile" + JS.string(JS.getp(battle.effectState, "layers"))))

static func _stockpile_onRestart_31(battle, target = null):
	if (JS.to_num(JS.getp(battle.effectState, "layers")) >= 3):
		return false
	JS.setp(battle.effectState, "layers", JS.to_num(JS.getp(battle.effectState, "layers")) + 1)
	battle.add("-start", target, ("stockpile" + JS.string(JS.getp(battle.effectState, "layers"))))

static func _stockpile_onEnd_32(battle, target = null):
	JS.setp(battle.effectState, "layers", 0)
	battle.add("-end", target, "Stockpile")

static func _taunt_onEnd_33(battle, target = null):
	battle.add("-end", target, "move: Taunt", "[silent]")

static func _uproar_durationCallback_34(battle):
	return battle.random(2, 6)

static func _weatherball_onModifyMove_35(battle, move = null):
	var _sw1 = battle.field.effectiveWeather()
	if JS.seq(_sw1, "sunnyday"):
		JS.setp(move, "type", "Fire")
		JS.setp(move, "category", "Special")
	elif JS.seq(_sw1, "raindance"):
		JS.setp(move, "type", "Water")
		JS.setp(move, "category", "Special")
	elif JS.seq(_sw1, "sandstorm"):
		JS.setp(move, "type", "Rock")
	elif JS.seq(_sw1, "hail"):
		JS.setp(move, "type", "Ice")
		JS.setp(move, "category", "Special")
	if JS.truthy(battle.field.effectiveWeather()):
		JS.setp(move, "basePower", JS.getp(move, "basePower") * 2)

