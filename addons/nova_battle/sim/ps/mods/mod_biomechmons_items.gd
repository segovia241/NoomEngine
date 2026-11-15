class_name PSModBiomechmonsItems
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/biomechmons/items.ts.

static var Items: Dictionary = {
	"airballoon": {"inherit": true, "onDamagingHit": JSFunction.new(PSModBiomechmonsItems._airballoon_onDamagingHit_1, true), "onAfterSubDamage": JSFunction.new(PSModBiomechmonsItems._airballoon_onAfterSubDamage_2, true)},
}

static func _airballoon_onDamagingHit_1(battle, damage = null, target = null, source = null, move = null):
	battle.add("-enditem", target, "Air Balloon")
	if JS.seq(target.item, "airballoon"):
		target.item = ""
		battle.clearEffectState(target.itemState)
	else:
		var isBMM = (null if JS.nullish(JS.getp(target.volatiles, "item:airballoon")) else JS.getp(JS.getp(target.volatiles, "item:airballoon"), "inSlot"))
		if JS.truthy(isBMM):
			target.removeVolatile("item:airballoon")
			var _f1 = func(e = null):
				return ((JS.seq(JS.call_fn(battle.toID, battle, [JS.getp(e, "thing")]), "airballoon")) and (JS.seq(JS.getp(e, "inSlot"), isBMM)))
			JS.call_method(JS.getp(JS.getp(target.m, "scrambled"), "items"), "splice", [JS.call_method((JS.getp(JS.getp(target.m, "scrambled"), "items")), "findIndex", [_f1]), 1])
			if JS.seq(isBMM, "Ability"):
				target.setAbility("No Ability")
	battle.runEvent("AfterUseItem", target, JS.NULL, JS.NULL, battle.dex.items.get_("airballoon"))

static func _airballoon_onAfterSubDamage_2(battle, damage = null, target = null, source = null, effect = null):
	battle.debug(("effect: " + JS.string(JS.getp(effect, "id"))))
	if (JS.getp(effect, "effectType") == "Move"):
		battle.add("-enditem", target, "Air Balloon")
		if JS.seq(target.item, "airballoon"):
			target.item = ""
			battle.clearEffectState(target.itemState)
		else:
			var isBMM = (null if JS.nullish(JS.getp(target.volatiles, "item:airballoon")) else JS.getp(JS.getp(target.volatiles, "item:airballoon"), "inSlot"))
			if JS.truthy(isBMM):
				target.removeVolatile("item:airballoon")
				var _f1 = func(e = null):
					return ((JS.seq(JS.call_fn(battle.toID, battle, [JS.getp(e, "thing")]), "airballoon")) and (JS.seq(JS.getp(e, "inSlot"), isBMM)))
				JS.call_method(JS.getp(JS.getp(target.m, "scrambled"), "items"), "splice", [JS.call_method((JS.getp(JS.getp(target.m, "scrambled"), "items")), "findIndex", [_f1]), 1])
				if JS.seq(isBMM, "Ability"):
					target.setAbility("No Ability")
		battle.runEvent("AfterUseItem", target, JS.NULL, JS.NULL, battle.dex.items.get_("airballoon"))

