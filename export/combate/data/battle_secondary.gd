class_name BattleSecondary
extends Resource
## Efecto secundario de un movimiento (`secondary`/`secondaries` de Showdown), o el
## bloque `self` (efectos sobre el usuario). Se edita como sub-resource dentro del
## movimiento. Para lógica propia (el `secondary.onHit` de Showdown) se puede
## extender este script y definir `func on_hit(battle, target, source, move)`.
##
##   Thunderbolt: chance 10, status "par"
##   Close Combat (self): self_boosts {def: -1, spd: -1}
##   Power-Up Punch: chance 100, self_boosts {atk: 1}

## Probabilidad en % (0 = siempre, como en Showdown cuando falta).
@export_range(0, 100) var chance: int = 0
## Estado principal que inflige: brn, par, psn, tox, slp, frz.
@export_custom(PROPERTY_HINT_ENUM_SUGGESTION, "brn,par,psn,tox,slp,frz") var status: String = ""
## Volátil que añade: flinch, confusion...
@export var volatile_status: String = ""
## Cambios de stats al objetivo.
@export var boosts: Dictionary[String, int] = {}
## Cambios de stats al usuario.
@export var self_boosts: Dictionary[String, int] = {}
## Solo en el bloque `self`: condición de lado / pseudo-clima que crea.
@export var side_condition: String = ""
@export var pseudo_weather: String = ""
## Campos de Showdown sin propiedad propia.
@export var extra: Dictionary = {}


func is_empty() -> bool:
	return status.is_empty() and volatile_status.is_empty() and boosts.is_empty() \
		and self_boosts.is_empty() and side_condition.is_empty() and pseudo_weather.is_empty() \
		and extra.is_empty() and not has_method(&"on_hit")
