class_name CaptureCalc
extends RefCounted
## La fórmula de captura de Pokémon Black 2 / White 2 (pokebw2 src/ov167/btl_server_flow_sub.c:
## CheckBallCapture, GetBallCaptureMod, GetDarkGrassCaptureMod y CheckCriticalCapture), con su
## aritmética de punto fijo fx32 de la DS (12 bits de fracción: FX_MUL, FX_Div y FX_Sqrt de NitroSDK)
## para que salgan los mismos números.
##
##   var r := CaptureCalc.attempt({"ball": &"greatball", "species": "pikachu", "max_hp": 35, "hp": 10,
##       "status": "par", "dex_caught": 12}, func(n: int) -> int: return randi() % n)
##   r.caught, r.shakes (0-3), r.critical
##
## `rng`: Callable(n: int) -> int en [0, n) (BattleRandom; en el combate, el PRNG del simulador).
## Claves de `ctx` (todas opcionales salvo ball, max_hp y hp):
##   ball           id de la Ball (GameItem: &"pokeball", &"masterball"...)
##   species        especie (id o nombre de Showdown), para su ratio de captura (catch_rates.json)
##   catch_rate     ratio de captura directo (si no, el de `species`)
##   max_hp, hp     PS máximos y actuales del objetivo
##   status         estado ("slp", "frz", "par", "brn", "psn", "tox" o "")
##   level          nivel del objetivo (Nido Ball)
##   types          tipos del objetivo (PackedStringArray: "Water", "Bug"; Malla Ball)
##   turn           turnos ya pasados (flow->turnCount: 0 en el primero; Turno Ball y Veloz Ball)
##   already_caught la especie ya está capturada en la Pokédex (Acopio Ball)
##   dex_caught     especies capturadas (captura crítica y hierba oscura)
##   dark_grass     combate en hierba oscura (BTL_SETUP_FLAG_DARK_GRASS)
##   fishing        combate de pesca (Buceo Ball)
##   dark_place     escenario oscuro a cualquier hora (cuevas: fondos 4 y 5; Ocaso Ball)
##   night          es de noche (DAY_PERIOD_NIGHT o MIDNIGHT; Ocaso Ball). Si falta, la hora real
##                  con la estación (is_night)
##
## Lo que B2W2 no tiene y aquí tampoco: las Bonguri (Rapid Ball, Nivel Ball, Cebo Ball...), la Ente
## Ball o la Ensueño Ball valen ×1; no hay pase de poder (PassPower_ApplyCapture) ni Amuleto Captura.

const DATA_PATH := "res://data/pokemon/catch_rates.json"
const DEFAULT_CATCH_RATE := 45
const FX_SHIFT := 12
const FX_ONE := 1 << FX_SHIFT
## Hora en que empieza la noche y la mañana en cada estación (pokebw2 src/system/rtc.c,
## LIGHT_CHANGE_HOURS: DAY_PERIOD_NIGHT y DAY_PERIOD_MORNING); primavera, verano, otoño, invierno.
const NIGHT_START: PackedInt32Array = [20, 21, 20, 19]
const MORNING_START: PackedInt32Array = [5, 4, 6, 7]

static var _rates: Dictionary = {}
static var _loaded := false


# ---------------------------------------------------------------------------
# Punto fijo fx32 (NitroSDK)
# ---------------------------------------------------------------------------

## FX32_CONST(x): redondeado al fx32 más cercano.
static func fx(x: float) -> int:
	return int(x * FX_ONE + (0.5 if x >= 0.0 else -0.5))


## FX_MUL: (a·b + 0x800) >> 12.
static func fx_mul(a: int, b: int) -> int:
	return (a * b + 0x800) >> FX_SHIFT


## FX_Div: (numer << 32) / denom, redondeado a fx32.
static func fx_div(numer: int, denom: int) -> int:
	if denom == 0:
		return 0x7FFFFFFF
	return (((numer << 32) / denom) + (1 << 19)) >> 20


## FX_Sqrt: raíz del registro de la DS ((x << 32)), redondeada a fx32.
static func fx_sqrt(x: int) -> int:
	if x <= 0:
		return 0
	var s := int(floor(sqrt(float(x) * 4294967296.0)))
	return (s + 512) >> 10


# ---------------------------------------------------------------------------
# Datos
# ---------------------------------------------------------------------------

## Ratio de captura de la especie (PERSONAL_CATCH_RATE; tools/rpg/build_catch_rates.py). Las formas
## sin dato propio usan el de su especie base.
static func catch_rate_of(species_id: String) -> int:
	if not _loaded:
		_loaded = true
		if FileAccess.file_exists(DATA_PATH):
			var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
			if d is Dictionary:
				_rates = d
	var id := BattleUtils.to_id(species_id)
	if _rates.has(id):
		return int(_rates[id])
	var sp := BattleDex.get_species(id)
	if sp != null:
		for k in [BattleUtils.to_id(sp.base_species), BattleUtils.to_id(String(sp.name).get_slice("-", 0))]:
			if not k.is_empty() and _rates.has(k):
				return int(_rates[k])
	return DEFAULT_CATCH_RATE


