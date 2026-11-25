extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (angershell).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damage(battle, damage = null, target = null, source = null, effect = null):
	JS.setp(battle.effectState, "checkedAngerShell", (not (((((JS.getp(effect, "effectType") == "Move")) and (not (JS.truthy(JS.getp(effect, "multihit")))))) and (not (battle.suppressingSecondaries())))))

func on_try_eat_item(battle, item = null):
	var healingItems = ["aguavberry", "enigmaberry", "figyberry", "iapapaberry", "magoberry", "sitrusberry", "wikiberry", "oranberry", "berryjuice"]
	if JS.includes(healingItems, JS.getp(item, "id")):
		return JS.getp(battle.effectState, "checkedAngerShell")
	return true

func on_after_move_secondary(battle, target = null, source = null, move = null):
	JS.setp(battle.effectState, "checkedAngerShell", true)
	if ((((((not (source)) or (JS.seq(source, target)))) or (not (JS.truthy(target.hp))))) or (not (JS.truthy(JS.getp(move, "totalDamage"))))):
		return null
	var lastAttackedBy = target.getLastAttackedBy()
	if not (JS.truthy(lastAttackedBy)):
		return null
	var damage = (JS.getp(move, "totalDamage") if JS.truthy(JS.getp(move, "multihit")) else JS.getp(lastAttackedBy, "damage"))
	if (((JS.to_num(target.hp) <= JS.div(target.maxhp, 2))) and (((target.hp + damage) > JS.div(target.maxhp, 2)))):
		battle.boost({"atk": 1, "spa": 1, "spe": 1, "def": -1, "spd": -1}, target, target)

