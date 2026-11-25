extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (vesselofruin).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	if battle.suppressingAbility(pokemon):
		return null
	battle.add("-ability", pokemon, "Vessel of Ruin")

func on_any_modify_sp_a(battle, spa = null, source = null, target = null, move = null):
	var abilityHolder = JS.getp(battle.effectState, "target")
	if source.hasAbility("Vessel of Ruin"):
		return null
	if not (JS.getp(move, "ruinedSpA")):
		JS.setp(move, "ruinedSpA", abilityHolder)
	if (not JS.seq(JS.getp(move, "ruinedSpA"), abilityHolder)):
		return null
	battle.debug("Vessel of Ruin SpA drop")
	return battle.chainModify(0.75)

