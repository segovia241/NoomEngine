class_name StatModifierEffect
extends BattleEffect
## Multiplica stats del Pokémon que tiene el efecto (onModifyAtk/Def/SpA/SpD/Spe).
##   Huge Power: stats [atk], multiplier 2
##   Blaze:      stats [atk, spa], multiplier 1.5, move_type "Fire", hp_threshold 0.3334
##   Guts:       stats [atk], multiplier 1.5, require_status true
## Prioridad recomendada (como Showdown): onModifyAtkPriority 5, onModifySpAPriority 5.

@export var stats: PackedStringArray = PackedStringArray(["atk"])
@export var multiplier: float = 1.5
## Solo con movimientos de este tipo (vacío = cualquiera).
@export var move_type: String = ""
## Solo si HP <= hp_threshold * HP máx. (0 = siempre). Blaze: 1/3.
@export_range(0.0, 1.0) var hp_threshold: float = 0.0
## Solo si tiene un estado alterado (brn, par...).
@export var require_status: bool = false


func on_modify_atk(battle, _atk: int, attacker, _defender, move) -> Variant:
	return _apply(battle, "atk", attacker, move)


func on_modify_def(battle, _def: int, defender, _attacker, move) -> Variant:
	return _apply(battle, "def", defender, move)


func on_modify_sp_a(battle, _spa: int, attacker, _defender, move) -> Variant:
	return _apply(battle, "spa", attacker, move)


func on_modify_sp_d(battle, _spd: int, defender, _attacker, move) -> Variant:
	return _apply(battle, "spd", defender, move)


func on_modify_spe(battle, _spe: int, pokemon) -> Variant:
	return _apply(battle, "spe", pokemon, null)


func _apply(battle, stat: String, pokemon, move) -> Variant:
	if not stats.has(stat):
		return null
	if not move_type.is_empty() and (move == null or JS.string(JS.getp(move, "type")) != move_type):
		return null
	if hp_threshold > 0.0 and pokemon.hp > pokemon.maxhp * hp_threshold:
		return null
	if require_status and not JS.truthy(pokemon.status):
		return null
	return battle.chainModify(multiplier)
