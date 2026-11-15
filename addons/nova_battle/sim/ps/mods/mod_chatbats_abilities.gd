class_name PSModChatbatsAbilities
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/chatbats/abilities.ts.

static var Abilities: Dictionary = {
	"thickfat": {"inherit": true, "onUpdate": JSFunction.new(PSModChatbatsAbilities._thickfat_onUpdate_1, true), "onSetStatus": JSFunction.new(PSModChatbatsAbilities._thickfat_onSetStatus_2, true), "shortDesc": "-50% damage from Fire and Ice. Burn immune."},
	"callillumise": {"onDamagePriority": -30, "onDamage": JSFunction.new(PSModChatbatsAbilities._callillumise_onDamage_3, true), "onUpdate": JSFunction.new(PSModChatbatsAbilities._callillumise_onUpdate_4, true), "flags": {"breakable": 1, "failroleplay": 1, "noreceiver": 1, "noentrain": 1, "notrace": 1, "failskillswap": 1, "notransform": 1}, "name": "Call Illumise", "rating": 5, "num": -100, "shortDesc": "When Volbeat gets low on HP, it calls Illumise for aid."},
	"callvolbeat": {"onDamagePriority": -30, "onDamage": JSFunction.new(PSModChatbatsAbilities._callvolbeat_onDamage_5, true), "onUpdate": JSFunction.new(PSModChatbatsAbilities._callvolbeat_onUpdate_6, true), "flags": {"breakable": 1, "failroleplay": 1, "noreceiver": 1, "noentrain": 1, "notrace": 1, "failskillswap": 1, "notransform": 1}, "name": "Call Volbeat", "rating": 5, "num": -101, "shortDesc": "When Illumise gets low on HP, it calls Volbeat for aid."},
	"shortfuse": {"onDamagePriority": -30, "onDamage": JSFunction.new(PSModChatbatsAbilities._shortfuse_onDamage_7, true), "onUpdate": JSFunction.new(PSModChatbatsAbilities._shortfuse_onUpdate_8, true), "flags": {"breakable": 1, "failroleplay": 1, "noreceiver": 1, "noentrain": 1, "notrace": 1, "failskillswap": 1}, "name": "Short Fuse", "rating": 5, "num": -102, "shortDesc": "If KO'd, use Explosion instead."},
	"hydroelectricdam": {"onDamagingHit": JSFunction.new(PSModChatbatsAbilities._hydroelectricdam_onDamagingHit_9, true), "flags": {}, "name": "Hydroelectric Dam", "rating": 5, "num": -103, "shortDesc": "Starts Rain Dance when hit by an attack."},
	"frozenarmor": {"onTryHit": JSFunction.new(PSModChatbatsAbilities._frozenarmor_onTryHit_10, true), "onSwitchInPriority": -1, "onUpdate": JSFunction.new(PSModChatbatsAbilities._frozenarmor_onUpdate_11, true), "flags": {"failroleplay": 1, "noreceiver": 1, "noentrain": 1, "notrace": 1, "failskillswap": 1}, "name": "Frozen Armor", "rating": 5, "num": -105, "shortDesc": "-20 BP on attacks targeting Glastrier, at 50% HP become Calyrex-Ice."},
	"flipflop": {"onDamagingHitOrder": 1, "onTryHit": JSFunction.new(PSModChatbatsAbilities._flipflop_onTryHit_12, true), "flags": {}, "name": "Flip Flop", "rating": 5, "num": -104, "shortDesc": "When hit by contact move, invert attacker’s stat boosts."},
	"grasspelt": {"inherit": true, "onDamagingHit": JSFunction.new(PSModChatbatsAbilities._grasspelt_onDamagingHit_13, true), "shortDesc": "Starts Grassy Terrain on hit. 1.5x Def in Grassy Terrain."},
	"aquaveil": {"onSwitchInPriority": -1, "onStart": JSFunction.new(PSModChatbatsAbilities._aquaveil_onStart_14, true), "onResidualOrder": 6, "onResidual": JSFunction.new(PSModChatbatsAbilities._aquaveil_onResidual_15, true), "onSourceModifyAtkPriority": 5, "onSourceModifyAtk": JSFunction.new(PSModChatbatsAbilities._aquaveil_onSourceModifyAtk_16, true), "onSourceModifySpAPriority": 5, "onSourceModifySpA": JSFunction.new(PSModChatbatsAbilities._aquaveil_onSourceModifySpA_17, true), "onModifyAtk": JSFunction.new(PSModChatbatsAbilities._aquaveil_onModifyAtk_18, true), "onModifySpA": JSFunction.new(PSModChatbatsAbilities._aquaveil_onModifySpA_19, true), "flags": {"cantsuppress": 1}, "name": "Aqua Veil", "rating": 5, "num": -106, "shortDesc": "Starts Aqua Ring on switch in."},
	"stillwater": {"onAnyModifyBoost": JSFunction.new(PSModChatbatsAbilities._stillwater_onAnyModifyBoost_20, true), "onTryHit": JSFunction.new(PSModChatbatsAbilities._stillwater_onTryHit_21, true), "flags": {"breakable": 1}, "name": "Still Water", "rating": 5, "num": -107, "shortDesc": "Unaware + Water Absorb"},
	"kingofthehill": {"onDamage": JSFunction.new(PSModChatbatsAbilities._kingofthehill_onDamage_22, true), "onTryHit": JSFunction.new(PSModChatbatsAbilities._kingofthehill_onTryHit_23, true), "onBasePowerPriority": 19, "onBasePower": JSFunction.new(PSModChatbatsAbilities._kingofthehill_onBasePower_24, true), "onStart": JSFunction.new(PSModChatbatsAbilities._kingofthehill_onStart_25, true), "onEnd": JSFunction.new(PSModChatbatsAbilities._kingofthehill_onEnd_26, true), "condition": {}, "flags": {"breakable": 1}, "name": "King of the Hill", "rating": 5, "num": -108, "shortDesc": "Mountaineer + Sharpness. Opponent cannot ignore hazard damage."},
	"omnivore": {"onDamagingHitOrder": 1, "onDamagingHit": JSFunction.new(PSModChatbatsAbilities._omnivore_onDamagingHit_27, true), "flags": {}, "name": "Omnivore", "rating": 5, "num": -109, "shortDesc": "Gain Stockpile charge when hit by attack."},
	"pseudowoodo": {"onDamagePriority": 1, "onDamage": JSFunction.new(PSModChatbatsAbilities._pseudowoodo_onDamage_28, true), "onCriticalHit": JSFunction.new(PSModChatbatsAbilities._pseudowoodo_onCriticalHit_29, true), "onEffectiveness": JSFunction.new(PSModChatbatsAbilities._pseudowoodo_onEffectiveness_30, true), "onUpdate": JSFunction.new(PSModChatbatsAbilities._pseudowoodo_onUpdate_31, true), "flags": {"failroleplay": 1, "noreceiver": 1, "noentrain": 1, "notrace": 1, "failskillswap": 1, "breakable": 1, "notransform": 1}, "name": "Pseudowoodo", "rating": 5, "num": -110, "shortDesc": "Disguise. Becomes Rock type when it breaks."},
	"magicguard": {"onDamage": JSFunction.new(PSModChatbatsAbilities._magicguard_onDamage_32, true), "flags": {}, "name": "Magic Guard", "rating": 4, "num": 98},
	"disguise": {"onDamagePriority": 1, "onDamage": JSFunction.new(PSModChatbatsAbilities._disguise_onDamage_33, true), "onCriticalHit": JSFunction.new(PSModChatbatsAbilities._disguise_onCriticalHit_34, true), "onEffectiveness": JSFunction.new(PSModChatbatsAbilities._disguise_onEffectiveness_35, true), "onUpdate": JSFunction.new(PSModChatbatsAbilities._disguise_onUpdate_36, true), "flags": {"failroleplay": 1, "noreceiver": 1, "noentrain": 1, "notrace": 1, "failskillswap": 1, "breakable": 1, "notransform": 1}, "name": "Disguise", "rating": 3.5, "num": 209},
	"gulpmissile": {"inherit": true, "onTryHit": JSFunction.new(PSModChatbatsAbilities._gulpmissile_onTryHit_37, true)},
	"asoneglastrier": {"inherit": true, "flags": {}},
	"protean": {"inherit": true, "onPrepareHit": JSFunction.new(PSModChatbatsAbilities._protean_onPrepareHit_38, true), "rating": 4.5, "shortDesc": "Gen 8 Protean."},
	"berserk": {"onUpdate": JSFunction.new(PSModChatbatsAbilities._berserk_onUpdate_39, true), "flags": {}, "name": "Berserk", "rating": 2, "num": 201},
	"bloodsoakedcrescent": {"onStart": JSFunction.new(PSModChatbatsAbilities._bloodsoakedcrescent_onStart_40, true), "onModifyAtkPriority": 1, "onModifyAtk": JSFunction.new(PSModChatbatsAbilities._bloodsoakedcrescent_onModifyAtk_41, true), "onAfterMove": JSFunction.new(PSModChatbatsAbilities._bloodsoakedcrescent_onAfterMove_42, true), "onAfterMoveSecondarySelf": JSFunction.new(PSModChatbatsAbilities._bloodsoakedcrescent_onAfterMoveSecondarySelf_43, true), "condition": {"duration": 2, "onResidual": JSFunction.new(PSModChatbatsAbilities._bloodsoakedcrescent_onResidual_44, true), "onStart": JSFunction.new(PSModChatbatsAbilities._bloodsoakedcrescent_onStart_45, true), "onRestart": JSFunction.new(PSModChatbatsAbilities._bloodsoakedcrescent_onRestart_46, true), "onEnd": JSFunction.new(PSModChatbatsAbilities._bloodsoakedcrescent_onEnd_47, true), "onLockMove": JSFunction.new(PSModChatbatsAbilities._bloodsoakedcrescent_onLockMove_48, true)}, "flags": {}, "name": "Blood-Soaked Crescent", "rating": 5, "num": -111, "shortDesc": "1.5x Attack, but attacks have the Outrage effect."},
	"powerspot": {"onChargeMove": JSFunction.new(PSModChatbatsAbilities._powerspot_onChargeMove_49, true), "onAfterMoveSecondarySelf": JSFunction.new(PSModChatbatsAbilities._powerspot_onAfterMoveSecondarySelf_50, true), "flags": {}, "name": "Power Spot", "rating": 5, "num": 249, "shortDesc": "Moves ignore charge/recharge turns."},
	"biogenesis": {"onSwitchInPriority": -1, "onBeforeSwitchIn": JSFunction.new(PSModChatbatsAbilities._biogenesis_onBeforeSwitchIn_51, true), "onSwitchIn": JSFunction.new(PSModChatbatsAbilities._biogenesis_onSwitchIn_52, true), "flags": {"failroleplay": 1, "noreceiver": 1, "noentrain": 1, "notrace": 1, "failskillswap": 1, "breakable": 1, "notransform": 1, "cantsuppress": 1}, "name": "Biogenesis", "rating": 5, "num": -112, "shortDesc": "This Pokemon receives 8 completely random moves at the start of the game."},
	"orichalcumpulse": {"onStart": JSFunction.new(PSModChatbatsAbilities._orichalcumpulse_onStart_53, true), "onModifyAtkPriority": 5, "onModifyAtk": JSFunction.new(PSModChatbatsAbilities._orichalcumpulse_onModifyAtk_54, true), "flags": {}, "name": "Orichalcum Pulse", "rating": 4.5, "num": 288},
	"hailmary": {"onStart": JSFunction.new(PSModChatbatsAbilities._hailmary_onStart_55, true), "onModifySpe": JSFunction.new(PSModChatbatsAbilities._hailmary_onModifySpe_56, true), "onModifyAtkPriority": 5, "onModifyAtk": JSFunction.new(PSModChatbatsAbilities._hailmary_onModifyAtk_57, true), "onSourceModifyAccuracyPriority": -1, "onSourceModifyAccuracy": JSFunction.new(PSModChatbatsAbilities._hailmary_onSourceModifyAccuracy_58, true), "flags": {}, "name": "Hail Mary", "rating": 5, "num": -113, "shortDesc": "In Snowscape: 2x Speed, 1.5x Attack, 0.8x accuracy."},
	"brainfreeze": {"onModifyCritRatio": JSFunction.new(PSModChatbatsAbilities._brainfreeze_onModifyCritRatio_59, true), "flags": {}, "name": "Brain Freeze", "rating": 5, "num": -114, "shortDesc": "If Snowscape or target is Frostbitten, attacks auto Crit."},
	"neutralizinggas": {"inherit": true, "onStart": JSFunction.new(PSModChatbatsAbilities._neutralizinggas_onStart_60, true)},
	"terawheel": {"onStart": JSFunction.new(PSModChatbatsAbilities._terawheel_onStart_61, true), "onResidualOrder": 6, "onResidual": JSFunction.new(PSModChatbatsAbilities._terawheel_onResidual_62, true), "flags": {}, "name": "Tera Wheel", "rating": 5, "num": -115, "shortDesc": "End of turn: this Pokemon switches to a random type (including Stellar)."},
	"download": {"inherit": true, "onUpdate": JSFunction.new(PSModChatbatsAbilities._download_onUpdate_63, true), "shortDesc": "Download + Gets weather setting move when Tera."},
	"battlerage": {"onDamagingHit": JSFunction.new(PSModChatbatsAbilities._battlerage_onDamagingHit_64, true), "flags": {}, "name": "Battle Rage", "rating": 5, "num": -116, "shortDesc": "+1 Atk when hit by an attack."},
	"terrainshift": {"onStart": JSFunction.new(PSModChatbatsAbilities._terrainshift_onStart_65, true), "flags": {}, "name": "Terrain Shift", "rating": 5, "num": -117, "shortDesc": "Sets terrain depending on HP value."},
	"dragonsjaw": {"onBasePower": JSFunction.new(PSModChatbatsAbilities._dragonsjaw_onBasePower_66, true), "onTryHit": JSFunction.new(PSModChatbatsAbilities._dragonsjaw_onTryHit_67, true), "onModifyMovePriority": -2, "onModifyMove": JSFunction.new(PSModChatbatsAbilities._dragonsjaw_onModifyMove_68, true), "flags": {}, "name": "Dragon's Jaw", "rating": 5, "num": -118, "shortDesc": "Serene Grace + Bite attacks are Dragon type."},
	"corrosivesoul": {"onStart": JSFunction.new(PSModChatbatsAbilities._corrosivesoul_onStart_69, true), "condition": {"effectType": "Terrain", "duration": 5, "durationCallback": JSFunction.new(PSModChatbatsAbilities._corrosivesoul_durationCallback_70, true), "onFieldStart": JSFunction.new(PSModChatbatsAbilities._corrosivesoul_onFieldStart_71, true), "onResidualOrder": 5, "onResidualSubOrder": 2, "onResidual": JSFunction.new(PSModChatbatsAbilities._corrosivesoul_onResidual_72, true), "onFieldResidualOrder": 27, "onFieldResidualSubOrder": 7, "onFieldEnd": JSFunction.new(PSModChatbatsAbilities._corrosivesoul_onFieldEnd_73, true)}, "flags": {}, "name": "Corrosive Soul", "rating": 5, "num": -119, "shortDesc": "Sets Corrosive Terrian: active Pokemon hit each other with Smog."},
	"oceanicblessing": {"onSwitchInPriority": -2, "onStart": JSFunction.new(PSModChatbatsAbilities._oceanicblessing_onStart_74, true), "onWeatherChange": JSFunction.new(PSModChatbatsAbilities._oceanicblessing_onWeatherChange_75, true), "onAllyModifyAtkPriority": 3, "onAllyModifyAtk": JSFunction.new(PSModChatbatsAbilities._oceanicblessing_onAllyModifyAtk_76, true), "onAllyModifySpDPriority": 4, "onAllyModifySpD": JSFunction.new(PSModChatbatsAbilities._oceanicblessing_onAllyModifySpD_77, true), "flags": {"failroleplay": 1, "noreceiver": 1, "noentrain": 1, "notrace": 1, "breakable": 1}, "name": "Oceanic Blessing", "rating": 5, "num": -120, "shortDesc": "Flower Gift but Kyogre"},
	"autospin": {"onResidual": JSFunction.new(PSModChatbatsAbilities._autospin_onResidual_78, true), "flags": {}, "name": "Auto Spin", "rating": 5, "num": -121, "shortDesc": "Use Metronome at end of turn."},
	"corrosion": {"inherit": true, "onModifyMovePriority": -5, "onModifyMove": JSFunction.new(PSModChatbatsAbilities._corrosion_onModifyMove_79, true), "shortDesc": "This Pokemon can poison a Pokemon regardless of its typing and hit them with Poison moves."},
	"jellobody": {"onTryHit": JSFunction.new(PSModChatbatsAbilities._jellobody_onTryHit_80, true), "onModifyMove": JSFunction.new(PSModChatbatsAbilities._jellobody_onModifyMove_81, true), "flags": {"breakable": 1}, "name": "Jello Body", "rating": 5, "num": -122, "shortDesc": "Immune to pivot moves, heals 50% HP when hit by one. All moves drain 50%."},
	"nibblenibble": {"onPrepareHit": JSFunction.new(PSModChatbatsAbilities._nibblenibble_onPrepareHit_82, true), "onSourceModifySecondaries": JSFunction.new(PSModChatbatsAbilities._nibblenibble_onSourceModifySecondaries_83, true), "flags": {}, "name": "Nibble Nibble", "rating": 5, "num": -123, "shortDesc": "Parental Bond but for Bite moves."},
}

