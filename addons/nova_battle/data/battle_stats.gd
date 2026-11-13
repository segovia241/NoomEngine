class_name BattleStats
extends RefCounted
## Cálculo de stats (Battle.statModify / spreadModify de Showdown).

## Mejor distribución por defecto de EVs/IVs de Showdown: 31 IV, 0 EV.
const DEFAULT_IV: int = 31
const DEFAULT_EV: int = 0


static func make_table(default_value: int = 0) -> Dictionary:
	var t: Dictionary = {}
	for s in BattleUtils.STAT_IDS:
		t[s] = default_value
	return t


## Calcula UNA stat. `base_stats`, `ivs` y `evs` son diccionarios por stat.
static func calculate(stat_id: String, base_stats: Dictionary, ivs: Dictionary, evs: Dictionary,
		level: int, nature: BattleNature = null) -> int:
	var base: int = int(base_stats[stat_id])
	var iv: int = int(ivs.get(stat_id, DEFAULT_IV))
	var ev_quarter: int = BattleUtils.trunc(float(evs.get(stat_id, DEFAULT_EV)) / 4.0)

	if stat_id == "hp":
		var hp_inner: int = BattleUtils.trunc(2.0 * base + iv + ev_quarter + 100.0)
		return BattleUtils.trunc(hp_inner * level / 100.0 + 10.0)

	var inner: int = BattleUtils.trunc(2.0 * base + iv + ev_quarter)
	var stat: int = BattleUtils.trunc(inner * level / 100.0 + 5.0)
	if nature != null:
		stat = nature.apply_to_stat(stat_id, stat)
	return stat


## Las 6 stats a la vez (hp, atk, def, spa, spd, spe).
static func calculate_all(base_stats: Dictionary, ivs: Dictionary, evs: Dictionary,
		level: int, nature: BattleNature = null) -> Dictionary:
	var out: Dictionary = {}
	for s in BattleUtils.STAT_IDS:
		out[s] = calculate(s, base_stats, ivs, evs, level, nature)
	return out


## Stat con etapa de boost aplicada (sin modificadores de habilidades/objetos).
static func with_boost(stat: int, boost: int) -> int:
	return BattleUtils.apply_boost(stat, boost)
