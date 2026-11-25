extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (magicguard).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damage(battle, damage = null, target = null, source = null, effect = null):
	if (not (JS.getp(effect, "effectType") == "Move")):
		if (JS.getp(effect, "effectType") == "Ability"):
			battle.add("-activate", source, ("ability: " + JS.getp(effect, "name")))
		return false