static func _thickfat_onUpdate_1(battle, pokemon = null):
	if JS.seq(pokemon.status, "brn"):
		battle.add("-activate", pokemon, "ability: Thick Fat")
		pokemon.cureStatus()

static func _thickfat_onSetStatus_2(battle, status = null, target = null, source = null, effect = null):
	if (not JS.seq(JS.getp(status, "id"), "brn")):
		return null
	if (null if JS.nullish((effect)) else JS.getp((effect), "status")):
		battle.add("-immune", target, "[from] ability: Thick Fat")
	return false

static func _callillumise_onDamage_3(battle, damage = null, target = null, source = null, effect = null):
	if (((damage >= JS.to_num(target.hp))) and (not (JS.truthy(JS.getp(target.m, "called"))))):
		battle.add("-ability", target, "Call Illumise")
		JS.setp(battle.effectState, "callillumise", true)
		return (target.hp - 1)

static func _callillumise_onUpdate_4(battle, pokemon = null):
	if not (JS.truthy(JS.getp(battle.effectState, "callillumise"))):
		return null
	battle.add("-message", "Volbeat calls upon Illumise for aid!")
	var newMoves = ["bugbuzz", "icebeam", "thunderbolt", "quiverdance"]
	var _f1 = func(move = null):
		var moveData = battle.dex.moves.get_(move)
		return {"move": JS.getp(moveData, "name"), "id": JS.getp(moveData, "id"), "pp": JS.getp(moveData, "pp"), "maxpp": JS.getp(moveData, "pp"), "target": JS.getp(moveData, "target"), "disabled": false, "used": false}
	pokemon.moveSlots = JS.map(newMoves, _f1)
	JS.setp((pokemon), "baseMoveSlots", JS.arr_slice(pokemon.moveSlots))
	pokemon.cureStatus()
	pokemon.clearBoosts()
	battle.add("-clearboost", pokemon, "[from] ability: Call Illumise", "[silent]")
	for _k2 in JS.keys(pokemon.volatiles):
		var volatile = _k2
		battle.add("-end", pokemon, volatile)
	pokemon.clearVolatile(true)
	pokemon.formeChange("Illumise", JS.NULL, true)
	battle.heal(pokemon.maxhp)
	pokemon.setAbility("Tinted Lens", JS.NULL, JS.NULL, true)
	pokemon.baseAbility = pokemon.ability
	JS.setp(pokemon.m, "called", true)
	battle.add("-ability", pokemon, "Tinted Lens")

