class_name Evolutions
extends RefCounted
## Comprueba y aplica evoluciones según los árboles (EvolutionTree, res://data/evolutions/).
##
##   var evo := Evolutions.level_up_target(pkmn, {"in_battle": true})   # tras subir de nivel
##   var evo := Evolutions.item_target(pkmn, &"firestone")              # al usar un objeto
##   var evo := Evolutions.trade_target(pkmn, "shelmet")                 # al intercambiar
##   var result := Evolutions.evolve(pkmn, evo)                          # la aplica
##
## El contexto (ctx) describe el momento: {"time": "day"/"night"/"morning"/"afternoon"/"evening"
## (por defecto, el reloj del sistema), "weather": "rain"/"sun"/"snow"/"sandstorm", "location": "...",
## "location_flags": ["Magnetic", ...], "party": Array[PartyPokemon], "bag": PlayerBag}.
## Los métodos que dependen del juego (Event, Beauty, LevelWalk, contadores...) se resuelven con
## register_check(método, func(pkmn, evo, ctx) -> bool); sin registrar, no se cumplen.

## Amistad para evolucionar (Gen 8+: 160; antes 220).
static var happiness_threshold := 160
static var custom := {}

const LEVEL_METHODS := ["Level", "LevelMale", "LevelFemale", "LevelDay", "LevelNight", "LevelMorning",
	"LevelAfternoon", "LevelEvening", "LevelNoWeather", "LevelSun", "LevelRain", "LevelSnow", "LevelSandstorm",
	"LevelCycling", "LevelSurfing", "LevelDiving", "LevelDarkness", "LevelDarkInParty", "LevelCoins", "LevelWalk",
	"LevelUseMoveCount", "LevelDefeatItsKindWithItem", "LevelRecoilDamage", "AttackGreater", "AtkDefEqual",
	"DefenseGreater", "Silcoon", "Cascoon", "Ninjask", "Happiness", "HappinessMale", "HappinessFemale",
	"HappinessDay", "HappinessNight", "HappinessMove", "HappinessMoveType", "HappinessHoldItem", "MaxHappiness",
	"Beauty", "HoldItem", "HoldItemMale", "HoldItemFemale", "DayHoldItem", "NightHoldItem", "HoldItemHappiness",
	"HasMove", "HasMoveType", "HasInParty", "Location", "LocationFlag", "Region"]
const ITEM_METHODS := ["Item", "ItemMale", "ItemFemale", "ItemDay", "ItemNight", "ItemHappiness"]
const TRADE_METHODS := ["Trade", "TradeMale", "TradeFemale", "TradeDay", "TradeNight", "TradeItem", "TradeSpecies"]
## Métodos que gastan el objeto equipado al evolucionar.
const CONSUMES_HELD := ["HoldItem", "HoldItemMale", "HoldItemFemale", "DayHoldItem", "NightHoldItem",
	"HoldItemHappiness", "TradeItem"]


static func register_check(method: String, check: Callable) -> void:
	custom[method] = check


## Momento del día del reloj (como PBDayNight de Essentials).
static func time_of_day() -> String:
	var h := int(Time.get_time_dict_from_system()["hour"])
	if h >= 5 and h < 10:
		return "morning"
	if h >= 10 and h < 17:
		return "afternoon"
	if h >= 17 and h < 20:
		return "evening"
	return "night"


static func _is_day(ctx: Dictionary) -> bool:
	var t: String = ctx.get("time", time_of_day())
	return t in ["day", "morning", "afternoon"]


## Ramas que salen de la especie del Pokémon.
static func branches(pkmn: PartyPokemon) -> Array[Evolution]:
	var tree := EvolutionTree.for_species(pkmn.species)
	return tree.evolutions_from(pkmn.species) if tree != null else ([] as Array[Evolution])


## Primera evolución por subida de nivel que cumple (o null).
static func level_up_target(pkmn: PartyPokemon, ctx: Dictionary = {}) -> Evolution:
	for e in branches(pkmn):
		if e.method in LEVEL_METHODS and _check(pkmn, e, ctx):
			return e
	return null


