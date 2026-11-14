extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (tabletsofruin).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	if battle.suppressingAbility(pokemon):
		return null
	battle.add("-ability", pokemon, "Tablets of Ruin")

func on_any_modify_atk(battle, atk = null, source = null, target = null, move = null):
	var abilityHolder = JS.getp(battle.effectState, "target")
	if source.hasAbility("Tablets of Ruin"):
		return null
	if not (JS.getp(move, "ruinedAtk")):
		JS.setp(move, "ruinedAtk", abilityHolder)
	if (not JS.seq(JS.getp(move, "ruinedAtk"), abilityHolder)):
		return null
	battle.debug("Tablets of Ruin Atk drop")
	return battle.chainModify(0.75)

