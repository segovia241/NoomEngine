@tool
class_name RegionalDex
extends Resource
## Una Pokédex regional: su nombre y sus especies en orden (ids de Showdown). Editable en el
## inspector (res://data/pokedex/regional/*.tres).

@export var id: String = ""
@export var name: String = ""
@export var species: PackedStringArray = []


## Número regional (desde 1) de una especie, o 0 si no está.
func number_of(species_id: String) -> int:
	return species.find(BattleUtils.to_id(species_id)) + 1
