class_name PSModGen3Abilities
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen3/abilities.ts.

static var Abilities: Dictionary = {
	"airlock": {"inherit": true, "onSwitchInPriority": 4, "onAfterEntryHazard": JSFunction.new(PSModGen3Abilities._airlock_onAfterEntryHazard_1, true), "onSwitchIn": null},
	"cloudnine": {"inherit": true, "onSwitchInPriority": 4, "onAfterEntryHazard": JSFunction.new(PSModGen3Abilities._cloudnine_onAfterEntryHazard_2, true), "onSwitchIn": null},
	"cutecharm": {"inherit": true, "onDamagingHit": JSFunction.new(PSModGen3Abilities._cutecharm_onDamagingHit_3, true)},
	"drizzle": {"inherit": true, "onSwitchInPriority": 3, "onAfterEntryHazard": JSFunction.new(PSModGen3Abilities._drizzle_onAfterEntryHazard_4, true), "onSwitchIn": null},
	"drought": {"inherit": true, "onSwitchInPriority": 3, "onAfterEntryHazard": JSFunction.new(PSModGen3Abilities._drought_onAfterEntryHazard_5, true), "onSwitchIn": null},
	"effectspore": {"inherit": true, "onDamagingHit": JSFunction.new(PSModGen3Abilities._effectspore_onDamagingHit_6, true)},
	"flamebody": {"inherit": true, "onDamagingHit": JSFunction.new(PSModGen3Abilities._flamebody_onDamagingHit_7, true)},
	"flashfire": {"inherit": true, "onTryHit": JSFunction.new(PSModGen3Abilities._flashfire_onTryHit_8, true)},
	"forecast": {"inherit": true, "onSwitchInPriority": 3, "onAfterEntryHazard": JSFunction.new(PSModGen3Abilities._forecast_onAfterEntryHazard_9, true), "onSwitchIn": null, "flags": {}},
	"hustle": {"inherit": true, "onSourceModifyAccuracy": JSFunction.new(PSModGen3Abilities._hustle_onSourceModifyAccuracy_10, true)},
	"intimidate": {"inherit": true, "onSwitchInPriority": 2, "onStart": JSFunction.new(PSModGen3Abilities._intimidate_onStart_11, true)},
	"lightningrod": {"inherit": true, "onAnyRedirectTarget": null, "onFoeRedirectTarget": JSFunction.new(PSModGen3Abilities._lightningrod_onFoeRedirectTarget_12, true)},
	"magnetpull": {"inherit": true, "onFoeTrapPokemon": null, "onFoeMaybeTrapPokemon": null, "onAnyTrapPokemon": JSFunction.new(PSModGen3Abilities._magnetpull_onAnyTrapPokemon_13, true), "onAnyMaybeTrapPokemon": JSFunction.new(PSModGen3Abilities._magnetpull_onAnyMaybeTrapPokemon_14, true)},
	"minus": {"inherit": true, "onModifySpA": JSFunction.new(PSModGen3Abilities._minus_onModifySpA_15, true)},
	"plus": {"inherit": true, "onModifySpA": JSFunction.new(PSModGen3Abilities._plus_onModifySpA_16, true)},
	"poisonpoint": {"inherit": true, "onDamagingHit": JSFunction.new(PSModGen3Abilities._poisonpoint_onDamagingHit_17, true)},
	"pressure": {"inherit": true, "onStart": JSFunction.new(PSModGen3Abilities._pressure_onStart_18, true)},
	"raindish": {"inherit": true, "onWeather": null, "onResidualOrder": 10, "onResidualSubOrder": 3, "onResidual": JSFunction.new(PSModGen3Abilities._raindish_onResidual_19, true)},
	"roughskin": {"inherit": true, "onDamagingHit": JSFunction.new(PSModGen3Abilities._roughskin_onDamagingHit_20, true)},
	"sandstream": {"inherit": true, "onSwitchInPriority": 3, "onAfterEntryHazard": JSFunction.new(PSModGen3Abilities._sandstream_onAfterEntryHazard_21, true), "onSwitchIn": null},
	"shadowtag": {"inherit": true, "onFoeTrapPokemon": JSFunction.new(PSModGen3Abilities._shadowtag_onFoeTrapPokemon_22, true)},
	"static": {"inherit": true, "onDamagingHit": JSFunction.new(PSModGen3Abilities._static_onDamagingHit_23, true)},
	"trace": {"inherit": true, "onUpdate": null, "onSwitchInPriority": 1, "onStart": JSFunction.new(PSModGen3Abilities._trace_onStart_24, true), "flags": {}},
	"truant": {"inherit": true, "onStart": null, "onSwitchIn": JSFunction.new(PSModGen3Abilities._truant_onSwitchIn_25, true), "onResidualOrder": 27, "onResidual": JSFunction.new(PSModGen3Abilities._truant_onResidual_26, true)},
	"voltabsorb": {"inherit": true, "onTryHit": JSFunction.new(PSModGen3Abilities._voltabsorb_onTryHit_27, true)},
}

