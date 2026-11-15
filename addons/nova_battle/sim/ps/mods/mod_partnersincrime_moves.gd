class_name PSModPartnersincrimeMoves
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/partnersincrime/moves.ts.

static var Moves: Dictionary = {
	"gastroacid": {"inherit": true, "condition": {"onStart": JSFunction.new(PSModPartnersincrimeMoves._gastroacid_onStart_1, true)}},
	"grudge": {"inherit": true, "condition": {"onStart": JSFunction.new(PSModPartnersincrimeMoves._grudge_onStart_2, true), "onFaint": JSFunction.new(PSModPartnersincrimeMoves._grudge_onFaint_3, true), "onBeforeMovePriority": 100, "onBeforeMove": JSFunction.new(PSModPartnersincrimeMoves._grudge_onBeforeMove_4, true)}},
	"lunardance": {"inherit": true, "condition": {"onSwitchIn": JSFunction.new(PSModPartnersincrimeMoves._lunardance_onSwitchIn_5, true), "onSwap": JSFunction.new(PSModPartnersincrimeMoves._lunardance_onSwap_6, true)}},
	"mimic": {"inherit": true, "onHit": JSFunction.new(PSModPartnersincrimeMoves._mimic_onHit_7, true)},
	"sketch": {"inherit": true, "onHit": JSFunction.new(PSModPartnersincrimeMoves._sketch_onHit_8, true)},
	"skillswap": {"inherit": true, "onHit": JSFunction.new(PSModPartnersincrimeMoves._skillswap_onHit_9, true)},
}

static func _gastroacid_onStart_1(battle, pokemon = null):
	if pokemon.hasItem("Ability Shield"):
		return false
	battle.add("-endability", pokemon)
	battle.singleEvent("End", pokemon.getAbility(), pokemon.abilityState, pokemon, pokemon, "gastroacid")
	var _f1 = func(x = null):
		return x.begins_with("ability:")
	var keys = JS.filter(JS.keys(pokemon.volatiles), _f1)
	if JS.truthy(keys.size()):
		var _it2 = keys
		var _i3 = 0
		while _i3 < _it2.size():
			var abil = _it2[_i3]
			_i3 += 1
			pokemon.removeVolatile(abil)

static func _grudge_onStart_2(battle, pokemon = null):
	battle.add("-singlemove", pokemon, "Grudge")

static func _grudge_onFaint_3(battle, target = null, source = null, effect = null):
	if ((((not (source)) or (source.fainted))) or (not (JS.truthy(effect)))):
		return null
	if (((((JS.getp(effect, "effectType") == "Move")) and (not (JS.truthy(JS.getp(JS.getp(effect, "flags"), "futuremove")))))) and (JS.truthy(source.lastMove))):
		var move = source.lastMove
		if ((JS.getp(move, "isMax")) and (JS.truthy(JS.getp(move, "baseMove")))):
			move = battle.dex.moves.get_(JS.getp(move, "baseMove"))
		var _it1 = source.moveSlots
		var _i2 = 0
		while _i2 < _it1.size():
			var moveSlot = _it1[_i2]
			_i2 += 1
			if JS.seq(JS.getp(moveSlot, "id"), JS.getp(move, "id")):
				JS.setp(moveSlot, "pp", 0)
				if ((not (JS.truthy(JS.call_method(JS.getp(source.m, "curMoves"), "includes", [JS.getp(moveSlot, "id")])))) and (JS.truthy(JS.call_method(JS.getp(source.m, "trackPP"), "get", [JS.getp(moveSlot, "id")])))):
					JS.call_method(JS.getp(source.m, "trackPP"), "set", [JS.getp(moveSlot, "id"), (JS.getp(moveSlot, "maxpp") - JS.getp(moveSlot, "pp"))])
				battle.add("-activate", source, "move: Grudge", JS.getp(move, "name"))

static func _grudge_onBeforeMove_4(battle, pokemon = null):
	battle.debug("removing Grudge before attack")
	pokemon.removeVolatile("grudge")

static func _lunardance_onSwitchIn_5(battle, target = null):
	battle.singleEvent("Swap", battle.effect, battle.effectState, target)

static func _lunardance_onSwap_6(battle, target = null):
	var _f1 = func(moveSlot = null):
		return (JS.to_num(JS.getp(moveSlot, "pp")) < JS.to_num(JS.getp(moveSlot, "maxpp")))
	if ((not (target.fainted)) and ((((((JS.to_num(target.hp) < JS.to_num(target.maxhp))) or (JS.truthy(target.status)))) or (JS.some(target.moveSlots, _f1))))):
		target.heal(target.maxhp)
		target.clearStatus()
		var _it2 = target.moveSlots
		var _i3 = 0
		while _i3 < _it2.size():
			var moveSlot_2 = _it2[_i3]
			_i3 += 1
			JS.setp(moveSlot_2, "pp", JS.getp(moveSlot_2, "maxpp"))
		var _it4 = JS.iter(JS.call_method(JS.getp(target.m, "trackPP"), "keys", []))
		var _i5 = 0
		while _i5 < _it4.size():
			var key = _it4[_i5]
			_i5 += 1
			JS.call_method(JS.getp(target.m, "trackPP"), "set", [key, 0])
		battle.add("-heal", target, target.getHealth, "[from] move: Lunar Dance")
		target.side.removeSlotCondition(target, "lunardance")

