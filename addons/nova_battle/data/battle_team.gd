class_name BattleTeam
extends Resource
## Equipo de hasta 6 PokemonSet (u otro tamaño según el formato).

@export var name: String = ""
@export var members: Array[PokemonSet] = []


## Export de Showdown del equipo completo (sets separados por línea en blanco).
func to_showdown_text() -> String:
	var parts: Array[String] = []
	for m in members:
		if m != null:
			parts.append(m.to_showdown_text())
	return "\n".join(parts)
