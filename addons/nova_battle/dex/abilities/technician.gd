extends BattleAbility
## Technician (port de data/abilities.ts). Prioridad: onBasePowerPriority = 30
## (en event_priorities del .tres).


func on_base_power(battle, base_power: int, _attacker, _defender, _move) -> Variant:
	var base_power_after_multiplier: int = battle.modify(base_power, battle.event.modifier)
	battle.debug("Base Power: %d" % base_power_after_multiplier)
	if base_power_after_multiplier <= 60:
		battle.debug("Technician boost")
		return battle.chain_modify(1.5)
	return null