static func _mimic_onHit_7(battle, target = null, source = null):
	var move = target.lastMove
	if ((((((source.transformed) or (not (JS.truthy(move))))) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "failmimic"))))) or (JS.includes(source.moves, JS.getp(move, "id")))):
		return false
	if ((JS.getp(move, "isZ")) or (JS.getp(move, "isMax"))):
		return false
	var mimicIndex = JS.index_of(source.moves, "mimic")
	if (mimicIndex < 0):
		return false
	if not (JS.truthy(JS.call_method(JS.getp(source.m, "curMoves"), "includes", ["mimic"]))):
		return false
	var mimickedMove = {"move": JS.getp(move, "name"), "id": JS.getp(move, "id"), "pp": JS.getp(move, "pp"), "maxpp": JS.getp(move, "pp"), "target": JS.getp(move, "target"), "disabled": false, "used": false, "virtual": true}
	JS.setp(source.moveSlots, mimicIndex, mimickedMove)
	JS.setp(JS.getp(source.m, "curMoves"), mimicIndex, JS.getp(mimickedMove, "id"))
	battle.add("-start", source, "Mimic", JS.getp(move, "name"))

static func _sketch_onHit_8(battle, target = null, source = null):
	var disallowedMoves = ["chatter", "sketch", "struggle"]
	var move = target.lastMove
	if ((((source.transformed) or (not (JS.truthy(move))))) or (JS.includes(source.moves, JS.getp(move, "id")))):
		return false
	if ((((JS.includes(disallowedMoves, JS.getp(move, "id"))) or (JS.getp(move, "isZ")))) or (JS.getp(move, "isMax"))):
		return false
	var sketchIndex = JS.index_of(source.moves, "sketch")
	if (sketchIndex < 0):
		return false
	if not (JS.truthy(JS.call_method(JS.getp(source.m, "curMoves"), "includes", ["sketch"]))):
		return false
	var sketchedMove = {"move": JS.getp(move, "name"), "id": JS.getp(move, "id"), "pp": JS.getp(move, "pp"), "maxpp": JS.getp(move, "pp"), "target": JS.getp(move, "target"), "disabled": false, "used": false}
	JS.setp(source.moveSlots, sketchIndex, sketchedMove)
	JS.setp(source.baseMoveSlots, sketchIndex, sketchedMove)
	JS.setp(JS.getp(source.m, "curMoves"), sketchIndex, JS.getp(sketchedMove, "id"))
	battle.add("-activate", source, "move: Sketch", JS.getp(move, "name"))

static func _skillswap_onHit_9(battle, target = null, source = null, move = null):
	var targetAbility = target.getAbility()
	var sourceAbility = source.getAbility()
	var _f1 = func(mon = null):
		return ((((mon) and ((not JS.seq(mon, source))))) and (not (mon.fainted)))
	var ally = JS.find(source.side.active, _f1)
	var _f2 = func(mon_2 = null):
		return ((((mon_2) and ((not JS.seq(mon_2, target))))) and (not (mon_2.fainted)))
	var foeAlly = JS.find(target.side.active, _f2)
	if target.isAlly(source):
		battle.add("-activate", source, "move: Skill Swap", "", "", ("[of] " + JS.string(target)))
	else:
		battle.add("-activate", source, "move: Skill Swap", targetAbility, sourceAbility, ("[of] " + JS.string(target)))
	battle.singleEvent("End", sourceAbility, source.abilityState, source)
	if (null if JS.nullish(ally) else JS.getp(ally.m, "innate")):
		ally.removeVolatile(JS.getp(ally.m, "innate"))
		JS.del(ally.m, "innate")
	battle.singleEvent("End", targetAbility, target.abilityState, target)
	if (null if JS.nullish(foeAlly) else JS.getp(foeAlly.m, "innate")):
		foeAlly.removeVolatile(JS.getp(foeAlly.m, "innate"))
		JS.del(foeAlly.m, "innate")
	source.ability = JS.getp(targetAbility, "id")
	source.abilityState = battle.initEffectState({"id": JS.call_fn(battle.toID, battle, [source.ability]), "target": source})
	if (null if JS.nullish(JS.getp(source.m, "innate")) else JS.call_method(JS.getp(source.m, "innate"), "endsWith", [JS.getp(targetAbility, "id")])):
		source.removeVolatile(JS.getp(source.m, "innate"))
		JS.del(source.m, "innate")
	if ((ally) and ((not JS.seq(ally.ability, JS.getp(targetAbility, "id"))))):
		if not (JS.getp(source.m, "innate")):
			JS.setp(source.m, "innate", ("ability:" + JS.string(JS.getp(ally.getAbility(), "id"))))
			source.addVolatile(JS.getp(source.m, "innate"))
		JS.setp(ally.m, "innate", ("ability:" + JS.string(JS.getp(targetAbility, "id"))))
		ally.addVolatile(JS.getp(ally.m, "innate"))
	target.ability = JS.getp(sourceAbility, "id")
	target.abilityState = battle.initEffectState({"id": JS.call_fn(battle.toID, battle, [target.ability]), "target": target})
	if (null if JS.nullish(JS.getp(target.m, "innate")) else JS.call_method(JS.getp(target.m, "innate"), "endsWith", [JS.getp(sourceAbility, "id")])):
		target.removeVolatile(JS.getp(target.m, "innate"))
		JS.del(target.m, "innate")
	if ((foeAlly) and ((not JS.seq(foeAlly.ability, JS.getp(sourceAbility, "id"))))):
		if not (JS.getp(target.m, "innate")):
			JS.setp(target.m, "innate", ("ability:" + JS.string(JS.getp(foeAlly.getAbility(), "id"))))
			target.addVolatile(JS.getp(target.m, "innate"))
		JS.setp(foeAlly.m, "innate", ("ability:" + JS.string(JS.getp(sourceAbility, "id"))))
		foeAlly.addVolatile(JS.getp(foeAlly.m, "innate"))
	if not (target.isAlly(source)):
		target.volatileStaleness = "external"
	battle.singleEvent("Start", targetAbility, source.abilityState, source)
	battle.singleEvent("Start", sourceAbility, target.abilityState, target)

