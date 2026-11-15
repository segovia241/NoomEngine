class_name RpgMetatileBehavior
extends RefCounted
## Port de pokeemerald/src/metatile_behavior.c (MetatileBehavior_*): qué hace cada
## comportamiento de metatile (agua surfeable, salientes, bloqueos por dirección, carriles...).
## GENERADO por tools/rpg/gen_metatile_behavior.py; no editar a mano.

const TILE_FLAG_HAS_ENCOUNTERS := 1
const TILE_FLAG_SURFABLE := 2
const TILE_FLAG_UNUSED := 4

static var sTileBitAttributes: PackedByteArray = _tile_bit_attributes()

static func _tile_bit_attributes() -> PackedByteArray:
	var a := PackedByteArray()
	a.resize(256)
	a[RpgConst.MB_NORMAL] = 4
	a[RpgConst.MB_TALL_GRASS] = 5
	a[RpgConst.MB_LONG_GRASS] = 5
	a[RpgConst.MB_UNUSED_05] = 1
	a[RpgConst.MB_DEEP_SAND] = 5
	a[RpgConst.MB_SHORT_GRASS] = 4
	a[RpgConst.MB_CAVE] = 5
	a[RpgConst.MB_LONG_GRASS_SOUTH_EDGE] = 4
	a[RpgConst.MB_NO_RUNNING] = 4
	a[RpgConst.MB_INDOOR_ENCOUNTER] = 5
	a[RpgConst.MB_MOUNTAIN_TOP] = 4
	a[RpgConst.MB_BATTLE_PYRAMID_WARP] = 4
	a[RpgConst.MB_MOSSDEEP_GYM_WARP] = 4
	a[RpgConst.MB_MT_PYRE_HOLE] = 4
	a[RpgConst.MB_POND_WATER] = 7
	a[RpgConst.MB_INTERIOR_DEEP_WATER] = 7
	a[RpgConst.MB_DEEP_WATER] = 7
	a[RpgConst.MB_WATERFALL] = 6
	a[RpgConst.MB_SOOTOPOLIS_DEEP_WATER] = 6
	a[RpgConst.MB_OCEAN_WATER] = 7
	a[RpgConst.MB_PUDDLE] = 4
	a[RpgConst.MB_SHALLOW_WATER] = 4
	a[RpgConst.MB_NO_SURFACING] = 6
	a[RpgConst.MB_STAIRS_OUTSIDE_ABANDONED_SHIP] = 4
	a[RpgConst.MB_SHOAL_CAVE_ENTRANCE] = 4
	a[RpgConst.MB_ICE] = 4
	a[RpgConst.MB_SAND] = 4
	a[RpgConst.MB_SEAWEED] = 7
	a[RpgConst.MB_UNUSED_23] = 4
	a[RpgConst.MB_ASHGRASS] = 5
	a[RpgConst.MB_FOOTPRINTS] = 5
	a[RpgConst.MB_THIN_ICE] = 4
	a[RpgConst.MB_CRACKED_ICE] = 4
	a[RpgConst.MB_HOT_SPRINGS] = 4
	a[RpgConst.MB_LAVARIDGE_GYM_B1F_WARP] = 4
	a[RpgConst.MB_SEAWEED_NO_SURFACING] = 7
	a[RpgConst.MB_REFLECTION_UNDER_BRIDGE] = 4
	a[RpgConst.MB_IMPASSABLE_EAST] = 4
	a[RpgConst.MB_IMPASSABLE_WEST] = 4
	a[RpgConst.MB_IMPASSABLE_NORTH] = 4
	a[RpgConst.MB_IMPASSABLE_SOUTH] = 4
	a[RpgConst.MB_IMPASSABLE_NORTHEAST] = 4
	a[RpgConst.MB_IMPASSABLE_NORTHWEST] = 4
	a[RpgConst.MB_IMPASSABLE_SOUTHEAST] = 4
	a[RpgConst.MB_IMPASSABLE_SOUTHWEST] = 4
	a[RpgConst.MB_JUMP_NORTHEAST] = 4
	a[RpgConst.MB_JUMP_NORTHWEST] = 4
	a[RpgConst.MB_JUMP_SOUTHEAST] = 4
	a[RpgConst.MB_JUMP_SOUTHWEST] = 4
	a[RpgConst.MB_WALK_EAST] = 4
	a[RpgConst.MB_WALK_WEST] = 4
	a[RpgConst.MB_WALK_NORTH] = 4
	a[RpgConst.MB_WALK_SOUTH] = 4
	a[RpgConst.MB_SLIDE_EAST] = 4
	a[RpgConst.MB_SLIDE_WEST] = 4
	a[RpgConst.MB_SLIDE_NORTH] = 4
	a[RpgConst.MB_SLIDE_SOUTH] = 4
	a[RpgConst.MB_TRICK_HOUSE_PUZZLE_8_FLOOR] = 4
	a[RpgConst.MB_UNUSED_49] = 4
	a[RpgConst.MB_UNUSED_4A] = 4
	a[RpgConst.MB_EASTWARD_CURRENT] = 6
	a[RpgConst.MB_WESTWARD_CURRENT] = 6
	a[RpgConst.MB_NORTHWARD_CURRENT] = 6
	a[RpgConst.MB_SOUTHWARD_CURRENT] = 6
	a[RpgConst.MB_NON_ANIMATED_DOOR] = 4
	a[RpgConst.MB_LADDER] = 4
	a[RpgConst.MB_EAST_ARROW_WARP] = 4
	a[RpgConst.MB_WEST_ARROW_WARP] = 4
	a[RpgConst.MB_NORTH_ARROW_WARP] = 4
	a[RpgConst.MB_SOUTH_ARROW_WARP] = 4
	a[RpgConst.MB_CRACKED_FLOOR_HOLE] = 4
	a[RpgConst.MB_AQUA_HIDEOUT_WARP] = 4
	a[RpgConst.MB_LAVARIDGE_GYM_1F_WARP] = 4
	a[RpgConst.MB_ANIMATED_DOOR] = 4
	a[RpgConst.MB_UP_ESCALATOR] = 4
	a[RpgConst.MB_DOWN_ESCALATOR] = 4
	a[RpgConst.MB_WATER_DOOR] = 6
	a[RpgConst.MB_WATER_SOUTH_ARROW_WARP] = 6
	a[RpgConst.MB_DEEP_SOUTH_WARP] = 4
	a[RpgConst.MB_UNUSED_6F] = 6
	a[RpgConst.MB_BRIDGE_OVER_POND_LOW] = 4
	a[RpgConst.MB_BRIDGE_OVER_POND_MED] = 4
	a[RpgConst.MB_BRIDGE_OVER_POND_HIGH] = 4
	a[RpgConst.MB_PACIFIDLOG_VERTICAL_LOG_TOP] = 4
	a[RpgConst.MB_PACIFIDLOG_VERTICAL_LOG_BOTTOM] = 4
	a[RpgConst.MB_PACIFIDLOG_HORIZONTAL_LOG_LEFT] = 4
	a[RpgConst.MB_PACIFIDLOG_HORIZONTAL_LOG_RIGHT] = 4
	a[RpgConst.MB_FORTREE_BRIDGE] = 4
	a[RpgConst.MB_BRIDGE_OVER_POND_MED_EDGE_1] = 4
	a[RpgConst.MB_BRIDGE_OVER_POND_MED_EDGE_2] = 4
	a[RpgConst.MB_BRIDGE_OVER_POND_HIGH_EDGE_1] = 4
	a[RpgConst.MB_BRIDGE_OVER_POND_HIGH_EDGE_2] = 4
	a[RpgConst.MB_UNUSED_BRIDGE] = 4
	a[RpgConst.MB_BIKE_BRIDGE_OVER_BARRIER] = 4
	a[RpgConst.MB_SECRET_BASE_SCENERY] = 4
	a[RpgConst.MB_SECRET_BASE_TRAINER_SPOT] = 4
	a[RpgConst.MB_HOLDS_SMALL_DECORATION] = 4
	a[RpgConst.MB_SECRET_BASE_BALLOON] = 4
	a[RpgConst.MB_SECRET_BASE_IMPASSABLE] = 4
	a[RpgConst.MB_SECRET_BASE_GLITTER_MAT] = 4
	a[RpgConst.MB_SECRET_BASE_JUMP_MAT] = 4
	a[RpgConst.MB_SECRET_BASE_SPIN_MAT] = 4
	a[RpgConst.MB_SECRET_BASE_SOUND_MAT] = 4
	a[RpgConst.MB_SECRET_BASE_BREAKABLE_DOOR] = 4
	a[RpgConst.MB_IMPASSABLE_SOUTH_AND_NORTH] = 4
	a[RpgConst.MB_IMPASSABLE_WEST_AND_EAST] = 4
	a[RpgConst.MB_SECRET_BASE_HOLE] = 4
	a[RpgConst.MB_HOLDS_LARGE_DECORATION] = 4
	a[RpgConst.MB_SECRET_BASE_TV_SHIELD] = 4
	a[RpgConst.MB_PLAYER_ROOM_PC_ON] = 4
	a[RpgConst.MB_MUDDY_SLOPE] = 4
	a[RpgConst.MB_BUMPY_SLOPE] = 4
	a[RpgConst.MB_CRACKED_FLOOR] = 4
	a[RpgConst.MB_ISOLATED_VERTICAL_RAIL] = 4
	a[RpgConst.MB_ISOLATED_HORIZONTAL_RAIL] = 4
	a[RpgConst.MB_VERTICAL_RAIL] = 4
	a[RpgConst.MB_HORIZONTAL_RAIL] = 4
	return a

