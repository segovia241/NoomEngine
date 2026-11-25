class_name PlayerData
extends RefCounted
## Datos de la partida del jugador: nombre, dinero, mochila, equipo y efectos de campo
## (repelente). Hay una partida activa, PlayerData.current, que sobrevive a los cambios de
## escena; se guarda y carga en user:// como JSON.
##
##   PlayerData.current.bag.add(&"potion", 5)
##   PlayerData.current.add_to_party(PartyPokemon.create("pikachu", 10))

signal party_changed

const MAX_PARTY := 6
const MAX_MONEY := 999999
const SAVE_PATH := "user://save.json"

static var current: PlayerData = PlayerData.new()

var player_name := "Jugador"
## Aspecto del jugador en el mapa: 0 = chico, 1 = chica (lo elige la nueva partida; el mapa del
## juego lo aplica con `RpgObjectGraphics` propios).
var appearance := 0
## Número de entrenador (ID No. de la ficha y de la tarjeta), 0-65535. Se sortea en new_game.
var trainer_id := 0
var money := 3000
var bag := PlayerBag.new()
var party: Array[PartyPokemon] = []
## Pasos que le quedan al repelente (0 = sin repelente) y cuál era (para el aviso al acabar).
var repel_steps := 0
var repel_item: StringName
## Escena y casilla a las que lleva la Cuerda Huida ("" = no se puede usar aquí).
var escape_scene := ""
var escape_coords := Vector2i.ZERO
## Datos libres del juego (interruptores, variables...).
var flags := {}
## Pokédex del jugador: especies vistas y capturadas (PokedexState).
var pokedex := PokedexState.new()
## NPC que acompaña al jugador (FieldFollowWk de B2W2; vacío = nadie). Lo gestiona RpgFollowers:
## {"persistent", "graphics" (ruta del RpgObjectGraphics), "name", "message", "trainer",
##  "scene" y "node" (de dónde salió)}.
var npc_follower := {}
## Cajas del PC (PCStorage).
var storage := PCStorage.new()
## Segundos jugados hasta el último guardado o carga (play_seconds() suma los de ahora).
var play_time := 0.0
## Medallas conseguidas (ids libres del juego, p. ej. &"trio_badge").
var badges: Array = []
## Dónde se guardó: escena, casilla y dirección del jugador ("" = sin sitio; lo pone
## GameState.save_game). El menú de inicio vuelve ahí al Continuar.
var location_scene := ""
var location_coords := Vector2i.ZERO
var location_facing := 0
## Dónde reaparece el jugador al perder (setrespawn: el último Centro Pokémon, o la casa al
## empezar): escena, casilla y dirección ("" = sin sitio; casilla (-1, -1) = la llegada del mapa).
## Lo usa la vuelta tras perder un combate (Blackout de la plantilla; event_battle_lose.c de B2W2).
var respawn_scene := ""
var respawn_coords := Vector2i.ZERO
var respawn_facing := 1
## local_id de la enfermera que cura en ese sitio (0 = ninguna: es la casa). Al reaparecer, ella
## dice su frase de después de perder (EventBattleLose: el script del Centro o el de casa).
var respawn_nurse := 0
## Cuándo empezó a contar el tiempo de esta sesión (Time.get_ticks_msec()).
var _session_start := Time.get_ticks_msec()


static func new_game() -> PlayerData:
	current = PlayerData.new()
	current.trainer_id = randi() % 65536
	return current


## Segundos jugados, contando los de esta sesión.
func play_seconds() -> float:
	return play_time + (Time.get_ticks_msec() - _session_start) / 1000.0


## «H:MM» del tiempo jugado (máximo 999:59, como en los juegos).
func play_time_text() -> String:
	var minutes := mini(int(play_seconds()) / 60, 999 * 60 + 59)
	return "%d:%02d" % [minutes / 60, minutes % 60]


func add_to_party(p: PartyPokemon) -> bool:
	if p == null or party.size() >= MAX_PARTY:
		return false
	marcar_origen(p)
	party.append(p)
	pokedex.register_pokemon(p)
	party_changed.emit()
	return true


## Un Pokémon nuevo (captura, regalo): al equipo o, si está lleno, al primer hueco del PC.
## Devuelve "party", "pc" o "" si no cabe en ningún sitio.
func receive(p: PartyPokemon) -> String:
	if p == null:
		return ""
	if add_to_party(p):
		return "party"
	marcar_origen(p)
	if storage.deposit(p).x >= 0:
		pokedex.register_pokemon(p)
		return "pc"
	return ""


## Si el Pokémon aún no tiene entrenador original, este jugador lo es: su nombre, su ID, el sitio
## (el último cartel del lugar), el nivel y la fecha de hoy (los datos de la ficha, página Origen).
func marcar_origen(p: PartyPokemon) -> void:
	if p == null or not p.ot_name.is_empty():
		return
	p.ot_name = player_name
	p.ot_id = trainer_id
	p.ot_gender = "F" if appearance == 1 else "M"
	if p.met_location.is_empty():
		p.met_location = RpgMapTravel.last_place_name
	if p.met_level <= 0:
		p.met_level = p.level
	if p.met_date.is_empty():
		p.met_date = Time.get_date_string_from_system()


