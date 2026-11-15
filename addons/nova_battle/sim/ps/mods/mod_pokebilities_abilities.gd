class_name PSModPokebilitiesAbilities
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/pokebilities/abilities.ts.

static var Abilities: Dictionary = {
	"mummy": {"inherit": true, "onDamagingHit": JSFunction.new(PSModPokebilitiesAbilities._mummy_onDamagingHit_1, true)},
	"neutralizinggas": {"inherit": true, "onSwitchIn": JSFunction.new(PSModPokebilitiesAbilities._neutralizinggas_onSwitchIn_2, true), "onEnd": JSFunction.new(PSModPokebilitiesAbilities._neutralizinggas_onEnd_3, true)},
	"powerofalchemy": {"inherit": true, "onAllyFaint": JSFunction.new(PSModPokebilitiesAbilities._powerofalchemy_onAllyFaint_4, true)},
	"receiver": {"inherit": true, "onAllyFaint": JSFunction.new(PSModPokebilitiesAbilities._receiver_onAllyFaint_5, true)},
	"trace": {"inherit": true, "onUpdate": JSFunction.new(PSModPokebilitiesAbilities._trace_onUpdate_6, true)},
	"wanderingspirit": {"inherit": true, "onDamagingHit": JSFunction.new(PSModPokebilitiesAbilities._wanderingspirit_onDamagingHit_7, true)},
}

static func _mummy_onDamagingHit_1(battle, damage = null, target = null, source = null, move = null):
	if JS.seq(target.ability, "mummy"):
		var sourceAbility = source.getAbility()
		if ((JS.truthy(JS.getp(JS.getp(sourceAbility, "flags"), "cantsuppress"))) or (JS.seq(JS.getp(sourceAbility, "id"), "mummy"))):
			return null
		if battle.checkMoveMakesContact(move, source, target, (not source.isAlly(target))):
			var oldAbility = source.setAbility("mummy", target)
			if JS.truthy(oldAbility):
				battle.add("-activate", target, "ability: Mummy", JS.getp(battle.dex.abilities.get_(oldAbility), "name"), ("[of] " + JS.string(source)))
	else:
		var _f1 = func(val = null):
			return ((not (JS.truthy(JS.getp(JS.getp(battle.dex.abilities.get_(val), "flags"), "cantsuppress")))) and ((not JS.seq(val, "mummy"))))
		var possibleAbilities = JS.filter(([] + [source.ability] + JS.iter(((JS.getp(source.m, "innates") if JS.truthy(JS.getp(source.m, "innates")) else [])))), _f1)
		if not (JS.truthy(possibleAbilities.size())):
			return null
		if battle.checkMoveMakesContact(move, source, target, (not source.isAlly(target))):
			var abil = battle.sample(possibleAbilities)
			if JS.seq(abil, source.ability):
				var oldAbility_2 = source.setAbility("mummy", target)
				if JS.truthy(oldAbility_2):
					battle.add("-activate", target, "ability: Mummy", JS.getp(battle.dex.abilities.get_(oldAbility_2), "name"), ("[of] " + JS.string(source)))
			else:
				source.removeVolatile(("ability:" + JS.string(abil)))
				source.addVolatile("ability:mummy", source)
				if JS.truthy(abil):
					battle.add("-activate", target, "ability: Mummy", JS.getp(battle.dex.abilities.get_(abil), "name"), ("[of] " + JS.string(source)))

static func _neutralizinggas_onSwitchIn_2(battle, pokemon = null):
	battle.add("-ability", pokemon, "Neutralizing Gas")
	JS.setp(pokemon.abilityState, "ending", false)
	var strongWeathers = ["desolateland", "primordialsea", "deltastream"]
	if ((JS.truthy(JS.getp(pokemon.m, "innates"))) and (not (pokemon.hasItem("Ability Shield")))):
		var _it1 = JS.iter(JS.getp(pokemon.m, "innates"))
		var _i2 = 0
		while _i2 < _it1.size():
			var innate = _it1[_i2]
			_i2 += 1
			if ((JS.truthy(JS.getp(JS.getp(battle.dex.abilities.get_(innate), "flags"), "cantsuppress"))) or (JS.seq(innate, "neutralizinggas"))):
				continue
			pokemon.removeVolatile(("ability:" + JS.string(innate)))
	var _it3 = battle.getAllActive()
	var _i4 = 0
	while _i4 < _it3.size():
		var target = _it3[_i4]
		_i4 += 1
		if JS.seq(target, pokemon):
			continue
		if target.hasItem("Ability Shield"):
			battle.add("-block", target, "item: Ability Shield")
			continue
		if JS.truthy(JS.getp(target.volatiles, "commanding")):
			continue
		if target.illusion:
			battle.singleEvent("End", battle.dex.abilities.get_("Illusion"), target.abilityState, target, pokemon, "neutralizinggas")
		if JS.truthy(JS.getp(target.volatiles, "slowstart")):
			JS.del(target.volatiles, "slowstart")
			battle.add("-end", target, "Slow Start", "[silent]")
		if JS.includes(strongWeathers, JS.getp(target.getAbility(), "id")):
			battle.singleEvent("End", battle.dex.abilities.get_(JS.getp(target.getAbility(), "id")), target.abilityState, target, pokemon, "neutralizinggas")
		if JS.truthy(JS.getp(target.m, "innates")):
			var _it5 = JS.iter(JS.getp(target.m, "innates"))
			var _i6 = 0
			while _i6 < _it5.size():
				var innate_2 = _it5[_i6]
				_i6 += 1
				if JS.truthy(JS.getp(JS.getp(battle.dex.abilities.get_(innate_2), "flags"), "cantsuppress")):
					continue
				target.removeVolatile(("ability:" + JS.string(innate_2)))

