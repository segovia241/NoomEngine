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


static func new_game() -> PlayerData:
	current = PlayerData.new()
	return current


func add_to_party(p: PartyPokemon) -> bool:
	if p == null or party.size() >= MAX_PARTY:
		return false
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
	if storage.deposit(p).x >= 0:
		pokedex.register_pokemon(p)
		return "pc"
	return ""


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
	party_changed.emit()


func add_money(amount: int) -> void:
	money = clampi(money + amount, 0, MAX_MONEY)


## Un paso en el mapa: descuenta el repelente. Devuelve true si se acaba de terminar.
func step_repel() -> bool:
	if repel_steps <= 0:
		return false
	repel_steps -= 1
	return repel_steps == 0


func to_dict() -> Dictionary:
	return {"player_name": player_name, "money": money, "bag": bag.to_dict(),
		"party": party.map(func(p: PartyPokemon) -> Dictionary: return p.to_dict()),
		"repel_steps": repel_steps, "repel_item": String(repel_item),
		"escape_scene": escape_scene, "escape_coords": [escape_coords.x, escape_coords.y], "flags": flags,
		"pokedex": pokedex.to_dict(), "npc_follower": npc_follower, "storage": storage.to_dict()}


static func from_dict(d: Dictionary) -> PlayerData:
	var pd := PlayerData.new()
	pd.player_name = String(d.get("player_name", pd.player_name))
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
	return pd


func save(path: String = SAVE_PATH) -> Error:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(JSON.stringify(to_dict(), "\t"))
	return OK


static func load_game(path: String = SAVE_PATH) -> PlayerData:
	if not FileAccess.file_exists(path):
		return null
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not d is Dictionary:
		return null
	current = from_dict(d)
	GameFlags.apply_saved()
	NovaLanguage.apply()
	return current
