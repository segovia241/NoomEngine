class_name RpgEncounters
extends Node2D
## Encuentros salvajes del mapa: el sistema de Pokémon Black 2 / White 2 (pokebw2
## src/ov036/field_encount.c, enc_pokeset.c y effect_encount.c) con la tabla del mapa
## (RpgMap.encounter_table, EncounterTable). RpgMap lo crea y lo llama a cada paso.
##
## Al andar (EncSys_UpdateEncountRate): cada tipo de terreno tiene una fila de ENCOUNT_RATE_CONFIGS
## (la tasa de la tabla): pasados `steps` pasos, cada `threshold` pasos la probabilidad sube
## `increase` hasta `max`. En cada paso sale un número de 0 a 99 y, si es <= la probabilidad, hay
## combate (EncSys_CheckRNGEncounter). Al cambiar de terreno y tras cada combate vuelve a 0.
##   hierba (MB_TALL_GRASS)       -> grass
##   hierba oscura (MB_LONG_GRASS) -> dark_grass: con dos Pokémon que puedan luchar, el 40 % doble
##   agua haciendo Surf            -> surf
## Repelente: si queda, no salen los de nivel menor que el primer Pokémon del equipo.
##
## Fenómenos (effect_encount.c): cada 20 pasos, el 10 %, aparece en una casilla de hierba o de
## agua de alrededor (11×11, o la mitad hacia un lado) hierba que se mueve o agua que burbujea. Al
## pisarla (o pescar en ella) sale un Pokémon de shaking_grass / rippling_surf / rippling_fishing.
##
## El combate lo empieza quien escuche RpgMap.wild_encounter (en la plantilla, map_test.gd), con
## un diccionario: {"kind", "pokemon": [{"species", "level"}...], "double", "zone" (para
## EncounterEffects), "stage" (escenario de combate)}.

## [increase, threshold, max, steps] de cada tasa (ENCOUNT_RATE_CONFIGS; la tasa 1 es la fila 0).
const RATE_CONFIGS := [[3, 1, 13, 2], [3, 1, 19, 2], [2, 3, 13, 3], [2, 2, 19, 2], [5, 1, 31, 2], [5, 1, 31, 2],
	[2, 18, 7, 8], [2, 9, 7, 4], [2, 3, 13, 3], [1, 12, 7, 3], [1, 9, 7, 3], [2, 3, 13, 3]]
## Pasos entre fenómenos y probabilidad (en %), sPhenomenonStepChances[0].
const PHENOMENON_STEPS := 20
const PHENOMENON_CHANCE := 10
## Área donde puede aparecer: izquierda, derecha, arriba, abajo (sPhenomenonSearchOffsets).
const SEARCH_AREAS := [[-5, 5, -5, 5], [0, 5, -5, 5], [-5, 0, -5, 5], [-5, 5, -5, 0], [-5, 5, 0, 5]]
## Combate doble en hierba oscura (CreateEncountManager).
const DOUBLE_CHANCE := 40

## Estado de los encuentros (EncountState, en los datos de la partida): sobrevive al cambiar de mapa.
static var step_counter := 0
static var block_counter := 0
static var encounter_rate := 0
static var terrain := ""
static var phenomenon_steps := 0

var map: RpgMap
var rng := RandomNumberGenerator.new()
## El fenómeno de este mapa: {"tile": Vector2i, "water": bool} o {}.
var spot: Dictionary = {}
## Si es false no aparecen fenómenos.
var phenomena := true
var _spot_node: Node2D
## Sin RpgMap (los mapas 3D, Suelo3DBW2): la tabla del mapa y el tipo de encuentro de cada casilla
## (Callable(Vector2i) -> String: "grass", "dark_grass", "surf" o "").
var tabla_propia: EncounterTable
var tipo_de_casilla: Callable


func _init(m: RpgMap = null) -> void:
	map = m
	name = "Encounters"
	rng.randomize()
	z_as_relative = false
	z_index = RpgMap.bg_z(2) + 1


func table() -> EncounterTable:
	if tabla_propia != null:
		return tabla_propia
	return map.current_encounter_table() if map != null else null


## El tipo de encuentro de una casilla ("" si no hay).
func kind_at(t: Vector2i) -> String:
	if tipo_de_casilla.is_valid():
		return String(tipo_de_casilla.call(t))
	var mb := map.get_metatile_behavior_at(t.x, t.y)
	var MB := RpgMetatileBehavior
	if map.player != null and map.player.test_flags(RpgConst.PLAYER_AVATAR_FLAG_SURFING) \
			and MB.MetatileBehavior_IsSurfableWaterOrUnderwater(mb):
		return "surf"
	if MB.MetatileBehavior_IsLongGrass(mb):
		return "dark_grass"
	if MB.MetatileBehavior_IsTallGrass(mb):
		return "grass"
	return ""


