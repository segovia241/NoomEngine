extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (poisonpuppeteer).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_any_after_set_status(battle, status = null, target = null, source = null, effect = null):
	if (not (source.baseSpecies.name == "Pecharunt")):
		return null
	if (((((not JS.seq(source, JS.getp(battle.effectState, "target")))) or (JS.seq(target, source)))) or ((not (JS.getp(effect, "effectType") == "Move")))):
		return null
	if ((JS.seq(status.id, "psn")) or (JS.seq(status.id, "tox"))):
		target.addVolatile("confusion")