static func _callvolbeat_onDamage_5(battle, damage = null, target = null, source = null, effect = null):
	if (((damage >= JS.to_num(target.hp))) and (not (JS.truthy(JS.getp(target.m, "called"))))):
		battle.add("-ability", target, "Call Volbeat")
		JS.setp(battle.effectState, "callvolbeat", true)
		return (target.hp - 1)

static func _callvolbeat_onUpdate_6(battle, pokemon = null):
	if not (JS.truthy(JS.getp(battle.effectState, "callvolbeat"))):
		return null
	battle.add("-message", "Illumise calls upon Volbeat for aid!")
	var newMoves = ["victorydance", "lunge", "mightycleave", "earthquake"]
	var _f1 = func(move = null):
		var moveData = battle.dex.moves.get_(move)
		return {"move": JS.getp(moveData, "name"), "id": JS.getp(moveData, "id"), "pp": JS.getp(moveData, "pp"), "maxpp": JS.getp(moveData, "pp"), "target": JS.getp(moveData, "target"), "disabled": false, "used": false}
	pokemon.moveSlots = JS.map(newMoves, _f1)
	JS.setp((pokemon), "baseMoveSlots", JS.arr_slice(pokemon.moveSlots))
	pokemon.cureStatus()
	pokemon.clearBoosts()
	battle.add("-clearboost", pokemon, "[from] ability: Call Volbeat", "[silent]")
	for _k2 in JS.keys(pokemon.volatiles):
		var volatile = _k2
		battle.add("-end", pokemon, volatile)
	pokemon.clearVolatile(true)
	pokemon.formeChange("Volbeat", JS.NULL, true)
	battle.heal(pokemon.maxhp)
	pokemon.setAbility("Dancer", JS.NULL, JS.NULL, true)
	pokemon.baseAbility = pokemon.ability
	JS.setp(pokemon.m, "called", true)
	battle.add("-ability", pokemon, "Dancer")