## Evolución por usar `item_id` sobre el Pokémon (o null).
static func item_target(pkmn: PartyPokemon, item_id: StringName, ctx: Dictionary = {}) -> Evolution:
	for e in branches(pkmn):
		if e.method in ITEM_METHODS and BattleUtils.to_id(e.parameter) == String(item_id) and _check(pkmn, e, ctx):
			return e
	return null


## Evolución por intercambio (other_species: con quién se intercambia).
static func trade_target(pkmn: PartyPokemon, other_species: String = "", ctx: Dictionary = {}) -> Evolution:
	var c := ctx.duplicate()
	c["trade_with"] = BattleUtils.to_id(other_species)
	for e in branches(pkmn):
		if e.method in TRADE_METHODS and _check(pkmn, e, c):
			return e
	return null


static func _check(p: PartyPokemon, e: Evolution, ctx: Dictionary) -> bool:
	if custom.has(e.method):
		return bool((custom[e.method] as Callable).call(p, e, ctx))
	var param := e.parameter
	var lv := e.level()
	if lv > 0 and p.level < lv:
		return false
	var gender_ok := not e.method.ends_with("Male") or p.gender == "M"
	gender_ok = gender_ok and (not e.method.ends_with("Female") or p.gender == "F")
	if not gender_ok:
		return false
	var held := String(p.item)
	var stats := p.stats()
	match e.method:
		"Level", "LevelMale", "LevelFemale", "Ninjask":
			return true
		"LevelDay":
			return _is_day(ctx)
		"LevelNight":
			return not _is_day(ctx)
		"LevelMorning":
			return ctx.get("time", time_of_day()) == "morning"
		"LevelAfternoon":
			return ctx.get("time", time_of_day()) in ["afternoon", "day"]
		"LevelEvening":
			return ctx.get("time", time_of_day()) == "evening"
		"LevelNoWeather":
			return String(ctx.get("weather", "")).is_empty()
		"LevelSun", "LevelRain", "LevelSnow", "LevelSandstorm":
			return String(ctx.get("weather", "")) == e.method.trim_prefix("Level").to_lower()
		"LevelDarkInParty":
			for other in ctx.get("party", []):
				if other != p and (other as PartyPokemon).get_species() != null \
						and (other as PartyPokemon).get_species().get_type_names().has("Dark"):
					return true
			return false
		"AttackGreater":
			return int(stats["atk"]) > int(stats["def"])
		"DefenseGreater":
			return int(stats["atk"]) < int(stats["def"])
		"AtkDefEqual":
			return int(stats["atk"]) == int(stats["def"])
		"Silcoon", "Cascoon":
			# La personalidad no se guarda: un valor fijo por Pokémon a partir de sus IV.
			var silcoon := (hash(p.ivs) & 0xFFFF) % 10 < 5
			return silcoon == (e.method == "Silcoon")
		"Happiness", "HappinessMale", "HappinessFemale":
			return p.happiness >= happiness_threshold
		"HappinessDay":
			return p.happiness >= happiness_threshold and _is_day(ctx)
		"HappinessNight":
			return p.happiness >= happiness_threshold and not _is_day(ctx)
		"HappinessMove":
			return p.happiness >= happiness_threshold and p.knows_move(param)
		"HappinessMoveType":
			return p.happiness >= happiness_threshold and _knows_type(p, param)
		"HappinessHoldItem", "HoldItemHappiness":
			return p.happiness >= happiness_threshold and held == BattleUtils.to_id(param)
		"MaxHappiness":
			return p.happiness >= 255
		"HoldItem", "HoldItemMale", "HoldItemFemale":
			return held == BattleUtils.to_id(param)
		"DayHoldItem":
			return held == BattleUtils.to_id(param) and _is_day(ctx)
		"NightHoldItem":
			return held == BattleUtils.to_id(param) and not _is_day(ctx)
		"HasMove":
			return p.knows_move(param)
		"HasMoveType":
			return _knows_type(p, param)
		"HasInParty":
			for other in ctx.get("party", []):
				if BattleUtils.to_id((other as PartyPokemon).species) == BattleUtils.to_id(param):
					return true
			return false
		"Location", "Region":
			return String(ctx.get("location", "")) == param
		"LocationFlag":
			return (ctx.get("location_flags", []) as Array).has(param)
		"Item", "ItemMale", "ItemFemale":
			return true
		"ItemDay":
			return _is_day(ctx)
		"ItemNight":
			return not _is_day(ctx)
		"ItemHappiness":
			return p.happiness >= happiness_threshold
		"Trade", "TradeMale", "TradeFemale":
			return true
		"TradeDay":
			return _is_day(ctx)
		"TradeNight":
			return not _is_day(ctx)
		"TradeItem":
			return held == BattleUtils.to_id(param)
		"TradeSpecies":
			return String(ctx.get("trade_with", "")) == BattleUtils.to_id(param)
	# Event, Beauty, LevelWalk, LevelCoins, contadores...: register_check.
	return false