## ¿Es de noche a la hora `hour` (0-23) en la estación `season` (RpgSeason: 0 primavera…)? Como
## GetDayPeriod de B2W2: DAY_PERIOD_NIGHT o DAY_PERIOD_MIDNIGHT.
static func is_night(season: int, hour: int) -> bool:
	var s := clampi(season, 0, 3)
	return hour >= NIGHT_START[s] or hour < MORNING_START[s]


# ---------------------------------------------------------------------------
# La fórmula
# ---------------------------------------------------------------------------

## GetBallCaptureMod: multiplicador de la Ball (fx32).
static func ball_modifier(ctx: Dictionary) -> int:
	var types: Variant = ctx.get("types", PackedStringArray())
	match StringName(String(ctx.get("ball", "pokeball")).to_lower()):
		&"greatball":
			return fx(1.5)
		&"ultraball":
			return fx(2.0)
		&"netball":
			if "Water" in types or "Bug" in types:
				return fx(3.0)
		&"diveball":
			# En pokebw2 también el terreno 6 (el agua de la pesca); aquí basta con `fishing`.
			if ctx.get("fishing", false):
				return fx(3.5)
		&"nestball":
			var level := int(ctx.get("level", 100))
			if level < 30:
				return fx(mini(41 - level, 40)) / 10
		&"repeatball":
			if ctx.get("already_caught", false):
				return fx(3.0)
		&"timerball":
			return mini(int(ctx.get("turn", 0)) * fx(0.3) + FX_ONE, fx(4.0))
		&"duskball":
			if ctx.get("dark_place", false):
				return fx(3.5)
			var night: bool = ctx["night"] if ctx.has("night") else \
				is_night(RpgSeason.current(), int(Time.get_time_dict_from_system()["hour"]))
			if night:
				return fx(3.5)
		&"quickball":
			if int(ctx.get("turn", 0)) == 0:
				return fx(5.0)
	return FX_ONE


## GetDarkGrassCaptureMod: en hierba oscura cuesta más cuantas menos especies se han capturado.
static func dark_grass_modifier(count: int) -> int:
	if count > 600:
		return FX_ONE
	if count > 450:
		return fx(0.9)
	if count > 300:
		return fx(0.8)
	if count > 150:
		return fx(0.7)
	if count > 30:
		return fx(0.5)
	return fx(0.3)


## El valor de captura (fx32) antes de las sacudidas: lo que CheckBallCapture compara con 255.
static func capture_value(ctx: Dictionary) -> int:
	var max_hp := maxi(1, int(ctx.get("max_hp", 1))) * 3
	var base := maxi(0, max_hp - clampi(int(ctx.get("hp", 1)), 0, max_hp) * 2)
	var rate := base << FX_SHIFT
	if ctx.get("dark_grass", false):
		rate = fx_mul(rate, dark_grass_modifier(int(ctx.get("dex_caught", 0))))
	var cr := int(ctx["catch_rate"]) if ctx.has("catch_rate") else catch_rate_of(String(ctx.get("species", "")))
	rate *= cr
	rate = fx_mul(rate, ball_modifier(ctx)) / max_hp
	match String(ctx.get("status", "")):
		"slp", "frz":
			rate = fx_mul(rate, fx(2.5))
		"par", "brn", "psn", "tox":
			rate = fx_mul(rate, fx(1.5))
	return rate


## Probabilidad de cada sacudida (sobre 65536) para un valor de captura por debajo de 255.
static func shake_threshold(value: int) -> int:
	if value <= 0:
		return 0
	return fx_div(fx(65536.0), fx_sqrt(fx_sqrt(fx_div(fx(255.0), value)))) >> FX_SHIFT


## CheckCriticalCapture: más probable cuantas más especies capturadas (ninguna con 30 o menos).
static func critical_check(count: int, value: int, rng: Callable) -> bool:
	var ratio := 0
	if count > 600:
		ratio = fx(2.5)
	elif count > 450:
		ratio = fx(2.0)
	elif count > 300:
		ratio = fx(1.5)
	elif count > 150:
		ratio = FX_ONE
	elif count > 30:
		ratio = fx(0.5)
	else:
		return false
	value = mini(value, fx(255.0))
	value = fx_mul(value, ratio) / 6
	return int(rng.call(256)) < (value >> FX_SHIFT)


## CheckBallCapture: {caught, shakes (0-3; 1 si es crítica), critical}.
static func attempt(ctx: Dictionary, rng: Callable) -> Dictionary:
	if StringName(String(ctx.get("ball", "")).to_lower()) == &"masterball":
		return {"caught": true, "shakes": 3, "critical": false}
	var value := capture_value(ctx)
	var critical := critical_check(int(ctx.get("dex_caught", 0)), value, rng)
	if value >= fx(255.0):
		return {"caught": true, "shakes": 1 if critical else 3, "critical": critical}
	var checks := 1 if critical else 3
	var threshold := shake_threshold(value)
	var shakes := 0
	for i in checks:
		if int(rng.call(65536)) < threshold:
			shakes += 1
		else:
			return {"caught": false, "shakes": shakes, "critical": critical}
	return {"caught": true, "shakes": shakes, "critical": critical}
