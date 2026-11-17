class_name RpgFollowers
extends Node
## Seguidores del jugador en el mapa: un NPC acompañante (como Cheren o Matís en las rutas de
## B2W2, pair_sys.c) y los Pokémon del equipo (como en HGSS). Van en cadena, cada uno detrás del
## anterior: jugador -> NPC -> Pokémon 1 -> Pokémon 2...
##
## Pokémon: los primeros del equipo que no estén debilitados (ni sean huevos), hasta el valor
## `followers` de GameFlags (0..6, menú DEBUG > Flags). Usan su hoja de mapa (OverworldSprites)
## según especie, sexo y variocolor. `refresh()` rehace la cadena (al cambiar el equipo o el flag).
##
## NPC (comandos de pair_sys):
##   map.followers.pair_set(npc, persistente, "id_entrenador")   # ActorPairSet: empieza a seguirte
##   map.followers.pair_end(RpgConst.MOVEMENT_TYPE_FACE_DOWN)     # ActorPairEnd: se queda ahí
##   map.followers.pair_set_move_enable(false)                    # ActorPairSetMoveEnable
##   map.followers.pair_trainer()                                 # ActorPairGetTrID (aliado en combate)
## Se guarda en PlayerData.npc_follower. Si es persistente, al cambiar de mapa reaparece detrás del
## jugador (TryRespawnFollowActor); si no, se acaba al salir del mapa (ShutdownFollowWork).
## Para persistir, su `graphics` tiene que ser un recurso guardado (.tres).
##
## Mientras el jugador hace Surf los seguidores se ocultan; al bajar salen a su lado, en tierra.

signal changed

## Texto al hablar con un Pokémon seguidor: func(pkmn: PartyPokemon) -> String.
var pokemon_message: Callable = func(p: PartyPokemon) -> String:
	return "%s parece contento de ir contigo." % p.display_name()

var map: RpgMap
## NPC acompañante (o null) y Pokémon seguidores, en orden.
var npc: ObjectEvent = null
var pokemon: Array[ObjectEvent] = []
var _hidden := false


func _init(m: RpgMap = null) -> void:
	name = "Followers"
	map = m


## Toda la cadena, en orden.
func chain() -> Array[ObjectEvent]:
	var out: Array[ObjectEvent] = []
	if npc != null:
		out.append(npc)
	out.append_array(pokemon)
	return out


# ---------------------------------------------------------------------------
# Pokémon del equipo
# ---------------------------------------------------------------------------

## Pokémon del equipo que pueden salir al mapa: con PS y que no sean huevos, hasta `count`.
static func eligible(party: Array, count: int) -> Array[PartyPokemon]:
	var out: Array[PartyPokemon] = []
	for p in party:
		if out.size() >= count:
			break
		var pk := p as PartyPokemon
		if pk == null or pk.is_fainted() or pk.is_egg():
			continue
		out.append(pk)
	return out


## Rehace la cadena con el NPC guardado y los Pokémon que tocan (los que ya estaban conservan su
## sitio; los nuevos salen al final de la fila).
func refresh() -> void:
	if map == null or map.player == null:
		return
	_restore_npc()
	var pd := PlayerData.current
	var want: Array[PartyPokemon] = eligible(pd.party if pd != null else [], GameFlags.value("followers"))
	var old := pokemon.duplicate()
	pokemon.clear()
	for p in want:
		var g := OverworldSprites.for_pokemon(p)
		if g == null:
			continue
		var reuse: ObjectEvent = null
		for o in old:
			if o.get_meta("pokemon") == p and o.graphics == g:
				reuse = o
				break
		if reuse != null:
			old.erase(reuse)
			reuse.message = pokemon_message.call(p)
			pokemon.append(reuse)
		else:
			pokemon.append(_make_pokemon(p, g))
	for o in old:
		_remove(o)
	_relink()
	changed.emit()


func _make_pokemon(p: PartyPokemon, g: RpgObjectGraphics) -> ObjectEvent:
	var o := ObjectEvent.new()
	o.name = "FollowerPokemon"
	o.graphics = g
	o.movement_type = RpgConst.MOVEMENT_TYPE_NONE
	o.message = pokemon_message.call(p)
	o.idle_anim = true
	o.set_meta("pokemon", p)
	o.set_meta("new_follower", true)
	_add_to_map(o)
	return o


func _add_to_map(o: ObjectEvent) -> void:
	var parent := map.player.get_parent()
	parent.add_child(o, true)
	o.position = Vector2(map.player.current_coords * ObjectEvent.TILE)
	o.spawn(map)


func _remove(o: ObjectEvent) -> void:
	map.objects.erase(o)
	o.stop_following()
	o.queue_free()


