@tool
class_name Evolution
extends Resource
## Una rama de un árbol de evolución: `species` evoluciona en `into` con `method` y `parameter`.
## Los métodos son los de Pokémon Essentials (GameData::Evolution), que cubren todos los de los
## juegos. Se editan en el inspector dentro de un EvolutionTree (res://data/evolutions/*.tres).
##
## Cuándo se comprueba cada método (Evolutions):
##   al subir de nivel  Level*, Happiness*, HoldItem*, DayHoldItem, NightHoldItem, HasMove*,
##                      HasInParty, Location*, AttackGreater, DefenseGreater, AtkDefEqual, Beauty,
##                      Silcoon, Cascoon, Ninjask, Shedinja, LevelDarkInParty, LevelUseMoveCount...
##   al usar un objeto  Item, ItemMale, ItemFemale, ItemDay, ItemNight, ItemHappiness
##   al intercambiar    Trade, TradeItem, TradeSpecies...
##   por evento         Event, BattleDealCriticalHit... (Evolutions.register_check)

const METHODS := "Level,LevelMale,LevelFemale,LevelDay,LevelNight,LevelMorning,LevelAfternoon,LevelEvening,LevelNoWeather,LevelSun,LevelRain,LevelSnow,LevelSandstorm,LevelCycling,LevelSurfing,LevelDiving,LevelDarkness,LevelDarkInParty,LevelCoins,LevelWalk,LevelUseMoveCount,LevelDefeatItsKindWithItem,LevelRecoilDamage,AttackGreater,AtkDefEqual,DefenseGreater,Silcoon,Cascoon,Ninjask,Shedinja,Happiness,HappinessMale,HappinessFemale,HappinessDay,HappinessNight,HappinessMove,HappinessMoveType,HappinessHoldItem,MaxHappiness,Beauty,HoldItem,HoldItemMale,HoldItemFemale,DayHoldItem,NightHoldItem,HoldItemHappiness,HasMove,HasMoveType,HasInParty,Location,LocationFlag,Region,Item,ItemMale,ItemFemale,ItemDay,ItemNight,ItemHappiness,Trade,TradeMale,TradeFemale,TradeDay,TradeNight,TradeItem,TradeSpecies,BattleDealCriticalHit,AfterBattleCounter,Event"

## Especie que evoluciona (id de Showdown: "eevee", "rattataalola").
@export var species: String = ""
## Especie en la que evoluciona.
@export var into: String = ""
@export_enum("Level", "LevelMale", "LevelFemale", "LevelDay", "LevelNight", "LevelMorning", "LevelAfternoon",
	"LevelEvening", "LevelNoWeather", "LevelSun", "LevelRain", "LevelSnow", "LevelSandstorm", "LevelCycling",
	"LevelSurfing", "LevelDiving", "LevelDarkness", "LevelDarkInParty", "LevelCoins", "LevelWalk",
	"LevelUseMoveCount", "LevelDefeatItsKindWithItem", "LevelRecoilDamage", "AttackGreater", "AtkDefEqual",
	"DefenseGreater", "Silcoon", "Cascoon", "Ninjask", "Shedinja", "Happiness", "HappinessMale",
	"HappinessFemale", "HappinessDay", "HappinessNight", "HappinessMove", "HappinessMoveType",
	"HappinessHoldItem", "MaxHappiness", "Beauty", "HoldItem", "HoldItemMale", "HoldItemFemale", "DayHoldItem",
	"NightHoldItem", "HoldItemHappiness", "HasMove", "HasMoveType", "HasInParty", "Location", "LocationFlag",
	"Region", "Item", "ItemMale", "ItemFemale", "ItemDay", "ItemNight", "ItemHappiness", "Trade", "TradeMale",
	"TradeFemale", "TradeDay", "TradeNight", "TradeItem", "TradeSpecies", "BattleDealCriticalHit",
	"AfterBattleCounter", "Event") var method: String = "Level"
