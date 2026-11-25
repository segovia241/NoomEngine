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
## (por defecto, el reloj con las horas de cada estación de B2W2), "weather": "rain"/"sun"/"snow"/
## "sandstorm", "location": "...", "location_flags": ["Magnetic", "MossRock", "IceRock"...],
## "party": Array[PartyPokemon], "bag": PlayerBag, "coins": int}. game_context() lo rellena con el
## lugar del mapa actual (RpgMap.evolution_flags), la mochila y el equipo.
##
## Como CheckEvolveSpecies de B2W2 (pokebw2 src/system/evolution_check.c): la Piedra Eterna impide
## evolucionar por nivel y por intercambio (no con objetos), salvo a Kadabra; la amistad pedida es
## 220; día y noche son los de la estación (IsDayPeriodNight); Wurmple usa la parte alta de su
## personalidad; Beauty mira la condición «belleza».
##
## Contadores (métodos posteriores a B2W2, como Essentials): LevelWalk, LevelUseMoveCount,
## LevelRecoilDamage y LevelDefeatItsKindWithItem miran PartyPokemon.evo_counters (count() los
## sube: los pasos el mapa, lo demás el combate con BattleBagBridge.record_battle_counters) y se
## comprueban al subir de nivel; BattleDealCriticalHit y AfterBattleCounter, al terminar el
## combate (after_battle_target); Event, cuando lo pide un script (event_target). register_check
## cambia cualquier método por uno propio.

## Amistad para evolucionar (EVO_FRIENDSHIP de B2W2: 220; desde la Gen 8, 160).
static var happiness_threshold := 220
static var custom := {}
## El lugar del mapa actual (lo pone RpgMap al entrar): nombre y marcas de evolución.
static var location := ""
static var location_flags: PackedStringArray = []

const LEVEL_METHODS := ["Level", "LevelMale", "LevelFemale", "LevelDay", "LevelNight", "LevelMorning",
	"LevelAfternoon", "LevelEvening", "LevelNoWeather", "LevelSun", "LevelRain", "LevelSnow", "LevelSandstorm",
	"LevelCycling", "LevelSurfing", "LevelDiving", "LevelDarkness", "LevelDarkInParty", "LevelCoins", "LevelWalk",
	"LevelUseMoveCount", "LevelDefeatItsKindWithItem", "LevelRecoilDamage", "AttackGreater", "AtkDefEqual",
	"DefenseGreater", "Silcoon", "Cascoon", "Ninjask", "Happiness", "HappinessMale", "HappinessFemale",
	"HappinessDay", "HappinessNight", "HappinessMove", "HappinessMoveType", "HappinessHoldItem", "MaxHappiness",
	"Beauty", "HoldItem", "HoldItemMale", "HoldItemFemale", "DayHoldItem", "NightHoldItem", "HoldItemHappiness",
	"HasMove", "HasMoveType", "HasInParty", "Location", "LocationFlag", "Region"]
## Métodos que se comprueban al terminar un combate (con los contadores de ese combate).
const AFTER_BATTLE_METHODS := ["BattleDealCriticalHit", "AfterBattleCounter"]
## LevelUseMoveCount: el movimiento de cada especie (los datos solo dicen las veces, 20).
const MOVE_COUNT_MOVES := {"stantler": "psyshieldbash", "primeape": "ragefist", "qwilfishhisui": "barbbarrage"}
## Los que llevan la Piedra Eterna y aun así evolucionan (CheckEvolveSpecies: SPECIES_KADABRA).
const EVERSTONE_EXCEPTIONS := ["kadabra"]
const ITEM_METHODS := ["Item", "ItemMale", "ItemFemale", "ItemDay", "ItemNight", "ItemHappiness"]
const TRADE_METHODS := ["Trade", "TradeMale", "TradeFemale", "TradeDay", "TradeNight", "TradeItem", "TradeSpecies"]
## Métodos que gastan el objeto equipado al evolucionar.
const CONSUMES_HELD := ["HoldItem", "HoldItemMale", "HoldItemFemale", "DayHoldItem", "NightHoldItem",
	"HoldItemHappiness", "TradeItem"]


static func register_check(method: String, check: Callable) -> void:
	custom[method] = check


