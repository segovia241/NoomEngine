class_name PokemonSet
extends Resource
## Un Pokémon concreto de un equipo (el PokemonSet de Showdown): especie, movimientos,
## habilidad, objeto, naturaleza, EVs/IVs... Se guarda en res://data/pokemon/ o
## dentro de un BattleTeam / entrenador.

@export var species: BattleSpecies
@export var nickname: String = ""
@export_range(1, 100) var level: int = 100
@export_custom(PROPERTY_HINT_ENUM_SUGGESTION, "M,F,N") var gender: String = ""
@export var shiny: bool = false
@export var ability: BattleAbility
@export var item: BattleItem
@export var nature: BattleNature
@export var moves: Array[BattleMove] = []
@export var evs: Dictionary[String, int] = {}
## Vacío = 31 en todas.
@export var ivs: Dictionary[String, int] = {}
@export_range(0, 255) var happiness: int = 255
@export var tera_type: BattleType
@export var gigantamax: bool = false
@export_range(0, 10) var dynamax_level: int = 10
@export var pokeball: String = ""


func get_display_name() -> String:
	if not nickname.is_empty():
		return nickname
	return species.name if species != null else "?"


## Stats calculadas (sin boosts).
func calculate_stats() -> Dictionary:
	if species == null:
		return {}
	return BattleStats.calculate_all(species.base_stats, ivs, evs, level, nature)


## Formato de exportación de Showdown (el texto que se pega en el teambuilder).
func to_showdown_text() -> String:
	var lines: Array[String] = []
	var head := species.name if species != null else "?"
	if not nickname.is_empty() and species != null and nickname != species.name:
		head = "%s (%s)" % [nickname, species.name]
	if gender in ["M", "F"]:
		head += " (%s)" % gender
	if item != null:
		head += " @ " + item.name
	lines.append(head)
	if ability != null:
		lines.append("Ability: " + ability.name)
	if level != 100:
		lines.append("Level: %d" % level)
	if shiny:
		lines.append("Shiny: Yes")
	if happiness != 255:
		lines.append("Happiness: %d" % happiness)
	if tera_type != null:
		lines.append("Tera Type: " + tera_type.name)
	if gigantamax:
		lines.append("Gigantamax: Yes")
	if dynamax_level != 10:
		lines.append("Dynamax Level: %d" % dynamax_level)
	var ev_text := _stat_line(evs, 0)
	if not ev_text.is_empty():
		lines.append("EVs: " + ev_text)
	if nature != null:
		lines.append("%s Nature" % nature.name)
	var iv_text := _stat_line(ivs, 31)
	if not iv_text.is_empty():
		lines.append("IVs: " + iv_text)
	for m in moves:
		if m != null:
			lines.append("- " + m.name)
	return "\n".join(lines) + "\n"


static func _stat_line(table: Dictionary, default_value: int) -> String:
	const LABELS := {"hp": "HP", "atk": "Atk", "def": "Def", "spa": "SpA", "spd": "SpD", "spe": "Spe"}
	var parts: Array[String] = []
	for s in BattleUtils.STAT_IDS:
		var v: int = int(table.get(s, default_value))
		if v != default_value:
			parts.append("%d %s" % [v, LABELS[s]])
	return " / ".join(parts)