## Encadena y ordena: cada seguidor se actualiza justo después de su líder (como la prioridad +1
## de MOVE_CODE_FOLLOW_PLAYER en B2W2), así da el paso en el mismo fotograma.
func _relink() -> void:
	var leader: ObjectEvent = map.player
	var cascade := false
	for o in chain():
		map.objects.erase(o)
		map.objects.append(o)
		# Los nuevos y los que cambian de líder se ponen detrás de él, y con ellos todos los que
		# vienen detrás; el NPC recién emparejado sigue desde donde está (ActorPairSet solo le
		# cambia el tipo de movimiento).
		var place := cascade or o.has_meta("new_follower") \
			or (o.follow_leader != leader and not o.has_meta("keep_position"))
		cascade = place
		if o.follow_leader != leader:
			o.start_following(leader)
		o.remove_meta("new_follower")
		o.remove_meta("keep_position")
		if place:
			o.place_behind_leader()
			if _hidden:
				o.invisible = true
		leader = o


## Coloca a toda la cadena detrás del jugador (tras un teletransporte o una escena).
func place_all() -> void:
	for o in chain():
		o.place_behind_leader()


# ---------------------------------------------------------------------------
# NPC acompañante (pair_sys.c)
# ---------------------------------------------------------------------------

## ActorPairSet: el NPC empieza a seguir al jugador. `persistent`: sigue tras cambiar de mapa.
## `trainer`: entrenador que combate a tu lado (ActorPairGetTrID). Devuelve false si ya hay uno.
func pair_set(obj: ObjectEvent, persistent := true, trainer := "") -> bool:
	if npc != null or obj == null or obj == map.player:
		return false
	var pd := PlayerData.current
	if pd != null:
		pd.npc_follower = {"persistent": persistent and obj.graphics != null and not obj.graphics.resource_path.is_empty(),
			"graphics": obj.graphics.resource_path if obj.graphics != null else "", "name": String(obj.name),
			"message": obj.message, "trainer": trainer, "scene": _scene_path(), "node": String(obj.name)}
	npc = obj
	obj.set_meta("pair_origin_movement", obj.movement_type)
	obj.set_meta("keep_position", true)
	_relink()
	changed.emit()
	return true


## ActorPairEnd: deja de seguir y se queda donde está con `movement_type`.
func pair_end(movement_type: int = -1) -> void:
	if npc != null:
		npc.stop_following()
		npc.clear_held_movement()
		npc.movement_type = movement_type if movement_type >= 0 else int(npc.get_meta("pair_origin_movement",
			RpgConst.MOVEMENT_TYPE_FACE_DOWN))
		npc.initial_coords = npc.current_coords
		npc = null
	if PlayerData.current != null:
		PlayerData.current.npc_follower = {}
	_relink()
	changed.emit()


## ActorPairSetMoveEnable: el acompañante se para (escenas) o vuelve a seguir.
func pair_set_move_enable(enabled: bool) -> void:
	if npc != null:
		npc.follow_enabled = enabled


## ActorPairGetTrID: entrenador aliado del acompañante ("" si no hay).
func pair_trainer() -> String:
	return String(PlayerData.current.npc_follower.get("trainer", "")) if PlayerData.current != null else ""


func has_pair() -> bool:
	return npc != null


func _scene_path() -> String:
	return map.scene_file_path


## Al cargar un mapa: el acompañante guardado vuelve (el mismo nodo si es su mapa de origen, una
## copia si es persistente) o se acaba (ShutdownFollowWork).
func _restore_npc() -> void:
	var pd := PlayerData.current
	if npc != null or pd == null or pd.npc_follower.is_empty():
		return
	var d := pd.npc_follower
	var origin: Node = null
	if String(d.get("scene", "")) == _scene_path():
		origin = map.player.get_parent().find_child(String(d.get("node", "")), true, false)
		if origin == null:
			origin = map.find_child(String(d.get("node", "")), true, false)
	if origin is ObjectEvent:
		npc = origin
		npc.set_meta("new_follower", true)
		return
	if not bool(d.get("persistent", false)) or not ResourceLoader.exists(String(d.get("graphics", ""))):
		pd.npc_follower = {}
		return
	var o := ObjectEvent.new()
	o.name = String(d.get("name", "Acompañante"))
	o.graphics = load(String(d["graphics"]))
	o.movement_type = RpgConst.MOVEMENT_TYPE_NONE
	o.message = String(d.get("message", ""))
	o.set_meta("new_follower", true)
	_add_to_map(o)
	npc = o


# ---------------------------------------------------------------------------
# Cada fotograma (después del de RpgMap)
# ---------------------------------------------------------------------------

func _physics_process(_delta: float) -> void:
	if map == null or map.player == null:
		return
	var surfing := map.player.test_flags(RpgConst.PLAYER_AVATAR_FLAG_SURFING)
	if surfing == _hidden:
		return
	_hidden = surfing
	for o in chain():
		o.clear_held_movement()
		o.move_to_map_coords(map.player.current_coords.x, map.player.current_coords.y)
		o.invisible = true
		o.active = not surfing
		o.start_following(o.follow_leader)
	# Al bajar a tierra salen junto al jugador (en tierra; si no hay sitio, al andar).
	if not surfing:
		place_all()
