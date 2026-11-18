@tool
class_name EncounterTable
extends Resource
## Tabla de encuentros salvajes de un mapa (RpgMap.encounter_table), como las de una zona de
## Pokémon Black 2 / White 2 (pokebw2 res/field/encounters/<zona>.json; tools/rpg/build_encounters.py).
## Cada tipo tiene sus huecos {"species": id de Showdown, "min": nivel, "max": nivel}:
##   grass            hierba (12 huecos)
##   dark_grass       hierba oscura (12): a veces combate doble (src/ov036/enc_pokeset.c)
##   shaking_grass    hierba que se mueve (12): los «fenómenos» de effect_encount.c
##   surf             haciendo Surf (5)
##   rippling_surf    agua que burbujea (5)
##   fishing          pescando (5)
##   rippling_fishing pescando en agua que burbujea (5)
## `rates`: la tasa de cada tipo como en B2W2 (0 = no hay). Para hierba y surf es la fila de
## ENCOUNT_RATE_CONFIGS (cómo sube la probabilidad al andar); para la pesca, el % de que piquen.
##
## Qué hueco sale: las probabilidades de B2W2 (ENCOUNTRATE_RND12 / RND5T1 / RND5T2).

const TYPES := ["grass", "dark_grass", "shaking_grass", "surf", "rippling_surf", "fishing", "rippling_fishing"]
## % de cada hueco (sin el Pase Cruzado de la Suerte).
const ODDS_12: Array[int] = [20, 20, 10, 10, 10, 10, 5, 5, 4, 4, 1, 1]
const ODDS_SURF: Array[int] = [60, 30, 5, 4, 1]
const ODDS_FISHING: Array[int] = [40, 40, 15, 4, 1]

@export var title := ""
## Zonas de pokebw2 de las que salió.
@export var source := ""
@export var grass: Array[Dictionary] = []
@export var dark_grass: Array[Dictionary] = []
@export var shaking_grass: Array[Dictionary] = []
@export var surf: Array[Dictionary] = []
@export var rippling_surf: Array[Dictionary] = []
@export var fishing: Array[Dictionary] = []
@export var rippling_fishing: Array[Dictionary] = []
## Tipo -> tasa de B2W2 (0 = sin encuentros de ese tipo).
@export var rates: Dictionary = {}


func slots(kind: String) -> Array:
	return get(kind) if kind in TYPES else []


func rate(kind: String) -> int:
	return int(rates.get(kind, 0))


## ¿Hay encuentros de ese tipo? (con tasa y algún hueco con especie)
func has(kind: String) -> bool:
	return rate(kind) > 0 and slots(kind).any(func(s): return String(s.get("species", "")) != "")


static func odds_for(kind: String) -> Array[int]:
	if kind.ends_with("fishing"):
		return ODDS_FISHING
	if kind.ends_with("surf"):
		return ODDS_SURF
	return ODDS_12


## Un Pokémon de un tipo de encuentro: {"species", "level", "slot"} (o {} si no hay).
## GetEncountSlotByProbability: un número de 0 a 99 y el hueco donde cae la suma de los %.
func pick(kind: String, rng: RandomNumberGenerator = null) -> Dictionary:
	var list := slots(kind)
	if list.is_empty():
		return {}
	var odds := odds_for(kind)
	var roll := (rng.randi() if rng != null else randi()) % 100
	var sum := 0
	var index := mini(list.size(), odds.size()) - 1
	for i in mini(list.size(), odds.size()):
		sum += odds[i]
		if roll < sum:
			index = i
			break
	var s: Dictionary = list[index]
	if String(s.get("species", "")) == "":
		return {}
	var lo := int(s.get("min", 1))
	var hi := maxi(lo, int(s.get("max", lo)))
	var level := lo + ((rng.randi() if rng != null else randi()) % (hi - lo + 1))
	return {"species": String(s["species"]), "level": level, "slot": index}
