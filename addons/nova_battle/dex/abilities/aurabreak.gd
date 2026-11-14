extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (aurabreak).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	battle.add("-ability", pokemon, "Aura Break")

func on_any_try_primary_hit(battle, target = null, source = null, move = null):
	if ((JS.seq(target, source)) or ((JS.getp(move, "category") == "Status"))):
		return null
	JS.setp(move, "hasAuraBreak", true)

