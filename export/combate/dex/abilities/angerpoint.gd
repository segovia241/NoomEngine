extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (angerpoint).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null, source = null, move = null):
	if not (JS.truthy(target.hp)):
		return null
	if ((((null if JS.nullish(move) else JS.getp(move, "effectType")) == "Move")) and (JS.getp(target.getMoveHitData(move), "crit"))):
		battle.boost({"atk": 12}, target, target)

