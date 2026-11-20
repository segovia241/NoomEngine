class_name RpgSeason
extends RefCounted
## Estaciones del año como en Black 2 / White 2 (pokebw2 src/system/season.c, include/system/season.h).
##
## En B2W2 la estación cambia CADA MES: Season_GetRealTime = (mes - 1) % 4, así que enero, mayo y
## septiembre son primavera; febrero, junio y octubre, verano; marzo, julio y noviembre, otoño; y
## abril, agosto y diciembre, invierno. La partida guarda la estación que tiene el mundo
## (GameData_GetSeason, PlayerSave_SaveSeason) y solo la cambia a la del reloj al entrar por un warp
## en un mapa exterior (EventMapChange_LoadSeasons + CORE_RUN_CHECKS de src/ov035/event_mapchange.c):
## entonces sale el cartel de cada estación que haya pasado (RpgSeasonBanner) y se cambian las
## texturas del mapa, las formas de Deerling y Sawsbuck del equipo, los encuentros, etc.
##
## En Nova:
##   RpgSeason.current()          la estación del mundo (la guardada en la partida)
##   RpgSeason.target()           la que toca: la forzada (DEBUG o script) o la del reloj según el modo
##   RpgSeason.pending()          [antes, ahora] si hay que cambiar (GameData_GetSeasons)
##   RpgSeason.set_current(s)     Season_Set + TransformVsPokePartyBySeason; avisa con `changed`
##   RpgSeason.force(s)           fuerza una estación (-1 = la del reloj); se guarda con la partida
##   RpgSeason.tileset_for(ts, s) el TileSet con las texturas de esa estación (las capas del mapa)
##
## Configuración (Project Settings, nova_rpg/season/...):
##   mode     0 = por mes como B2W2; 1 = estaciones meteorológicas del hemisferio norte (primavera
##            de marzo a mayo...); 2 = fija (la de `fixed`)
##   fixed    estación del modo fijo (0..3)
##   banner_dir  carpeta de los carteles (spring.png, summer.png, autumn.png, winter.png)
## y en código: RpgSeason.calculator = func() -> int: ... (manda sobre el modo), y las variantes de
## texturas (ver texture_for): RpgSeason.texture_variants["res://.../outside.png"] = [primavera,
## verano, otoño, invierno] (rutas o Texture2D; "" o null = la original).
##
## Flags (GameFlags, menú DEBUG > Estación): season_override (-1 = la del reloj; 0..3 forzada) y
## season_banner (enseñar el cartel al cambiar).

## Avisa al cambiar la estación del mundo (set_current), en RpgSeason.events(). RpgMap lo escucha
## para cambiar sus tiles.
signal changed(previous: int, season: int)

enum Season { SPRING, SUMMER, AUTUMN, WINTER }

const COUNT := 4
## Nombre de cada estación en los archivos (outside_autumn.png, graphics/ui/season_banner/autumn.png).
const FILE_NAMES: PackedStringArray = ["spring", "summer", "autumn", "winter"]
const NAMES: PackedStringArray = ["Primavera", "Verano", "Otoño", "Invierno"]
## Clave de la partida con la estación del mundo (gameData->season).
const SAVE_KEY := "season"

enum Mode { MONTH_B2W2, METEOROLOGICAL, FIXED }

const SETTING_MODE := "nova_rpg/season/mode"
const SETTING_FIXED := "nova_rpg/season/fixed"
const SETTING_BANNER_DIR := "nova_rpg/season/banner_dir"
const DEFAULT_BANNER_DIR := "res://graphics/ui/season_banner"

## Cálculo propio de la estación (func() -> int). Si es válido manda sobre el modo (no sobre la forzada).
static var calculator: Callable
## Variantes de texturas por estación: ruta de la textura original -> [4] (ruta, Texture2D o vacío).
static var texture_variants: Dictionary = {}
## Mes que usar en lugar del reloj (1..12; 0 = el reloj). Para pruebas.
static var month_override := 0
static var _events: RpgSeason
## Cachés: ruta de textura + estación -> Texture2D (o null si no hay variante) y
## TileSet + estación -> TileSet de la estación.
static var _texture_cache := {}
static var _tileset_cache := {}


# ---------------------------------------------------------------------------
# season.c
# ---------------------------------------------------------------------------

## Quién avisa de los cambios: RpgSeason.events().changed.connect(...)
static func events() -> RpgSeason:
	if _events == null:
		_events = RpgSeason.new()
	return _events


## Season_GetNext
static func next(season: int) -> int:
	return (season + 1) % COUNT


