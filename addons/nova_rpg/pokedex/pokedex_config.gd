@tool
class_name PokedexConfig
extends Resource
## Qué Pokédex tiene el juego (res://data/pokedex/pokedex_config.tres): las regionales, en orden,
## y la Nacional. La escena de la Pokédex cambia entre ellas con Select.

const PATH := "res://data/pokedex/pokedex_config.tres"

@export var regional_dexes: Array[RegionalDex] = []
## Ofrecer la Pokédex Nacional (todas las especies del Dex por número).
@export var national := true
@export var national_name := "Pokédex Nacional"
## Hasta qué número llega la Nacional (0 = todas).
@export var national_max := 1025
## Qué Pokédex se ve primero (índice en regional_dexes; -1 = Nacional).
@export var default_dex := -1

static var _current: PokedexConfig


static func current() -> PokedexConfig:
	if _current == null:
		_current = load(PATH) if ResourceLoader.exists(PATH) else PokedexConfig.new()
	return _current
