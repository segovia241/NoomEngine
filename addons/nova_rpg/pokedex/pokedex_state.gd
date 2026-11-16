class_name PokedexState
extends RefCounted
## Lo que el jugador sabe de cada especie (se guarda con la partida, PlayerData.pokedex):
## vista o capturada, qué formas, sexos y variocolores ha visto, y la última especie consultada.
##   PlayerData.current.pokedex.register_seen("pikachu")
##   PlayerData.current.pokedex.register_caught("pikachu")
## Se registran solas: vistas al salir un rival en combate, capturadas al entrar en el equipo
## (PlayerData.add_to_party) y al evolucionar.

signal changed(species_id: String)

## Tener la Pokédex (el menú de Start la enseña si es true o si el flag "pokedex_always" está).
var obtained := true
var seen := {}        # id de especie -> true
var caught := {}      # id de especie -> true
var forms := {}       # id de especie -> {id de forma: true}
var genders := {}     # id de especie -> {"M": true, "F": true}
var shiny := {}       # id de forma -> true
var last_species := ""


static func _base(species_id: String) -> String:
	var sp := BattleDex.get_species(species_id)
	if sp != null and not sp.base_species.is_empty():
		return BattleUtils.to_id(sp.base_species)
	return BattleUtils.to_id(species_id)


func register_seen(species_id: String, gender := "", is_shiny := false) -> void:
	var base := _base(species_id)
	var form := BattleUtils.to_id(species_id)
	var was := seen.has(base)
	seen[base] = true
	if not forms.has(base):
		forms[base] = {}
	forms[base][form] = true
	if gender in ["M", "F"]:
		if not genders.has(base):
			genders[base] = {}
		genders[base][gender] = true
	if is_shiny:
		shiny[form] = true
	if not was:
		changed.emit(base)


func register_caught(species_id: String, gender := "", is_shiny := false) -> void:
	register_seen(species_id, gender, is_shiny)
	var base := _base(species_id)
	if not caught.has(base):
		caught[base] = true
		changed.emit(base)


func register_pokemon(p: PartyPokemon) -> void:
	register_caught(p.species, p.gender, p.shiny)


func is_seen(species_id: String) -> bool:
	return seen.has(_base(species_id))


func is_caught(species_id: String) -> bool:
	return caught.has(_base(species_id))


func seen_count(list: PackedStringArray = []) -> int:
	if list.is_empty():
		return seen.size()
	var n := 0
	for id in list:
		if seen.has(id):
			n += 1
	return n


func caught_count(list: PackedStringArray = []) -> int:
	if list.is_empty():
		return caught.size()
	var n := 0
	for id in list:
		if caught.has(id):
			n += 1
	return n


func seen_forms(species_id: String) -> Array:
	return (forms.get(_base(species_id), {}) as Dictionary).keys()


func to_dict() -> Dictionary:
	return {"obtained": obtained, "seen": seen.keys(), "caught": caught.keys(), "forms": forms,
		"genders": genders, "shiny": shiny.keys(), "last": last_species}


static func from_dict(d: Dictionary) -> PokedexState:
	var s := PokedexState.new()
	s.obtained = bool(d.get("obtained", true))
	for id in d.get("seen", []):
		s.seen[String(id)] = true
	for id in d.get("caught", []):
		s.caught[String(id)] = true
	s.forms = d.get("forms", {})
	s.genders = d.get("genders", {})
	for id in d.get("shiny", []):
		s.shiny[String(id)] = true
	s.last_species = String(d.get("last", ""))
	return s