## Parámetro del método: nivel ("16"), objeto ("firestone"), movimiento ("rollout"), tipo
## ("Fairy"), especie ("remoraid"), lugar o flag de lugar ("Magnetic"), número (pasos, veces...).
@export var parameter: String = ""
## Texto propio (si el método es Event o para explicar algo especial).
@export var note: String = ""


## Nivel mínimo si el método lo usa (Level*, AttackGreater..., Ninjask...), si no 0.
func level() -> int:
	if not parameter.is_valid_int() or method in ["LevelCoins", "LevelWalk", "LevelUseMoveCount", "LevelRecoilDamage"]:
		return 0
	if method.begins_with("Level") or method in ["AttackGreater", "AtkDefEqual", "DefenseGreater", "Silcoon",
			"Cascoon", "Ninjask", "Shedinja"]:
		return int(parameter)
	return 0


## Descripción en español para menús y documentación.
func describe() -> String:
	var p := parameter
	var item := GameItem.get_item(StringName(p)) if not p.is_empty() and not p.is_valid_int() else null
	if item != null:
		p = item.name
	elif method in ["HasMove"]:
		p = ItemEffects.move_name(parameter)
	match method:
		"Level": return "Nivel %s" % p
		"LevelMale": return "Nivel %s (macho)" % p
		"LevelFemale": return "Nivel %s (hembra)" % p
		"LevelDay": return "Nivel %s de día" % p
		"LevelNight": return "Nivel %s de noche" % p
		"LevelMorning": return "Nivel %s por la mañana" % p
		"LevelAfternoon": return "Nivel %s por la tarde" % p
		"LevelEvening": return "Nivel %s al atardecer" % p
		"LevelRain": return "Nivel %s con lluvia" % p
		"LevelDarkInParty": return "Nivel %s con un Pokémon siniestro en el equipo" % p
		"AttackGreater": return "Nivel %s con más Ataque que Defensa" % p
		"DefenseGreater": return "Nivel %s con más Defensa que Ataque" % p
		"AtkDefEqual": return "Nivel %s con Ataque igual a Defensa" % p
		"Silcoon", "Cascoon": return "Nivel %s (según su personalidad)" % p
		"Ninjask": return "Nivel %s" % p
		"Shedinja": return "Nivel %s con hueco en el equipo y una Poké Ball" % p
		"Happiness": return "Amistad alta al subir de nivel"
		"HappinessDay": return "Amistad alta al subir de nivel de día"
		"HappinessNight": return "Amistad alta al subir de nivel de noche"
		"HappinessMoveType": return "Amistad alta y un movimiento de tipo %s" % p
		"Item": return "Usar %s" % p
		"ItemMale": return "Usar %s (macho)" % p
		"ItemFemale": return "Usar %s (hembra)" % p
		"ItemNight": return "Usar %s de noche" % p
		"HoldItem": return "Subir de nivel con %s equipado" % p
		"DayHoldItem": return "Subir de nivel de día con %s equipado" % p
		"NightHoldItem": return "Subir de nivel de noche con %s equipado" % p
		"HasMove": return "Subir de nivel conociendo %s" % p
		"HasInParty": return "Subir de nivel con %s en el equipo" % p
		"LocationFlag": return "Subir de nivel en un lugar especial (%s)" % p
		"Trade": return "Intercambio"
		"TradeItem": return "Intercambio con %s equipado" % p
		"TradeSpecies": return "Intercambio por %s" % p
		"LevelWalk": return "Subir de nivel tras andar %s pasos" % p
		"LevelUseMoveCount": return "Subir de nivel tras usar %s veces un movimiento" % p
		"LevelCoins": return "Subir de nivel con %s monedas" % p
		"LevelRecoilDamage": return "Subir de nivel tras recibir %s PS de daño de retroceso" % p
		"BattleDealCriticalHit": return "Asestar %s golpes críticos en un combate" % p
	return "%s %s %s" % [method, p, note]