static func _shortfuse_onDamage_7(battle, damage = null, target = null, source = null, effect = null):
	if (damage >= JS.to_num(target.hp)):
		battle.add("-ability", target, "Short Fuse")
		JS.setp(battle.effectState, "shortfuse", true)
		return (target.hp - 1)

static func _shortfuse_onUpdate_8(battle, pokemon = null):
	if JS.truthy(JS.getp(battle.effectState, "shortfuse")):
		JS.del(battle.effectState, "shortfuse")
		battle.actions.useMove("explosion", pokemon)
	battle.checkFainted()

static func _hydroelectricdam_onDamagingHit_9(battle, damage = null, target = null, source = null, move = null):
	battle.field.setWeather("raindance")

static func _frozenarmor_onTryHit_10(battle, target = null, source = null, move = null):
	if (not (JS.getp(move, "category") == "Status")):
		battle.add("-ability", target, "Frozen Armor")
		JS.setp(move, "basePower", JS.max_((JS.getp(move, "basePower") - 20), 0))

static func _frozenarmor_onUpdate_11(battle, pokemon = null):
	if (((not JS.seq(JS.getp(pokemon.species, "id"), "glastrier"))) or (not (JS.truthy(pokemon.hp)))):
		return null
	if (JS.to_num(pokemon.hp) < JS.div(pokemon.maxhp, 2)):
		if (((not JS.seq(JS.getp(pokemon.species, "id"), "calyrexice"))) and (JS.seq(pokemon.ability, "frozenarmor"))):
			pokemon.formeChange("Calyrex-Ice", JS.NULL, true)
			battle.add("-message", "Glastrier's Frozen Armor has shattered!")
			pokemon.baseAbility = pokemon.ability

static func _flipflop_onTryHit_12(battle, target = null, source = null, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "contact")):
		var flipFlopBoosts = false
		var invertedBoosts = {}
		for _k1 in JS.keys(source.boosts):
			var stat = _k1
			if (JS.to_num(JS.getp(source.boosts, stat)) > 0):
				JS.setp(invertedBoosts, stat, (-2 * JS.to_num(JS.getp(source.boosts, stat))))
				if not (flipFlopBoosts):
					battle.add("-ability", target, "Flip Flop")
					flipFlopBoosts = true
		battle.boost(invertedBoosts, source, target)

static func _grasspelt_onDamagingHit_13(battle, damage = null, target = null, source = null, move = null):
	battle.field.setTerrain("grassyterrain")

static func _aquaveil_onStart_14(battle, pokemon = null):
	battle.add("-start", pokemon, "Aqua Ring")

static func _aquaveil_onResidual_15(battle, pokemon = null):
	battle.heal(JS.div(pokemon.baseMaxhp, 16))

