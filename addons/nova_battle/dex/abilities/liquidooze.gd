extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (liquidooze).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_source_try_heal(battle, damage = null, target = null, source = null, effect = null):
	battle.debug(("Heal is occurring: " + JS.string(target) + " <- " + JS.string(source) + " :: " + JS.string(JS.getp(effect, "id"))))
	var canOoze = ["drain", "leechseed", "strengthsap"]
	if JS.includes(canOoze, JS.getp(effect, "id")):
		battle.damage(damage)
		return 0

