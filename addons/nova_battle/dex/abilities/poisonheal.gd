extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (poisonheal).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damage(battle, damage = null, target = null, source = null, effect = null):
	if ((JS.seq(JS.getp(effect, "id"), "psn")) or (JS.seq(JS.getp(effect, "id"), "tox"))):
		battle.heal(JS.div(target.baseMaxhp, 8))
		return false