static func _neutralizinggas_onEnd_3(battle, source = null):
	if JS.getp(source, "transformed"):
		return null
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if (((not JS.seq(pokemon, source))) and (pokemon.hasAbility("Neutralizing Gas"))):
			return null
	battle.add("-end", source, "ability: Neutralizing Gas")
	if JS.truthy(JS.getp(JS.getp(source, "abilityState"), "ending")):
		return null
	JS.setp(JS.getp(source, "abilityState"), "ending", true)
	var sortedActive = battle.getAllActive()
	battle.speedSort(sortedActive)
	var _it3 = sortedActive
	var _i4 = 0
	while _i4 < _it3.size():
		var pokemon_2 = _it3[_i4]
		_i4 += 1
		if (not JS.seq(pokemon_2, source)):
			if JS.truthy(JS.getp(JS.getp(pokemon_2.getAbility(), "flags"), "cantsuppress")):
				continue
			if pokemon_2.hasItem("abilityshield"):
				continue
			battle.singleEvent("Start", pokemon_2.getAbility(), pokemon_2.abilityState, pokemon_2)
			if JS.seq(pokemon_2.ability, "gluttony"):
				JS.setp(pokemon_2.abilityState, "gluttony", false)
			if JS.truthy(JS.getp(pokemon_2.m, "innates")):
				var _it5 = JS.iter(JS.getp(pokemon_2.m, "innates"))
				var _i6 = 0
				while _i6 < _it5.size():
					var innate = _it5[_i6]
					_i6 += 1
					if JS.truthy(JS.getp(pokemon_2.volatiles, ("ability:" + JS.string(innate)))):
						continue
					if JS.seq(innate, "gluttony"):
						JS.setp(pokemon_2.abilityState, "gluttony", false)
					pokemon_2.addVolatile(("ability:" + JS.string(innate)), pokemon_2)

static func _powerofalchemy_onAllyFaint_4(battle, ally = null):
	var pokemon = JS.getp(battle.effectState, "target")
	if not (JS.truthy(JS.getp(pokemon, "hp"))):
		return null
	var isAbility = JS.seq(JS.getp(pokemon, "ability"), "powerofalchemy")
	var possibleAbilities = [ally.ability]
	if JS.truthy(JS.getp(ally.m, "innates")):
		JS.push(possibleAbilities, JS.iter(JS.getp(ally.m, "innates")))
	var additionalBannedAbilities = ([] + [JS.getp(pokemon, "ability")] + JS.iter(((JS.getp(JS.getp(pokemon, "m"), "innates") if JS.truthy(JS.getp(JS.getp(pokemon, "m"), "innates")) else []))))
	var _f1 = func(val = null):
		return ((not (JS.truthy(JS.getp(JS.getp(battle.dex.abilities.get_(val), "flags"), "noreceiver")))) and (not (JS.includes(additionalBannedAbilities, val))))
	possibleAbilities = JS.filter(possibleAbilities, _f1)
	if not (JS.truthy(possibleAbilities.size())):
		return null
	var ability = battle.dex.abilities.get_(JS.getp(possibleAbilities, battle.random(possibleAbilities.size())))
	battle.add("-ability", pokemon, ability, "[from] ability: Power of Alchemy", ("[of] " + JS.string(ally)))
	if isAbility:
		JS.call_method(pokemon, "setAbility", [ability])
	else:
		JS.call_method(pokemon, "removeVolatile", ["ability:powerofalchemy"])
		JS.call_method(pokemon, "addVolatile", [("ability:" + JS.string(ability)), pokemon])

static func _receiver_onAllyFaint_5(battle, ally = null):
	var pokemon = JS.getp(battle.effectState, "target")
	if not (JS.truthy(JS.getp(pokemon, "hp"))):
		return null
	var isAbility = JS.seq(JS.getp(pokemon, "ability"), "receiver")
	var possibleAbilities = [ally.ability]
	if JS.truthy(JS.getp(ally.m, "innates")):
		JS.push(possibleAbilities, JS.iter(JS.getp(ally.m, "innates")))
	var additionalBannedAbilities = ([] + [JS.getp(pokemon, "ability")] + JS.iter(((JS.getp(JS.getp(pokemon, "m"), "innates") if JS.truthy(JS.getp(JS.getp(pokemon, "m"), "innates")) else []))))
	var _f1 = func(val = null):
		return ((not (JS.truthy(JS.getp(JS.getp(battle.dex.abilities.get_(val), "flags"), "noreceiver")))) and (not (JS.includes(additionalBannedAbilities, val))))
	possibleAbilities = JS.filter(possibleAbilities, _f1)
	if not (JS.truthy(possibleAbilities.size())):
		return null
	var ability = battle.dex.abilities.get_(JS.getp(possibleAbilities, battle.random(possibleAbilities.size())))
	battle.add("-ability", pokemon, ability, "[from] ability: Receiver", ("[of] " + JS.string(ally)))
	if isAbility:
		JS.call_method(pokemon, "setAbility", [ability])
	else:
		JS.call_method(pokemon, "removeVolatile", ["ability:receiver"])
		JS.call_method(pokemon, "addVolatile", [("ability:" + JS.string(ability)), pokemon])

