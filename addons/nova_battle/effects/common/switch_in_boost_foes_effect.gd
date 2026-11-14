class_name SwitchInBoostFoesEffect
extends BattleEffect
## Al entrar en combate cambia stats de los rivales adyacentes (onStart).
##   Intimidate: boosts {atk: -1}

@export var boosts: Dictionary[String, int] = {"atk": -1}


func on_start(battle, pokemon) -> Variant:
	var activated: bool = false
	for target in pokemon.adjacentFoes():
		if not activated:
			battle.add("-ability", pokemon, JS.getp(battle.effect, "name"), "boost")
			activated = true
		if JS.truthy(JS.getp(target.volatiles, "substitute")):
			battle.add("-immune", target)
		else:
			battle.boost(boosts, target, pokemon, null, true)
	return null
