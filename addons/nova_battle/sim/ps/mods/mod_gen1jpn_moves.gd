class_name PSModGen1jpnMoves
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen1jpn/moves.ts.

static var Moves: Dictionary = {
	"blizzard": {"inherit": true, "secondary": {"chance": 30, "status": "frz"}},
	"substitute": {"inherit": true, "condition": {"inherit": true, "onTryHit": JSFunction.new(PSModGen1jpnMoves._substitute_onTryHit_1, true), "onAccuracy": JSFunction.new(PSModGen1jpnMoves._substitute_onAccuracy_2, true)}},
	"swift": {"inherit": true, "accuracy": 100},
}

static func _substitute_onTryHit_1(battle, target = null, source = null, move = null):
	if JS.truthy(JS.getp(move, "drain")):
		battle.add("-miss", source)
		battle.hint("In the Japanese versions of Gen 1, draining moves always miss against substitutes.")
		return JS.NULL
	if (JS.getp(move, "category") == "Status"):
		var subBlocked = ["lockon", "meanlook", "mindreader", "nightmare"]
		if ((((((((JS.truthy(JS.getp(move, "status"))) and (JS.includes(["psn", "tox"], JS.getp(move, "status"))))) or (((JS.truthy(JS.getp(move, "boosts"))) and ((not JS.seq(target, source))))))) or (JS.seq(JS.getp(move, "volatileStatus"), "confusion")))) or (JS.includes(subBlocked, JS.getp(move, "id")))):
			return false
		return null
	if ((JS.getp(move, "volatileStatus")) and (JS.seq(target, source))):
		return null
	var uncappedDamage = (battle.lastDamage if (JS.to_num(JS.getp(move, "hit")) > 1) else battle.actions.getDamage(source, target, move))
	if ((not (JS.truthy(uncappedDamage))) and ((not JS.seq(uncappedDamage, 0)))):
		return JS.NULL
	battle.lastDamage = uncappedDamage
	JS.setp(JS.getp(target.volatiles, "substitute"), "hp", JS.to_num(JS.getp(JS.getp(target.volatiles, "substitute"), "hp")) - JS.to_num((JS.getp(JS.getp(target.volatiles, "substitute"), "hp") if (uncappedDamage > JS.to_num(JS.getp(JS.getp(target.volatiles, "substitute"), "hp"))) else uncappedDamage)))
	if (JS.to_num(JS.getp(JS.getp(target.volatiles, "substitute"), "hp")) <= 0):
		target.removeVolatile("substitute")
		target.subFainted = true
	else:
		battle.add("-activate", target, "Substitute", "[damage]")
	if JS.truthy(JS.getp(target.volatiles, "substitute")):
		if JS.truthy(uncappedDamage):
			battle.actions.applyRecoilDamage(uncappedDamage, move, source)
		if JS.getp(move, "drain"):
			battle.heal(JS.ceil_(JS.div((uncappedDamage * JS.to_num(JS.getp(JS.getp(move, "drain"), 0))), JS.getp(JS.getp(move, "drain"), 1))), source, target, "drain")
	battle.runEvent("AfterSubDamage", target, source, move, uncappedDamage)
	var lastAttackedBy = target.getLastAttackedBy()
	if not (JS.truthy(lastAttackedBy)):
		target.attackedBy.append({"source": source, "move": JS.getp(move, "id"), "damage": uncappedDamage, "thisTurn": true, "slot": source.getSlot()})
	else:
		JS.setp(lastAttackedBy, "move", JS.getp(move, "id"))
		JS.setp(lastAttackedBy, "damage", uncappedDamage)
	return 0

static func _substitute_onAccuracy_2(battle, accuracy = null, target = null, source = null, move = null):
	if JS.seq(JS.getp(move, "id"), "swift"):
		return true
	return accuracy

