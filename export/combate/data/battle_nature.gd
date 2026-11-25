class_name BattleNature
extends BattleDexEntry
## Naturaleza: +10% a una stat y -10% a otra (data/natures.ts). res://combate/dex_data/natures/<id>.tres

## Stat que sube ("" si es neutra).
@export_custom(PROPERTY_HINT_ENUM_SUGGESTION, "atk,def,spa,spd,spe") var plus: String = ""
## Stat que baja ("" si es neutra).
@export_custom(PROPERTY_HINT_ENUM_SUGGESTION, "atk,def,spa,spd,spe") var minus: String = ""


func is_neutral() -> bool:
	return plus.is_empty() and minus.is_empty()


## Aplica el efecto de la naturaleza a una stat ya calculada (nunca a HP).
## Showdown usa truncado de 16 bits en la multiplicación.
func apply_to_stat(stat_id: String, stat: int) -> int:
	if plus == stat_id:
		return BattleUtils.trunc(float(BattleUtils.trunc(stat * 110.0, 16)) / 100.0)
	if minus == stat_id:
		return BattleUtils.trunc(float(BattleUtils.trunc(stat * 90.0, 16)) / 100.0)
	return stat
