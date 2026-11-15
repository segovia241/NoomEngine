class_name PSModGen3frlgAbilities
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen3frlg/abilities.ts.

static var Abilities: Dictionary = {
	"effectspore": {"inherit": true, "onDamagingHit": JSFunction.new(PSModGen3frlgAbilities._effectspore_onDamagingHit_1, true)},
	"flamebody": {"inherit": true, "onDamagingHit": JSFunction.new(PSModGen3frlgAbilities._flamebody_onDamagingHit_2, true)},
	"poisonpoint": {"inherit": true, "onDamagingHit": JSFunction.new(PSModGen3frlgAbilities._poisonpoint_onDamagingHit_3, true)},
	"static": {"inherit": true, "onDamagingHit": JSFunction.new(PSModGen3frlgAbilities._static_onDamagingHit_4, true)},
}

static func attemptStatuses(battle = null, target = null, source = null, move = null, status = null):
	var attackerStatused = source.trySetStatus(status, target)
	if ((((((JS.truthy(JS.getp(move, "multihit"))) and ((not JS.seq(JS.getp(move, "id"), "triplekick"))))) and (((JS.getp(move, "lastHit")) or (((attackerStatused) and ((status == "slp")))))))) and (battle.randomChance(1, 100))):
		var defenderStatused = target.trySetStatus(status, target, move)
		if defenderStatused:
			battle.hint("In Pokemon Ruby, Sapphire, FireRed, LeafGreen, and Colosseum, if the final hit of a multihit move (except for Triple Kick) that makes contact triggers an ability that inflicts status, then there is a 1% chance that the defender is afflicted by the same status.")

static func _effectspore_onDamagingHit_1(battle, damage = null, target = null, source = null, move = null):
	if ((((JS.truthy(damage)) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "contact"))))) and (not (JS.truthy(source.status)))):
		var r = battle.random(300)
		var status = JS.NULL
		if (r < 10):
			status = "slp"
		elif (r < 20):
			status = "par"
		elif (r < 30):
			status = "psn"
		if status:
			PSModGen3frlgAbilities.attemptStatuses(battle, target, source, move, status)

static func _flamebody_onDamagingHit_2(battle, damage = null, target = null, source = null, move = null):
	if ((JS.truthy(damage)) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "contact")))):
		if battle.randomChance(1, 3):
			PSModGen3frlgAbilities.attemptStatuses(battle, target, source, move, "brn")

static func _poisonpoint_onDamagingHit_3(battle, damage = null, target = null, source = null, move = null):
	if ((JS.truthy(damage)) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "contact")))):
		if battle.randomChance(1, 3):
			PSModGen3frlgAbilities.attemptStatuses(battle, target, source, move, "psn")

static func _static_onDamagingHit_4(battle, damage = null, target = null, source = null, move = null):
	if ((JS.truthy(damage)) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "contact")))):
		if battle.randomChance(1, 3):
			PSModGen3frlgAbilities.attemptStatuses(battle, target, source, move, "par")

