@tool
class_name EncounterEffects
extends Resource
## Qué transición de entrada al combate se usa en cada terreno (data/encounter/encounter_effects.tres).
## Como EventBattleCall_DecideEnvWild / DecideEnvTrainer de pokebw2 (src/ov036/enceff.c):
##   salvaje:    hierba -> grass, hierba alta en dobles -> grass_double, agua y pesca -> water/fishing,
##               arena -> sand, cueva -> cave, interior -> indoor, resto -> ground,
##               Pokémon fuerte / legendario / sacudida de hierba -> strong
##   entrenador: trainer, trainer_water, trainer_indoor (y cueva), trainer_sand
## Cambia los efectos (o el .tres de cada uno, en data/encounter/effects/) en el inspector.

const PATH := "res://data/encounter/encounter_effects.tres"
const ZONES := ["grass", "grass_double", "water", "fishing", "sand", "cave", "indoor", "ground", "strong",
	"trainer", "trainer_water", "trainer_indoor", "trainer_sand"]

## zona -> EncounterEffect
@export var effects: Dictionary = {}
## Si una zona no tiene efecto.
@export var fallback: EncounterEffect


static func load_default() -> EncounterEffects:
	return load(PATH) as EncounterEffects if ResourceLoader.exists(PATH) else EncounterEffects.new()


func for_zone(zone: String) -> EncounterEffect:
	var e: EncounterEffect = effects.get(zone)
	if e == null and zone.begins_with("trainer"):
		e = effects.get("trainer")
	if e == null:
		e = fallback
	return e


## Zona del jugador en el mapa: lo que pisa (agua, hierba, arena) y, si no, el entorno del mapa
## (RpgMap.environment: ground, cave, indoor). `double`: combate doble; `trainer`: de entrenador;
## `fishing`: con caña; `strong`: Pokémon fuerte o legendario.
static func zone_for(map: RpgMap, trainer := false, double := false, fishing := false, strong := false) -> String:
	if strong and not trainer:
		return "strong"
	var mb := 0
	var env := "ground"
	if map != null and map.player != null:
		var c := map.player.current_coords
		mb = map.get_metatile_behavior_at(c.x, c.y)
		env = String(map.get("environment")) if map.get("environment") != null else "ground"
	var MB := RpgMetatileBehavior
	var water := fishing or MB.MetatileBehavior_IsSurfableWaterOrUnderwater(mb) \
		or (map != null and map.player != null and map.player.test_flags(RpgConst.PLAYER_AVATAR_FLAG_SURFING))
	if trainer:
		if water:
			return "trainer_water"
		if MB.MetatileBehavior_IsSandOrDeepSand(mb):
			return "trainer_sand"
		return "trainer_indoor" if env in ["cave", "indoor"] else "trainer"
	if fishing:
		return "fishing"
	if water:
		return "water"
	if MB.MetatileBehavior_IsTallGrass(mb) or MB.MetatileBehavior_IsLongGrass(mb):
		return "grass_double" if double else "grass"
	if MB.MetatileBehavior_IsSandOrDeepSand(mb):
		return "sand"
	return env if env in ["cave", "indoor"] else "ground"
