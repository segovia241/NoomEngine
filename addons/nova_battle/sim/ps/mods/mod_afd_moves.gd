class_name PSModAfdMoves
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/afd/moves.ts.

static var Moves: Dictionary = {
	"banefulbunker": {"inherit": true, "condition": {"inherit": true, "onTryHit": JSFunction.new(PSModAfdMoves._banefulbunker_onTryHit_1, true)}},
	"burningbulwark": {"inherit": true, "condition": {"inherit": true, "onTryHit": JSFunction.new(PSModAfdMoves._burningbulwark_onTryHit_2, true)}},
	"kingsshield": {"inherit": true, "condition": {"inherit": true, "onTryHit": JSFunction.new(PSModAfdMoves._kingsshield_onTryHit_3, true)}},
	"maxguard": {"inherit": true, "condition": {"inherit": true, "onTryHit": JSFunction.new(PSModAfdMoves._maxguard_onTryHit_4, true)}},
	"meteorbeam": {"inherit": true, "onTryMove": JSFunction.new(PSModAfdMoves._meteorbeam_onTryMove_5, true)},
	"obstruct": {"inherit": true, "condition": {"inherit": true, "onTryHit": JSFunction.new(PSModAfdMoves._obstruct_onTryHit_6, true)}},
	"protect": {"inherit": true, "condition": {"inherit": true, "onTryHit": JSFunction.new(PSModAfdMoves._protect_onTryHit_7, true)}},
	"silktrap": {"inherit": true, "condition": {"inherit": true, "onTryHit": JSFunction.new(PSModAfdMoves._silktrap_onTryHit_8, true)}},
	"spikyshield": {"inherit": true, "condition": {"inherit": true, "onTryHit": JSFunction.new(PSModAfdMoves._spikyshield_onTryHit_9, true)}},
	"stealthrock": {"inherit": true, "condition": {"onSideStart": JSFunction.new(PSModAfdMoves._stealthrock_onSideStart_10, true), "onSideRestart": JSFunction.new(PSModAfdMoves._stealthrock_onSideRestart_11, true), "onSwitchIn": JSFunction.new(PSModAfdMoves._stealthrock_onSwitchIn_12, true)}},
	"gmaxsteelsurge": {"inherit": true, "condition": {"onSideStart": JSFunction.new(PSModAfdMoves._gmaxsteelsurge_onSideStart_13, true), "onSideRestart": JSFunction.new(PSModAfdMoves._gmaxsteelsurge_onSideRestart_14, true), "onSwitchIn": JSFunction.new(PSModAfdMoves._gmaxsteelsurge_onSwitchIn_15, true)}},
	"spikes": {"inherit": true, "condition": {"inherit": true, "onSwitchIn": JSFunction.new(PSModAfdMoves._spikes_onSwitchIn_16, true)}},
	"stickyweb": {"inherit": true, "condition": {"inherit": true, "onSwitchIn": JSFunction.new(PSModAfdMoves._stickyweb_onSwitchIn_17, true)}},
	"toxicspikes": {"inherit": true, "condition": {"inherit": true, "onSwitchIn": JSFunction.new(PSModAfdMoves._toxicspikes_onSwitchIn_18, true)}},
	"suckerpunch": {"inherit": true, "onTry": JSFunction.new(PSModAfdMoves._suckerpunch_onTry_19, true), "onModifyPriority": JSFunction.new(PSModAfdMoves._suckerpunch_onModifyPriority_20, true)},
	"thousandarrows": {"inherit": true, "basePower": 120},
	"healpulse": {"inherit": true, "onHit": JSFunction.new(PSModAfdMoves._healpulse_onHit_21, true)},
	"headsmash": {"inherit": true, "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1, "heal": 1}, "secondary": {"chance": 100, "onHit": JSFunction.new(PSModAfdMoves._headsmash_onHit_22, true)}},
	"knockoff": {"inherit": true, "accuracy": 90},
	"shitpulse": {"num": -400, "gen": 9, "accuracy": 100, "basePower": 75, "category": "Special", "name": "Shit Pulse", "pp": 15, "priority": 0, "flags": {"protect": 1, "mirror": 1, "distance": 1, "metronome": 1, "pulse": 1}, "secondary": {"chance": 30, "boosts": {"accuracy": -2}}, "target": "any", "type": "Poison", "shortDesc": "30% chance to lower foe's accuracy by 2."},
	"solarflare": {"num": -4324534, "gen": 9, "accuracy": 100, "basePower": 75, "category": "Special", "name": "Solar Flare", "pp": 15, "priority": 0, "flags": {"protect": 1, "mirror": 1, "metronome": 1}, "secondary": {"chance": 50, "onHit": JSFunction.new(PSModAfdMoves._solarflare_onHit_23, true)}, "target": "normal", "type": "Fire", "shortDesc": "Sun active: 50% chance to burn."},
	"onslaught": {"num": -3023, "gen": 9, "accuracy": 100, "basePower": 100, "category": "Physical", "name": "Onslaught", "pp": 5, "priority": 0, "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1}, "self": {"boosts": {"atk": -1, "def": -1}}, "target": "normal", "type": "Dark"},
	"scald": {"inherit": true, "onEffectiveness": JSFunction.new(PSModAfdMoves._scald_onEffectiveness_24, true), "secondary": null, "secondaries": [{"chance": 30, "status": "brn"}, {"chance": 100, "onHit": JSFunction.new(PSModAfdMoves._scald_onHit_25, true)}]},
	"explosion": {"inherit": true, "onAfterMove": JSFunction.new(PSModAfdMoves._explosion_onAfterMove_26, true)},
	"selfdestruct": {"inherit": true, "onAfterMove": JSFunction.new(PSModAfdMoves._selfdestruct_onAfterMove_27, true)},
	"mistyexplosion": {"inherit": true, "onAfterMove": JSFunction.new(PSModAfdMoves._mistyexplosion_onAfterMove_28, true)},
	"moonblast": {"inherit": true, "basePower": 90, "accuracy": 90, "secondary": {"chance": 10, "boosts": {"atk": -1}}, "category": "Physical"},
	"noretreat": {"name": "No Retreat", "exists": false},
	"blastiodon": {"num": -306345534534523, "gen": 9, "accuracy": 100, "basePower": 0, "basePowerCallback": JSFunction.new(PSModAfdMoves._blastiodon_basePowerCallback_29, true), "category": "Physical", "name": "Blastiodon", "pp": 15, "priority": 0, "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1}, "overrideOffensiveStat": "def", "secondary": {"chance": 50, "boosts": {"def": -1}}, "target": "normal", "type": "Rock", "shortDesc": "Higher user Def than target Def = higher BP."},
	"focusblast": {"inherit": true, "accuracy": 100, "recoil": [1, 4], "category": "Physical"},
	"darkvoid": {"inherit": true, "onModifyMove": JSFunction.new(PSModAfdMoves._darkvoid_onModifyMove_30, true), "onTry": JSFunction.new(PSModAfdMoves._darkvoid_onTry_31, true)},
	"rapidspin": {"inherit": true, "type": "Dark"},
}

static func _banefulbunker_onTryHit_1(battle, target = null, source = null, move = null):
	if battle.checkMoveBypassesProtect(move, source, target):
		return null
	if JS.getp(move, "smartTarget"):
		JS.setp(move, "smartTarget", false)
	else:
		if not (battle.randomChance(2, 10)):
			battle.add("-activate", target, "move: Protect")
			if (JS.to_num(JS.getp(move, "basePower")) >= 100):
				battle.add("message", "**BWUAHAAUAAAANGGGGGG**")
		else:
			return null
	var lockedmove = source.getVolatile("lockedmove")
	if JS.truthy(lockedmove):
		if JS.seq(JS.getp(JS.getp(source.volatiles, "lockedmove"), "duration"), 2):
			JS.del(source.volatiles, "lockedmove")
	if battle.checkMoveMakesContact(move, source, target):
		source.trySetStatus("psn", target)
	return battle.NOT_FAIL

static func _burningbulwark_onTryHit_2(battle, target = null, source = null, move = null):
	if battle.checkMoveBypassesProtect(move, source, target, false):
		return null
	if JS.getp(move, "smartTarget"):
		JS.setp(move, "smartTarget", false)
	else:
		if not (battle.randomChance(2, 10)):
			battle.add("-activate", target, "move: Protect")
			if (JS.to_num(JS.getp(move, "basePower")) >= 100):
				battle.add("message", "**BWUAHAAUAAAANGGGGGG**")
		else:
			return null
	var lockedmove = source.getVolatile("lockedmove")
	if JS.truthy(lockedmove):
		if JS.seq(JS.getp(JS.getp(source.volatiles, "lockedmove"), "duration"), 2):
			JS.del(source.volatiles, "lockedmove")
	if battle.checkMoveMakesContact(move, source, target):
		source.trySetStatus("brn", target)
	return battle.NOT_FAIL

static func _kingsshield_onTryHit_3(battle, target = null, source = null, move = null):
	if battle.checkMoveBypassesProtect(move, source, target, false):
		return null
	if JS.getp(move, "smartTarget"):
		JS.setp(move, "smartTarget", false)
	else:
		if not (battle.randomChance(2, 10)):
			battle.add("-activate", target, "move: Protect")
			if (JS.to_num(JS.getp(move, "basePower")) >= 100):
				battle.add("message", "**BWUAHAAUAAAANGGGGGG**")
		else:
			return null
	var lockedmove = source.getVolatile("lockedmove")
	if JS.truthy(lockedmove):
		if JS.seq(JS.getp(JS.getp(source.volatiles, "lockedmove"), "duration"), 2):
			JS.del(source.volatiles, "lockedmove")
	if battle.checkMoveMakesContact(move, source, target):
		battle.boost({"atk": -1}, source, target, battle.dex.getActiveMove("King's Shield"))
	return battle.NOT_FAIL

static func _maxguard_onTryHit_4(battle, target = null, source = null, move = null):
	var bypassesMaxGuard = ["acupressure", "afteryou", "allyswitch", "aromatherapy", "aromaticmist", "coaching", "confide", "copycat", "curse", "decorate", "doomdesire", "feint", "futuresight", "gmaxoneblow", "gmaxrapidflow", "healbell", "holdhands", "howl", "junglehealing", "lifedew", "meanlook", "perishsong", "playnice", "powertrick", "roar", "roleplay", "tearfullook"]
	if JS.includes(bypassesMaxGuard, JS.getp(move, "id")):
		return null
	if JS.getp(move, "smartTarget"):
		JS.setp(move, "smartTarget", false)
	else:
		if not (battle.randomChance(2, 10)):
			battle.add("-activate", target, "move: Protect")
			if (JS.to_num(JS.getp(move, "basePower")) >= 100):
				battle.add("message", "**BWUAHAAUAAAANGGGGGG**")
		else:
			return null
	var lockedmove = source.getVolatile("lockedmove")
	if JS.truthy(lockedmove):
		if JS.seq(JS.getp(JS.getp(source.volatiles, "lockedmove"), "duration"), 2):
			JS.del(source.volatiles, "lockedmove")
	return battle.NOT_FAIL

static func _meteorbeam_onTryMove_5(battle, attacker = null, defender = null, move = null):
	if attacker.removeVolatile(JS.getp(move, "id")):
		return null
	battle.add("-prepare", attacker, JS.getp(move, "name"))
	battle.boost({"spa": 1}, attacker, attacker, move)
	if JS.includes(["sandstorm"], attacker.effectiveWeather()):
		battle.attrLastMove("[still]")
		battle.addMove("-anim", attacker, JS.getp(move, "name"), defender)
		return null
	if not (JS.truthy(battle.runEvent("ChargeMove", attacker, defender, move))):
		return null
	attacker.addVolatile("twoturnmove", defender)
	return JS.NULL

static func _obstruct_onTryHit_6(battle, target = null, source = null, move = null):
	if battle.checkMoveBypassesProtect(move, source, target, false):
		return null
	if JS.getp(move, "smartTarget"):
		JS.setp(move, "smartTarget", false)
	else:
		if not (battle.randomChance(2, 10)):
			battle.add("-activate", target, "move: Protect")
			if (JS.to_num(JS.getp(move, "basePower")) >= 100):
				battle.add("message", "**BWUAHAAUAAAANGGGGGG**")
		else:
			return null
	var lockedmove = source.getVolatile("lockedmove")
	if JS.truthy(lockedmove):
		if JS.seq(JS.getp(JS.getp(source.volatiles, "lockedmove"), "duration"), 2):
			JS.del(source.volatiles, "lockedmove")
	if battle.checkMoveMakesContact(move, source, target):
		battle.boost({"def": -2}, source, target, battle.dex.getActiveMove("Obstruct"))
	return battle.NOT_FAIL

static func _protect_onTryHit_7(battle, target = null, source = null, move = null):
	if battle.checkMoveBypassesProtect(move, source, target):
		return null
	if JS.getp(move, "smartTarget"):
		JS.setp(move, "smartTarget", false)
	else:
		if not (battle.randomChance(2, 10)):
			battle.add("-activate", target, "move: Protect")
			if (JS.to_num(JS.getp(move, "basePower")) >= 100):
				battle.add("message", "**BWUAHAAUAAAANGGGGGG**")
		else:
			return null
	var lockedmove = source.getVolatile("lockedmove")
	if JS.truthy(lockedmove):
		if JS.seq(JS.getp(JS.getp(source.volatiles, "lockedmove"), "duration"), 2):
			JS.del(source.volatiles, "lockedmove")
	return battle.NOT_FAIL

static func _silktrap_onTryHit_8(battle, target = null, source = null, move = null):
	if battle.checkMoveBypassesProtect(move, source, target, false):
		return null
	if JS.getp(move, "smartTarget"):
		JS.setp(move, "smartTarget", false)
	else:
		if not (battle.randomChance(2, 10)):
			battle.add("-activate", target, "move: Protect")
			if (JS.to_num(JS.getp(move, "basePower")) >= 100):
				battle.add("message", "**BWUAHAAUAAAANGGGGGG**")
		else:
			return null
	var lockedmove = source.getVolatile("lockedmove")
	if JS.truthy(lockedmove):
		if JS.seq(JS.getp(JS.getp(source.volatiles, "lockedmove"), "duration"), 2):
			JS.del(source.volatiles, "lockedmove")
	if battle.checkMoveMakesContact(move, source, target):
		battle.boost({"spe": -1}, source, target, battle.dex.getActiveMove("Silk Trap"))
	return battle.NOT_FAIL

static func _spikyshield_onTryHit_9(battle, target = null, source = null, move = null):
	if battle.checkMoveBypassesProtect(move, source, target):
		return null
	if JS.getp(move, "smartTarget"):
		JS.setp(move, "smartTarget", false)
	else:
		if not (battle.randomChance(2, 10)):
			battle.add("-activate", target, "move: Protect")
			if (JS.to_num(JS.getp(move, "basePower")) >= 100):
				battle.add("message", "**BWUAHAAUAAAANGGGGGG**")
		else:
			return null
	var lockedmove = source.getVolatile("lockedmove")
	if JS.truthy(lockedmove):
		if JS.seq(JS.getp(JS.getp(source.volatiles, "lockedmove"), "duration"), 2):
			JS.del(source.volatiles, "lockedmove")
	if battle.checkMoveMakesContact(move, source, target):
		battle.damage(JS.div(source.baseMaxhp, 8), source, target)
	return battle.NOT_FAIL

static func _stealthrock_onSideStart_10(battle, side = null):
	battle.add("-sidestart", side, "Stealth Rock")
	JS.setp(battle.effectState, "layers", 1)

static func _stealthrock_onSideRestart_11(battle, side = null):
	if (JS.to_num(JS.getp(battle.effectState, "layers")) >= 5):
		return false
	battle.add("-sidestart", side, "Stealth Rock")
	JS.setp(battle.effectState, "layers", JS.to_num(JS.getp(battle.effectState, "layers")) + 1)

static func _stealthrock_onSwitchIn_12(battle, pokemon = null):
	if pokemon.hasItem(["heavydutyboots", "hoots"]):
		return null
	var typeMod = JS.call_fn(battle.clampIntRange, battle, [pokemon.runEffectiveness(battle.dex.getActiveMove("stealthrock")), -6, 6])
	var damageAmounts = [0, 1, 2, 3, 4, 5]
	battle.damage((((JS.div(JS.getp(damageAmounts, JS.getp(battle.effectState, "layers")), 5)) * pokemon.maxhp) * (JS.div((JS.num(pow(2, typeMod))), 8))))

static func _gmaxsteelsurge_onSideStart_13(battle, side = null):
	battle.add("-sidestart", side, "G-Max Steelsurge")
	JS.setp(battle.effectState, "layers", 1)

static func _gmaxsteelsurge_onSideRestart_14(battle, side = null):
	if (JS.to_num(JS.getp(battle.effectState, "layers")) >= 5):
		return false
	battle.add("-sidestart", side, "G-Max Steelsurge")
	JS.setp(battle.effectState, "layers", JS.to_num(JS.getp(battle.effectState, "layers")) + 1)

static func _gmaxsteelsurge_onSwitchIn_15(battle, pokemon = null):
	if pokemon.hasItem(["heavydutyboots", "hoots"]):
		return null
	var steelHazard = battle.dex.getActiveMove("Stealth Rock")
	JS.setp(steelHazard, "type", "Steel")
	var typeMod = JS.call_fn(battle.clampIntRange, battle, [pokemon.runEffectiveness(steelHazard), -6, 6])
	var damageAmounts = [0, 1, 2, 3, 4, 5]
	battle.damage((((JS.div(JS.getp(damageAmounts, JS.getp(battle.effectState, "layers")), 5)) * pokemon.maxhp) * (JS.div((JS.num(pow(2, typeMod))), 8))))

static func _spikes_onSwitchIn_16(battle, pokemon = null):
	if ((not (pokemon.isGrounded())) or (pokemon.hasItem(["heavydutyboots", "hoots"]))):
		return null
	var damageAmounts = [0, 3, 4, 6]
	battle.damage(JS.div((JS.to_num(JS.getp(damageAmounts, JS.getp(battle.effectState, "layers"))) * pokemon.maxhp), 24))

static func _stickyweb_onSwitchIn_17(battle, pokemon = null):
	if ((not (pokemon.isGrounded())) or (pokemon.hasItem(["heavydutyboots", "hoots"]))):
		return null
	battle.add("-activate", pokemon, "move: Sticky Web")
	battle.boost({"spe": -1}, pokemon, JS.getp(pokemon.side.foe.active, 0), battle.dex.getActiveMove("stickyweb"))

static func _toxicspikes_onSwitchIn_18(battle, pokemon = null):
	if not (pokemon.isGrounded()):
		return null
	if pokemon.hasType("Poison"):
		battle.add("-sideend", pokemon.side, "move: Toxic Spikes", ("[of] " + JS.string(pokemon)))
		pokemon.side.removeSideCondition("toxicspikes")
	elif ((pokemon.hasType("Steel")) or (pokemon.hasItem(["heavydutyboots", "hoots"]))):
		pass
	elif (JS.to_num(JS.getp(battle.effectState, "layers")) >= 2):
		pokemon.trySetStatus("tox", JS.getp(pokemon.side.foe.active, 0))
	else:
		pokemon.trySetStatus("psn", JS.getp(pokemon.side.foe.active, 0))

static func _suckerpunch_onTry_19(battle):
	pass

static func _suckerpunch_onModifyPriority_20(battle, priority = null, source = null, target = null, move = null):
	if not (target):
		return (priority - 1)
	var action = battle.queue.willMove(target)
	var aMove = (JS.getp(action, "move") if JS.seq((null if JS.nullish(action) else JS.getp(action, "choice")), "move") else JS.NULL)
	if ((((not (JS.truthy(aMove))) or ((((JS.getp(aMove, "category") == "Status")) and ((not JS.seq(JS.getp(aMove, "id"), "mefirst"))))))) or (JS.truthy(JS.getp(target.volatiles, "mustrecharge")))):
		return (priority - 1)
	return priority

static func _healpulse_onHit_21(battle, target = null, source = null):
	var success = false
	if source.hasAbility("supermegalauncher"):
		success = (not not (JS.truthy(battle.heal(battle.modify(target.baseMaxhp, 2)))))
	elif source.hasAbility("megalauncher"):
		success = (not not (JS.truthy(battle.heal(battle.modify(target.baseMaxhp, 0.75)))))
	else:
		success = (not not (JS.truthy(battle.heal(JS.ceil_((target.baseMaxhp * 0.5))))))
	if ((success) and (not (target.isAlly(source)))):
		target.staleness = "external"
	if not (success):
		battle.add("-fail", target, "heal")
		return battle.NOT_FAIL
	return success

static func _headsmash_onHit_22(battle, target = null, source = null, move = null):
	if not (JS.truthy(battle.heal(battle.modify(target.baseMaxhp, 0.25)))):
		return battle.NOT_FAIL

static func _solarflare_onHit_23(battle, target = null, source = null, move = null):
	if not (JS.includes(["sunnyday", "desolateland"], target.effectiveWeather())):
		return null
	target.trySetStatus("brn", source, move)

static func _scald_onEffectiveness_24(battle, typeMod = null, target = null, type = null):
	if (type == "Steel"):
		return 1

static func _scald_onHit_25(battle, target = null, source = null, move = null):
	if target.hasType(["Normal", "Fairy"]):
		target.trySetStatus("brn", source, move)

static func _explosion_onAfterMove_26(battle, pokemon = null, target = null, move = null):
	if ((target) and ((JS.to_num(target.hp) <= 0))):
		JS.del(move, "selfdestruct")
		return null

static func _selfdestruct_onAfterMove_27(battle, pokemon = null, target = null, move = null):
	if ((target) and ((JS.to_num(target.hp) <= 0))):
		JS.del(move, "selfdestruct")
		return null

static func _mistyexplosion_onAfterMove_28(battle, pokemon = null, target = null, move = null):
	if ((target) and ((JS.to_num(target.hp) <= 0))):
		JS.del(move, "selfdestruct")
		return null

static func _blastiodon_basePowerCallback_29(battle, pokemon = null, target = null):
	var targetDef = target.getStat("def", false, true)
	var pokemonDef = pokemon.getStat("def", false, true)
	var bp = null
	if (pokemonDef >= (targetDef * 5)):
		bp = 150
	elif (pokemonDef >= (targetDef * 4)):
		bp = 125
	elif (pokemonDef >= (targetDef * 3)):
		bp = 100
	elif (pokemonDef >= (targetDef * 2)):
		bp = 75
	else:
		bp = 50
	battle.debug(("BP: " + JS.string(bp)))
	return bp

static func _darkvoid_onModifyMove_30(battle, move = null, pokemon = null, target = null):
	if (JS.getp(pokemon.species, "baseSpecies") == "Calyrex"):
		JS.setp(move, "accuracy", 80)

static func _darkvoid_onTry_31(battle, source = null, target = null, move = null):
	if (((((JS.getp(source.species, "baseSpecies") == "Darkrai")) or ((JS.getp(source.species, "baseSpecies") == "Calyrex")))) or (JS.getp(move, "hasBounced"))):
		return null
	battle.add("-fail", source, "move: Dark Void")
	battle.hint("Only a Pokemon whose form is Darkrai can use this move.")
	return JS.NULL

