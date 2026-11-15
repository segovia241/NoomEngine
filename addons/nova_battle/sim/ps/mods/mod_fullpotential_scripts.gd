class_name PSModFullpotentialScripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/fullpotential/scripts.ts.

static var Scripts: Dictionary = {
	"gen": 9,
	"actions": {"getDamage": JSFunction.new(PSModFullpotentialScripts._actions_getDamage_1, true)},
}

static func _actions_getDamage_1(this_, source = null, target = null, move = null, suppressMessages = null):
	if (JS.type_of(move) == "string"):
		move = this_.dex.getActiveMove(move)
	if (JS.type_of(move) == "number"):
		var basePower = move
		move = this_.dex.Move.new({"basePower": basePower, "type": "???", "category": "Physical", "willCrit": false})
		JS.setp(move, "hit", 0)
	if not (target.runImmunity(move, (not suppressMessages))):
		return false
	if JS.getp(move, "ohko"):
		return target.maxhp
	if JS.truthy(JS.getp(move, "damageCallback")):
		return JS.call_fn(JS.getp(move, "damageCallback"), this_.battle, [source, target])
	if JS.seq(JS.getp(move, "damage"), "level"):
		return source.level
	elif JS.truthy(JS.getp(move, "damage")):
		return JS.getp(move, "damage")
	var basePower_2 = JS.getp(move, "basePower")
	if JS.truthy(JS.getp(move, "basePowerCallback")):
		basePower_2 = JS.call_fn(JS.getp(move, "basePowerCallback"), this_.battle, [source, target, move])
	if not (JS.truthy(basePower_2)):
		return (null if JS.seq(basePower_2, 0) else basePower_2)
	basePower_2 = JS.call_fn(this_.battle.clampIntRange, this_.battle, [basePower_2, 1])
	var critMult = null
	var critRatio = this_.battle.runEvent("ModifyCritRatio", source, target, move, (JS.getp(move, "critRatio") if JS.truthy(JS.getp(move, "critRatio")) else 0))
	if (JS.to_num(this_.battle.gen) <= 5):
		critRatio = JS.call_fn(this_.battle.clampIntRange, this_.battle, [critRatio, 0, 5])
		critMult = [0, 16, 8, 4, 3, 2]
	else:
		critRatio = JS.call_fn(this_.battle.clampIntRange, this_.battle, [critRatio, 0, 4])
		if JS.seq(this_.battle.gen, 6):
			critMult = [0, 16, 8, 2, 1]
		else:
			critMult = [0, 24, 8, 2, 1]
	var moveHit = target.getMoveHitData(move)
	JS.setp(moveHit, "crit", (JS.getp(move, "willCrit") if (JS.getp(move, "willCrit")) else false))
	if (JS.getp(move, "willCrit") == null):
		if JS.truthy(critRatio):
			JS.setp(moveHit, "crit", this_.battle.randomChance(1, JS.getp(critMult, critRatio)))
	if JS.getp(moveHit, "crit"):
		JS.setp(moveHit, "crit", this_.battle.runEvent("CriticalHit", target, JS.NULL, move))
	basePower_2 = this_.battle.runEvent("BasePower", source, target, move, basePower_2, true)
	if not (JS.truthy(basePower_2)):
		return 0
	basePower_2 = JS.call_fn(this_.battle.clampIntRange, this_.battle, [basePower_2, 1])
	if ((((not (JS.truthy(JS.getp(source.volatiles, "dynamax")))) and (JS.getp(move, "isMax")))) or (((JS.getp(move, "isMax")) and (JS.getp(this_.dex.moves.get_(JS.getp(move, "baseMove")), "isMax"))))):
		basePower_2 = 0
	var level = source.level
	var attacker = (target if JS.seq(JS.getp(move, "overrideOffensivePokemon"), "target") else source)
	var defender = (source if JS.seq(JS.getp(move, "overrideDefensivePokemon"), "source") else target)
	var isPhysical = (JS.getp(move, "category") == "Physical")
	var defenseStat = (JS.getp(move, "overrideDefensiveStat") if (JS.getp(move, "overrideDefensiveStat")) else (("def" if isPhysical else "spd")))
	var statTable = {"atk": "Atk", "def": "Def", "spa": "SpA", "spd": "SpD", "spe": "Spe"}
	var maxAttack = 0
	var defBoosts = JS.getp(defender.boosts, defenseStat)
	var ignoreNegativeOffensive = (not not (JS.getp(move, "ignoreNegativeOffensive")))
	var ignorePositiveDefensive = (not not (JS.getp(move, "ignorePositiveDefensive")))
	if JS.getp(moveHit, "crit"):
		ignoreNegativeOffensive = true
		ignorePositiveDefensive = true
	var ignoreDefensive = (not not (((JS.getp(move, "ignoreDefensive")) or (((ignorePositiveDefensive) and ((defBoosts > 0)))))))
	if ignoreDefensive:
		this_.battle.debug("Negating (sp)def boost/penalty.")
		defBoosts = 0
	var attack = 0
	for _k1 in JS.keys(statTable):
		var attackStat = _k1
		var atkBoosts = JS.getp(attacker.boosts, attackStat)
		var ignoreOffensive = (not not (((JS.getp(move, "ignoreOffensive")) or (((ignoreNegativeOffensive) and ((atkBoosts < 0)))))))
		if ignoreOffensive:
			this_.battle.debug("Negating (sp)atk boost/penalty.")
			atkBoosts = 0
		attack = attacker.calculateStat(attackStat, atkBoosts, 1, source)
		attack = this_.battle.runEvent(("Modify" + JS.string(JS.getp((statTable), attackStat))), source, target, move, attack)
		if (attack > maxAttack):
			maxAttack = attack
	var defense = defender.calculateStat(defenseStat, defBoosts, 1, target)
	defense = this_.battle.runEvent(("Modify" + JS.getp(statTable, defenseStat)), target, source, move, defense)
	if (((((JS.to_num(this_.battle.gen) <= 4)) and (JS.includes(["explosion", "selfdestruct"], JS.getp(move, "id"))))) and ((defenseStat == "def"))):
		defense = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.floor_(JS.div(defense, 2)), 1])
	var tr_ = this_.battle.trunc
	var baseDamage = JS.invoke(tr_, [JS.div(JS.invoke(tr_, [JS.div(JS.invoke(tr_, [((JS.invoke(tr_, [(JS.div((2 * level), 5) + 2)]) * basePower_2) * maxAttack)]), defense)]), 50)])
	return this_.modifyDamage(baseDamage, source, target, move, suppressMessages)

