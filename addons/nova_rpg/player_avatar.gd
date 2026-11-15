@tool
class_name PlayerAvatar
extends ObjectEvent
## El jugador: port de pokeemerald/src/field_player_avatar.c (gPlayerAvatar, PlayerStep,
## girar en el sitio, andar, correr con B, chocar, salientes, movimiento forzado por casillas,
## surf) y de src/bike.c (bici de carreras y acrobática).
##
## Entrada: máscaras de botones del GBA (RpgInput). `player_step()` la llama RpgMap una vez
## por fotograma, antes de mover los sprites, igual que CB1_Overworld.

signal sound_requested(name: StringName)

const BIKE_NONE := 0
const BIKE_MACH := 1
const BIKE_ACRO := 2

## Gráficos por estado (sPlayerAvatarGfxIds).
@export var graphics_mach_bike: RpgObjectGraphics
@export var graphics_acro_bike: RpgObjectGraphics
@export var graphics_surfing: RpgObjectGraphics
@export var graphics_field_move: RpgObjectGraphics
## Bici registrada para Select (en el juego, la del objeto registrado).
@export_enum("Ninguna", "Carreras", "Acrobática") var registered_bike: int = BIKE_MACH
## FLAG_SYS_B_DASH: correr con B (las Deportivas).
@export var can_run: bool = true
## Puede usar Surf (en el juego: un Pokémon del equipo con Surf y la medalla).
@export var can_surf: bool = true
## gMapHeader.allowRunning / mapa interior (no se puede ir en bici).
@export var map_allows_running: bool = true
@export var map_allows_cycling: bool = true

var graphics_normal: RpgObjectGraphics

# --- gPlayerAvatar
var flags: int = 0
var transition_flags: int = 0
var running_state: int = RpgConst.NOT_MOVING
var tile_transition_state: int = RpgConst.T_NOT_MOVING
var prevent_step: bool = false
var acro_bike_state: int = RpgConst.ACRO_STATE_NORMAL
var new_dir_backup: int = 0
var bike_frame_counter: int = 0
var bike_speed: int = RpgConst.PLAYER_SPEED_STANDING
var direction_history: int = 0
var ab_start_select_history: int = 0
var dir_timer_history: PackedByteArray = PackedByteArray([0, 0, 0, 0, 0, 0, 0, 0])
var ab_start_select_timer_history: PackedByteArray = PackedByteArray([0, 0, 0, 0, 0, 0, 0, 0])
var surf_blob: RpgFieldEffects.Effect

# Estados de transición (PLAYER_AVATAR_STATE_* como bits de transitionFlags)
const TRANS_NORMAL := 1
const TRANS_MACH_BIKE := 2
const TRANS_ACRO_BIKE := 4
const TRANS_SURFING := 8
const TRANS_UNDERWATER := 16
const TRANS_FIELD_MOVE := 32


func _init() -> void:
	movement_type = RpgConst.MOVEMENT_TYPE_PLAYER


# ---------------------------------------------------------------------------
# InitPlayerAvatar
# ---------------------------------------------------------------------------

func spawn(m: RpgMap) -> void:
	movement_type = RpgConst.MOVEMENT_TYPE_PLAYER
	elevation = RpgConst.ELEVATION_TRANSITION
	graphics_normal = graphics
	super.spawn(m)


func _spawned() -> void:
	is_player = true
	tracked_by_camera = true
	object_event_turn(facing_direction)
	running_state = RpgConst.NOT_MOVING
	tile_transition_state = RpgConst.T_NOT_MOVING
	set_state_mask(RpgConst.PLAYER_AVATAR_FLAG_CONTROLLABLE | RpgConst.PLAYER_AVATAR_FLAG_ON_FOOT)


## ObjectEventTurn
func object_event_turn(direction: int) -> void:
	set_object_event_direction(direction)
	if not inanimate:
		sprite.start_anim(ObjectEvent.FACE_ANIM_NUMS[facing_direction])
		sprite.seek_anim(0)


## ObjectEventSetGraphicsId: el sprite vuelve a la casilla actual.
func set_graphics_id(g: RpgObjectGraphics) -> void:
	if g == null:
		return
	_set_graphics(g)
	sprite.x = current_coords.x * TILE
	sprite.y = current_coords.y * TILE


func test_flags(f: int) -> bool:
	return (flags & f) != 0


## SetPlayerAvatarStateMask
func set_state_mask(f: int) -> void:
	flags &= (RpgConst.PLAYER_AVATAR_FLAG_DASH | RpgConst.PLAYER_AVATAR_FLAG_FORCED_MOVE | RpgConst.PLAYER_AVATAR_FLAG_CONTROLLABLE)
	flags |= f


func play_se(name: StringName) -> void:
	sound_requested.emit(name)
	if map != null and map.field_effects != null:
		map.field_effects.play_se(name)


# ---------------------------------------------------------------------------
# Entrada del overworld (field_control_avatar.c / overworld.c)
# ---------------------------------------------------------------------------

## UpdatePlayerAvatarTransitionState
func update_transition_state() -> void:
	tile_transition_state = RpgConst.T_NOT_MOVING
	if is_movement_overridden():
		if check_held_movement_status() == 0:
			if not _anim_is_multi_frame_stationary():
				tile_transition_state = RpgConst.T_TILE_TRANSITION
		else:
			if not (_anim_is_multi_frame_stationary() and running_state != RpgConst.TURN_DIRECTION):
				tile_transition_state = RpgConst.T_TILE_CENTER


## PlayerAnimIsMultiFrameStationary
func _anim_is_multi_frame_stationary() -> bool:
	var a := movement_action_id
	return a <= RpgConst.MOVEMENT_ACTION_FACE_RIGHT \
		or (a >= RpgConst.MOVEMENT_ACTION_DELAY_1 and a <= RpgConst.MOVEMENT_ACTION_DELAY_16) \
		or (a >= RpgConst.MOVEMENT_ACTION_WALK_IN_PLACE_SLOW_DOWN and a <= RpgConst.MOVEMENT_ACTION_WALK_IN_PLACE_FASTER_RIGHT) \
		or (a >= RpgConst.MOVEMENT_ACTION_ACRO_WHEELIE_FACE_DOWN and a <= RpgConst.MOVEMENT_ACTION_ACRO_END_WHEELIE_FACE_RIGHT) \
		or (a >= RpgConst.MOVEMENT_ACTION_ACRO_WHEELIE_IN_PLACE_DOWN and a <= RpgConst.MOVEMENT_ACTION_ACRO_WHEELIE_IN_PLACE_RIGHT)


## FieldGetPlayerInput
func get_field_input(new_keys: int, held_keys: int) -> Dictionary:
	var input := {"pressed_a": false, "pressed_b": false, "pressed_start": false, "pressed_select": false,
		"held_direction": false, "took_step": false, "dpad_direction": 0}
	var forced := RpgMetatileBehavior.MetatileBehavior_IsForcedMovementTile(current_metatile_behavior)
	if (tile_transition_state == RpgConst.T_TILE_CENTER and not forced) or tile_transition_state == RpgConst.T_NOT_MOVING:
		if get_player_speed() != RpgConst.PLAYER_SPEED_FASTEST:
			input["pressed_start"] = (new_keys & RpgInput.START) != 0
			input["pressed_select"] = (new_keys & RpgInput.SELECT) != 0
			input["pressed_a"] = (new_keys & RpgInput.A) != 0
			input["pressed_b"] = (new_keys & RpgInput.B) != 0
		if held_keys & RpgInput.DPAD:
			input["held_direction"] = true
	if not forced and tile_transition_state == RpgConst.T_TILE_CENTER and running_state == RpgConst.MOVING:
		input["took_step"] = true
	input["dpad_direction"] = RpgInput.dpad_to_direction(held_keys)
	return input