static func _aquaveil_onSourceModifyAtk_16(battle, atk = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Fire"):
		return battle.chainModify(0.5)

static func _aquaveil_onSourceModifySpA_17(battle, atk = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Fire"):
		return battle.chainModify(0.5)

static func _aquaveil_onModifyAtk_18(battle, atk = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Water"):
		return battle.chainModify(2)

static func _aquaveil_onModifySpA_19(battle, atk = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Water"):
		return battle.chainModify(2)

static func _stillwater_onAnyModifyBoost_20(battle, boosts = null, pokemon = null):
	var unawareUser = JS.getp(battle.effectState, "target")
	if JS.seq(unawareUser, pokemon):
		return null
	if ((JS.seq(unawareUser, battle.activePokemon)) and (JS.seq(pokemon, battle.activeTarget))):
		JS.setp(boosts, "def", 0)
		JS.setp(boosts, "spd", 0)
		JS.setp(boosts, "evasion", 0)
	if ((JS.seq(pokemon, battle.activePokemon)) and (JS.seq(unawareUser, battle.activeTarget))):
		JS.setp(boosts, "atk", 0)
		JS.setp(boosts, "def", 0)
		JS.setp(boosts, "spa", 0)
		JS.setp(boosts, "accuracy", 0)

static func _stillwater_onTryHit_21(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and ((JS.getp(move, "type") == "Water"))):
		if not (JS.truthy(battle.heal(JS.div(target.baseMaxhp, 4)))):
			battle.add("-immune", target, "[from] ability: Still Water")
		return JS.NULL

static func _kingofthehill_onDamage_22(battle, damage = null, target = null, source = null, effect = null):
	if JS.seq((null if JS.nullish(effect) else JS.getp(effect, "id")), "stealthrock"):
		return false

static func _kingofthehill_onTryHit_23(battle, target = null, source = null, move = null):
	if (((JS.getp(move, "type") == "Rock")) and (not (JS.truthy(target.activeTurns)))):
		battle.add("-immune", target, "[from] ability: King of the Hill")
		return JS.NULL

static func _kingofthehill_onBasePower_24(battle, basePower = null, attacker = null, defender = null, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "slicing")):
		battle.debug("Sharpness boost")
		return battle.chainModify(1.5)

static func _kingofthehill_onStart_25(battle, pokemon = null):
	battle.add("-ability", pokemon, "King of the Hill")
	var _it1 = pokemon.side.foeSidesWithConditions()
	var _i2 = 0
	while _i2 < _it1.size():
		var side = _it1[_i2]
		_i2 += 1
		side.addSideCondition("kingofthehill")

static func _kingofthehill_onEnd_26(battle, pokemon = null):
	var _it1 = JS.getp(pokemon, "side").foeSidesWithConditions()
	var _i2 = 0
	while _i2 < _it1.size():
		var side = _it1[_i2]
		_i2 += 1
		if JS.truthy(side.getSideCondition("kingofthehill")):
			side.removeSideCondition("kingofthehill")

static func _omnivore_onDamagingHit_27(battle, damage = null, target = null, source = null, move = null):
	if not (JS.truthy(target.hp)):
		return null
	battle.add("-activate", target, "ability: Omnivore")
	target.addVolatile("stockpile")

static func _pseudowoodo_onDamage_28(battle, damage = null, target = null, source = null, effect = null):
	if ((((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Move")) and (JS.includes(["sudowoodo"], JS.getp(target.species, "id")))):
		battle.add("-activate", target, "ability: Pseudowoodo")
		JS.setp(battle.effectState, "rock", true)
		return 0

static func _pseudowoodo_onCriticalHit_29(battle, target = null, source = null, move = null):
	if not (target):
		return null
	if not (JS.includes(["sudowoodo"], JS.getp(target.species, "id"))):
		return null
	var hitSub = ((((JS.truthy(JS.getp(target.volatiles, "substitute"))) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "bypasssub")))))) and (not (((JS.getp(move, "infiltrates")) and ((JS.to_num(battle.gen) >= 6))))))
	if hitSub:
		return null
	if not (target.runImmunity(JS.getp(move, "type"))):
		return null
	return false

static func _pseudowoodo_onEffectiveness_30(battle, typeMod = null, target = null, type = null, move = null):
	if ((not (target)) or ((JS.getp(move, "category") == "Status"))):
		return null
	if not (JS.includes(["sudowoodo"], JS.getp(target.species, "id"))):
		return null
	var hitSub = ((((JS.truthy(JS.getp(target.volatiles, "substitute"))) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "bypasssub")))))) and (not (((JS.getp(move, "infiltrates")) and ((JS.to_num(battle.gen) >= 6))))))
	if hitSub:
		return null
	if not (target.runImmunity(JS.getp(move, "type"))):
		return null
	return 0

static func _pseudowoodo_onUpdate_31(battle, pokemon = null):
	if ((JS.includes(["sudowoodo"], JS.getp(pokemon.species, "id"))) and (JS.truthy(JS.getp(battle.effectState, "rock")))):
		var speciesid = "Sudowoodo-Rock"
		pokemon.formeChange(speciesid, battle.effect, true)
		battle.damage(JS.div(pokemon.baseMaxhp, 8), pokemon, pokemon, battle.dex.species.get_(speciesid))

static func _magicguard_onDamage_32(battle, damage = null, target = null, source = null, effect = null):
	if JS.truthy(target.side.getSideCondition("kingofthehill")):
		var hazards = ["stealthrock", "spikes", "toxicspikes", "stickyweb"]
		if ((JS.truthy(effect)) and (JS.includes(hazards, JS.getp(effect, "id")))):
			return null
	if (not (JS.getp(effect, "effectType") == "Move")):
		if (JS.getp(effect, "effectType") == "Ability"):
			battle.add("-activate", source, ("ability: " + JS.getp(effect, "name")))
		return false

static func _disguise_onDamage_33(battle, damage = null, target = null, source = null, effect = null):
	if ((((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Move")) and (JS.includes(["mimikyu", "mimikyutotem"], JS.getp(target.species, "id")))):
		battle.add("-activate", target, "ability: Disguise")
		JS.setp(battle.effectState, "busted", true)
		return 0

static func _disguise_onCriticalHit_34(battle, target = null, source = null, move = null):
	if not (target):
		return null
	if not (JS.includes(["mimikyu", "mimikyutotem"], JS.getp(target.species, "id"))):
		return null
	var hitSub = ((((JS.truthy(JS.getp(target.volatiles, "substitute"))) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "bypasssub")))))) and (not (((JS.getp(move, "infiltrates")) and ((JS.to_num(battle.gen) >= 6))))))
	if hitSub:
		return null
	if not (target.runImmunity(JS.getp(move, "type"))):
		return null
	return false

static func _disguise_onEffectiveness_35(battle, typeMod = null, target = null, type = null, move = null):
	if ((not (target)) or ((JS.getp(move, "category") == "Status"))):
		return null
	if not (JS.includes(["mimikyu", "mimikyutotem"], JS.getp(target.species, "id"))):
		return null
	var hitSub = ((((JS.truthy(JS.getp(target.volatiles, "substitute"))) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "bypasssub")))))) and (not (((JS.getp(move, "infiltrates")) and ((JS.to_num(battle.gen) >= 6))))))
	if hitSub:
		return null
	if not (target.runImmunity(JS.getp(move, "type"))):
		return null
	return 0

static func _disguise_onUpdate_36(battle, pokemon = null):
	if ((JS.includes(["mimikyu", "mimikyutotem"], JS.getp(pokemon.species, "id"))) and (JS.truthy(JS.getp(battle.effectState, "busted")))):
		var speciesid = ("Mimikyu-Busted-Totem" if JS.seq(JS.getp(pokemon.species, "id"), "mimikyutotem") else "Mimikyu-Busted")
		pokemon.formeChange(speciesid, battle.effect, true)
		battle.damage(JS.div(pokemon.baseMaxhp, 8), pokemon, pokemon, battle.dex.species.get_(speciesid))
	if ((JS.seq(JS.getp(pokemon.species, "id"), "mimikyubusted")) and (JS.seq(pokemon.ability, "disguise"))):
		pokemon.setAbility("Perish Body")
		pokemon.baseAbility = pokemon.ability