static func MetatileBehavior_IsATile(metatileBehavior: int) -> bool:
	return true


static func MetatileBehavior_IsEncounterTile(metatileBehavior: int) -> bool:
	if (sTileBitAttributes[metatileBehavior] & TILE_FLAG_HAS_ENCOUNTERS):
		return true
	else:
		return false


static func MetatileBehavior_IsJumpEast(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_JUMP_EAST:
		return true
	else:
		return false


static func MetatileBehavior_IsJumpWest(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_JUMP_WEST:
		return true
	else:
		return false


static func MetatileBehavior_IsJumpNorth(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_JUMP_NORTH:
		return true
	else:
		return false


static func MetatileBehavior_IsJumpSouth(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_JUMP_SOUTH:
		return true
	else:
		return false


static func MetatileBehavior_IsPokeGrass(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_TALL_GRASS or metatileBehavior == RpgConst.MB_LONG_GRASS:
		return true
	else:
		return false


static func MetatileBehavior_IsSandOrDeepSand(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SAND or metatileBehavior == RpgConst.MB_DEEP_SAND:
		return true
	else:
		return false


static func MetatileBehavior_IsDeepSand(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_DEEP_SAND:
		return true
	else:
		return false


static func MetatileBehavior_IsReflective(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_POND_WATER or metatileBehavior == RpgConst.MB_PUDDLE or metatileBehavior == RpgConst.MB_UNUSED_SOOTOPOLIS_DEEP_WATER_2 or metatileBehavior == RpgConst.MB_ICE or metatileBehavior == RpgConst.MB_SOOTOPOLIS_DEEP_WATER or metatileBehavior == RpgConst.MB_REFLECTION_UNDER_BRIDGE:
		return true
	else:
		return false


static func MetatileBehavior_IsIce(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_ICE:
		return true
	else:
		return false


static func MetatileBehavior_IsWarpDoor(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_ANIMATED_DOOR:
		return true
	else:
		return false


static func MetatileBehavior_IsDoor(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_PETALBURG_GYM_DOOR or metatileBehavior == RpgConst.MB_ANIMATED_DOOR:
		return true
	else:
		return false


static func MetatileBehavior_IsEscalator(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_UP_ESCALATOR or metatileBehavior == RpgConst.MB_DOWN_ESCALATOR:
		return true
	else:
		return false


static func Unref_MetatileBehavior_IsUnused04(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_UNUSED_04:
		return true
	else:
		return false


static func MetatileBehavior_IsLadder(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_LADDER:
		return true
	else:
		return false


static func MetatileBehavior_IsNonAnimDoor(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_NON_ANIMATED_DOOR or metatileBehavior == RpgConst.MB_WATER_DOOR or metatileBehavior == RpgConst.MB_DEEP_SOUTH_WARP:
		return true
	else:
		return false


static func MetatileBehavior_IsDeepSouthWarp(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_DEEP_SOUTH_WARP:
		return true
	else:
		return false


static func MetatileBehavior_IsSurfableWaterOrUnderwater(metatileBehavior: int) -> bool:
	if (sTileBitAttributes[metatileBehavior] & TILE_FLAG_SURFABLE):
		return true
	else:
		return false


static func MetatileBehavior_IsEastArrowWarp(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_EAST_ARROW_WARP:
		return true
	else:
		return false


static func MetatileBehavior_IsWestArrowWarp(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_WEST_ARROW_WARP:
		return true
	else:
		return false


static func MetatileBehavior_IsNorthArrowWarp(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_NORTH_ARROW_WARP or metatileBehavior == RpgConst.MB_STAIRS_OUTSIDE_ABANDONED_SHIP:
		return true
	else:
		return false


static func MetatileBehavior_IsSouthArrowWarp(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SOUTH_ARROW_WARP or metatileBehavior == RpgConst.MB_WATER_SOUTH_ARROW_WARP or metatileBehavior == RpgConst.MB_SHOAL_CAVE_ENTRANCE:
		return true
	else:
		return false


static func Unref_MetatileBehavior_IsArrowWarp(metatileBehavior: int) -> bool:
	var isArrowWarp = false
	if MetatileBehavior_IsEastArrowWarp(metatileBehavior) or MetatileBehavior_IsWestArrowWarp(metatileBehavior) or MetatileBehavior_IsNorthArrowWarp(metatileBehavior) or MetatileBehavior_IsSouthArrowWarp(metatileBehavior):
		isArrowWarp = true
	return isArrowWarp


static func MetatileBehavior_IsForcedMovementTile(metatileBehavior: int) -> bool:
	if (metatileBehavior >= RpgConst.MB_WALK_EAST and metatileBehavior <= RpgConst.MB_TRICK_HOUSE_PUZZLE_8_FLOOR) or (metatileBehavior >= RpgConst.MB_EASTWARD_CURRENT and metatileBehavior <= RpgConst.MB_SOUTHWARD_CURRENT) or metatileBehavior == RpgConst.MB_MUDDY_SLOPE or metatileBehavior == RpgConst.MB_CRACKED_FLOOR or metatileBehavior == RpgConst.MB_WATERFALL or metatileBehavior == RpgConst.MB_ICE or metatileBehavior == RpgConst.MB_SECRET_BASE_JUMP_MAT or metatileBehavior == RpgConst.MB_SECRET_BASE_SPIN_MAT:
		return true
	else:
		return false


static func MetatileBehavior_IsIce_2(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_ICE:
		return true
	else:
		return false


static func MetatileBehavior_IsTrickHouseSlipperyFloor(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_TRICK_HOUSE_PUZZLE_8_FLOOR:
		return true
	else:
		return false


static func Unref_MetatileBehavior_IsUnused05(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_UNUSED_05:
		return true
	else:
		return false


static func MetatileBehavior_IsWalkNorth(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_WALK_NORTH:
		return true
	else:
		return false


static func MetatileBehavior_IsWalkSouth(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_WALK_SOUTH:
		return true
	else:
		return false


static func MetatileBehavior_IsWalkWest(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_WALK_WEST:
		return true
	else:
		return false


static func MetatileBehavior_IsWalkEast(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_WALK_EAST:
		return true
	else:
		return false


static func MetatileBehavior_IsNorthwardCurrent(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_NORTHWARD_CURRENT:
		return true
	else:
		return false


static func MetatileBehavior_IsSouthwardCurrent(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SOUTHWARD_CURRENT:
		return true
	else:
		return false


static func MetatileBehavior_IsWestwardCurrent(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_WESTWARD_CURRENT:
		return true
	else:
		return false


static func MetatileBehavior_IsEastwardCurrent(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_EASTWARD_CURRENT:
		return true
	else:
		return false


static func MetatileBehavior_IsSlideNorth(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SLIDE_NORTH:
		return true
	else:
		return false


static func MetatileBehavior_IsSlideSouth(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SLIDE_SOUTH:
		return true
	else:
		return false


static func MetatileBehavior_IsSlideWest(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SLIDE_WEST:
		return true
	else:
		return false


static func MetatileBehavior_IsSlideEast(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SLIDE_EAST:
		return true
	else:
		return false


static func MetatileBehavior_IsCounter(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_COUNTER:
		return true
	else:
		return false


static func MetatileBehavior_IsPC(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_PC:
		return true
	else:
		return false


static func MetatileBehavior_IsCableBoxResults1(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_CABLE_BOX_RESULTS_1:
		return true
	else:
		return false


static func MetatileBehavior_IsOpenSecretBaseDoor(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SECRET_BASE_SPOT_RED_CAVE_OPEN or metatileBehavior == RpgConst.MB_SECRET_BASE_SPOT_BROWN_CAVE_OPEN or metatileBehavior == RpgConst.MB_SECRET_BASE_SPOT_YELLOW_CAVE_OPEN or metatileBehavior == RpgConst.MB_SECRET_BASE_SPOT_TREE_LEFT_OPEN or metatileBehavior == RpgConst.MB_SECRET_BASE_SPOT_SHRUB_OPEN or metatileBehavior == RpgConst.MB_SECRET_BASE_SPOT_BLUE_CAVE_OPEN or metatileBehavior == RpgConst.MB_SECRET_BASE_SPOT_TREE_RIGHT_OPEN:
		return true
	else:
		return false


static func MetatileBehavior_IsSecretBaseCave(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SECRET_BASE_SPOT_RED_CAVE or metatileBehavior == RpgConst.MB_SECRET_BASE_SPOT_BROWN_CAVE or metatileBehavior == RpgConst.MB_SECRET_BASE_SPOT_YELLOW_CAVE or metatileBehavior == RpgConst.MB_SECRET_BASE_SPOT_BLUE_CAVE:
		return true
	else:
		return false


static func MetatileBehavior_IsSecretBaseTree(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SECRET_BASE_SPOT_TREE_LEFT or metatileBehavior == RpgConst.MB_SECRET_BASE_SPOT_TREE_RIGHT:
		return true
	else:
		return false


static func MetatileBehavior_IsSecretBaseShrub(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SECRET_BASE_SPOT_SHRUB:
		return true
	else:
		return false


static func MetatileBehavior_IsSecretBasePC(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SECRET_BASE_PC:
		return true
	else:
		return false


static func MetatileBehavior_IsRecordMixingSecretBasePC(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SECRET_BASE_REGISTER_PC:
		return true
	else:
		return false


static func MetatileBehavior_IsSecretBaseScenery1(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SECRET_BASE_SCENERY:
		return true
	else:
		return false


static func MetatileBehavior_IsSecretBaseTrainerSpot(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SECRET_BASE_TRAINER_SPOT:
		return true
	else:
		return false


static func MetatileBehavior_IsSecretBaseImpassable(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SECRET_BASE_IMPASSABLE:
		return true
	else:
		return false


static func MetatileBehavior_IsSecretBaseDecorationBase(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SECRET_BASE_DECORATION_BASE:
		return true
	else:
		return false


static func MetatileBehavior_IsSecretBasePoster(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SECRET_BASE_POSTER:
		return true
	else:
		return false


static func MetatileBehavior_IsNormal(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_NORMAL:
		return true
	else:
		return false


static func MetatileBehavior_IsSecretBaseNorthWall(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SECRET_BASE_NORTH_WALL:
		return true
	else:
		return false


static func MetatileBehavior_IsSecretBaseScenery2(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SECRET_BASE_SCENERY:
		return true
	else:
		return false


static func MetatileBehavior_HoldsSmallDecoration(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_HOLDS_SMALL_DECORATION:
		return true
	else:
		return false


static func MetatileBehavior_HoldsLargeDecoration(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_HOLDS_LARGE_DECORATION:
		return true
	else:
		return false


static func MetatileBehavior_IsSecretBaseHole(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SECRET_BASE_HOLE:
		return true
	else:
		return false


static func MetatileBehavior_IsSecretBaseBalloon(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SECRET_BASE_BALLOON:
		return true
	else:
		return false


static func MetatileBehavior_IsSecretBaseBreakableDoor(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SECRET_BASE_BREAKABLE_DOOR:
		return true
	else:
		return false


static func MetatileBehavior_IsSecretBaseSoundMat(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SECRET_BASE_SOUND_MAT:
		return true
	else:
		return false


static func MetatileBehavior_IsSecretBaseGlitterMat(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SECRET_BASE_GLITTER_MAT:
		return true
	else:
		return false


static func MetatileBehavior_IsSecretBaseSandOrnament(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SECRET_BASE_SAND_ORNAMENT:
		return true
	else:
		return false


static func MetatileBehavior_IsSecretBaseShieldOrToyTV(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SECRET_BASE_TV_SHIELD:
		return true
	else:
		return false


static func MetatileBehavior_IsPlayerRoomPCOn(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_PLAYER_ROOM_PC_ON:
		return true
	else:
		return false


static func MetatileBehavior_HasRipples(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_POND_WATER or metatileBehavior == RpgConst.MB_PUDDLE or metatileBehavior == RpgConst.MB_SOOTOPOLIS_DEEP_WATER:
		return true
	else:
		return false


static func MetatileBehavior_IsPuddle(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_PUDDLE:
		return true
	else:
		return false


static func MetatileBehavior_IsTallGrass(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_TALL_GRASS:
		return true
	else:
		return false


static func MetatileBehavior_IsLongGrass(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_LONG_GRASS:
		return true
	else:
		return false


static func MetatileBehavior_IsBerryTreeSoil(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_BERRY_TREE_SOIL:
		return true
	else:
		return false


static func MetatileBehavior_IsAshGrass(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_ASHGRASS:
		return true
	else:
		return false


static func MetatileBehavior_IsFootprints(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_FOOTPRINTS:
		return true
	else:
		return false


static func MetatileBehavior_IsBridgeOverWater(metatileBehavior: int) -> bool:
	if (metatileBehavior == RpgConst.MB_BRIDGE_OVER_OCEAN or metatileBehavior == RpgConst.MB_BRIDGE_OVER_POND_LOW or metatileBehavior == RpgConst.MB_BRIDGE_OVER_POND_MED or metatileBehavior == RpgConst.MB_BRIDGE_OVER_POND_HIGH) or (metatileBehavior == RpgConst.MB_BRIDGE_OVER_POND_HIGH_EDGE_1 or metatileBehavior == RpgConst.MB_BRIDGE_OVER_POND_HIGH_EDGE_2 or metatileBehavior == RpgConst.MB_UNUSED_BRIDGE or metatileBehavior == RpgConst.MB_BIKE_BRIDGE_OVER_BARRIER):
		return true
	else:
		return false


static func MetatileBehavior_GetBridgeType(metatileBehavior: int) -> int:
	if metatileBehavior >= RpgConst.MB_BRIDGE_OVER_OCEAN and metatileBehavior <= RpgConst.MB_BRIDGE_OVER_POND_HIGH:
		return metatileBehavior - RpgConst.MB_BRIDGE_OVER_OCEAN
	if metatileBehavior >= RpgConst.MB_BRIDGE_OVER_POND_MED_EDGE_1 and metatileBehavior <= RpgConst.MB_BRIDGE_OVER_POND_MED_EDGE_2:
		return RpgConst.BRIDGE_TYPE_POND_MED
	if metatileBehavior >= RpgConst.MB_BRIDGE_OVER_POND_HIGH_EDGE_1 and metatileBehavior <= RpgConst.MB_BRIDGE_OVER_POND_HIGH_EDGE_2:
		return RpgConst.BRIDGE_TYPE_POND_HIGH
	return RpgConst.BRIDGE_TYPE_OCEAN


static func MetatileBehavior_IsBridgeOverWaterNoEdge(metatileBehavior: int) -> bool:
	if metatileBehavior >= RpgConst.MB_BRIDGE_OVER_OCEAN and metatileBehavior <= RpgConst.MB_BRIDGE_OVER_POND_HIGH:
		return true
	else:
		return false


static func MetatileBehavior_IsLandWildEncounter(metatileBehavior: int) -> bool:
	if MetatileBehavior_IsSurfableWaterOrUnderwater(metatileBehavior) == false and MetatileBehavior_IsEncounterTile(metatileBehavior) == true:
		return true
	else:
		return false


static func MetatileBehavior_IsWaterWildEncounter(metatileBehavior: int) -> bool:
	if MetatileBehavior_IsSurfableWaterOrUnderwater(metatileBehavior) == true and MetatileBehavior_IsEncounterTile(metatileBehavior) == true:
		return true
	else:
		return false


static func MetatileBehavior_IsIndoorEncounter(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_INDOOR_ENCOUNTER:
		return true
	else:
		return false


static func MetatileBehavior_IsMountain(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_MOUNTAIN_TOP:
		return true
	else:
		return false


static func MetatileBehavior_IsDiveable(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_INTERIOR_DEEP_WATER or metatileBehavior == RpgConst.MB_DEEP_WATER or metatileBehavior == RpgConst.MB_SOOTOPOLIS_DEEP_WATER:
		return true
	else:
		return false


static func MetatileBehavior_IsUnableToEmerge(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_NO_SURFACING or metatileBehavior == RpgConst.MB_SEAWEED_NO_SURFACING:
		return true
	else:
		return false


static func MetatileBehavior_IsShallowFlowingWater(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SHALLOW_WATER or metatileBehavior == RpgConst.MB_STAIRS_OUTSIDE_ABANDONED_SHIP or metatileBehavior == RpgConst.MB_SHOAL_CAVE_ENTRANCE:
		return true
	else:
		return false


static func MetatileBehavior_IsThinIce(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_THIN_ICE:
		return true
	else:
		return false


static func MetatileBehavior_IsCrackedIce(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_CRACKED_ICE:
		return true
	else:
		return false


static func MetatileBehavior_IsDeepOrOceanWater(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_OCEAN_WATER or metatileBehavior == RpgConst.MB_INTERIOR_DEEP_WATER or metatileBehavior == RpgConst.MB_DEEP_WATER:
		return true
	else:
		return false


static func Unref_MetatileBehavior_IsUnusedSootopolisWater(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_UNUSED_SOOTOPOLIS_DEEP_WATER or metatileBehavior == RpgConst.MB_UNUSED_SOOTOPOLIS_DEEP_WATER_2:
		return true
	else:
		return false


static func MetatileBehavior_IsSurfableAndNotWaterfall(metatileBehavior: int) -> bool:
	if MetatileBehavior_IsSurfableWaterOrUnderwater(metatileBehavior) and MetatileBehavior_IsWaterfall(metatileBehavior) == false:
		return true
	else:
		return false


static func MetatileBehavior_IsEastBlocked(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_IMPASSABLE_EAST or metatileBehavior == RpgConst.MB_IMPASSABLE_NORTHEAST or metatileBehavior == RpgConst.MB_IMPASSABLE_SOUTHEAST or metatileBehavior == RpgConst.MB_IMPASSABLE_WEST_AND_EAST or metatileBehavior == RpgConst.MB_SECRET_BASE_BREAKABLE_DOOR:
		return true
	else:
		return false


static func MetatileBehavior_IsWestBlocked(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_IMPASSABLE_WEST or metatileBehavior == RpgConst.MB_IMPASSABLE_NORTHWEST or metatileBehavior == RpgConst.MB_IMPASSABLE_SOUTHWEST or metatileBehavior == RpgConst.MB_IMPASSABLE_WEST_AND_EAST or metatileBehavior == RpgConst.MB_SECRET_BASE_BREAKABLE_DOOR:
		return true
	else:
		return false


static func MetatileBehavior_IsNorthBlocked(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_IMPASSABLE_NORTH or metatileBehavior == RpgConst.MB_IMPASSABLE_NORTHEAST or metatileBehavior == RpgConst.MB_IMPASSABLE_NORTHWEST or metatileBehavior == RpgConst.MB_IMPASSABLE_SOUTH_AND_NORTH:
		return true
	else:
		return false


static func MetatileBehavior_IsSouthBlocked(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_IMPASSABLE_SOUTH or metatileBehavior == RpgConst.MB_IMPASSABLE_SOUTHEAST or metatileBehavior == RpgConst.MB_IMPASSABLE_SOUTHWEST or metatileBehavior == RpgConst.MB_IMPASSABLE_SOUTH_AND_NORTH:
		return true
	else:
		return false


static func MetatileBehavior_IsShortGrass(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SHORT_GRASS:
		return true
	else:
		return false


static func MetatileBehavior_IsHotSprings(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_HOT_SPRINGS:
		return true
	else:
		return false


static func MetatileBehavior_IsWaterfall(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_WATERFALL:
		return true
	else:
		return false


static func MetatileBehavior_IsFortreeBridge(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_FORTREE_BRIDGE:
		return true
	else:
		return false


static func MetatileBehavior_IsPacifidlogVerticalLogTop(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_PACIFIDLOG_VERTICAL_LOG_TOP:
		return true
	else:
		return false


static func MetatileBehavior_IsPacifidlogVerticalLogBottom(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_PACIFIDLOG_VERTICAL_LOG_BOTTOM:
		return true
	else:
		return false


static func MetatileBehavior_IsPacifidlogHorizontalLogLeft(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_PACIFIDLOG_HORIZONTAL_LOG_LEFT:
		return true
	else:
		return false


static func MetatileBehavior_IsPacifidlogHorizontalLogRight(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_PACIFIDLOG_HORIZONTAL_LOG_RIGHT:
		return true
	else:
		return false


static func MetatileBehavior_IsPacifidlogLog(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_PACIFIDLOG_VERTICAL_LOG_TOP or metatileBehavior == RpgConst.MB_PACIFIDLOG_VERTICAL_LOG_BOTTOM or metatileBehavior == RpgConst.MB_PACIFIDLOG_HORIZONTAL_LOG_LEFT or metatileBehavior == RpgConst.MB_PACIFIDLOG_HORIZONTAL_LOG_RIGHT:
		return true
	else:
		return false


static func MetatileBehavior_IsTrickHousePuzzleDoor(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_TRICK_HOUSE_PUZZLE_DOOR:
		return true
	else:
		return false


static func MetatileBehavior_IsRegionMap(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_REGION_MAP:
		return true
	else:
		return false


static func MetatileBehavior_IsClosedSootopolisDoor(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_CLOSED_SOOTOPOLIS_DOOR:
		return true
	else:
		return false


static func MetatileBehavior_IsSkyPillarClosedDoor(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SKY_PILLAR_CLOSED_DOOR:
		return true
	else:
		return false


static func MetatileBehavior_IsRoulette(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_ROULETTE:
		return true
	else:
		return false


static func MetatileBehavior_IsPokeblockFeeder(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_POKEBLOCK_FEEDER:
		return true
	else:
		return false


static func MetatileBehavior_IsSecretBaseJumpMat(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SECRET_BASE_JUMP_MAT:
		return true
	else:
		return false


static func MetatileBehavior_IsSecretBaseSpinMat(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SECRET_BASE_SPIN_MAT:
		return true
	else:
		return false


static func MetatileBehavior_IsLavaridgeB1FWarp(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_LAVARIDGE_GYM_B1F_WARP:
		return true
	else:
		return false


static func MetatileBehavior_IsLavaridge1FWarp(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_LAVARIDGE_GYM_1F_WARP:
		return true
	else:
		return false


static func MetatileBehavior_IsAquaHideoutWarp(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_AQUA_HIDEOUT_WARP:
		return true
	else:
		return false


static func MetatileBehavior_IsUnionRoomWarp(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_BRIDGE_OVER_OCEAN:
		return true
	else:
		return false


static func MetatileBehavior_IsMossdeepGymWarp(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_MOSSDEEP_GYM_WARP:
		return true
	else:
		return false


static func MetatileBehavior_IsSurfableFishableWater(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_POND_WATER or metatileBehavior == RpgConst.MB_OCEAN_WATER or metatileBehavior == RpgConst.MB_INTERIOR_DEEP_WATER or metatileBehavior == RpgConst.MB_DEEP_WATER or metatileBehavior == RpgConst.MB_SOOTOPOLIS_DEEP_WATER or (metatileBehavior == RpgConst.MB_EASTWARD_CURRENT or metatileBehavior == RpgConst.MB_WESTWARD_CURRENT or metatileBehavior == RpgConst.MB_NORTHWARD_CURRENT or metatileBehavior == RpgConst.MB_SOUTHWARD_CURRENT):
		return true
	else:
		return false


static func MetatileBehavior_IsMtPyreHole(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_MT_PYRE_HOLE:
		return true
	else:
		return false


static func MetatileBehavior_IsCrackedFloorHole(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_CRACKED_FLOOR_HOLE:
		return true
	else:
		return false


static func MetatileBehavior_IsCrackedFloor(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_CRACKED_FLOOR:
		return true
	else:
		return false


static func MetatileBehavior_IsMuddySlope(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_MUDDY_SLOPE:
		return true
	else:
		return false


static func MetatileBehavior_IsBumpySlope(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_BUMPY_SLOPE:
		return true
	else:
		return false


static func MetatileBehavior_IsIsolatedVerticalRail(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_ISOLATED_VERTICAL_RAIL:
		return true
	else:
		return false


static func MetatileBehavior_IsIsolatedHorizontalRail(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_ISOLATED_HORIZONTAL_RAIL:
		return true
	else:
		return false


static func MetatileBehavior_IsVerticalRail(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_VERTICAL_RAIL:
		return true
	else:
		return false


static func MetatileBehavior_IsHorizontalRail(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_HORIZONTAL_RAIL:
		return true
	else:
		return false


static func MetatileBehavior_IsSeaweed(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SEAWEED or metatileBehavior == RpgConst.MB_SEAWEED_NO_SURFACING:
		return true
	else:
		return false


static func MetatileBehavior_IsRunningDisallowed(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_NO_RUNNING or metatileBehavior == RpgConst.MB_LONG_GRASS or metatileBehavior == RpgConst.MB_HOT_SPRINGS or MetatileBehavior_IsPacifidlogLog(metatileBehavior) != false:
		return true
	else:
		return false


static func MetatileBehavior_IsCuttableGrass(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_TALL_GRASS or metatileBehavior == RpgConst.MB_LONG_GRASS or metatileBehavior == RpgConst.MB_ASHGRASS or metatileBehavior == RpgConst.MB_LONG_GRASS_SOUTH_EDGE:
		return true
	else:
		return false


static func MetatileBehavior_IsRunningShoesManual(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_RUNNING_SHOES_INSTRUCTION:
		return true
	else:
		return false


static func MetatileBehavior_IsPictureBookShelf(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_PICTURE_BOOK_SHELF:
		return true
	else:
		return false


static func MetatileBehavior_IsBookShelf(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_BOOKSHELF:
		return true
	else:
		return false


static func MetatileBehavior_IsPokeCenterBookShelf(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_POKEMON_CENTER_BOOKSHELF:
		return true
	else:
		return false


static func MetatileBehavior_IsVase(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_VASE:
		return true
	else:
		return false


static func MetatileBehavior_IsTrashCan(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_TRASH_CAN:
		return true
	else:
		return false


static func MetatileBehavior_IsShopShelf(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_SHOP_SHELF:
		return true
	else:
		return false


static func MetatileBehavior_IsBlueprint(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_BLUEPRINT:
		return true
	else:
		return false


static func MetatileBehavior_IsBattlePyramidWarp(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_BATTLE_PYRAMID_WARP:
		return true
	else:
		return false


static func MetatileBehavior_IsQuestionnaire(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_QUESTIONNAIRE:
		return true
	else:
		return false


static func MetatileBehavior_IsLongGrass_Duplicate(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_LONG_GRASS:
		return true
	else:
		return false


static func MetatileBehavior_IsLongGrassSouthEdge(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_LONG_GRASS_SOUTH_EDGE:
		return true
	else:
		return false


static func MetatileBehavior_IsTrainerHillTimer(metatileBehavior: int) -> bool:
	if metatileBehavior == RpgConst.MB_TRAINER_HILL_TIMER:
		return true
	else:
		return false
