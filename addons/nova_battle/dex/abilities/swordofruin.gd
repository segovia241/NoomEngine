extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (swordofruin).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	if battle.suppressingAbility(pokemon):
		return null
	battle.add("-ability", pokemon, "Sword of Ruin")

func on_any_modify_def(battle, def = null, target = null, source = null, move = null):
	var abilityHolder = JS.getp(battle.effectState, "target")
	if target.hasAbility("Sword of Ruin"):
		return null
	if not ((null if JS.nullish(JS.getp(move, "ruinedDef")) else JS.getp(move, "ruinedDef").hasAbility("Sword of Ruin"))):
		JS.setp(move, "ruinedDef", abilityHolder)
	if (not JS.seq(JS.getp(move, "ruinedDef"), abilityHolder)):
		return null
	battle.debug("Sword of Ruin Def drop")
	return battle.chainModify(0.75)