## GetXYCoordsOneStepInFrontOfPlayer
func get_in_front_position() -> Vector2i:
	return current_coords + ObjectEvent.dir_vector(facing_direction)


# ---------------------------------------------------------------------------
# PlayerStep
# ---------------------------------------------------------------------------

func player_step(direction: int, new_keys: int, held_keys: int) -> void:
	if prevent_step:
		return
	_bike_try_acro_bike_history_update(new_keys, held_keys)
	if not _try_interrupt_special_anim(direction):
		_clear_strange_bits()
		do_avatar_transition()
		if not _try_do_metatile_behavior_forced_movement():
			_move_using_keypad_input(direction, new_keys, held_keys)
			# PlayerAllowForcedMovementIfMovingSameDirection
			if running_state == RpgConst.MOVING:
				flags &= ~RpgConst.PLAYER_AVATAR_FLAG_CONTROLLABLE


## TryInterruptObjectEventSpecialAnim
func _try_interrupt_special_anim(direction: int) -> bool:
	if is_movement_overridden() and clear_held_movement_if_finished() == 0:
		var held := get_held_movement_action_id()
		if held > RpgConst.MOVEMENT_ACTION_WALK_FAST_RIGHT and held < RpgConst.MOVEMENT_ACTION_WALK_IN_PLACE_NORMAL_DOWN:
			if direction == RpgConst.DIR_NONE:
				return true
			if movement_direction != direction:
				clear_held_movement()
				return false
			if _check_static_collision(direction) == RpgConst.COLLISION_NONE:
				clear_held_movement()
				return false
		return true
	return false


## npc_clear_strange_bits
func _clear_strange_bits() -> void:
	inanimate = false
	disable_anim = false
	facing_direction_locked = false
	flags &= ~RpgConst.PLAYER_AVATAR_FLAG_DASH


## MovePlayerAvatarUsingKeypadInput
func _move_using_keypad_input(direction: int, new_keys: int, held_keys: int) -> void:
	if test_flags(RpgConst.PLAYER_AVATAR_FLAG_MACH_BIKE | RpgConst.PLAYER_AVATAR_FLAG_ACRO_BIKE):
		_move_on_bike(direction, new_keys, held_keys)
	else:
		_move_not_on_bike(direction, held_keys)


## MovePlayerNotOnBike / CheckMovementInputNotOnBike
func _move_not_on_bike(direction: int, held_keys: int) -> void:
	if direction == RpgConst.DIR_NONE:
		running_state = RpgConst.NOT_MOVING
		player_face_direction(facing_direction)
	elif direction != movement_direction and running_state != RpgConst.MOVING:
		running_state = RpgConst.TURN_DIRECTION
		player_turn_in_place(direction)
	else:
		running_state = RpgConst.MOVING
		_not_on_bike_moving(direction, held_keys)


## PlayerNotOnBikeMoving
func _not_on_bike_moving(direction: int, held_keys: int) -> void:
	var collision := _check_collision(direction)
	if collision != 0:
		if collision == RpgConst.COLLISION_LEDGE_JUMP:
			player_jump_ledge(direction)
		elif collision != RpgConst.COLLISION_STOP_SURFING and collision != RpgConst.COLLISION_LEDGE_JUMP \
				and collision != RpgConst.COLLISION_PUSHED_BOULDER and collision != RpgConst.COLLISION_ROTATING_GATE:
			_play_collision_sound_if_not_facing_warp(direction)
			player_set_anim_id(get_walk_in_place_slow_movement_action(direction), RpgConst.COPY_MOVE_WALK)
		return
	if test_flags(RpgConst.PLAYER_AVATAR_FLAG_SURFING):
		player_walk_fast(direction)
		return
	if not test_flags(RpgConst.PLAYER_AVATAR_FLAG_UNDERWATER) and (held_keys & RpgInput.B) and can_run \
			and not is_running_disallowed(current_metatile_behavior):
		player_set_anim_id(get_player_run_movement_action(direction), RpgConst.COPY_MOVE_WALK)
		flags |= RpgConst.PLAYER_AVATAR_FLAG_DASH
	else:
		player_walk_normal(direction)


## CheckForPlayerAvatarCollision
func _check_collision(direction: int) -> int:
	var dest := current_coords + ObjectEvent.dir_vector(direction)
	return check_for_object_event_collision(dest.x, dest.y, direction, map.get_metatile_behavior_at(dest.x, dest.y))


## CheckForPlayerAvatarStaticCollision
func _check_static_collision(direction: int) -> int:
	var dest := current_coords + ObjectEvent.dir_vector(direction)
	var collision := get_collision_at_coords(dest.x, dest.y, direction)
	if collision == RpgConst.COLLISION_NONE:
		collision = _check_acro_bike_collision(map.get_metatile_behavior_at(dest.x, dest.y), collision)
	return collision


## CheckForObjectEventCollision
func check_for_object_event_collision(x: int, y: int, direction: int, behavior: int) -> int:
	var collision := get_collision_at_coords(x, y, direction)
	if collision == RpgConst.COLLISION_ELEVATION_MISMATCH and _can_stop_surfing(x, y, direction):
		return RpgConst.COLLISION_STOP_SURFING
	if _get_ledge_jump_direction(x, y, direction) != RpgConst.DIR_NONE:
		return RpgConst.COLLISION_LEDGE_JUMP
	if collision == RpgConst.COLLISION_NONE:
		collision = _check_acro_bike_collision(behavior, collision)
	return collision


## CheckAcroBikeCollision (sAcroBikeTrickMetatiles)
func _check_acro_bike_collision(behavior: int, collision: int) -> int:
	var MB := RpgMetatileBehavior
	if MB.MetatileBehavior_IsBumpySlope(behavior): return RpgConst.COLLISION_WHEELIE_HOP
	if MB.MetatileBehavior_IsIsolatedVerticalRail(behavior): return RpgConst.COLLISION_ISOLATED_VERTICAL_RAIL
	if MB.MetatileBehavior_IsIsolatedHorizontalRail(behavior): return RpgConst.COLLISION_ISOLATED_HORIZONTAL_RAIL
	if MB.MetatileBehavior_IsVerticalRail(behavior): return RpgConst.COLLISION_VERTICAL_RAIL
	if MB.MetatileBehavior_IsHorizontalRail(behavior): return RpgConst.COLLISION_HORIZONTAL_RAIL
	return collision


## GetLedgeJumpDirection
func _get_ledge_jump_direction(x: int, y: int, direction: int) -> int:
	if direction == RpgConst.DIR_NONE:
		return RpgConst.DIR_NONE
	if direction > RpgConst.DIR_EAST:
		direction -= RpgConst.DIR_EAST
	var b := map.get_metatile_behavior_at(x, y)
	var MB := RpgMetatileBehavior
	var jump: bool = [MB.MetatileBehavior_IsJumpSouth(b), MB.MetatileBehavior_IsJumpNorth(b),
		MB.MetatileBehavior_IsJumpWest(b), MB.MetatileBehavior_IsJumpEast(b)][direction - 1]
	return direction if jump else RpgConst.DIR_NONE