## Un paso del jugador a la casilla `t`. Devuelve el encuentro (o {}).
func on_step(t: Vector2i) -> Dictionary:
	var tb := table()
	if tb == null:
		return {}
	if not spot.is_empty() and spot["tile"] == t:
		var water: bool = spot["water"]
		clear_spot()
		var info := _encounter("rippling_surf" if water else "shaking_grass")
		if not info.is_empty():
			return info
	var kind := kind_at(t)
	_update_terrain(kind)
	_update_rate(kind)
	_update_phenomenon(t)
	if kind == "" or not tb.has(kind) or not _check_rng(kind):
		return {}
	return _encounter(kind)


## Pokémon de pesca (BtlSetup_CreateFishing): {} si no pica. `rippling`: en agua que burbujea
## (siempre pica); si no, pica con el % de la tasa de pesca.
func fishing_encounter(rippling: bool) -> Dictionary:
	var tb := table()
	var kind := "rippling_fishing" if rippling else "fishing"
	if tb == null or not tb.has(kind):
		return {}
	if not rippling and rng.randi() % 100 > mini(tb.rate("fishing"), 100):
		return {}
	return _encounter(kind)


## Vuelve a empezar la cuenta (EncountState_SyncToPlayer, tras un combate).
static func reset_state() -> void:
	step_counter = 0
	block_counter = 0
	encounter_rate = 0
	phenomenon_steps = 0


func _config(kind: String) -> Array:
	var tb := table()
	if tb == null or kind == "" or kind.ends_with("fishing"):
		return []
	var r := tb.rate(kind)
	if r <= 0:
		return []
	var i := r - 1
	return RATE_CONFIGS[i if i < RATE_CONFIGS.size() else 0]


## EncountState_UpdateTerrain: al pasar a otro tipo de terreno, la cuenta vuelve a empezar.
func _update_terrain(kind: String) -> void:
	if kind != terrain:
		terrain = kind
		step_counter = 0
		block_counter = 0
		encounter_rate = 0


## EncSys_UpdateEncountRate.
func _update_rate(kind: String) -> void:
	var cfg := _config(kind)
	if cfg.is_empty():
		return
	step_counter += 1
	if step_counter <= cfg[3]:
		return
	block_counter += 1
	if block_counter < cfg[1]:
		return
	block_counter = 0
	encounter_rate = mini(encounter_rate + cfg[0], cfg[2])


## EncSys_CheckRNGEncounter.
func _check_rng(kind: String) -> bool:
	var cfg := _config(kind)
	if cfg.is_empty() or step_counter <= cfg[3]:
		return false
	return rng.randi() % 100 <= mini(encounter_rate, 100)


## Los Pokémon de un encuentro (FieldEncount_GenWilds), con el doble de la hierba oscura y el
## repelente.
func _encounter(kind: String) -> Dictionary:
	var tb := table()
	if tb == null or not tb.has(kind):
		return {}
	var pd := PlayerData.current
	var double := kind == "dark_grass" and pd != null and pd.able_count() >= 2 and rng.randi() % 100 < DOUBLE_CHANCE
	var lead := 0
	if pd != null and pd.repel_steps > 0:
		for p in pd.party:
			if not p.is_fainted():
				lead = p.level
				break
	var mons: Array = []
	for i in (2 if double else 1):
		var p := tb.pick(kind, rng)
		if p.is_empty():
			continue
		if lead > 0 and int(p["level"]) < lead:
			continue
		mons.append(p)
	if mons.is_empty():
		return {}
	double = double and mons.size() == 2
	reset_state()
	var water := kind.ends_with("surf") or kind.ends_with("fishing")
	var zone := "fishing" if kind.ends_with("fishing") else ("water" if water else
		("strong" if kind == "shaking_grass" else ("grass_double" if double else "grass")))
	return {"kind": kind, "pokemon": mons, "double": double, "zone": zone, "stage": "water" if water else "grass"}


# ---------------------------------------------------------------------------
# Fenómenos: hierba que se mueve y agua que burbujea
# ---------------------------------------------------------------------------