## Season_GetPrevious
static func previous(season: int) -> int:
	return (season + COUNT - 1) % COUNT


## Season_GetRealTime: (mes - 1) % 4.
static func of_month_b2w2(month: int) -> int:
	return (month - 1) % COUNT


## Estaciones meteorológicas del hemisferio norte: marzo-mayo primavera, junio-agosto verano...
static func of_month_meteorological(month: int) -> int:
	return ((month + 9) % 12) / 3


## La estación de un mes según el modo del proyecto.
static func of_month(month: int) -> int:
	match mode():
		Mode.METEOROLOGICAL:
			return of_month_meteorological(month)
		Mode.FIXED:
			return clampi(int(ProjectSettings.get_setting(SETTING_FIXED, 0)), 0, COUNT - 1)
	return of_month_b2w2(month)


static func mode() -> int:
	return int(ProjectSettings.get_setting(SETTING_MODE, Mode.MONTH_B2W2))


## El mes del reloj (o month_override).
static func month() -> int:
	if month_override >= 1 and month_override <= 12:
		return month_override
	return int(Time.get_date_dict_from_system()["month"])


## La estación del reloj (Season_GetRealTime), o la de `calculator` si la hay.
static func real_time() -> int:
	if calculator.is_valid():
		return posmod(int(calculator.call()), COUNT)
	return of_month(month())


## La estación que toca ahora: la forzada (flag season_override) o la del reloj.
static func target() -> int:
	var forced := GameFlags.value("season_override")
	return forced if forced >= 0 else real_time()


## GameData_GetSeason: la estación del mundo, la guardada en la partida. Una partida nueva (sin
## estación guardada) empieza con la que toca (GameData_Init: gameData->season = Season_GetRealTime()).
static func current() -> int:
	var pd := PlayerData.current
	if pd == null:
		return target()
	if not pd.flags.has(SAVE_KEY):
		# La primera vez que se mira, la partida se queda con la que toca (como al crearla).
		pd.flags[SAVE_KEY] = target()
	return posmod(int(pd.flags[SAVE_KEY]), COUNT)


## GameData_GetSeasons: [la del mundo, la que toca]. Son distintas si hay que cambiar.
static func pending() -> PackedInt32Array:
	return PackedInt32Array([current(), target()])


static func has_pending() -> bool:
	var p := pending()
	return p[0] != p[1]


## Season_Set (y lo que hace CORE_RUN_CHECKS al cambiar: TransformVsPokePartyBySeason). Avisa con
## `changed` si cambia.
static func set_current(season: int) -> void:
	season = posmod(season, COUNT)
	var prev := current()
	var pd := PlayerData.current
	if pd != null:
		pd.flags[SAVE_KEY] = season
		transform_party(pd.party, season)
	if prev != season:
		events().changed.emit(prev, season)


## Fuerza una estación (0..3) o vuelve a la del reloj (-1). No la aplica: lo hace el próximo warp a
## un exterior, o RpgMap.refresh_season (el menú DEBUG y el comando setseason con cambio inmediato).
static func force(season: int) -> void:
	GameFlags.set_value("season_override", clampi(season, -1, COUNT - 1))


static func name_of(season: int) -> String:
	return NAMES[posmod(season, COUNT)]


## Las estaciones que enseña el cartel al pasar de `from` a `to` (EventSeasonBanner: empieza por la
## siguiente a la del mundo y sigue con Season_GetNext hasta la nueva). Igual = solo esa.
static func chain(from: int, to: int) -> PackedInt32Array:
	var out := PackedInt32Array()
	if from == to:
		out.append(to)
		return out
	var s := next(from)
	out.append(s)
	while s != to:
		s = next(s)
		out.append(s)
	return out


# ---------------------------------------------------------------------------
# Formas de Deerling y Sawsbuck (src/ov012/season_form.c, TransformVsPokePartyBySeason)
# ---------------------------------------------------------------------------

## Nombre de Showdown de cada forma (las formas cosméticas de deerling/sawsbuck).
const SEASON_FORMS := {
	"deerling": ["Deerling", "Deerling-Summer", "Deerling-Autumn", "Deerling-Winter"],
	"sawsbuck": ["Sawsbuck", "Sawsbuck-Summer", "Sawsbuck-Autumn", "Sawsbuck-Winter"],
}


## Pone a Deerling y Sawsbuck del equipo la forma de la estación. Devuelve cuántos cambió.
static func transform_party(party: Array, season: int) -> int:
	var n := 0
	for p in party:
		if p == null:
			continue
		var base := species_base(String(p.species))
		if not SEASON_FORMS.has(base):
			continue
		var form: String = SEASON_FORMS[base][posmod(season, COUNT)]
		if String(p.species) != form:
			p.species = form
			n += 1
	return n