static func _airlock_onAfterEntryHazard_1(battle, pokemon = null):
	JS.call_fn((JS.getp((battle.effect), "onStart")), battle, [pokemon])

static func _cloudnine_onAfterEntryHazard_2(battle, pokemon = null):
	JS.call_fn((JS.getp((battle.effect), "onStart")), battle, [pokemon])

static func _cutecharm_onDamagingHit_3(battle, damage = null, target = null, source = null, move = null):
	if ((JS.truthy(damage)) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "contact")))):
		if battle.randomChance(1, 3):
			source.addVolatile("attract", target)

static func _drizzle_onAfterEntryHazard_4(battle, pokemon = null):
	JS.call_fn((JS.getp((battle.effect), "onStart")), battle, [pokemon])

static func _drought_onAfterEntryHazard_5(battle, pokemon = null):
	JS.call_fn((JS.getp((battle.effect), "onStart")), battle, [pokemon])

static func _effectspore_onDamagingHit_6(battle, damage = null, target = null, source = null, move = null):
	if ((((JS.truthy(damage)) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "contact"))))) and (battle.randomChance(1, 10))):
		var status = battle.sample(["slp", "par", "psn"])
		source.trySetStatus(status, target)

static func _flamebody_onDamagingHit_7(battle, damage = null, target = null, source = null, move = null):
	if ((JS.truthy(damage)) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "contact")))):
		if battle.randomChance(1, 3):
			source.trySetStatus("brn", target)

static func _flashfire_onTryHit_8(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and ((JS.getp(move, "type") == "Fire"))):
		if ((JS.seq(JS.getp(move, "id"), "willowisp")) and (((((target.hasType("Fire")) or (JS.truthy(target.status)))) or (JS.truthy(JS.getp(target.volatiles, "substitute")))))):
			return null
		if JS.seq(target.status, "frz"):
			return null
		if not (JS.truthy(target.addVolatile("flashfire"))):
			battle.add("-immune", target, "[from] ability: Flash Fire")
		return JS.NULL

static func _forecast_onAfterEntryHazard_9(battle, pokemon = null):
	JS.call_fn((JS.getp((battle.effect), "onStart")), battle, [pokemon])

static func _hustle_onSourceModifyAccuracy_10(battle, accuracy = null, target = null, source = null, move = null):
	var physicalTypes = ["Normal", "Fighting", "Flying", "Poison", "Ground", "Rock", "Bug", "Ghost", "Steel"]
	if ((JS.includes(physicalTypes, JS.getp(move, "type"))) and ((JS.type_of(accuracy) == "number"))):
		return battle.chainModify([3277, 4096])

static func _intimidate_onStart_11(battle, pokemon = null):
	var activated = false
	var _it1 = pokemon.adjacentFoes()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		if not (JS.truthy(JS.getp(target.volatiles, "substitute"))):
			activated = true
			break
	if not (activated):
		battle.hint("In Gen 3, Intimidate does not activate if every target has a Substitute.", false, pokemon.side)
		return null
	battle.add("-ability", pokemon, "Intimidate", "boost")
	var _it3 = pokemon.adjacentFoes()
	var _i4 = 0
	while _i4 < _it3.size():
		var target_2 = _it3[_i4]
		_i4 += 1
		if JS.truthy(JS.getp(target_2.volatiles, "substitute")):
			battle.add("-immune", target_2)
		else:
			battle.boost({"atk": -1}, target_2, pokemon, JS.NULL, true)