## CanStopSurfing
func _can_stop_surfing(x: int, y: int, direction: int) -> bool:
	if test_flags(RpgConst.PLAYER_AVATAR_FLAG_SURFING) and map.get_elevation_at(x, y) == RpgConst.ELEVATION_DEFAULT \
			and map.get_object_at(x, y, RpgConst.ELEVATION_DEFAULT) == null:
		_create_stop_surfing_task(direction)
		return true
	return false


## IsRunningDisallowed (+ IsRunningDisallowedByMetatile)
func is_running_disallowed(behavior: int) -> bool:
	return not map_allows_running or _is_running_disallowed_by_metatile(behavior)


func _is_running_disallowed_by_metatile(behavior: int) -> bool:
	if RpgMetatileBehavior.MetatileBehavior_IsRunningDisallowed(behavior):
		return true
	if RpgMetatileBehavior.MetatileBehavior_IsFortreeBridge(behavior) and (previous_elevation & 1) == 0:
		return true
	return false


## PlayCollisionSoundIfNotFacingWarp
func _play_collision_sound_if_not_facing_warp(direction: int) -> void:
	var MB := RpgMetatileBehavior
	var b := current_metatile_behavior
	var arrow: bool = [MB.MetatileBehavior_IsSouthArrowWarp(b), MB.MetatileBehavior_IsNorthArrowWarp(b),
		MB.MetatileBehavior_IsWestArrowWarp(b), MB.MetatileBehavior_IsEastArrowWarp(b)][direction - 1]
	if not arrow:
		if direction == RpgConst.DIR_NORTH:
			var p := current_coords + ObjectEvent.dir_vector(direction)
			if MB.MetatileBehavior_IsWarpDoor(map.get_metatile_behavior_at(p.x, p.y)):
				return
		play_se(&"wall_hit")


# --- Animaciones del jugador (PlayerSetAnimId y compañía)

## PlayerSetAnimId
func player_set_anim_id(action: int, copyable: int) -> void:
	if not is_movement_overridden():
		player_copyable_movement = copyable
		set_held_movement(action)


func player_walk_normal(d: int) -> void: player_set_anim_id(get_walk_normal_movement_action(d), RpgConst.COPY_MOVE_WALK)
func player_walk_fast(d: int) -> void: player_set_anim_id(get_walk_fast_movement_action(d), RpgConst.COPY_MOVE_WALK)
func player_ride_water_current(d: int) -> void: player_set_anim_id(get_ride_water_current_movement_action(d), RpgConst.COPY_MOVE_WALK)
func player_walk_faster(d: int) -> void: player_set_anim_id(get_walk_faster_movement_action(d), RpgConst.COPY_MOVE_WALK)
func player_face_direction(d: int) -> void: player_set_anim_id(get_face_direction_movement_action(d), RpgConst.COPY_MOVE_FACE)
func player_turn_in_place(d: int) -> void: player_set_anim_id(get_walk_in_place_fast_movement_action(d), RpgConst.COPY_MOVE_FACE)
func player_idle_wheelie(d: int) -> void: player_set_anim_id(get_acro_wheelie_face_direction_movement_action(d), RpgConst.COPY_MOVE_FACE)
func player_start_wheelie(d: int) -> void: player_set_anim_id(get_acro_pop_wheelie_face_direction_movement_action(d), RpgConst.COPY_MOVE_FACE)
func player_end_wheelie(d: int) -> void: player_set_anim_id(get_acro_end_wheelie_face_direction_movement_action(d), RpgConst.COPY_MOVE_FACE)
func player_pop_wheelie_while_moving(d: int) -> void: player_set_anim_id(get_acro_pop_wheelie_move_direction_movement_action(d), RpgConst.COPY_MOVE_WALK)
func player_wheelie_move(d: int) -> void: player_set_anim_id(get_acro_wheelie_move_direction_movement_action(d), RpgConst.COPY_MOVE_WALK)
func player_end_wheelie_while_moving(d: int) -> void: player_set_anim_id(get_acro_end_wheelie_move_direction_movement_action(d), RpgConst.COPY_MOVE_WALK)


func player_jump_ledge(d: int) -> void:
	play_se(&"ledge")
	player_set_anim_id(get_jump2_movement_action(d), RpgConst.COPY_MOVE_JUMP2)


func player_on_bike_collide(d: int) -> void:
	_play_collision_sound_if_not_facing_warp(d)
	player_set_anim_id(get_walk_in_place_normal_movement_action(d), RpgConst.COPY_MOVE_WALK)


func player_standing_hopping_wheelie(d: int) -> void:
	play_se(&"bike_hop")
	player_set_anim_id(get_acro_wheelie_hop_face_direction_movement_action(d), RpgConst.COPY_MOVE_FACE)


func player_moving_hopping_wheelie(d: int) -> void:
	play_se(&"bike_hop")
	player_set_anim_id(get_acro_wheelie_hop_direction_movement_action(d), RpgConst.COPY_MOVE_WALK)


func player_ledge_hopping_wheelie(d: int) -> void:
	play_se(&"bike_hop")
	player_set_anim_id(get_acro_wheelie_jump_direction_movement_action(d), RpgConst.COPY_MOVE_JUMP2)


func player_acro_turn_jump(d: int) -> void:
	play_se(&"bike_hop")
	# gJumpInPlaceTurnAroundMovementActions: S->UP_DOWN, N->DOWN_UP, O->RIGHT_LEFT, E->LEFT_RIGHT
	var action: int = [RpgConst.MOVEMENT_ACTION_JUMP_IN_PLACE_UP_DOWN, RpgConst.MOVEMENT_ACTION_JUMP_IN_PLACE_UP_DOWN,
		RpgConst.MOVEMENT_ACTION_JUMP_IN_PLACE_DOWN_UP, RpgConst.MOVEMENT_ACTION_JUMP_IN_PLACE_RIGHT_LEFT,
		RpgConst.MOVEMENT_ACTION_JUMP_IN_PLACE_LEFT_RIGHT][d if d <= 4 else 0]
	player_set_anim_id(action, RpgConst.COPY_MOVE_FACE)


func player_wheelie_in_place(d: int) -> void:
	play_se(&"wall_hit")
	player_set_anim_id(get_acro_wheelie_in_place_direction_movement_action(d), RpgConst.COPY_MOVE_WALK)


## PlayerFreeze
func player_freeze() -> void:
	if tile_transition_state == RpgConst.T_TILE_CENTER or tile_transition_state == RpgConst.T_NOT_MOVING:
		if _is_not_using_acro_bike_on_bumpy_slope():
			force_set_held_movement(get_face_direction_movement_action(facing_direction))


## IsPlayerStandingStill
func is_standing_still() -> bool:
	return tile_transition_state != RpgConst.T_TILE_TRANSITION


## StopPlayerAvatar
func stop_avatar() -> void:
	_clear_strange_bits()
	set_object_event_direction(facing_direction)
	if test_flags(RpgConst.PLAYER_AVATAR_FLAG_MACH_BIKE | RpgConst.PLAYER_AVATAR_FLAG_ACRO_BIKE):
		_bike_handle_bumpy_slope_jump()
		_bike_update_bike_counter_speed(0)


# ---------------------------------------------------------------------------
# Movimiento forzado por la casilla (sForcedMovementTestFuncs)
# ---------------------------------------------------------------------------

