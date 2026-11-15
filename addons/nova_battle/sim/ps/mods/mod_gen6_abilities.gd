class_name PSModGen6Abilities
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen6/abilities.ts.

static var Abilities: Dictionary = {
	"aerilate": {"inherit": true, "onBasePower": JSFunction.new(PSModGen6Abilities._aerilate_onBasePower_1, true), "rating": 4.5},
	"aftermath": {"inherit": true, "onDamagingHit": JSFunction.new(PSModGen6Abilities._aftermath_onDamagingHit_2, true)},
	"galewings": {"inherit": true, "onModifyPriority": JSFunction.new(PSModGen6Abilities._galewings_onModifyPriority_3, true), "rating": 4},
	"ironbarbs": {"inherit": true, "onDamagingHit": JSFunction.new(PSModGen6Abilities._ironbarbs_onDamagingHit_4, true)},
	"liquidooze": {"inherit": true, "onSourceTryHeal": JSFunction.new(PSModGen6Abilities._liquidooze_onSourceTryHeal_5, true)},
	"magicguard": {"inherit": true, "onDamage": JSFunction.new(PSModGen6Abilities._magicguard_onDamage_6, true)},
	"normalize": {"inherit": true, "onModifyMovePriority": 1, "onModifyMove": JSFunction.new(PSModGen6Abilities._normalize_onModifyMove_7, true), "onBasePower": null, "rating": -1},
	"parentalbond": {"inherit": true, "rating": 5},
	"pixilate": {"inherit": true, "onBasePower": JSFunction.new(PSModGen6Abilities._pixilate_onBasePower_8, true), "rating": 4.5},
	"refrigerate": {"inherit": true, "onBasePower": JSFunction.new(PSModGen6Abilities._refrigerate_onBasePower_9, true), "rating": 4.5},
	"roughskin": {"inherit": true, "onDamagingHit": JSFunction.new(PSModGen6Abilities._roughskin_onDamagingHit_10, true)},
	"stancechange": {"inherit": true, "onBeforeMovePriority": 11, "onBeforeMove": JSFunction.new(PSModGen6Abilities._stancechange_onBeforeMove_11, true), "onModifyMove": null},
	"symbiosis": {"inherit": true, "onAllyAfterUseItem": JSFunction.new(PSModGen6Abilities._symbiosis_onAllyAfterUseItem_12, true)},
	"weakarmor": {"inherit": true, "onDamagingHit": JSFunction.new(PSModGen6Abilities._weakarmor_onDamagingHit_13, true), "rating": 0.5},
	"zenmode": {"inherit": true, "flags": {"failroleplay": 1, "noentrain": 1, "notrace": 1}},
}

static func _aerilate_onBasePower_1(battle, basePower = null, pokemon = null, target = null, move = null):
	if JS.seq(JS.getp(move, "typeChangerBoosted"), battle.effect):
		return battle.chainModify([5325, 4096])

static func _aftermath_onDamagingHit_2(battle, damage = null, target = null, source = null, move = null):
	if ((JS.truthy(JS.getp(JS.getp(move, "flags"), "contact"))) and (not (JS.truthy(target.hp)))):
		battle.damage(JS.div(source.baseMaxhp, 4), source, target, JS.NULL, true)

static func _galewings_onModifyPriority_3(battle, priority = null, pokemon = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Flying"):
		return (priority + 1)

static func _ironbarbs_onDamagingHit_4(battle, damage = null, target = null, source = null, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "contact")):
		battle.damage(JS.div(source.baseMaxhp, 8), source, target, JS.NULL, true)

static func _liquidooze_onSourceTryHeal_5(battle, damage = null, target = null, source = null, effect = null):
	battle.debug(("Heal is occurring: " + JS.string(target) + " <- " + JS.string(source) + " :: " + JS.string(JS.getp(effect, "id"))))
	var canOoze = ["drain", "leechseed"]
	if JS.includes(canOoze, JS.getp(effect, "id")):
		battle.damage(damage, JS.NULL, JS.NULL, JS.NULL, true)
		return 0

static func _magicguard_onDamage_6(battle, damage = null, target = null, source = null, effect = null):
	if (not (JS.getp(effect, "effectType") == "Move")):
		return false

static func _normalize_onModifyMove_7(battle, move = null):
	if (((not JS.seq(JS.getp(move, "id"), "struggle"))) and ((not (JS.getp(battle.dex.moves.get_(JS.getp(move, "id")), "type") == "Normal")))):
		JS.setp(move, "type", "Normal")

static func _pixilate_onBasePower_8(battle, basePower = null, pokemon = null, target = null, move = null):
	if JS.seq(JS.getp(move, "typeChangerBoosted"), battle.effect):
		return battle.chainModify([5325, 4096])

static func _refrigerate_onBasePower_9(battle, basePower = null, pokemon = null, target = null, move = null):
	if JS.seq(JS.getp(move, "typeChangerBoosted"), battle.effect):
		return battle.chainModify([5325, 4096])

static func _roughskin_onDamagingHit_10(battle, damage = null, target = null, source = null, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "contact")):
		battle.damage(JS.div(source.baseMaxhp, 8), source, target, JS.NULL, true)

static func _stancechange_onBeforeMove_11(battle, attacker = null, defender = null, move = null):
	if (((not (JS.getp(attacker.species, "baseSpecies") == "Aegislash"))) or (attacker.transformed)):
		return null
	if (((JS.getp(move, "category") == "Status")) and ((not JS.seq(JS.getp(move, "id"), "kingsshield")))):
		return null
	var targetForme = (("Aegislash" if JS.seq(JS.getp(move, "id"), "kingsshield") else "Aegislash-Blade"))
	if (not JS.seq(JS.getp(attacker.species, "name"), targetForme)):
		attacker.formeChange(targetForme)

static func _symbiosis_onAllyAfterUseItem_12(battle, item = null, pokemon = null):
	var source = JS.getp(battle.effectState, "target")
	var myItem = JS.call_method(source, "takeItem", [])
	if not (JS.truthy(myItem)):
		return null
	if ((not (JS.truthy(battle.singleEvent("TakeItem", myItem, JS.getp(source, "itemState"), pokemon, source, battle.effect, myItem)))) or (not (pokemon.setItem(myItem)))):
		JS.setp(source, "item", JS.getp(myItem, "id"))
		return null
	battle.add("-activate", source, "ability: Symbiosis", myItem, ("[of] " + JS.string(pokemon)))

static func _weakarmor_onDamagingHit_13(battle, damage = null, target = null, source = null, move = null):
	if (JS.getp(move, "category") == "Physical"):
		battle.boost({"def": -1, "spe": 1}, target, target)

