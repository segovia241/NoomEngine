class_name PSModSharingiscaringItems
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/sharingiscaring/items.ts.

static var Items: Dictionary = {
	"airballoon": {"inherit": true, "onDamagingHit": JSFunction.new(PSModSharingiscaringItems._airballoon_onDamagingHit_1, true), "onAfterSubDamage": JSFunction.new(PSModSharingiscaringItems._airballoon_onAfterSubDamage_2, true)},
}

static func _airballoon_onDamagingHit_1(battle, damage = null, target = null, source = null, move = null):
	battle.add("-enditem", target, "Air Balloon")
	if JS.seq(target.item, "airballoon"):
		target.item = ""
		battle.clearEffectState(target.itemState)
	else:
		JS.del(target.volatiles, "item:airballoon")
		JS.call_method(JS.getp(target.m, "sharedItemsUsed"), "push", ["airballoon"])
	battle.runEvent("AfterUseItem", target, JS.NULL, JS.NULL, battle.dex.items.get_("airballoon"))

static func _airballoon_onAfterSubDamage_2(battle, damage = null, target = null, source = null, effect = null):
	battle.debug(("effect: " + JS.string(JS.getp(effect, "id"))))
	if (JS.getp(effect, "effectType") == "Move"):
		battle.add("-enditem", target, "Air Balloon")
		if JS.seq(target.item, "airballoon"):
			target.item = ""
			battle.clearEffectState(target.itemState)
		else:
			JS.del(target.volatiles, "item:airballoon")
			JS.call_method(JS.getp(target.m, "sharedItemsUsed"), "push", ["airballoon"])
		battle.runEvent("AfterUseItem", target, JS.NULL, JS.NULL, battle.dex.items.get_("airballoon"))

