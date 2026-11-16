@tool
class_name ExpRules
extends Resource
## Reglas de experiencia al derrotar (o capturar) a un Pokémon. Por defecto, las de las últimas
## generaciones (Gen 7-9, como Essentials con MECHANICS_GENERATION 9):
##   - Participantes: los Pokémon del equipo que estuvieron en el campo a la vez que el derrotado
##     y no se han debilitado. Cada uno gana la experiencia entera (desde Gen 6 no se reparte).
##   - Repartir Experiencia siempre activo: los demás Pokémon que pueden combatir ganan el 50 %.
##   - Fórmula escalada por nivel (Gen 5 y Gen 7+):
##       exp = floor(b·L/5 · ((2L+10)/(L+Lp+10))^2.5) + 1
##     b = experiencia base del derrotado, L = su nivel, Lp = nivel del que gana.
##   - Sin bonificación de ×1,5 en combates contra entrenadores (solo hasta Gen 6).
##   - Huevo Suerte ×1,5, Amuleto Exp ×1,5, Pokémon de otro entrenador ×1,5 (×1,7 de otro idioma).
##   - Los debilitados no ganan nada. Todos los que ganan experiencia ganan también los EV.
## Los Pokémon de nivel 100 no ganan experiencia (sí EV).
##
## Interruptor global: el flag `exp_gain` (GameFlags; propiedad del proyecto
## `nova_rpg/battle/exp_gain`, por defecto true; se puede cambiar en el menú DEBUG > Flags).
## El flag `exp_share` apaga el 50 % del resto del equipo.
## Cada combate tiene además su `exp_rules` (BattleScene) con `enabled`.

enum Share { MODERN, SPLIT, OFF }

## Activar o desactivar la experiencia al derrotar Pokémon.
@export var enabled := true
## MODERN: participantes 100 % y el resto del equipo 50 % (Gen 6+).
## SPLIT: se reparte a partes iguales entre los participantes y nadie más (Gen 1-5 sin Rep. Exp).
## OFF: solo los participantes, sin repartir.
@export var share := Share.MODERN
## Parte de los que no participan con MODERN.
@export_range(0.0, 1.0) var share_ratio := 0.5
## Fórmula escalada por el nivel del que gana (Gen 5, Gen 7+). Si no, b·L/7 (Gen 1-4, 6).
@export var scaled_formula := true
## ×1,5 contra Pokémon de entrenadores (Gen 1-6).
@export var trainer_bonus := false
## Multiplicadores por objeto equipado o en la mochila.
@export var lucky_egg_items: PackedStringArray = ["luckyegg"]
@export var lucky_egg_multiplier := 1.5
@export var exp_charm_item := "expcharm"
@export var exp_charm_multiplier := 1.5
## Ganar los EV del derrotado.
@export var gain_evs := true
## Multiplicador global (eventos, dificultad...).
@export var multiplier := 1.0

const SETTING := "nova_rpg/battle/exp_gain"


## ¿Se gana experiencia? (las reglas y la propiedad del proyecto).
func is_active() -> bool:
	return enabled and GameFlags.is_on("exp_gain")


## Experiencia que gana `gainer` por derrotar a una especie de nivel `foe_level`.
## participant: estuvo en el campo frente a él. num_participants: para SPLIT. trainer: era de
## un entrenador. bag: para el Amuleto Exp.
func exp_for(gainer: PartyPokemon, foe_species: String, foe_level: int, participant: bool,
		num_participants: int = 1, trainer: bool = false, bag: PlayerBag = null) -> int:
	if gainer == null or gainer.is_fainted() or gainer.level >= PartyPokemon.MAX_LEVEL:
		return 0
	var a := float(foe_level * GrowthRate.base_exp(foe_species))
	var exp := 0.0
	match share:
		Share.MODERN:
			# Flag exp_share apagado: solo los participantes.
			exp = a if participant else (a * share_ratio if GameFlags.is_on("exp_share") else 0.0)
		Share.SPLIT:
			exp = a / maxi(1, num_participants) if participant else 0.0
		Share.OFF:
			exp = a if participant else 0.0
	if exp <= 0.0:
		return 0
	if trainer_bonus and trainer:
		exp = floor(exp * 1.5)
	if scaled_formula:
		exp /= 5.0
		var adjust := pow((2.0 * foe_level + 10.0) / (float(gainer.level) + foe_level + 10.0), 2.5)
		exp = floor(exp * adjust) + 1.0
	else:
		exp = floor(exp / 7.0)
	if lucky_egg_items.has(String(gainer.item)):
		exp = floor(exp * lucky_egg_multiplier)
	if bag != null and not exp_charm_item.is_empty() and bag.has(StringName(exp_charm_item)):
		exp = floor(exp * exp_charm_multiplier)
	exp = floor(exp * multiplier)
	# Sin pasarse del máximo.
	return clampi(int(exp), 0, maxi(0, gainer.exp_at(PartyPokemon.MAX_LEVEL) - gainer.experience))


## EV del derrotado sumados a `gainer` (máx. 252 por estadística y 510 en total).
func add_evs(gainer: PartyPokemon, foe_species: String) -> void:
	if not gain_evs or gainer == null:
		return
	var total := 0
	for k in gainer.evs:
		total += int(gainer.evs[k])
	var y: Dictionary = GrowthRate.ev_yield(foe_species)
	for stat in y:
		var add := clampi(int(y[stat]), 0, 252 - int(gainer.evs.get(stat, 0)))
		add = clampi(add, 0, 510 - total)
		gainer.evs[stat] = int(gainer.evs.get(stat, 0)) + add
		total += add