func _try_do_metatile_behavior_forced_movement() -> bool:
	var kind := 0
	if not test_flags(RpgConst.PLAYER_AVATAR_FLAG_CONTROLLABLE):
		var b := current_metatile_behavior
		var MB := RpgMetatileBehavior
		var tests: Array = [MB.MetatileBehavior_IsTrickHouseSlipperyFloor(b), MB.MetatileBehavior_IsIce_2(b),
			MB.MetatileBehavior_IsWalkSouth(b), MB.MetatileBehavior_IsWalkNorth(b), MB.MetatileBehavior_IsWalkWest(b),
			MB.MetatileBehavior_IsWalkEast(b), MB.MetatileBehavior_IsSouthwardCurrent(b), MB.MetatileBehavior_IsNorthwardCurrent(b),
			MB.MetatileBehavior_IsWestwardCurrent(b), MB.MetatileBehavior_IsEastwardCurrent(b), MB.MetatileBehavior_IsSlideSouth(b),
			MB.MetatileBehavior_IsSlideNorth(b), MB.MetatileBehavior_IsSlideWest(b), MB.MetatileBehavior_IsSlideEast(b),
			MB.MetatileBehavior_IsWaterfall(b), MB.MetatileBehavior_IsSecretBaseJumpMat(b), MB.MetatileBehavior_IsSecretBaseSpinMat(b),
			MB.MetatileBehavior_IsMuddySlope(b)]
		for i in tests.size():
			if tests[i]:
				kind = i + 1
				break
	match kind:
		0: return _forced_movement_none()
		1, 2:
			disable_anim = true
			return _do_forced_movement(movement_direction, player_walk_fast)
		3: return _do_forced_movement(RpgConst.DIR_SOUTH, player_walk_normal)
		4: return _do_forced_movement(RpgConst.DIR_NORTH, player_walk_normal)
		5: return _do_forced_movement(RpgConst.DIR_WEST, player_walk_normal)
		6: return _do_forced_movement(RpgConst.DIR_EAST, player_walk_normal)
		7, 15: return _do_forced_movement(RpgConst.DIR_SOUTH, player_ride_water_current)
		8: return _do_forced_movement(RpgConst.DIR_NORTH, player_ride_water_current)
		9: return _do_forced_movement(RpgConst.DIR_WEST, player_ride_water_current)
		10: return _do_forced_movement(RpgConst.DIR_EAST, player_ride_water_current)
		11, 12, 13, 14:
			disable_anim = true
			facing_direction_locked = true
			return _do_forced_movement([RpgConst.DIR_SOUTH, RpgConst.DIR_NORTH, RpgConst.DIR_WEST, RpgConst.DIR_EAST][kind - 11], player_walk_fast)
		16, 17:
			return true   # alfombras de la base secreta: no portadas
		18:
			# ForcedMovement_MuddySlope
			if movement_direction != RpgConst.DIR_NORTH or get_player_speed() < RpgConst.PLAYER_SPEED_FASTEST:
				_bike_update_bike_counter_speed(0)
				facing_direction_locked = true
				return _do_forced_movement(RpgConst.DIR_SOUTH, player_walk_fast)
			return false
	return false


## ForcedMovement_None
func _forced_movement_none() -> bool:
	if test_flags(RpgConst.PLAYER_AVATAR_FLAG_FORCED_MOVE):
		facing_direction_locked = false
		enable_anim = true
		set_object_event_direction(facing_direction)
		flags &= ~RpgConst.PLAYER_AVATAR_FLAG_FORCED_MOVE
	return false


## DoForcedMovement
func _do_forced_movement(direction: int, move_func: Callable) -> bool:
	var collision := _check_collision(direction)
	flags |= RpgConst.PLAYER_AVATAR_FLAG_FORCED_MOVE
	if collision != 0:
		_forced_movement_none()
		if collision < RpgConst.COLLISION_STOP_SURFING:
			return false
		if collision == RpgConst.COLLISION_LEDGE_JUMP:
			player_jump_ledge(direction)
		flags |= RpgConst.PLAYER_AVATAR_FLAG_FORCED_MOVE
		running_state = RpgConst.MOVING
		return true
	running_state = RpgConst.MOVING
	move_func.call(direction)
	return true


# ---------------------------------------------------------------------------
# Transiciones de estado (a pie, bici, surf)
# ---------------------------------------------------------------------------

## SetPlayerAvatarTransitionFlags
func set_transition_flags(f: int) -> void:
	transition_flags |= f
	do_avatar_transition()


## DoPlayerAvatarTransition
func do_avatar_transition() -> void:
	if transition_flags == 0:
		return
	var f := transition_flags
	if f & TRANS_NORMAL:
		set_graphics_id(graphics_normal)
		object_event_turn(movement_direction)
		set_state_mask(RpgConst.PLAYER_AVATAR_FLAG_ON_FOOT)
	if f & TRANS_MACH_BIKE:
		set_graphics_id(graphics_mach_bike)
		object_event_turn(movement_direction)
		set_state_mask(RpgConst.PLAYER_AVATAR_FLAG_MACH_BIKE)
		bike_clear_state(0, 0)
	if f & TRANS_ACRO_BIKE:
		set_graphics_id(graphics_acro_bike)
		object_event_turn(movement_direction)
		set_state_mask(RpgConst.PLAYER_AVATAR_FLAG_ACRO_BIKE)
		bike_clear_state(0, 0)
		_bike_handle_bumpy_slope_jump()
	if f & TRANS_SURFING:
		set_graphics_id(graphics_surfing)
		object_event_turn(movement_direction)
		set_state_mask(RpgConst.PLAYER_AVATAR_FLAG_SURFING)
		surf_blob = map.field_effects.start_surf_blob(self, current_coords)
		surf_blob.bob_state = RpgFieldEffects.BOB_PLAYER_AND_MON
	if f & TRANS_FIELD_MOVE:
		flags |= RpgConst.PLAYER_AVATAR_FLAG_CONTROLLABLE
	transition_flags = 0


## Select: subir o bajar de la bici registrada (ItemUseOnFieldCB_Bike + GetOnOffBike).
func try_toggle_bike() -> bool:
	if registered_bike == BIKE_NONE or graphics_mach_bike == null:
		return false
	if test_flags(RpgConst.PLAYER_AVATAR_FLAG_MACH_BIKE | RpgConst.PLAYER_AVATAR_FLAG_ACRO_BIKE):
		set_transition_flags(TRANS_NORMAL)
		return false
	if not map_allows_cycling or _is_biking_disallowed():
		map.show_message("No puedes usar la bici aquí.")
		return true
	set_transition_flags(TRANS_MACH_BIKE if registered_bike == BIKE_MACH else TRANS_ACRO_BIKE)
	return false


## IsBikingDisallowedByPlayer
func _is_biking_disallowed() -> bool:
	if not test_flags(RpgConst.PLAYER_AVATAR_FLAG_SURFING | RpgConst.PLAYER_AVATAR_FLAG_UNDERWATER):
		if not _is_running_disallowed_by_metatile(map.get_metatile_behavior_at(current_coords.x, current_coords.y)):
			return false
	return true


# ---------------------------------------------------------------------------
# Surf (field_effect.c: FldEff_UseSurf / Task_SurfFieldEffect; CreateStopSurfingTask)
# ---------------------------------------------------------------------------

## IsPlayerFacingSurfableFishableWater
func is_facing_surfable_water() -> bool:
	var p := get_in_front_position()
	return get_collision_at_coords(p.x, p.y, facing_direction) == RpgConst.COLLISION_ELEVATION_MISMATCH \
		and previous_elevation == RpgConst.ELEVATION_DEFAULT \
		and RpgMetatileBehavior.MetatileBehavior_IsSurfableFishableWater(map.get_metatile_behavior_at(p.x, p.y))


