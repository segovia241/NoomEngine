class_name ResidualHealEffect
extends BattleEffect
## Cura una fracción de los PS máximos al final de cada turno (onResidual).
##   Leftovers: fraction 1/16 (onResidualOrder 5, onResidualSubOrder 4)
## Con fraction negativa resta PS (Black Sludge en no-Veneno, Sticky Barb...).

@export var fraction: float = 1.0 / 16.0
## Solo si el portador es de este tipo (vacío = siempre). Black Sludge: "Poison".
@export var only_type: String = ""


func on_residual(battle, pokemon, _source, _effect) -> Variant:
	if not only_type.is_empty() and not pokemon.has_type(only_type):
		return null
	if fraction >= 0.0:
		battle.heal(pokemon.base_maxhp * fraction)
	else:
		battle.damage(pokemon.base_maxhp * -fraction)
	return null