func _update_phenomenon(player_tile: Vector2i) -> void:
	var tb := table()
	if map == null or not phenomena or tb == null or not spot.is_empty():
		return
	var land := tb.has("shaking_grass")
	var water := tb.has("rippling_surf") or tb.has("rippling_fishing")
	if not land and not water:
		return
	phenomenon_steps += 1
	if phenomenon_steps < PHENOMENON_STEPS:
		return
	phenomenon_steps = 0
	if rng.randi() % 1000 >= PHENOMENON_CHANCE * 10:
		return
	var area: Array = SEARCH_AREAS[1 + rng.randi() % 4]
	var candidates: Array = []
	for dy in range(area[2], area[3] + 1):
		for dx in range(area[0], area[1] + 1):
			var t := player_tile + Vector2i(dx, dy)
			if t == player_tile or not map.is_inside(t.x, t.y) or map.get_object_at(t.x, t.y) != null:
				continue
			var mb := map.get_metatile_behavior_at(t.x, t.y)
			if land and (RpgMetatileBehavior.MetatileBehavior_IsTallGrass(mb) or RpgMetatileBehavior.MetatileBehavior_IsLongGrass(mb)):
				candidates.append([t, false])
			elif water and RpgMetatileBehavior.MetatileBehavior_IsSurfableWaterOrUnderwater(mb):
				candidates.append([t, true])
	if candidates.is_empty():
		return
	var c: Array = candidates[rng.randi() % candidates.size()]
	place_spot(c[0], c[1])


## Pone un fenómeno en una casilla (también para pruebas o scripts).
func place_spot(t: Vector2i, water: bool) -> void:
	clear_spot()
	spot = {"tile": t, "water": water}
	_spot_node = PhenomenonEffect.new(map, t, water)
	add_child(_spot_node)


func clear_spot() -> void:
	spot = {}
	if _spot_node != null and is_instance_valid(_spot_node):
		_spot_node.queue_free()
	_spot_node = null


## El dibujo de un fenómeno: la hierba de la casilla que se sacude con hojas que saltan, o anillos
## en el agua con burbujas.
class PhenomenonEffect:
	extends Node2D
	var map: RpgMap
	var tile: Vector2i
	var water: bool
	var t := 0.0
	var _tex: Texture2D
	var _region: Rect2

	func _init(m: RpgMap, at: Vector2i, w: bool) -> void:
		map = m
		tile = at
		water = w
		position = Vector2(at * RpgMap.TILE)
		if not w:
			_find_grass_texture()

	## La hierba de esa casilla (de la capa gráfica más alta que tenga tile allí).
	func _find_grass_texture() -> void:
		for i in range(map.graphic_layers.size() - 1, -1, -1):
			var l := map.graphic_layers[i]
			var ts := l.tile_set
			if ts == null or ts.tile_size.x != RpgMap.TILE:
				continue
			var src_id := l.get_cell_source_id(tile)
			if src_id < 0:
				continue
			var src := ts.get_source(src_id) as TileSetAtlasSource
			if src == null:
				continue
			_tex = src.texture
			_region = src.get_tile_texture_region(l.get_cell_atlas_coords(tile))
			return

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		if water:
			for k in 3:
				var ph := fmod(t * 0.9 + k / 3.0, 1.0)
				draw_arc(Vector2(8, 9), 2.0 + ph * 8.0, 0.0, TAU, 20, Color(1, 1, 1, 0.75 * (1.0 - ph)), 1.0)
			var b := fmod(t * 2.0, 1.0)
			draw_circle(Vector2(5 + 6 * fmod(t * 1.3, 1.0), 10 - b * 6.0), 1.2, Color(1, 1, 1, 0.8 * (1.0 - b)))
			return
		# Sacudida: la hierba se mueve 1 px a los lados a saltos, y saltan dos hojas.
		var shake := (1.0 if fmod(t * 12.0, 2.0) < 1.0 else -1.0) if fmod(t, 1.2) < 0.7 else 0.0
		if _tex != null:
			draw_texture_rect_region(_tex, Rect2(Vector2(shake, 0), Vector2(16, 16)), _region)
		var leaf := fmod(t * 1.6, 1.0)
		var c := Color(0.45, 0.8, 0.35, 1.0 - leaf)
		draw_rect(Rect2(Vector2(3 - leaf * 4.0, 4 - leaf * 7.0 + leaf * leaf * 6.0), Vector2(2, 2)), c)
		draw_rect(Rect2(Vector2(11 + leaf * 4.0, 3 - leaf * 6.0 + leaf * leaf * 6.0), Vector2(2, 2)), c)
