extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (airballoon).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, target = null):
	if ((not (target.ignoringItem())) and (not (battle.field.getPseudoWeather("gravity")))):
		battle.add("-item", target, "Air Balloon")

func on_damaging_hit(battle, damage = null, target = null, source = null, move = null):
	battle.add("-enditem", target, "Air Balloon")
	target.item = ""
	battle.clearEffectState(target.itemState)
	battle.runEvent("AfterUseItem", target, JS.NULL, JS.NULL, battle.dex.items.get_("airballoon"))

func on_after_sub_damage(battle, damage = null, target = null, source = null, effect = null):
	battle.debug(("effect: " + JS.string(JS.getp(effect, "id"))))
	if (JS.getp(effect, "effectType") == "Move"):
		battle.add("-enditem", target, "Air Balloon")
		target.item = ""
		battle.clearEffectState(target.itemState)
		battle.runEvent("AfterUseItem", target, JS.NULL, JS.NULL, battle.dex.items.get_("airballoon"))