static func _lightningrod_onFoeRedirectTarget_12(battle, target = null, source = null, source2 = null, move = null):
	if (not (JS.getp(battle.dex.moves.get_(JS.getp(move, "id")), "type") == "Electric")):
		return null
	if battle.validTarget(JS.getp(battle.effectState, "target"), source, JS.getp(move, "target")):
		return JS.getp(battle.effectState, "target")

static func _magnetpull_onAnyTrapPokemon_13(battle, pokemon = null):
	if ((pokemon.hasType("Steel")) and (pokemon.isAdjacent(JS.getp(battle.effectState, "target")))):
		pokemon.tryTrap(true)

static func _magnetpull_onAnyMaybeTrapPokemon_14(battle, pokemon = null, source = null):
	if not (source):
		source = JS.getp(battle.effectState, "target")
	if ((not (source)) or (not (pokemon.isAdjacent(source)))):
		return null
	if ((not (pokemon.knownType)) or (pokemon.hasType("Steel"))):
		pokemon.maybeTrapped = true

static func _minus_onModifySpA_15(battle, spa = null, pokemon = null):
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var active = _it1[_i2]
		_i2 += 1
		if ((not (active.fainted)) and (active.hasAbility("plus"))):
			return battle.chainModify(1.5)

static func _plus_onModifySpA_16(battle, spa = null, pokemon = null):
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var active = _it1[_i2]
		_i2 += 1
		if ((not (active.fainted)) and (active.hasAbility("minus"))):
			return battle.chainModify(1.5)

static func _poisonpoint_onDamagingHit_17(battle, damage = null, target = null, source = null, move = null):
	if ((JS.truthy(damage)) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "contact")))):
		if battle.randomChance(1, 3):
			source.trySetStatus("psn", target)

static func _pressure_onStart_18(battle, pokemon = null):
	battle.addSplit(pokemon.side.id, ["-ability", pokemon, "Pressure", "[silent]"])

static func _raindish_onResidual_19(battle, pokemon = null):
	if JS.includes(["raindance", "primordialsea"], pokemon.effectiveWeather()):
		battle.heal(JS.div(pokemon.baseMaxhp, 16))

static func _roughskin_onDamagingHit_20(battle, damage = null, target = null, source = null, move = null):
	if ((JS.truthy(damage)) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "contact")))):
		battle.damage(JS.div(source.baseMaxhp, 16), source, target)

static func _sandstream_onAfterEntryHazard_21(battle, pokemon = null):
	JS.call_fn((JS.getp((battle.effect), "onStart")), battle, [pokemon])

static func _shadowtag_onFoeTrapPokemon_22(battle, pokemon = null):
	pokemon.trapped = true

static func _static_onDamagingHit_23(battle, damage = null, target = null, source = null, move = null):
	if ((JS.truthy(damage)) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "contact")))):
		if battle.randomChance(1, 3):
			source.trySetStatus("par", target)

static func _trace_onStart_24(battle, pokemon = null):
	var target = pokemon.side.randomFoe()
	if ((not (target)) or (target.fainted)):
		return null
	var ability = target.getAbility()
	pokemon.setAbility(ability, target)

static func _truant_onSwitchIn_25(battle, pokemon = null):
	pokemon.truantTurn = (not JS.seq(battle.turn, 0))
	if pokemon.truantTurn:
		pokemon.addVolatile("truant")
	else:
		pokemon.removeVolatile("truant")

static func _truant_onResidual_26(battle, pokemon = null):
	pokemon.truantTurn = (not pokemon.truantTurn)
	if pokemon.truantTurn:
		pokemon.addVolatile("truant")
	else:
		pokemon.removeVolatile("truant")

static func _voltabsorb_onTryHit_27(battle, target = null, source = null, move = null):
	if (((((not JS.seq(target, source))) and ((JS.getp(move, "type") == "Electric")))) and ((not JS.seq(JS.getp(move, "id"), "thunderwave")))):
		if not (JS.truthy(battle.heal(JS.div(target.baseMaxhp, 4)))):
			battle.add("-immune", target, "[from] ability: Volt Absorb")
		return JS.NULL

