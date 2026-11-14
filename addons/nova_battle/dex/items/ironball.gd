extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (ironball).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_effectiveness(battle, typeMod = null, target = null, type = null, move = null):
	if not (target):
		return null
	if ((((JS.truthy(JS.getp(target.volatiles, "ingrain"))) or (JS.truthy(JS.getp(target.volatiles, "smackdown"))))) or (battle.field.getPseudoWeather("gravity"))):
		return null
	if (((JS.getp(move, "type") == "Ground")) and (target.hasType("Flying"))):
		return 0

func on_modify_spe(battle, spe = null):
	return battle.chainModify(0.5)