static func _knows_type(p: PartyPokemon, type_name: String) -> bool:
	for m in p.moves:
		var mv := BattleDex.get_move(m)
		if mv != null and mv.get_type_name().to_lower() == type_name.to_lower():
			return true
	return false


## Aplica la evolución. Devuelve {"from", "into", "learned": [ids], "shedinja": PartyPokemon o null,
## "consumed_item": id} y, si hay movimientos que no caben, "aprender": [ids]. ctx: party y bag para Shedinja.
static func evolve(p: PartyPokemon, e: Evolution, ctx: Dictionary = {}) -> Dictionary:
	var result := {"from": p.species, "into": e.into, "learned": [], "shedinja": null, "consumed_item": ""}
	var target := BattleDex.get_species(e.into)
	if target == null:
		return result
	var damage := p.max_hp() - p.hp
	p.species = target.name
	if target.abilities.has(p.ability_slot) and target.abilities[p.ability_slot] != null:
		p.ability = String(target.abilities[p.ability_slot].id)
	elif target.abilities.has("0"):
		p.ability = String(target.abilities["0"].id)
	if p.hp > 0:
		p.hp = maxi(1, p.max_hp() - damage)
	if PlayerData.current != null:
		PlayerData.current.pokedex.register_pokemon(p)
	if e.method in CONSUMES_HELD:
		result["consumed_item"] = String(p.item)
		p.item = &""
	# Movimientos que la nueva especie aprende a su nivel actual.
	# Los que no caben (cuatro ya sabidos) van a "aprender": la escena de evolución los ofrece con
	# AprenderMovimiento (olvidar uno o desistir), como B2W2 tras evolucionar.
	for mv in p.moves_learned_at(p.level):
		if p.knows_move(mv):
			continue
		if p.moves.size() < 4 and not result.has("aprender"):
			p.learn_move(mv)
			result["learned"].append(mv)
		else:
			if not result.has("aprender"):
				result["aprender"] = []
			result["aprender"].append(mv)
	# Ninjask: si el árbol tiene Shedinja, aparece con hueco en el equipo y una Poké Ball.
	if e.method == "Ninjask":
		var tree := EvolutionTree.for_species(e.species)
		var party: Array = ctx.get("party", [])
		var bag: PlayerBag = ctx.get("bag", null)
		for s in (tree.evolutions_from(e.species) if tree else []):
			if s.method == "Shedinja" and party.size() < PlayerData.MAX_PARTY and bag != null and bag.has(&"pokeball"):
				var shed := PartyPokemon.create(s.into, p.level)
				if shed != null:
					bag.remove(&"pokeball", 1)
					result["shedinja"] = shed
	return result


## Especie de la forma Mega/Primigenia/Ultra/Gigamax que puede tomar el Pokémon (o null).
static func megas_of(pkmn: PartyPokemon) -> Array[MegaEvolution]:
	var tree := EvolutionTree.for_species(pkmn.species)
	return tree.megas_of(pkmn.species) if tree != null else ([] as Array[MegaEvolution])
