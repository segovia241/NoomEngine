extends BattleCondition
## Quemadura (port de data/conditions.ts). La reducción de daño físico la aplica
## directamente el cálculo de daño, como en Showdown. onResidualOrder = 10.


func on_start(battle, target, source, source_effect) -> Variant:
	if source_effect != null and source_effect.id == &"flameorb":
		battle.add("-status", target, "brn", "[from] item: Flame Orb")
	elif source_effect != null and source_effect.get_effect_type() == "Ability":
		battle.add("-status", target, "brn", "[from] ability: " + source_effect.name, "[of] %s" % source)
	else:
		battle.add("-status", target, "brn")
	return null


func on_residual(battle, pokemon, _source, _effect) -> Variant:
	battle.damage(pokemon.base_maxhp / 16.0)
	return null
