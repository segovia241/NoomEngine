class_name ContactDamageEffect
extends BattleEffect
## Daña al atacante cuando golpea con contacto (onDamagingHit).
##   Rough Skin / Iron Barbs: fraction 1/8 (onDamagingHitOrder 1)
##   Rocky Helmet: fraction 1/6

@export var fraction: float = 1.0 / 8.0


func on_damaging_hit(battle, _damage: int, target, source, move) -> Variant:
	if battle.checkMoveMakesContact(move, source, target, true):
		battle.damage(source.baseMaxhp * fraction, source, target)
	return null
