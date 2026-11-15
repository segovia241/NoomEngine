extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (armortail).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_foe_try_move(battle, target = null, source = null, move = null):
	var targetAllExceptions = ["perishsong", "flowershield", "rototiller"]
	if (((JS.getp(move, "target") == "foeSide")) or ((((JS.getp(move, "target") == "all")) and (not (JS.includes(targetAllExceptions, JS.getp(move, "id"))))))):
		return null
	var armorTailHolder = JS.getp(battle.effectState, "target")
	if ((((source.isAlly(armorTailHolder)) or ((JS.getp(move, "target") == "all")))) and ((JS.to_num(JS.getp(move, "priority")) > 0.1))):
		battle.attrLastMove("[still]")
		battle.add("cant", armorTailHolder, "ability: Armor Tail", move, ("[of] " + JS.string(target)))
		return false