## A frente al agua: EventScript_UseSurf (con la confirmación ya respondida que sí).
func try_start_surf() -> bool:
	if not can_surf or graphics_surfing == null or test_flags(RpgConst.PLAYER_AVATAR_FLAG_SURFING):
		return false
	if not is_facing_surfable_water():
		return false
	map.add_task(SurfTask.new(self))
	return true


class SurfTask:
	extends RpgTask
	var p: PlayerAvatar
	var state := 0
	var dest := Vector2i.ZERO

	func _init(player: PlayerAvatar) -> void:
		p = player

	func run() -> void:
		match state:
			0:  # SurfFieldEffect_Init
				p.map.player_controls_locked = true
				for o in p.map.objects:
					o.freeze()
				p.prevent_step = true
				p.set_state_mask(RpgConst.PLAYER_AVATAR_FLAG_SURFING)
				dest = p.current_coords + ObjectEvent.dir_vector(p.movement_direction)
				state = 1
			1:  # SurfFieldEffect_FieldMovePose
				if not p.is_movement_overridden() or p.clear_held_movement_if_finished() != 0:
					if p.graphics_field_move != null:
						p.set_graphics_id(p.graphics_field_move)
						p.sprite.start_anim(0)
						p.set_held_movement(RpgConst.MOVEMENT_ACTION_START_ANIM_IN_DIRECTION)
					state = 2
			2:  # SurfFieldEffect_ShowMon (sin la secuencia del Pokémon)
				if not p.is_movement_overridden() or p.check_held_movement_status() != 0:
					state = 3
			3:  # SurfFieldEffect_JumpOnSurfBlob
				p.set_graphics_id(p.graphics_surfing)
				p.clear_held_movement_if_finished()
				p.set_held_movement(ObjectEvent.get_jump_special_movement_action(p.movement_direction))
				p.surf_blob = p.map.field_effects.start_surf_blob(p, dest)
				state = 4
			4:  # SurfFieldEffect_End
				if p.clear_held_movement_if_finished() != 0:
					p.prevent_step = false
					p.flags &= ~RpgConst.PLAYER_AVATAR_FLAG_CONTROLLABLE
					p.set_held_movement(ObjectEvent.get_face_direction_movement_action(p.movement_direction))
					p.surf_blob.bob_state = RpgFieldEffects.BOB_PLAYER_AND_MON
					for o in p.map.objects:
						o.unfreeze()
					p.map.player_controls_locked = false
					done = true


## CreateStopSurfingTask
func _create_stop_surfing_task(direction: int) -> void:
	map.player_controls_locked = true
	flags &= ~RpgConst.PLAYER_AVATAR_FLAG_SURFING
	flags |= RpgConst.PLAYER_AVATAR_FLAG_ON_FOOT
	prevent_step = true
	var t := StopSurfTask.new(self, direction)
	map.add_task(t)
	t.run()


class StopSurfTask:
	extends RpgTask
	var p: PlayerAvatar
	var direction: int
	var waiting := false

	func _init(player: PlayerAvatar, d: int) -> void:
		p = player
		direction = d

	func run() -> void:
		if done:
			return
		if not waiting:
			# Task_StopSurfingInit
			if p.is_movement_overridden() and p.clear_held_movement_if_finished() == 0:
				return
			if p.surf_blob != null:
				p.surf_blob.bob_state = RpgFieldEffects.BOB_JUST_MON
			p.set_held_movement(ObjectEvent.get_jump_special_movement_action(direction))
			waiting = true
			return
		# Task_WaitStopSurfing
		if p.clear_held_movement_if_finished() != 0:
			p.set_graphics_id(p.graphics_normal)
			p.set_held_movement(ObjectEvent.get_face_direction_movement_action(p.facing_direction))
			p.prevent_step = false
			p.map.player_controls_locked = false
			if p.surf_blob != null:
				p.map.field_effects.stop(p.surf_blob)
				p.surf_blob = null
			done = true


# ---------------------------------------------------------------------------
# bike.c
# ---------------------------------------------------------------------------

## GetPlayerSpeed
func get_player_speed() -> int:
	if test_flags(RpgConst.PLAYER_AVATAR_FLAG_MACH_BIKE):
		return [RpgConst.PLAYER_SPEED_NORMAL, RpgConst.PLAYER_SPEED_FAST, RpgConst.PLAYER_SPEED_FASTEST][bike_frame_counter]
	if test_flags(RpgConst.PLAYER_AVATAR_FLAG_ACRO_BIKE):
		return RpgConst.PLAYER_SPEED_FASTER
	if test_flags(RpgConst.PLAYER_AVATAR_FLAG_SURFING | RpgConst.PLAYER_AVATAR_FLAG_DASH):
		return RpgConst.PLAYER_SPEED_FAST
	return RpgConst.PLAYER_SPEED_NORMAL


## BikeClearState
func bike_clear_state(new_dir_history: int, new_ab_history: int) -> void:
	acro_bike_state = RpgConst.ACRO_STATE_NORMAL
	new_dir_backup = RpgConst.DIR_NONE
	bike_frame_counter = 0
	bike_speed = RpgConst.PLAYER_SPEED_STANDING
	direction_history = new_dir_history
	ab_start_select_history = new_ab_history
	dir_timer_history.fill(0)
	ab_start_select_timer_history.fill(0)


## Bike_UpdateBikeCounterSpeed
func _bike_update_bike_counter_speed(counter: int) -> void:
	bike_frame_counter = counter
	bike_speed = bike_frame_counter + (bike_frame_counter >> 1)


## Bike_SetBikeStill
func _bike_set_bike_still() -> void:
	bike_frame_counter = 0
	bike_speed = RpgConst.PLAYER_SPEED_STANDING


## Bike_HandleBumpySlopeJump
func _bike_handle_bumpy_slope_jump() -> void:
	if test_flags(RpgConst.PLAYER_AVATAR_FLAG_ACRO_BIKE):
		if RpgMetatileBehavior.MetatileBehavior_IsBumpySlope(map.get_metatile_behavior_at(current_coords.x, current_coords.y)):
			acro_bike_state = RpgConst.ACRO_STATE_WHEELIE_STANDING
			# PlayerUseAcroBikeOnBumpySlope
			set_graphics_id(graphics_acro_bike)
			sprite.start_anim(RpgAnims.ACRO_WHEELIE_DIRECTION_ANIM_NUMS[movement_direction])
			sprite.seek_anim(1)


## IsPlayerNotUsingAcroBikeOnBumpySlope
func _is_not_using_acro_bike_on_bumpy_slope() -> bool:
	return not (test_flags(RpgConst.PLAYER_AVATAR_FLAG_ACRO_BIKE)
		and RpgMetatileBehavior.MetatileBehavior_IsBumpySlope(current_metatile_behavior))


## MovePlayerOnBike
func _move_on_bike(direction: int, new_keys: int, held_keys: int) -> void:
	if test_flags(RpgConst.PLAYER_AVATAR_FLAG_MACH_BIKE):
		_move_on_mach_bike(direction)
	else:
		_move_on_acro_bike(direction, new_keys, held_keys)


