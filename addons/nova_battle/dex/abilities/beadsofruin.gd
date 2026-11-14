extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (beadsofruin).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	if battle.suppressingAbility(pokemon):
		return null
	battle.add("-ability", pokemon, "Beads of Ruin")

func on_any_modify_sp_d(battle, spd = null, target = null, source = null, move = null):
	var abilityHolder = JS.getp(battle.effectState, "target")
	if target.hasAbility("Beads of Ruin"):
		return null
	if not ((null if JS.nullish(JS.getp(move, "ruinedSpD")) else JS.getp(move, "ruinedSpD").hasAbility("Beads of Ruin"))):
		JS.setp(move, "ruinedSpD", abilityHolder)
	if (not JS.seq(JS.getp(move, "ruinedSpD"), abilityHolder)):
		return null
	battle.debug("Beads of Ruin SpD drop")
	return battle.chainModify(0.75)

