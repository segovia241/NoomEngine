extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (heatproof).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_source_modify_atk(battle, atk = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Fire"):
		battle.debug("Heatproof Atk weaken")
		return battle.chainModify(0.5)

func on_source_modify_sp_a(battle, atk = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Fire"):
		battle.debug("Heatproof SpA weaken")
		return battle.chainModify(0.5)

func on_damage(battle, damage = null, target = null, source = null, effect = null):
	if JS.seq((null if JS.nullish(effect) else JS.getp(effect, "id")), "brn"):
		return JS.div(damage, 2)