## MovePlayerOnMachBike / GetMachBikeTransition
func _move_on_mach_bike(dir_traveling: int) -> void:
	var direction := movement_direction
	var trans: int
	if dir_traveling == 0:
		dir_traveling = direction
		if bike_speed == RpgConst.PLAYER_SPEED_STANDING:
			running_state = RpgConst.NOT_MOVING
			trans = RpgConst.MACH_TRANS_FACE_DIRECTION
		else:
			running_state = RpgConst.MOVING
			trans = RpgConst.MACH_TRANS_START_MOVING
	elif dir_traveling != direction and running_state != RpgConst.MOVING:
		if bike_speed != RpgConst.PLAYER_SPEED_STANDING:
			dir_traveling = direction
			running_state = RpgConst.MOVING
			trans = RpgConst.MACH_TRANS_START_MOVING
		else:
			running_state = RpgConst.TURN_DIRECTION
			trans = RpgConst.MACH_TRANS_TURN_DIRECTION
	else:
		running_state = RpgConst.MOVING
		trans = RpgConst.MACH_TRANS_KEEP_MOVING
	match trans:
		RpgConst.MACH_TRANS_FACE_DIRECTION: _mach_face_direction(dir_traveling)
		RpgConst.MACH_TRANS_TURN_DIRECTION: _mach_turn_direction(dir_traveling)
		RpgConst.MACH_TRANS_KEEP_MOVING: _mach_try_speed_up(dir_traveling)
		RpgConst.MACH_TRANS_START_MOVING: _mach_try_slow_down(dir_traveling)


func _mach_face_direction(direction: int) -> void:
	player_face_direction(direction)
	_bike_set_bike_still()


func _mach_turn_direction(direction: int) -> void:
	if _can_bike_face_dir_on_metatile(direction, current_metatile_behavior):
		player_turn_in_place(direction)
		_bike_set_bike_still()
	else:
		_mach_face_direction(facing_direction)


## sMachBikeSpeedCallbacks
func _mach_speed_callback(direction: int) -> void:
	match bike_frame_counter:
		0: player_walk_normal(direction)
		1: player_walk_fast(direction)
		_: player_walk_faster(direction)


func _mach_try_speed_up(direction: int) -> void:
	if not _can_bike_face_dir_on_metatile(direction, current_metatile_behavior):
		if bike_speed != 0:
			_mach_try_slow_down(movement_direction)
		else:
			_mach_face_direction(movement_direction)
		return
	var collision := _get_bike_collision(direction)
	if collision > 0 and collision < RpgConst.COLLISION_VERTICAL_RAIL:
		if collision == RpgConst.COLLISION_LEDGE_JUMP:
			player_jump_ledge(direction)
		else:
			_bike_set_bike_still()
			if collision < RpgConst.COLLISION_STOP_SURFING or collision > RpgConst.COLLISION_ROTATING_GATE:
				player_on_bike_collide(direction)
	else:
		_mach_speed_callback(direction)
		bike_speed = bike_frame_counter + (bike_frame_counter >> 1)
		if bike_frame_counter < 2:
			bike_frame_counter += 1


func _mach_try_slow_down(direction: int) -> void:
	if bike_speed != RpgConst.PLAYER_SPEED_STANDING:
		bike_speed -= 1
		bike_frame_counter = bike_speed
	var collision := _get_bike_collision(direction)
	if collision > 0 and collision < RpgConst.COLLISION_VERTICAL_RAIL:
		if collision == RpgConst.COLLISION_LEDGE_JUMP:
			player_jump_ledge(direction)
		else:
			_bike_set_bike_still()
			if collision < RpgConst.COLLISION_STOP_SURFING or collision > RpgConst.COLLISION_ROTATING_GATE:
				player_on_bike_collide(direction)
	else:
		_mach_speed_callback(direction)


## MovePlayerOnAcroBike: el manejador de entrada del estado elige la transición.
func _move_on_acro_bike(new_direction: int, new_keys: int, held_keys: int) -> void:
	var r := _acro_check_input([new_direction], new_keys, held_keys)
	_acro_transition(r[0], r[1])


## CheckMovementInputAcroBike. `nd` es [newDirection] (puntero en C). Devuelve [trans, dir].
func _acro_check_input(nd: Array, new_keys: int, held_keys: int) -> Array:
	var trans: int
	match acro_bike_state:
		RpgConst.ACRO_STATE_NORMAL: trans = _acro_input_normal(nd, new_keys, held_keys)
		RpgConst.ACRO_STATE_TURNING: trans = _acro_input_turning(nd, new_keys, held_keys)
		RpgConst.ACRO_STATE_WHEELIE_STANDING: trans = _acro_input_wheelie_standing(nd, new_keys, held_keys)
		RpgConst.ACRO_STATE_BUNNY_HOP: trans = _acro_input_bunny_hop(nd, new_keys, held_keys)
		RpgConst.ACRO_STATE_WHEELIE_MOVING: trans = _acro_input_wheelie_moving(nd, new_keys, held_keys)
		RpgConst.ACRO_STATE_SIDE_JUMP:
			facing_direction_locked = false
			set_object_event_direction(facing_direction)
			acro_bike_state = RpgConst.ACRO_STATE_NORMAL
			return _acro_check_input(nd, new_keys, held_keys)
		_:
			acro_bike_state = RpgConst.ACRO_STATE_NORMAL
			return _acro_check_input(nd, new_keys, held_keys)
	if trans < 0:
		return [-trans - 1, nd[0]]
	return [trans, nd[0]]


## Las funciones que en C devuelven CheckMovementInputAcroBike(...) devuelven aquí -(t+1).
func _acro_recurse(nd: Array, new_keys: int, held_keys: int) -> int:
	var r := _acro_check_input(nd, new_keys, held_keys)
	nd[0] = r[1]
	return -r[0] - 1


func _acro_input_normal(nd: Array, new_keys: int, held_keys: int) -> int:
	var direction := movement_direction
	bike_frame_counter = 0
	if nd[0] == RpgConst.DIR_NONE:
		nd[0] = direction
		running_state = RpgConst.NOT_MOVING
		if new_keys & RpgInput.B:
			acro_bike_state = RpgConst.ACRO_STATE_WHEELIE_STANDING
			return RpgConst.ACRO_TRANS_NORMAL_TO_WHEELIE
		return RpgConst.ACRO_TRANS_FACE_DIRECTION
	if nd[0] == direction and (held_keys & RpgInput.B) and bike_speed == RpgConst.PLAYER_SPEED_STANDING:
		bike_speed += 1
		acro_bike_state = RpgConst.ACRO_STATE_WHEELIE_MOVING
		return RpgConst.ACRO_TRANS_WHEELIE_RISING_MOVING
	if nd[0] != direction and running_state != RpgConst.MOVING:
		acro_bike_state = RpgConst.ACRO_STATE_TURNING
		new_dir_backup = nd[0]
		running_state = RpgConst.NOT_MOVING
		return _acro_recurse(nd, new_keys, held_keys)
	running_state = RpgConst.MOVING
	return RpgConst.ACRO_TRANS_MOVING


func _acro_input_turning(nd: Array, _new_keys: int, _held_keys: int) -> int:
	nd[0] = new_dir_backup
	bike_frame_counter += 1
	if bike_frame_counter > 6:
		running_state = RpgConst.TURN_DIRECTION
		acro_bike_state = RpgConst.ACRO_STATE_NORMAL
		_bike_set_bike_still()
		return RpgConst.ACRO_TRANS_TURN_DIRECTION
	var direction := movement_direction
	if nd[0] == _acro_bike_get_jump_direction():
		_bike_set_bike_still()
		bike_speed = RpgConst.PLAYER_SPEED_NORMAL
		if nd[0] == get_opposite_direction(direction):
			acro_bike_state = RpgConst.ACRO_STATE_TURN_JUMP
			return RpgConst.ACRO_TRANS_TURN_JUMP
		running_state = RpgConst.MOVING
		acro_bike_state = RpgConst.ACRO_STATE_SIDE_JUMP
		return RpgConst.ACRO_TRANS_SIDE_JUMP
	nd[0] = direction
	return RpgConst.ACRO_TRANS_FACE_DIRECTION