func remove_from_party(index: int) -> PartyPokemon:
	if index < 0 or index >= party.size():
		return null
	var p := party[index]
	party.remove_at(index)
	party_changed.emit()
	return p


func able_count() -> int:
	return party.filter(func(p: PartyPokemon) -> bool: return not p.is_fainted()).size()


func heal_party() -> void:
	for p in party:
		p.heal_full()
	# Curar el equipo (Centro Pokémon, HealPlayerParty, volver a casa) recarga el Teraorbe, como en
	# Escarlata y Púrpura.
	flags.erase(NovaScript.FLAG_KEY + MecanicasCombate.FLAG_TERAORBE_SIN_CARGA)
	party_changed.emit()


func add_money(amount: int) -> void:
	money = clampi(money + amount, 0, MAX_MONEY)


## Un paso en el mapa: descuenta el repelente. Devuelve true si se acaba de terminar.
func step_repel() -> bool:
	if repel_steps <= 0:
		return false
	repel_steps -= 1
	return repel_steps == 0


## Un paso en el mapa para los contadores de evolución (LevelWalk: Pawmo, Bramblin): cada Pokémon
## del equipo que no esté debilitado suma uno (Evolutions.count).
func count_step() -> void:
	for p in party:
		if not p.is_fainted():
			Evolutions.count(p, "steps")


func to_dict() -> Dictionary:
	return {"player_name": player_name, "appearance": appearance, "trainer_id": trainer_id, "money": money, "bag": bag.to_dict(),
		"party": party.map(func(p: PartyPokemon) -> Dictionary: return p.to_dict()),
		"repel_steps": repel_steps, "repel_item": String(repel_item),
		"escape_scene": escape_scene, "escape_coords": [escape_coords.x, escape_coords.y], "flags": flags,
		"pokedex": pokedex.to_dict(), "npc_follower": npc_follower, "storage": storage.to_dict(),
		"play_time": play_seconds(), "badges": badges.map(func(b: Variant) -> String: return str(b)),
		"location": {"scene": location_scene, "coords": [location_coords.x, location_coords.y], "facing": location_facing},
		"respawn": {"scene": respawn_scene, "coords": [respawn_coords.x, respawn_coords.y], "facing": respawn_facing,
			"nurse": respawn_nurse}}


static func from_dict(d: Dictionary) -> PlayerData:
	var pd := PlayerData.new()
	pd.player_name = String(d.get("player_name", pd.player_name))
	pd.appearance = int(d.get("appearance", 0))
	pd.trainer_id = int(d.get("trainer_id", 0))
	pd.money = int(d.get("money", pd.money))
	pd.bag.from_dict(d.get("bag", {}))
	for pdict in d.get("party", []):
		pd.party.append(PartyPokemon.from_dict(pdict))
	pd.repel_steps = int(d.get("repel_steps", 0))
	pd.repel_item = StringName(d.get("repel_item", ""))
	pd.escape_scene = String(d.get("escape_scene", ""))
	var ec: Array = d.get("escape_coords", [0, 0])
	pd.escape_coords = Vector2i(int(ec[0]), int(ec[1]))
	pd.flags = d.get("flags", {})
	pd.pokedex = PokedexState.from_dict(d.get("pokedex", {}))
	pd.npc_follower = d.get("npc_follower", {})
	if d.get("storage") is Dictionary:
		pd.storage = PCStorage.from_dict(d["storage"])
		for b in pd.storage.boxes:
			for s in b["slots"]:
				if s != null:
					pd.pokedex.register_pokemon(s)
	for p in pd.party:   # partidas guardadas antes de la Pokédex
		pd.pokedex.register_pokemon(p)
	pd.play_time = float(d.get("play_time", 0.0))
	pd.badges = (d.get("badges", []) as Array).map(func(b: Variant) -> StringName: return StringName(b))
	var loc: Dictionary = d.get("location", {})
	pd.location_scene = String(loc.get("scene", ""))
	var lc: Array = loc.get("coords", [0, 0])
	pd.location_coords = Vector2i(int(lc[0]), int(lc[1]))
	pd.location_facing = int(loc.get("facing", 0))
	var rs: Dictionary = d.get("respawn", {})
	pd.respawn_scene = String(rs.get("scene", ""))
	var rc: Array = rs.get("coords", [0, 0])
	pd.respawn_coords = Vector2i(int(rc[0]), int(rc[1]))
	pd.respawn_facing = int(rs.get("facing", 1))
	pd.respawn_nurse = int(rs.get("nurse", 0))
	return pd


func save(path: String = SAVE_PATH) -> Error:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(JSON.stringify(to_dict(), "\t"))
	return OK


static func has_save(path: String = SAVE_PATH) -> bool:
	return FileAccess.file_exists(path)


## Lee una partida guardada sin cambiar la activa (para enseñarla, p. ej. en Continuar).
static func read_save(path: String = SAVE_PATH) -> PlayerData:
	if not FileAccess.file_exists(path):
		return null
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return from_dict(d) if d is Dictionary else null


static func load_game(path: String = SAVE_PATH) -> PlayerData:
	var pd := read_save(path)
	if pd == null:
		return null
	current = pd
	GameFlags.apply_saved()
	NovaLanguage.apply()
	return current
