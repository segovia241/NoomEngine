extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (innardsout).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damaging_hit(battle, damage = null, target = null, source = null, move = null):
	if not (JS.truthy(target.hp)):
		if not (JS.getp(move, "smartTarget")):
			damage = damage + JS.to_num(JS.getp(move, "totalDamage"))
		battle.damage(target.getUndynamaxedHP(damage), source, target)