func _acro_input_wheelie_standing(nd: Array, _new_keys: int, held_keys: int) -> int:
	var direction := movement_direction
	running_state = RpgConst.NOT_MOVING
	if held_keys & RpgInput.B:
		bike_frame_counter += 1
	else:
		bike_frame_counter = 0
		if not RpgMetatileBehavior.MetatileBehavior_IsBumpySlope(current_metatile_behavior):
			nd[0] = direction
			acro_bike_state = RpgConst.ACRO_STATE_NORMAL
			_bike_set_bike_still()
			return RpgConst.ACRO_TRANS_WHEELIE_TO_NORMAL
	if bike_frame_counter >= 40:
		nd[0] = direction
		acro_bike_state = RpgConst.ACRO_STATE_BUNNY_HOP
		_bike_set_bike_still()
		return RpgConst.ACRO_TRANS_WHEELIE_HOPPING_STANDING
	if nd[0] == direction:
		running_state = RpgConst.MOVING
		acro_bike_state = RpgConst.ACRO_STATE_WHEELIE_MOVING
		_bike_set_bike_still()
		return RpgConst.ACRO_TRANS_WHEELIE_MOVING
	if nd[0] == 0:
		nd[0] = direction
		return RpgConst.ACRO_TRANS_WHEELIE_IDLE
	running_state = RpgConst.TURN_DIRECTION
	return RpgConst.ACRO_TRANS_WHEELIE_IDLE


func _acro_input_bunny_hop(nd: Array, new_keys: int, held_keys: int) -> int:
	var direction := movement_direction
	if not (held_keys & RpgInput.B):
		_bike_set_bike_still()
		if RpgMetatileBehavior.MetatileBehavior_IsBumpySlope(current_metatile_behavior):
			acro_bike_state = RpgConst.ACRO_STATE_WHEELIE_STANDING
			return _acro_recurse(nd, new_keys, held_keys)
		nd[0] = direction
		running_state = RpgConst.NOT_MOVING
		acro_bike_state = RpgConst.ACRO_STATE_NORMAL
		return RpgConst.ACRO_TRANS_WHEELIE_TO_NORMAL
	if nd[0] == RpgConst.DIR_NONE:
		nd[0] = direction
		running_state = RpgConst.NOT_MOVING
		return RpgConst.ACRO_TRANS_WHEELIE_HOPPING_STANDING
	if nd[0] != direction and running_state != RpgConst.MOVING:
		running_state = RpgConst.TURN_DIRECTION
		return RpgConst.ACRO_TRANS_WHEELIE_HOPPING_STANDING
	running_state = RpgConst.MOVING
	return RpgConst.ACRO_TRANS_WHEELIE_HOPPING_MOVING


func _acro_input_wheelie_moving(nd: Array, new_keys: int, held_keys: int) -> int:
	var direction := facing_direction
	if not (held_keys & RpgInput.B):
		_bike_set_bike_still()
		if not RpgMetatileBehavior.MetatileBehavior_IsBumpySlope(current_metatile_behavior):
			acro_bike_state = RpgConst.ACRO_STATE_NORMAL
			if nd[0] == RpgConst.DIR_NONE:
				nd[0] = direction
				running_state = RpgConst.NOT_MOVING
				return RpgConst.ACRO_TRANS_WHEELIE_TO_NORMAL
			if nd[0] != direction and running_state != RpgConst.MOVING:
				running_state = RpgConst.NOT_MOVING
				return RpgConst.ACRO_TRANS_WHEELIE_TO_NORMAL
			running_state = RpgConst.MOVING
			return RpgConst.ACRO_TRANS_WHEELIE_LOWERING_MOVING
		acro_bike_state = RpgConst.ACRO_STATE_WHEELIE_STANDING
		return _acro_recurse(nd, new_keys, held_keys)
	if nd[0] == RpgConst.DIR_NONE:
		nd[0] = direction
		acro_bike_state = RpgConst.ACRO_STATE_WHEELIE_STANDING
		running_state = RpgConst.NOT_MOVING
		_bike_set_bike_still()
		return RpgConst.ACRO_TRANS_WHEELIE_IDLE
	if direction != nd[0] and running_state != RpgConst.MOVING:
		running_state = RpgConst.NOT_MOVING
		return RpgConst.ACRO_TRANS_WHEELIE_IDLE
	running_state = RpgConst.MOVING
	return RpgConst.ACRO_TRANS_WHEELIE_MOVING