static func _gulpmissile_onTryHit_37(battle, target = null, source = null, move = null):
	if (((((not JS.seq(target, source))) and ((JS.getp(move, "type") == "Water")))) and (JS.seq(JS.getp(target.species, "id"), "cramorantgulping"))):
		if not (JS.truthy(battle.boost({"spa": 1}))):
			battle.add("-immune", target, "[from] ability: Gulp Missile")
		return JS.NULL
	if (((((not JS.seq(target, source))) and ((JS.getp(move, "type") == "Electric")))) and (JS.seq(JS.getp(target.species, "id"), "cramorantgorging"))):
		if not (JS.truthy(battle.boost({"spa": 1}))):
			battle.add("-immune", target, "[from] ability: Gulp Missile")
		return JS.NULL
	return null

static func _protean_onPrepareHit_38(battle, source = null, target = null, move = null):
	if ((((((JS.getp(move, "hasBounced")) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "futuremove"))))) or ((JS.getp(move, "sourceEffect") == "snatch")))) or (JS.getp(move, "callsMove"))):
		return null
	var type = JS.getp(move, "type")
	if ((((type) and ((not (type == "???"))))) and ((not JS.seq(JS.join(source.getTypes()), type)))):
		if not (source.setType(type)):
			return null
		battle.add("-start", source, "typechange", type, "[from] ability: Protean")

static func _berserk_onUpdate_39(battle, pokemon = null):
	if (((((not JS.seq(JS.getp(pokemon.species, "id"), "infernape"))) or (not (JS.truthy(pokemon.hp))))) or (JS.truthy(JS.getp(pokemon.m, "triggeredBerserk")))):
		return null
	if (JS.to_num(pokemon.hp) < JS.div(pokemon.maxhp, 2)):
		battle.boost({"spa": 1}, pokemon, pokemon)
		JS.setp(pokemon.m, "triggeredBerserk", true)

static func _bloodsoakedcrescent_onStart_40(battle, pokemon = null):
	battle.add("-ability", pokemon, "Blood-Soaked Crescent")

static func _bloodsoakedcrescent_onModifyAtk_41(battle, atk = null, pokemon = null):
	if JS.truthy(JS.getp(pokemon.volatiles, "dynamax")):
		return null
	battle.debug("bsc Attack boost")
	return battle.chainModify(1.5)

static func _bloodsoakedcrescent_onAfterMove_42(battle, pokemon = null):
	if JS.seq((null if JS.nullish(JS.getp(pokemon.volatiles, "bloodsoakedcrescent")) else JS.getp(JS.getp(pokemon.volatiles, "bloodsoakedcrescent"), "duration")), 1):
		pokemon.removeVolatile("bloodsoakedcrescent")
		battle.add("-end", pokemon, "Blood-Soaked Rage")

static func _bloodsoakedcrescent_onAfterMoveSecondarySelf_43(battle, pokemon = null, source = null, move = null):
	if JS.seq(JS.getp(move, "id"), "dragondance"):
		return null
	if not (JS.truthy(JS.getp(pokemon.volatiles, "bloodsoakedcrescent"))):
		battle.add("-start", pokemon, "Blood-Soaked Rage")
	pokemon.addVolatile("bloodsoakedcrescent")

static func _bloodsoakedcrescent_onResidual_44(battle, target = null):
	if JS.seq(target.status, "slp"):
		JS.del(target.volatiles, "bloodsoakedcrescent")
	JS.setp(battle.effectState, "trueDuration", JS.to_num(JS.getp(battle.effectState, "trueDuration")) - 1)

static func _bloodsoakedcrescent_onStart_45(battle, target = null, source = null, effect = null):
	JS.setp(battle.effectState, "trueDuration", battle.random(2, 4))
	JS.setp(battle.effectState, "move", battle.activeMove)

static func _bloodsoakedcrescent_onRestart_46(battle):
	if (JS.to_num(JS.getp(battle.effectState, "trueDuration")) >= 2):
		JS.setp(battle.effectState, "duration", 2)

static func _bloodsoakedcrescent_onEnd_47(battle, target = null):
	if (JS.to_num(JS.getp(battle.effectState, "trueDuration")) > 1):
		return null
	target.addVolatile("confusion")

static func _bloodsoakedcrescent_onLockMove_48(battle, pokemon = null):
	if JS.truthy(JS.getp(pokemon.volatiles, "dynamax")):
		return null
	return JS.getp(battle.effectState, "move")

static func _powerspot_onChargeMove_49(battle, pokemon = null, target = null, move = null):
	battle.debug(("power spot - remove charge turn for " + JS.string(JS.getp(move, "id"))))
	battle.attrLastMove("[still]")
	battle.addMove("-anim", pokemon, JS.getp(move, "name"), target)
	return false

static func _powerspot_onAfterMoveSecondarySelf_50(battle, pokemon = null, target = null, move = null):
	if JS.truthy(pokemon.getVolatile("mustrecharge")):
		pokemon.removeVolatile("mustrecharge")
		battle.add("-end", pokemon, "mustrecharge")

static func _biogenesis_onBeforeSwitchIn_51(battle, pokemon = null):
	if JS.truthy(JS.getp(pokemon.m, "didRandomMoves")):
		return null
	var moves = battle.dex.moves.all()
	var newMoves = []
	while (newMoves.size() < 8):
		var newMove = battle.sample(moves)
		if JS.seq(JS.getp(newMove, "basePower"), 1):
			continue
		if JS.getp(newMove, "isMax"):
			continue
		var _f1 = func(x = null):
			return JS.getp(x, "id")
		if JS.includes(JS.map(newMoves, _f1), JS.getp(newMove, "id")):
			continue
		newMoves.append(newMove)
	var _f2 = func(move = null):
		var moveData = battle.dex.moves.get_(move)
		return {"move": JS.getp(moveData, "name"), "id": JS.getp(moveData, "id"), "pp": JS.getp(moveData, "pp"), "maxpp": JS.getp(moveData, "pp"), "target": JS.getp(moveData, "target"), "disabled": false, "used": false}
	pokemon.moveSlots = JS.map(newMoves, _f2)
	JS.setp((pokemon), "baseMoveSlots", JS.arr_slice(pokemon.moveSlots))
	JS.setp(pokemon.m, "didRandomMoves", true)

