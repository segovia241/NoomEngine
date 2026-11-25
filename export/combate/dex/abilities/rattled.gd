extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (rattled).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damaging_hit(battle, damage = null, target = null, source = null, move = null):
	if JS.includes(["Dark", "Bug", "Ghost"], JS.getp(move, "type")):
		battle.boost({"spe": 1})

func on_after_boost(battle, boost = null, target = null, source = null, effect = null):
	if ((((null if JS.nullish(effect) else JS.getp(effect, "name")) == "Intimidate")) and (JS.truthy(JS.getp(boost, "atk")))):
		battle.boost({"spe": 1})

