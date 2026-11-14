class_name TypeAbsorbEffect
extends BattleEffect
## Inmunidad a un tipo que además cura o sube stats al recibirlo (onTryHit).
##   Volt Absorb:    move_type "Electric", heal_fraction 0.25
##   Lightning Rod:  move_type "Electric", boosts {spa: 1}
##   Sap Sipper:     move_type "Grass", boosts {atk: 1}
## Si no cura ni sube nada se muestra "-immune" (como Showdown).

@export var move_type: String = "Electric"
@export_range(0.0, 1.0) var heal_fraction: float = 0.0
@export var boosts: Dictionary[String, int] = {}


func on_try_hit(battle, target, source, move) -> Variant:
	if target == source or JS.string(JS.getp(move, "type")) != move_type:
		return null
	var absorbed: bool = false
	if heal_fraction > 0.0:
		absorbed = bool(battle.heal(target.baseMaxhp * heal_fraction))
	elif not boosts.is_empty():
		absorbed = bool(battle.boost(boosts))
	if not absorbed:
		battle.add("-immune", target, "[from] ability: %s" % JS.getp(battle.effect, "name"))
	return BattleEvents.NULL