## Suma `n` al contador `key` de `p` (ver PartyPokemon.evo_counters).
static func count(p: PartyPokemon, key: String, n: int = 1) -> void:
	if p != null and n != 0:
		p.evo_counters[key] = int(p.evo_counters.get(key, 0)) + n


static func counter(p: PartyPokemon, key: String) -> int:
	return int(p.evo_counters.get(key, 0))


## El contexto del juego para las comprobaciones: equipo, mochila, monedas y el lugar del mapa
## actual; `extra` lo completa o lo cambia.
static func game_context(extra: Dictionary = {}) -> Dictionary:
	var ctx := {"location": location, "location_flags": Array(location_flags)}
	var pd := PlayerData.current
	if pd != null:
		ctx["party"] = pd.party
		ctx["bag"] = pd.bag
		ctx["party_data"] = pd
		var coins: Variant = pd.get("coins")
		if coins != null:
			ctx["coins"] = int(coins)
	ctx.merge(extra, true)
	return ctx


## ¿Lleva la Piedra Eterna? (HOLD_EFFECT_NO_EVOLVE; Kadabra evoluciona igual).
static func blocked_by_everstone(p: PartyPokemon) -> bool:
	return String(p.item) == "everstone" and not BattleUtils.to_id(p.species) in EVERSTONE_EXCEPTIONS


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


## ¿Es de día? Con ctx "time", ese momento; si no, las horas de la estación de B2W2
## (IsDayPeriodNight con LIGHT_CHANGE_HOURS; ctx "season" y "hour" lo cambian).
static func _is_day(ctx: Dictionary) -> bool:
	if ctx.has("time"):
		return String(ctx["time"]) in ["day", "morning", "afternoon"]
	var season := int(ctx.get("season", RpgSeason.current()))
	var hour := int(ctx.get("hour", Time.get_time_dict_from_system()["hour"]))
	return not CaptureCalc.is_night(season, hour)


## Ramas que salen de la especie del Pokémon.
static func branches(pkmn: PartyPokemon) -> Array[Evolution]:
	var tree := EvolutionTree.for_species(pkmn.species)
	return tree.evolutions_from(pkmn.species) if tree != null else ([] as Array[Evolution])


## Primera evolución por subida de nivel que cumple (o null).
static func level_up_target(pkmn: PartyPokemon, ctx: Dictionary = {}) -> Evolution:
	if blocked_by_everstone(pkmn):
		return null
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
## ctx "trade_partner": el PartyPokemon que llega a cambio (si lleva la Piedra Eterna, Karrablast
## y Shelmet no evolucionan, como en B2W2).
static func trade_target(pkmn: PartyPokemon, other_species: String = "", ctx: Dictionary = {}) -> Evolution:
	if blocked_by_everstone(pkmn):
		return null
	var c := ctx.duplicate()
	c["trade_with"] = BattleUtils.to_id(other_species)
	for e in branches(pkmn):
		if e.method in TRADE_METHODS and _check(pkmn, e, c):
			return e
	return null


## Al terminar un combate (Farfetch'd de Galar con 3 golpes críticos en él, Yamask de Galar con 49
## PS perdidos sin debilitarse): `battle_counters` son los de ese combate ({"crits", "damage"},
## BattleBagBridge.record_battle_counters). Los debilitados no evolucionan.
static func after_battle_target(pkmn: PartyPokemon, battle_counters: Dictionary, ctx: Dictionary = {}) -> Evolution:
	if pkmn.is_fainted() or blocked_by_everstone(pkmn):
		return null
	for e in branches(pkmn):
		if not e.method in AFTER_BATTLE_METHODS:
			continue
		if custom.has(e.method):
			if bool((custom[e.method] as Callable).call(pkmn, e, ctx.merged({"battle_counters": battle_counters}))):
				return e
			continue
		var need := maxi(1, int(e.parameter)) if e.parameter.is_valid_int() else 1
		var key := "crits" if e.method == "BattleDealCriticalHit" else "damage"
		if int(battle_counters.get(key, 0)) >= need:
			return e
	return null


