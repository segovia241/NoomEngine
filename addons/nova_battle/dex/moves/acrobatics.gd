extends BattleMove
## Acrobatics (port de data/moves.ts): potencia doble si el usuario no lleva objeto.


func base_power_callback(battle, pokemon, _target, move) -> Variant:
	if not pokemon.item:
		battle.debug("BP doubled for no item")
		return move.base_power * 2
	return move.base_power