static func _trace_onUpdate_6(battle, pokemon = null):
	if not (JS.truthy(JS.getp(battle.effectState, "seek"))):
		return null
	var isAbility = JS.seq(pokemon.ability, "trace")
	var possibleTargets = []
	var _it1 = pokemon.side.foe.active
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		if ((target) and (not (target.fainted))):
			possibleTargets.append(target)
	while JS.truthy(possibleTargets.size()):
		var rand = battle.random(possibleTargets.size())
		var target_2 = JS.getp(possibleTargets, rand)
		var possibleAbilities = [target_2.ability]
		if JS.truthy(JS.getp(target_2.m, "innates")):
			JS.push(possibleAbilities, JS.iter(JS.getp(target_2.m, "innates")))
		var additionalBannedAbilities = ([] + [pokemon.ability] + JS.iter(((JS.getp(pokemon.m, "innates") if JS.truthy(JS.getp(pokemon.m, "innates")) else []))))
		var _f3 = func(val = null):
			return ((not (JS.truthy(JS.getp(JS.getp(battle.dex.abilities.get_(val), "flags"), "notrace")))) and (not (JS.includes(additionalBannedAbilities, val))))
		possibleAbilities = JS.filter(possibleAbilities, _f3)
		if not (JS.truthy(possibleAbilities.size())):
			JS.splice(possibleTargets, rand, 1, [])
			continue
		var ability = battle.dex.abilities.get_(battle.sample(possibleAbilities))
		battle.add("-ability", pokemon, ability, "[from] ability: Trace", ("[of] " + JS.string(target_2)))
		if isAbility:
			pokemon.setAbility(ability)
		else:
			pokemon.removeVolatile("ability:trace")
			pokemon.addVolatile(("ability:" + JS.string(ability)), pokemon)
		return null

static func _wanderingspirit_onDamagingHit_7(battle, damage = null, target = null, source = null, move = null):
	var isAbility = JS.seq(target.ability, "wanderingspirit")
	if isAbility:
		if ((JS.truthy(JS.getp(JS.getp(source.getAbility(), "flags"), "failskillswap"))) or (JS.truthy(JS.getp(target.volatiles, "dynamax")))):
			return null
		if battle.checkMoveMakesContact(move, source, target):
			var sourceAbility = source.setAbility("wanderingspirit", target)
			if not (JS.truthy(sourceAbility)):
				return null
			if target.isAlly(source):
				battle.add("-activate", target, "Skill Swap", "", "", ("[of] " + JS.string(source)))
			else:
				battle.add("-activate", target, "ability: Wandering Spirit", JS.getp(battle.dex.abilities.get_(sourceAbility), "name"), "Wandering Spirit", ("[of] " + JS.string(source)))
			target.setAbility(sourceAbility)
	else:
		var _f1 = func(val = null):
			return (not JS.truthy(JS.getp(JS.getp(battle.dex.abilities.get_(val), "flags"), "failskillswap")))
		var possibleAbilities = JS.filter(([] + [source.ability] + JS.iter(((JS.getp(source.m, "innates") if JS.truthy(JS.getp(source.m, "innates")) else [])))), _f1)
		if ((not (JS.truthy(possibleAbilities.size()))) or (JS.truthy(JS.getp(target.volatiles, "dynamax")))):
			return null
		if JS.truthy(JS.getp(JS.getp(move, "flags"), "contact")):
			var sourceAbility_2 = battle.sample(possibleAbilities)
			if JS.seq(sourceAbility_2, source.ability):
				if not (JS.truthy(source.setAbility("wanderingspirit", target))):
					return null
			else:
				source.removeVolatile(("ability:" + JS.string(sourceAbility_2)))
				source.addVolatile("ability:wanderingspirit", source)
			if target.isAlly(source):
				battle.add("-activate", target, "Skill Swap", "", "", ("[of] " + JS.string(source)))
			else:
				battle.add("-activate", target, "ability: Wandering Spirit", JS.getp(battle.dex.abilities.get_(sourceAbility_2), "name"), "Wandering Spirit", ("[of] " + JS.string(source)))
			if JS.seq(sourceAbility_2, source.ability):
				target.setAbility(sourceAbility_2)
			else:
				target.removeVolatile("ability:wanderingspirit")
				target.addVolatile(("ability:" + JS.string(sourceAbility_2)), target)