## Evolución por un evento del juego (método Event: Milcery, Kubfu...). `value`: el número o texto
## del evento; una rama sin parámetro vale con cualquiera.
static func event_target(pkmn: PartyPokemon, value: Variant = "", ctx: Dictionary = {}) -> Evolution:
	for e in branches(pkmn):
		if e.method != "Event":
			continue
		if custom.has("Event"):
			if bool((custom["Event"] as Callable).call(pkmn, e, ctx.merged({"event": value}))):
				return e
			continue
		# Con parámetro, el evento tiene que ser ese; sin él (Kubfu, Milcery), vale cualquiera o, si hay
		# varias ramas, la especie de destino ("urshifurapidstrike").
		var v := str(value)
		if e.parameter == v or (e.parameter.is_empty() and (v.is_empty() or BattleUtils.to_id(v) == BattleUtils.to_id(e.into))):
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
			# EVO_METHOD_LEVEL_PERSONALITY_LOW / HIGH: la parte alta de la personalidad % 10 < 5. Sin
			# personalidad (0), un valor fijo a partir de sus IV.
			var high := (p.personality >> 16) & 0xFFFF if p.personality != 0 else hash(p.ivs) & 0xFFFF
			return (high % 10 < 5) == (e.method == "Silcoon")
		"Beauty":
			# EVO_METHOD_BEAUTY: la condición «belleza» llega al parámetro (Feebas, 170).
			return int(p.contest.get("beauty", 0)) >= (int(param) if param.is_valid_int() else 170)
		"LevelWalk":
			return counter(p, "steps") >= (int(param) if param.is_valid_int() else 1000)
		"LevelUseMoveCount":
			var mv := String(MOVE_COUNT_MOVES.get(BattleUtils.to_id(p.species), "")) if param.is_valid_int() else BattleUtils.to_id(param)
			var times := int(param) if param.is_valid_int() else 20
			return not mv.is_empty() and counter(p, "move:" + mv) >= times
		"LevelRecoilDamage":
			# Basculegion: la forma hembra es otra rama con el mismo método.
			if e.into in ["basculegion", "basculegionf"] and (p.gender == "F") != (e.into == "basculegionf"):
				return false
			return counter(p, "recoil") >= (int(param) if param.is_valid_int() else 294)
		"LevelDefeatItsKindWithItem":
			# Los datos dan las veces (3) y el objeto va en la nota (Leader's Crest).
			var item := "leaderscrest" if param.is_empty() or param.is_valid_int() else BattleUtils.to_id(param)
			return counter(p, "crest:" + item) >= (int(param) if param.is_valid_int() else 3)
		"LevelCoins":
			return int(ctx.get("coins", 0)) >= (int(param) if param.is_valid_int() else 999)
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
			var partner: Variant = ctx.get("trade_partner")
			if partner is PartyPokemon and String((partner as PartyPokemon).item) == "everstone":
				return false
			return String(ctx.get("trade_with", "")) == BattleUtils.to_id(param)
	# Event (event_target), BattleDealCriticalHit y AfterBattleCounter (after_battle_target) y los
	# métodos desconocidos: register_check.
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
	# Los contadores del método se gastan (after_evolution_proc de Essentials).
	match e.method:
		"LevelWalk":
			p.evo_counters.erase("steps")
		"LevelRecoilDamage":
			p.evo_counters.erase("recoil")
		"LevelUseMoveCount", "LevelDefeatItsKindWithItem":
			var prefix := "move:" if e.method == "LevelUseMoveCount" else "crest:"
			for k in p.evo_counters.keys():
				if String(k).begins_with(prefix):
					p.evo_counters.erase(k)
		"LevelCoins":
			var cost := int(e.parameter) if e.parameter.is_valid_int() else 999
			result["coins_spent"] = cost
			var pd: Object = ctx.get("party_data", PlayerData.current)
			if pd != null and pd.get("coins") != null:
				pd.set("coins", maxi(0, int(pd.get("coins")) - cost))
	# Movimientos al evolucionar: los de evolución de la nueva especie («nivel 0» de los datos, desde
	# la Gen 7) y los de su nivel actual (en B2W2, solo estos; el demo de evolución los enseña
	# después). Los que no caben (cuatro ya sabidos) van a "aprender": la escena de evolución los
	# ofrece con AprenderMovimiento (olvidar uno o desistir), como B2W2 tras evolucionar.
	result["aprender"] = []
	var to_learn := p.moves_learned_at(0)
	for mv in p.moves_learned_at(p.level):
		if not to_learn.has(mv):
			to_learn.append(mv)
	for mv in to_learn:
		if p.knows_move(mv):
			continue
		if p.moves.size() < 4:
			p.learn_move(mv)
			result["learned"].append(mv)
		else:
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