static func _biogenesis_onSwitchIn_52(battle, pokemon = null):
	if not (pokemon):
		return null
	if not (JS.truthy(JS.getp(pokemon.m, "hasTypeChanged"))):
		battle.add("-ability", pokemon, "Biogenesis")
		battle.add("-anim", pokemon, "Growth", pokemon)
		battle.add("-message", "Mew evolves into a new form with its Biogenesis!")
	var _f1 = func(slot = null):
		return battle.dex.moves.get_(JS.getp(slot, "id"))
	var _f2 = func(move = null):
		return (not (JS.getp(move, "category") == "Status"))
	var attackingMoves = JS.filter(JS.map(pokemon.baseMoveSlots, _f1), _f2)
	var _f3 = func(move_2 = null):
		return JS.getp(move_2, "type")
	var types = (([] + JS.iter(JSSet.new(JS.map(JS.arr_slice(attackingMoves, 0, 2), _f3)))) if JS.truthy(attackingMoves.size()) else pokemon.types)
	pokemon.setType(types)
	pokemon.baseTypes = pokemon.types
	JS.setp(pokemon.m, "hasTypeChanged", true)
	battle.add("-start", pokemon, "typechange", JS.join(((pokemon.illusion if (pokemon.illusion) else pokemon)).getTypes(true), "/"), "[silent]")

static func _orichalcumpulse_onStart_53(battle, pokemon = null):
	pokemon.updateMaxHp()
	if battle.field.setWeather("sunnyday"):
		battle.add("-activate", pokemon, "Orichalcum Pulse", "[source]")
	elif battle.field.isWeather("sunnyday"):
		battle.add("-activate", pokemon, "ability: Orichalcum Pulse")

static func _orichalcumpulse_onModifyAtk_54(battle, atk = null, pokemon = null):
	if JS.includes(["sunnyday", "desolateland"], pokemon.effectiveWeather()):
		battle.debug("Orichalcum boost")
		return battle.chainModify([5461, 4096])

static func _hailmary_onStart_55(battle, pokemon = null):
	battle.add("-activate", pokemon, "ability: Hail Mary")

static func _hailmary_onModifySpe_56(battle, spe = null, pokemon = null):
	if battle.field.isWeather(["hail", "snowscape"]):
		battle.debug("hail mary spe boost")
		return battle.chainModify(2)

static func _hailmary_onModifyAtk_57(battle, atk = null, pokemon = null):
	if battle.field.isWeather(["hail", "snowscape"]):
		battle.debug("hail mary atk boost")
		return battle.chainModify(1.5)

static func _hailmary_onSourceModifyAccuracy_58(battle, accuracy = null, target = null, source = null, move = null):
	if battle.field.isWeather(["hail", "snowscape"]):
		if (((JS.getp(move, "category") == "Physical")) and ((JS.type_of(accuracy) == "number"))):
			return battle.chainModify([3277, 4096])

static func _brainfreeze_onModifyCritRatio_59(battle, critRatio = null, source = null, target = null):
	if ((target) and (((JS.seq(target.status, "frostbite")) or (battle.field.isWeather("snowscape"))))):
		return 5

static func _neutralizinggas_onStart_60(battle, pokemon = null):
	battle.add("-ability", pokemon, "Neutralizing Gas")

static func _terawheel_onStart_61(battle, pokemon = null):
	pokemon.canTerastallize = JS.NULL

static func _terawheel_onResidual_62(battle, source = null):
	var _f1 = func(i = null):
		return (not JS.seq(i, JS.getp(source.getTypes(), 0)))
	var type = battle.sample(JS.filter(battle.dex.types.names(), _f1))
	if source.setType(type):
		battle.add("-start", source, "typechange", type, "[from] ability: Tera Wheel")

static func _download_onUpdate_63(battle, pokemon = null):
	if (((JS.getp(pokemon.species, "name") == "Genesect-Burn")) and (pokemon.terastallized)):
		pokemon.setAbility("Drought", JS.NULL, JS.NULL, true)
		pokemon.baseAbility = pokemon.ability
		battle.add("-ability", pokemon, "Drought")
	if (((JS.getp(pokemon.species, "name") == "Genesect-Chill")) and (pokemon.terastallized)):
		pokemon.setAbility("Snow Warning", JS.NULL, JS.NULL, true)
		pokemon.baseAbility = pokemon.ability
		battle.add("-ability", pokemon, "Snow Warning")
	if (((JS.getp(pokemon.species, "name") == "Genesect-Douse")) and (pokemon.terastallized)):
		pokemon.setAbility("Drizzle", JS.NULL, JS.NULL, true)
		pokemon.baseAbility = pokemon.ability
		battle.add("-ability", pokemon, "Drizzle")
	if (((JS.getp(pokemon.species, "name") == "Genesect-Shock")) and (pokemon.terastallized)):
		pokemon.setAbility("Electric Surge", JS.NULL, JS.NULL, true)
		pokemon.baseAbility = pokemon.ability
		battle.add("-ability", pokemon, "Electric Surge")

static func _battlerage_onDamagingHit_64(battle, damage = null, target = null, source = null, effect = null):
	battle.boost({"atk": 1})

static func _terrainshift_onStart_65(battle, source = null):
	if (JS.to_num(source.hp) >= JS.to_num(source.maxhp)):
		source.setType("Electric")
		battle.field.setTerrain("electricterrain")
		battle.add("-start", source, "typechange", "Electric", "[silent]")
	elif (JS.to_num(source.hp) >= JS.div(((2 * source.maxhp)), 3)):
		source.setType("Fairy")
		battle.field.setTerrain("mistyterrain")
		battle.add("-start", source, "typechange", "Fairy", "[silent]")
	elif (JS.to_num(source.hp) >= JS.div(source.maxhp, 3)):
		source.setType("Grass")
		battle.field.setTerrain("grassyterrain")
		battle.add("-start", source, "typechange", "Grass", "[silent]")
	else:
		source.setType("Psychic")
		battle.field.setTerrain("psychicterrain")
		battle.add("-start", source, "typechange", "Psychic", "[silent]")

static func _dragonsjaw_onBasePower_66(battle, basePower = null, attacker = null, defender = null, move = null):
	if ((defender.hasType("Dragon")) and (defender.hasType("Steel"))):
		return battle.chainModify(1.5)
	elif defender.hasType("Dragon"):
		return battle.chainModify(2.25)
	elif defender.hasType("Steel"):
		return null
	else:
		return battle.chainModify(1.5)