## sAcroBikeTransitions
func _acro_transition(trans: int, direction: int) -> void:
	match trans:
		RpgConst.ACRO_TRANS_FACE_DIRECTION:
			player_face_direction(direction)
		RpgConst.ACRO_TRANS_TURN_DIRECTION:
			if not _can_bike_face_dir_on_metatile(direction, current_metatile_behavior):
				direction = movement_direction
			player_face_direction(direction)
		RpgConst.ACRO_TRANS_MOVING:
			if not _can_bike_face_dir_on_metatile(direction, current_metatile_behavior):
				player_face_direction(movement_direction)
				return
			var collision := _get_bike_collision(direction)
			if collision > 0 and collision < RpgConst.COLLISION_VERTICAL_RAIL:
				if collision == RpgConst.COLLISION_LEDGE_JUMP:
					player_jump_ledge(direction)
				elif collision < RpgConst.COLLISION_STOP_SURFING or collision > RpgConst.COLLISION_ROTATING_GATE:
					player_on_bike_collide(direction)
			else:
				player_ride_water_current(direction)
		RpgConst.ACRO_TRANS_NORMAL_TO_WHEELIE:
			if not _can_bike_face_dir_on_metatile(direction, current_metatile_behavior):
				direction = movement_direction
			player_start_wheelie(direction)
		RpgConst.ACRO_TRANS_WHEELIE_TO_NORMAL:
			if not _can_bike_face_dir_on_metatile(direction, current_metatile_behavior):
				direction = movement_direction
			player_end_wheelie(direction)
		RpgConst.ACRO_TRANS_WHEELIE_IDLE:
			if not _can_bike_face_dir_on_metatile(direction, current_metatile_behavior):
				direction = movement_direction
			player_idle_wheelie(direction)
		RpgConst.ACRO_TRANS_WHEELIE_HOPPING_STANDING:
			_acro_wheelie_hopping_standing(direction)
		RpgConst.ACRO_TRANS_WHEELIE_HOPPING_MOVING:
			if not _can_bike_face_dir_on_metatile(direction, current_metatile_behavior):
				_acro_wheelie_hopping_standing(movement_direction)
				return
			var collision := _get_bike_collision(direction)
			if collision != 0 and collision != RpgConst.COLLISION_WHEELIE_HOP:
				if collision == RpgConst.COLLISION_LEDGE_JUMP:
					player_ledge_hopping_wheelie(direction)
					return
				if collision >= RpgConst.COLLISION_STOP_SURFING and collision <= RpgConst.COLLISION_ROTATING_GATE:
					return
				if collision < RpgConst.COLLISION_VERTICAL_RAIL:
					_acro_wheelie_hopping_standing(direction)
					return
			player_moving_hopping_wheelie(direction)
		RpgConst.ACRO_TRANS_SIDE_JUMP:
			var collision := _get_bike_collision(direction)
			if collision != 0:
				if collision == RpgConst.COLLISION_PUSHED_BOULDER:
					return
				if collision < RpgConst.COLLISION_ISOLATED_VERTICAL_RAIL or not _will_player_collide_with_collision(collision, direction):
					_acro_transition(RpgConst.ACRO_TRANS_TURN_DIRECTION, direction)
					return
			play_se(&"bike_hop")
			facing_direction_locked = true
			player_set_anim_id(get_jump_movement_action(direction), RpgConst.COPY_MOVE_WALK)
		RpgConst.ACRO_TRANS_TURN_JUMP:
			player_acro_turn_jump(direction)
		RpgConst.ACRO_TRANS_WHEELIE_MOVING:
			if not _can_bike_face_dir_on_metatile(direction, current_metatile_behavior):
				player_idle_wheelie(movement_direction)
				return
			var collision := _get_bike_collision(direction)
			if collision > 0 and collision < RpgConst.COLLISION_VERTICAL_RAIL:
				if collision == RpgConst.COLLISION_LEDGE_JUMP:
					player_ledge_hopping_wheelie(direction)
				elif collision == RpgConst.COLLISION_WHEELIE_HOP:
					player_idle_wheelie(direction)
				elif collision < RpgConst.COLLISION_STOP_SURFING:
					if RpgMetatileBehavior.MetatileBehavior_IsBumpySlope(current_metatile_behavior):
						player_idle_wheelie(direction)
					else:
						player_wheelie_in_place(direction)
				return
			player_wheelie_move(direction)
			running_state = RpgConst.MOVING
		RpgConst.ACRO_TRANS_WHEELIE_RISING_MOVING:
			if not _can_bike_face_dir_on_metatile(direction, current_metatile_behavior):
				player_start_wheelie(movement_direction)
				return
			var collision := _get_bike_collision(direction)
			if collision > 0 and collision < RpgConst.COLLISION_VERTICAL_RAIL:
				if collision == RpgConst.COLLISION_LEDGE_JUMP:
					player_ledge_hopping_wheelie(direction)
				elif collision == RpgConst.COLLISION_WHEELIE_HOP:
					player_idle_wheelie(direction)
				elif collision < RpgConst.COLLISION_STOP_SURFING:
					if RpgMetatileBehavior.MetatileBehavior_IsBumpySlope(current_metatile_behavior):
						player_idle_wheelie(direction)
					else:
						player_wheelie_in_place(direction)
				return
			player_pop_wheelie_while_moving(direction)
			running_state = RpgConst.MOVING
		RpgConst.ACRO_TRANS_WHEELIE_LOWERING_MOVING:
			if not _can_bike_face_dir_on_metatile(direction, current_metatile_behavior):
				player_end_wheelie(movement_direction)
				return
			var collision := _get_bike_collision(direction)
			if collision > 0 and collision < RpgConst.COLLISION_VERTICAL_RAIL:
				if collision == RpgConst.COLLISION_LEDGE_JUMP:
					player_jump_ledge(direction)
				elif collision < RpgConst.COLLISION_STOP_SURFING or collision > RpgConst.COLLISION_ROTATING_GATE:
					player_end_wheelie(direction)
				return
			player_end_wheelie_while_moving(direction)


func _acro_wheelie_hopping_standing(direction: int) -> void:
	if not _can_bike_face_dir_on_metatile(direction, current_metatile_behavior):
		direction = movement_direction
	player_standing_hopping_wheelie(direction)


## Bike_TryAcroBikeHistoryUpdate / AcroBike_TryHistoryUpdate
func _bike_try_acro_bike_history_update(_new_keys: int, held_keys: int) -> void:
	if not test_flags(RpgConst.PLAYER_AVATAR_FLAG_ACRO_BIKE):
		return
	var direction := RpgInput.dpad_to_direction(held_keys)
	if direction == (direction_history & 0xF):
		if dir_timer_history[0] < 0xFF:
			dir_timer_history[0] += 1
	else:
		direction_history = ((direction_history << 4) | (direction & 0xF)) & 0xFFFFFFFF
		for i in range(7, 0, -1):
			dir_timer_history[i] = dir_timer_history[i - 1]
		dir_timer_history[0] = 1
		bike_speed = RpgConst.PLAYER_SPEED_STANDING
	var buttons := held_keys & (RpgInput.A | RpgInput.B | RpgInput.SELECT | RpgInput.START)
	if buttons == (ab_start_select_history & 0xF):
		if ab_start_select_timer_history[0] < 0xFF:
			ab_start_select_timer_history[0] += 1
	else:
		ab_start_select_history = ((ab_start_select_history << 4) | (buttons & 0xF)) & 0xFFFFFFFF
		for i in range(7, 0, -1):
			ab_start_select_timer_history[i] = ab_start_select_timer_history[i - 1]
		ab_start_select_timer_history[0] = 1
		bike_speed = RpgConst.PLAYER_SPEED_STANDING


## AcroBike_GetJumpDirection (sAcroBikeTricksList: dirección + B dentro de 4 fotogramas)
func _acro_bike_get_jump_direction() -> int:
	for d in [RpgConst.DIR_SOUTH, RpgConst.DIR_NORTH, RpgConst.DIR_WEST, RpgConst.DIR_EAST]:
		if (direction_history & 0xF) == d and (ab_start_select_history & 0xF) == RpgInput.B \
				and dir_timer_history[0] <= 4 and ab_start_select_timer_history[0] <= 4:
			return d
	return 0


## GetBikeCollision / GetBikeCollisionAt
func _get_bike_collision(direction: int) -> int:
	var dest := current_coords + ObjectEvent.dir_vector(direction)
	var behavior := map.get_metatile_behavior_at(dest.x, dest.y)
	var collision := check_for_object_event_collision(dest.x, dest.y, direction, behavior)
	if collision > RpgConst.COLLISION_OBJECT_EVENT:
		return collision
	if collision == RpgConst.COLLISION_NONE and _is_running_disallowed_by_metatile(behavior):
		collision = RpgConst.COLLISION_IMPASSABLE
	return collision


## CanBikeFaceDirOnMetatile
func _can_bike_face_dir_on_metatile(direction: int, tile: int) -> bool:
	var MB := RpgMetatileBehavior
	if direction == RpgConst.DIR_EAST or direction == RpgConst.DIR_WEST:
		if MB.MetatileBehavior_IsIsolatedVerticalRail(tile) or MB.MetatileBehavior_IsVerticalRail(tile):
			return false
	else:
		if MB.MetatileBehavior_IsIsolatedHorizontalRail(tile) or MB.MetatileBehavior_IsHorizontalRail(tile):
			return false
	return true


## WillPlayerCollideWithCollision
func _will_player_collide_with_collision(collision: int, direction: int) -> bool:
	if direction == RpgConst.DIR_NORTH or direction == RpgConst.DIR_SOUTH:
		if collision == RpgConst.COLLISION_ISOLATED_VERTICAL_RAIL or collision == RpgConst.COLLISION_VERTICAL_RAIL:
			return false
	elif collision == RpgConst.COLLISION_ISOLATED_HORIZONTAL_RAIL or collision == RpgConst.COLLISION_HORIZONTAL_RAIL:
		return false
	return true
