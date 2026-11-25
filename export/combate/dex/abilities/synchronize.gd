extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (synchronize).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_after_set_status(battle, status = null, target = null, source = null, effect = null):
	if ((not (source)) or (JS.seq(source, target))):
		return null
	if JS.seq((null if JS.nullish(effect) else JS.getp(effect, "id")), "toxicspikes"):
		return null
	if ((JS.seq(JS.getp(status, "id"), "slp")) or (JS.seq(JS.getp(status, "id"), "frz"))):
		return null
	battle.add("-activate", target, "ability: Synchronize")
	source.trySetStatus(status, target, {"status": JS.getp(status, "id"), "id": "synchronize"})