static func _dragonsjaw_onTryHit_67(battle, target = null, source = null, move = null):
	if target.hasType("Fairy"):
		return JS.NULL

static func _dragonsjaw_onModifyMove_68(battle, move = null):
	if JS.truthy(JS.getp(move, "secondaries")):
		battle.debug("doubling secondary chance")
		var _it1 = JS.getp(move, "secondaries")
		var _i2 = 0
		while _i2 < _it1.size():
			var secondary = _it1[_i2]
			_i2 += 1
			if JS.truthy(JS.getp(secondary, "chance")):
				JS.setp(secondary, "chance", JS.getp(secondary, "chance") * 2)
	if JS.truthy((null if JS.nullish(JS.getp(move, "self")) else JS.getp(JS.getp(move, "self"), "chance"))):
		JS.setp(JS.getp(move, "self"), "chance", JS.getp(JS.getp(move, "self"), "chance") * 2)

static func _corrosivesoul_onStart_69(battle, source = null):
	battle.field.setTerrain("corrosivesoul")

static func _corrosivesoul_durationCallback_70(battle, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasItem("terrainextender")):
		return 8
	return 5

static func _corrosivesoul_onFieldStart_71(battle, field = null, source = null, effect = null):
	if ((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Ability"):
		battle.add("-fieldstart", "move: Corrosive Soul", ("[from] ability: " + JS.getp(effect, "name")), ("[of] " + JS.string(source)))
	else:
		battle.add("-fieldstart", "move: Corrosive Soul")

static func _corrosivesoul_onResidual_72(battle, pokemon = null):
	var move = battle.dex.getActiveMove("smog")
	JS.setp(move, "accuracy", 100)
	var target = JS.getp(pokemon.foes(), 0)
	if ((target) and (not (target.fainted))):
		battle.actions.useMove(move, pokemon, {"target": target})

static func _corrosivesoul_onFieldEnd_73(battle):
	battle.add("-fieldend", "move: Corrosive Soul")

static func _oceanicblessing_onStart_74(battle, pokemon = null):
	battle.singleEvent("WeatherChange", battle.effect, battle.effectState, pokemon)

static func _oceanicblessing_onWeatherChange_75(battle, pokemon = null):
	if ((((not (pokemon.isActive)) or ((not (JS.getp(pokemon.baseSpecies, "baseSpecies") == "Kyogre"))))) or (pokemon.transformed)):
		return null
	if not (JS.truthy(pokemon.hp)):
		return null
	if JS.includes(["raindance", "primordialsea"], pokemon.effectiveWeather()):
		if (not JS.seq(JS.getp(pokemon.species, "id"), "kyogreprimal")):
			pokemon.formeChange("Kyogre-Primal", battle.effect, false)
	else:
		if JS.seq(JS.getp(pokemon.species, "id"), "kyogreprimal"):
			pokemon.formeChange("kyogre", battle.effect, false)

static func _oceanicblessing_onAllyModifyAtk_76(battle, atk = null, pokemon = null):
	if (not JS.seq(JS.getp(JS.getp(JS.getp(battle.effectState, "target"), "baseSpecies"), "baseSpecies"), "Kyogre")):
		return null
	if JS.includes(["raindance", "primordialsea"], pokemon.effectiveWeather()):
		return battle.chainModify(1.5)

static func _oceanicblessing_onAllyModifySpD_77(battle, spd = null, pokemon = null):
	if (not JS.seq(JS.getp(JS.getp(JS.getp(battle.effectState, "target"), "baseSpecies"), "baseSpecies"), "Kyogre")):
		return null
	if JS.includes(["raindance", "primordialsea"], pokemon.effectiveWeather()):
		return battle.chainModify(1.5)

static func _autospin_onResidual_78(battle, pokemon = null, s = null, effect = null):
	var move = battle.dex.getActiveMove("metronome")
	var target = JS.getp(pokemon.foes(), 0)
	if ((((target) and (not (target.fainted)))) and ((JS.to_num(pokemon.hp) >= JS.div(pokemon.maxhp, 2)))):
		battle.actions.useMove(move, pokemon, {"target": target, "sourceEffect": effect})
	elif ((((target) and (not (target.fainted)))) and ((JS.to_num(pokemon.hp) <= JS.div(pokemon.maxhp, 10)))):
		battle.actions.useMove(move, pokemon, {"target": target, "sourceEffect": effect})
		battle.actions.useMove(move, pokemon, {"target": target, "sourceEffect": effect})
		battle.actions.useMove(move, pokemon, {"target": target, "sourceEffect": effect})
	elif ((target) and (not (target.fainted))):
		battle.actions.useMove(move, pokemon, {"target": target, "sourceEffect": effect})
		battle.actions.useMove(move, pokemon, {"target": target, "sourceEffect": effect})

static func _corrosion_onModifyMove_79(battle, move = null):
	if not (JS.truthy(JS.getp(move, "ignoreImmunity"))):
		JS.setp(move, "ignoreImmunity", {})
	if (not JS.seq(JS.getp(move, "ignoreImmunity"), true)):
		JS.setp(JS.getp(move, "ignoreImmunity"), "Poison", true)

static func _jellobody_onTryHit_80(battle, pokemon = null, target = null, move = null):
	if JS.getp(move, "selfSwitch"):
		battle.add("-immune", pokemon, "[from] ability: Jello Body")
		battle.heal(JS.div(target.baseMaxhp, 2))
		return JS.NULL

static func _jellobody_onModifyMove_81(battle, move = null, source = null, target = null):
	JS.setp(move, "drain", [1, 2])

static func _nibblenibble_onPrepareHit_82(battle, source = null, target = null, move = null):
	if (((((((((((((((((JS.getp(move, "category") == "Status")) or (JS.truthy(JS.getp(move, "multihit"))))) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "noparentalbond"))))) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "charge"))))) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "futuremove"))))) or (JS.getp(move, "spreadHit")))) or (JS.getp(move, "isZ")))) or (JS.getp(move, "isMax")))) or (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "bite"))))):
		return null
	JS.setp(move, "multihit", 2)
	JS.setp(move, "multihitType", "parentalbond")

static func _nibblenibble_onSourceModifySecondaries_83(battle, secondaries = null, target = null, source = null, move = null):
	if ((((JS.seq(JS.getp(move, "multihitType"), "parentalbond")) and (JS.seq(JS.getp(move, "id"), "secretpower")))) and ((JS.to_num(JS.getp(move, "hit")) < 2))):
		var _f1 = func(effect = null):
			return JS.seq(JS.getp(effect, "volatileStatus"), "flinch")
		return JS.filter(secondaries, _f1)

