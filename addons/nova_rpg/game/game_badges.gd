class_name GameBadges
extends RefCounted
## Las medallas de gimnasio (las ocho de Teselia en B2W2: BADGE_* de pokebw2, 0 = la Básica de
## Cheren ... 7 = la Ola de Ciprián). Se guardan en PlayerData.badges por su id («basic_badge»...).
## En los scripts: setbadge(N) / checkbadge(N) / clearbadge(N), con N el número de B2W2 (0-7) o su
## constante (BADGE_BASIC...); es TrainerCardAddBadge / TrainerCardHasBadge (aspertia_city_gym.s).
## Un fangame con otras medallas cambia LIST (docs/ENTRENADORES.md).

## [id, nombre, constante de los scripts, líder]; su icono es graphics/ui/ficha_entrenador/medallas/<n + 1>.png.
static var LIST: Array = [
	["basic_badge", "Medalla Básica", "BADGE_BASIC", "Cheren"],
	["toxic_badge", "Medalla Toxina", "BADGE_TOXIC", "Hiedra"],
	["insect_badge", "Medalla Insecto", "BADGE_INSECT", "Camus"],
	["bolt_badge", "Medalla Voltio", "BADGE_BOLT", "Camila"],
	["quake_badge", "Medalla Temblor", "BADGE_QUAKE", "Yakón"],
	["jet_badge", "Medalla Jet", "BADGE_JET", "Gerania"],
	["legend_badge", "Medalla Leyenda", "BADGE_LEGEND", "Lirio"],
	["wave_badge", "Medalla Ola", "BADGE_WAVE", "Ciprián"],
]
const ICONS := "res://graphics/ui/ficha_entrenador/medallas/%d.png"


static func count() -> int:
	return LIST.size()


## El id de la medalla `n` (0..7), o "" si no existe.
static func id(n: int) -> String:
	return String(LIST[n][0]) if n >= 0 and n < LIST.size() else ""


static func name_of(n: int) -> String:
	return String(LIST[n][1]) if n >= 0 and n < LIST.size() else ""


static func icon(n: int) -> Texture2D:
	var path := ICONS % (n + 1)
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


## Las constantes BADGE_* para los scripts (NovaScript.register_constant).
static func constants() -> Dictionary:
	var out := {}
	for i in LIST.size():
		out[String(LIST[i][2])] = i
	return out


static func has(n: int, pd: PlayerData = null) -> bool:
	pd = pd if pd != null else PlayerData.current
	return pd != null and n >= 0 and n < LIST.size() and pd.badges.has(StringName(id(n)))


static func give(n: int, pd: PlayerData = null) -> void:
	pd = pd if pd != null else PlayerData.current
	if pd != null and n >= 0 and n < LIST.size() and not has(n, pd):
		pd.badges.append(StringName(id(n)))


static func take(n: int, pd: PlayerData = null) -> void:
	pd = pd if pd != null else PlayerData.current
	if pd != null:
		pd.badges.erase(StringName(id(n)))
