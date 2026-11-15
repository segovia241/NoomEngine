extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (pickpocket).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_after_move_secondary(battle, target = null, source = null, move = null):
	if ((((source) and ((not JS.seq(source, target))))) and (JS.truthy((null if JS.nullish(move) else JS.getp(JS.getp(move, "flags"), "contact"))))):
		if ((((((JS.truthy(target.item)) or (JS.truthy(target.switchFlag)))) or (target.forceSwitchFlag))) or (JS.seq(source.switchFlag, true))):
			return null
		var yourItem = source.takeItem(target)
		if not (yourItem):
			return null
		if not (target.setItem(yourItem)):
			source.item = JS.getp(yourItem, "id")
			return null
		battle.add("-enditem", source, yourItem, "[silent]", "[from] ability: Pickpocket", ("[of] " + JS.string(source)))
		battle.add("-item", target, yourItem, "[from] ability: Pickpocket", ("[of] " + JS.string(source)))

