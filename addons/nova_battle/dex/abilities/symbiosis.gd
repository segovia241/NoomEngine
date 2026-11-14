extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (symbiosis).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_ally_after_use_item(battle, item = null, pokemon = null):
	if JS.truthy(pokemon.switchFlag):
		return null
	var source = JS.getp(battle.effectState, "target")
	var myItem = JS.call_method(source, "takeItem", [])
	if not (JS.truthy(myItem)):
		return null
	if ((not (JS.truthy(battle.singleEvent("TakeItem", myItem, JS.getp(source, "itemState"), pokemon, source, battle.effect, myItem)))) or (not (pokemon.setItem(myItem)))):
		JS.setp(source, "item", JS.getp(myItem, "id"))
		return null
	battle.add("-activate", source, "ability: Symbiosis", myItem, ("[of] " + JS.string(pokemon)))