## "Deerling-Autumn" -> "deerling".
static func species_base(species: String) -> String:
	return species.get_slice("-", 0).to_lower().replace(" ", "")


# ---------------------------------------------------------------------------
# Texturas y tilesets por estación
# ---------------------------------------------------------------------------

## La textura de `base` para la estación: la de texture_variants si la hay; si no, la del mismo
## nombre con la estación detrás (outside.png -> outside_autumn.png) si existe; si no, la original.
static func texture_for(base: Texture2D, season: int, extra: Dictionary = {}) -> Texture2D:
	if base == null:
		return null
	var path := base.resource_path
	if path.is_empty():
		return base
	var key := "%s|%d" % [path, season]
	if extra.is_empty() and _texture_cache.has(key):
		var cached: Variant = _texture_cache[key]
		return cached if cached != null else base
	var found: Texture2D = null
	for table in [extra, texture_variants]:
		if found == null and (table as Dictionary).has(path):
			found = _variant(table[path], season)
	if found == null:
		var guess := "%s_%s.%s" % [path.get_basename(), FILE_NAMES[posmod(season, COUNT)], path.get_extension()]
		if ResourceLoader.exists(guess):
			found = load(guess) as Texture2D
	if extra.is_empty():
		_texture_cache[key] = found
	return found if found != null else base


static func _variant(list: Variant, season: int) -> Texture2D:
	if not (list is Array) or (list as Array).size() <= season:
		return null
	var v: Variant = list[season]
	if v is Texture2D:
		return v
	if v is String and not String(v).is_empty() and ResourceLoader.exists(v):
		return load(v) as Texture2D
	return null


## El TileSet de la estación: una copia de `base` con la textura de cada atlas cambiada por la de la
## estación (los tiles, sus datos y colisiones son los mismos). Si ninguna textura tiene variante,
## `base` tal cual. Las copias se guardan (una por TileSet y estación).
static func tileset_for(base: TileSet, season: int, extra: Dictionary = {}) -> TileSet:
	if base == null:
		return null
	var key := "%d|%d" % [base.get_instance_id(), season]
	if extra.is_empty() and _tileset_cache.has(key):
		var c: Variant = _tileset_cache[key]
		return c if c != null else base
	var swaps := {}
	for i in base.get_source_count():
		var src := base.get_source(base.get_source_id(i)) as TileSetAtlasSource
		if src == null or src.texture == null:
			continue
		var tex := texture_for(src.texture, season, extra)
		if tex != src.texture:
			swaps[base.get_source_id(i)] = tex
	var result: TileSet = null
	if not swaps.is_empty():
		result = base.duplicate(true) as TileSet
		for id in swaps:
			var dsrc := result.get_source(id) as TileSetAtlasSource
			if dsrc == base.get_source(id):
				# Por si la copia compartiera el atlas: se copia aparte.
				dsrc = (base.get_source(id) as TileSetAtlasSource).duplicate(true)
				result.remove_source(id)
				result.add_source(dsrc, id)
			dsrc.texture = swaps[id]
	if extra.is_empty():
		_tileset_cache[key] = result
	return result if result != null else base


## Pone la estación a unas capas: cada una guarda su TileSet original (meta "season_base") y recibe
## el de la estación.
static func apply_to_layers(layers: Array, season: int, extra: Dictionary = {}) -> void:
	for l in layers:
		var layer := l as TileMapLayer
		if layer == null or not is_instance_valid(layer):
			continue
		if not layer.has_meta(&"season_base"):
			layer.set_meta(&"season_base", layer.tile_set)
		var base: TileSet = layer.get_meta(&"season_base")
		var ts := tileset_for(base, season, extra)
		if layer.tile_set != ts:
			layer.tile_set = ts


## Vacía las cachés (si cambian las variantes en marcha).
static func clear_cache() -> void:
	_texture_cache.clear()
	_tileset_cache.clear()


## La imagen del cartel de una estación (graphics/ui/season_banner/<estación>.png).
static func banner_texture(season: int) -> Texture2D:
	var dir := String(ProjectSettings.get_setting(SETTING_BANNER_DIR, DEFAULT_BANNER_DIR))
	var path := dir.path_join(FILE_NAMES[posmod(season, COUNT)] + ".png")
	return load(path) as Texture2D if ResourceLoader.exists(path) else null
