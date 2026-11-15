class_name RpgAnims
extends RefCounted
## Animaciones de los objetos del mapa de pokeemerald y tablas dirección -> animación.
## GENERADO por tools/rpg/gen_anims.py; no editar a mano.

## sAnimTable_Inanimate
const INANIMATE: Array = [
	[[0, 8, false], [0, 8, false], [0, 8, false], [0, 8, false], [RpgSprite.ANIM_JUMP, 0]],  # 0 sAnim_StayStill
]

## sAnimTable_Standard
const STANDARD: Array = [
	[[0, 16, false], [RpgSprite.ANIM_JUMP, 0]],  # 0 sAnim_FaceSouth
	[[1, 16, false], [RpgSprite.ANIM_JUMP, 0]],  # 1 sAnim_FaceNorth
	[[2, 16, false], [RpgSprite.ANIM_JUMP, 0]],  # 2 sAnim_FaceWest
	[[2, 16, true], [RpgSprite.ANIM_JUMP, 0]],  # 3 sAnim_FaceEast
	[[3, 8, false], [0, 8, false], [4, 8, false], [0, 8, false], [RpgSprite.ANIM_JUMP, 0]],  # 4 sAnim_GoSouth
	[[5, 8, false], [1, 8, false], [6, 8, false], [1, 8, false], [RpgSprite.ANIM_JUMP, 0]],  # 5 sAnim_GoNorth
	[[7, 8, false], [2, 8, false], [8, 8, false], [2, 8, false], [RpgSprite.ANIM_JUMP, 0]],  # 6 sAnim_GoWest
	[[7, 8, true], [2, 8, true], [8, 8, true], [2, 8, true], [RpgSprite.ANIM_JUMP, 0]],  # 7 sAnim_GoEast
	[[3, 4, false], [0, 4, false], [4, 4, false], [0, 4, false], [RpgSprite.ANIM_JUMP, 0]],  # 8 sAnim_GoFastSouth
	[[5, 4, false], [1, 4, false], [6, 4, false], [1, 4, false], [RpgSprite.ANIM_JUMP, 0]],  # 9 sAnim_GoFastNorth
	[[7, 4, false], [2, 4, false], [8, 4, false], [2, 4, false], [RpgSprite.ANIM_JUMP, 0]],  # 10 sAnim_GoFastWest
	[[7, 4, true], [2, 4, true], [8, 4, true], [2, 4, true], [RpgSprite.ANIM_JUMP, 0]],  # 11 sAnim_GoFastEast
	[[3, 2, false], [0, 2, false], [4, 2, false], [0, 2, false], [RpgSprite.ANIM_JUMP, 0]],  # 12 sAnim_GoFasterSouth
	[[5, 2, false], [1, 2, false], [6, 2, false], [1, 2, false], [RpgSprite.ANIM_JUMP, 0]],  # 13 sAnim_GoFasterNorth
	[[7, 2, false], [2, 2, false], [8, 2, false], [2, 2, false], [RpgSprite.ANIM_JUMP, 0]],  # 14 sAnim_GoFasterWest
	[[7, 2, true], [2, 2, true], [8, 2, true], [2, 2, true], [RpgSprite.ANIM_JUMP, 0]],  # 15 sAnim_GoFasterEast
	[[3, 1, false], [0, 1, false], [4, 1, false], [0, 1, false], [RpgSprite.ANIM_JUMP, 0]],  # 16 sAnim_GoFastestSouth
	[[5, 1, false], [1, 1, false], [6, 1, false], [1, 1, false], [RpgSprite.ANIM_JUMP, 0]],  # 17 sAnim_GoFastestNorth
	[[7, 1, false], [2, 1, false], [8, 1, false], [2, 1, false], [RpgSprite.ANIM_JUMP, 0]],  # 18 sAnim_GoFastestWest
	[[7, 1, true], [2, 1, true], [8, 1, true], [2, 1, true], [RpgSprite.ANIM_JUMP, 0]],  # 19 sAnim_GoFastestEast
]

## sAnimTable_BrendanMayNormal
const BRENDAN_MAY_NORMAL: Array = [
	[[0, 16, false], [RpgSprite.ANIM_JUMP, 0]],  # 0 sAnim_FaceSouth
	[[1, 16, false], [RpgSprite.ANIM_JUMP, 0]],  # 1 sAnim_FaceNorth
	[[2, 16, false], [RpgSprite.ANIM_JUMP, 0]],  # 2 sAnim_FaceWest
	[[2, 16, true], [RpgSprite.ANIM_JUMP, 0]],  # 3 sAnim_FaceEast
	[[3, 8, false], [0, 8, false], [4, 8, false], [0, 8, false], [RpgSprite.ANIM_JUMP, 0]],  # 4 sAnim_GoSouth
	[[5, 8, false], [1, 8, false], [6, 8, false], [1, 8, false], [RpgSprite.ANIM_JUMP, 0]],  # 5 sAnim_GoNorth
	[[7, 8, false], [2, 8, false], [8, 8, false], [2, 8, false], [RpgSprite.ANIM_JUMP, 0]],  # 6 sAnim_GoWest
	[[7, 8, true], [2, 8, true], [8, 8, true], [2, 8, true], [RpgSprite.ANIM_JUMP, 0]],  # 7 sAnim_GoEast
	[[3, 4, false], [0, 4, false], [4, 4, false], [0, 4, false], [RpgSprite.ANIM_JUMP, 0]],  # 8 sAnim_GoFastSouth
	[[5, 4, false], [1, 4, false], [6, 4, false], [1, 4, false], [RpgSprite.ANIM_JUMP, 0]],  # 9 sAnim_GoFastNorth
	[[7, 4, false], [2, 4, false], [8, 4, false], [2, 4, false], [RpgSprite.ANIM_JUMP, 0]],  # 10 sAnim_GoFastWest
	[[7, 4, true], [2, 4, true], [8, 4, true], [2, 4, true], [RpgSprite.ANIM_JUMP, 0]],  # 11 sAnim_GoFastEast
	[[3, 2, false], [0, 2, false], [4, 2, false], [0, 2, false], [RpgSprite.ANIM_JUMP, 0]],  # 12 sAnim_GoFasterSouth
	[[5, 2, false], [1, 2, false], [6, 2, false], [1, 2, false], [RpgSprite.ANIM_JUMP, 0]],  # 13 sAnim_GoFasterNorth
	[[7, 2, false], [2, 2, false], [8, 2, false], [2, 2, false], [RpgSprite.ANIM_JUMP, 0]],  # 14 sAnim_GoFasterWest
	[[7, 2, true], [2, 2, true], [8, 2, true], [2, 2, true], [RpgSprite.ANIM_JUMP, 0]],  # 15 sAnim_GoFasterEast
	[[3, 1, false], [0, 1, false], [4, 1, false], [0, 1, false], [RpgSprite.ANIM_JUMP, 0]],  # 16 sAnim_GoFastestSouth
	[[5, 1, false], [1, 1, false], [6, 1, false], [1, 1, false], [RpgSprite.ANIM_JUMP, 0]],  # 17 sAnim_GoFastestNorth
	[[7, 1, false], [2, 1, false], [8, 1, false], [2, 1, false], [RpgSprite.ANIM_JUMP, 0]],  # 18 sAnim_GoFastestWest
	[[7, 1, true], [2, 1, true], [8, 1, true], [2, 1, true], [RpgSprite.ANIM_JUMP, 0]],  # 19 sAnim_GoFastestEast
	[[12, 5, false], [9, 3, false], [13, 5, false], [9, 3, false], [RpgSprite.ANIM_JUMP, 0]],  # 20 sAnim_RunSouth
	[[14, 5, false], [10, 3, false], [15, 5, false], [10, 3, false], [RpgSprite.ANIM_JUMP, 0]],  # 21 sAnim_RunNorth
	[[16, 5, false], [11, 3, false], [17, 5, false], [11, 3, false], [RpgSprite.ANIM_JUMP, 0]],  # 22 sAnim_RunWest
	[[16, 5, true], [11, 3, true], [17, 5, true], [11, 3, true], [RpgSprite.ANIM_JUMP, 0]],  # 23 sAnim_RunEast
]

## sAnimTable_AcroBike
const ACRO_BIKE: Array = [
	[[0, 16, false], [RpgSprite.ANIM_JUMP, 0]],  # 0 sAnim_FaceSouth
	[[1, 16, false], [RpgSprite.ANIM_JUMP, 0]],  # 1 sAnim_FaceNorth
	[[2, 16, false], [RpgSprite.ANIM_JUMP, 0]],  # 2 sAnim_FaceWest
	[[2, 16, true], [RpgSprite.ANIM_JUMP, 0]],  # 3 sAnim_FaceEast
	[[3, 8, false], [0, 8, false], [4, 8, false], [0, 8, false], [RpgSprite.ANIM_JUMP, 0]],  # 4 sAnim_GoSouth
	[[5, 8, false], [1, 8, false], [6, 8, false], [1, 8, false], [RpgSprite.ANIM_JUMP, 0]],  # 5 sAnim_GoNorth
	[[7, 8, false], [2, 8, false], [8, 8, false], [2, 8, false], [RpgSprite.ANIM_JUMP, 0]],  # 6 sAnim_GoWest
	[[7, 8, true], [2, 8, true], [8, 8, true], [2, 8, true], [RpgSprite.ANIM_JUMP, 0]],  # 7 sAnim_GoEast
	[[3, 4, false], [0, 4, false], [4, 4, false], [0, 4, false], [RpgSprite.ANIM_JUMP, 0]],  # 8 sAnim_GoFastSouth
	[[5, 4, false], [1, 4, false], [6, 4, false], [1, 4, false], [RpgSprite.ANIM_JUMP, 0]],  # 9 sAnim_GoFastNorth
	[[7, 4, false], [2, 4, false], [8, 4, false], [2, 4, false], [RpgSprite.ANIM_JUMP, 0]],  # 10 sAnim_GoFastWest
	[[7, 4, true], [2, 4, true], [8, 4, true], [2, 4, true], [RpgSprite.ANIM_JUMP, 0]],  # 11 sAnim_GoFastEast
	[[3, 2, false], [0, 2, false], [4, 2, false], [0, 2, false], [RpgSprite.ANIM_JUMP, 0]],  # 12 sAnim_GoFasterSouth
	[[5, 2, false], [1, 2, false], [6, 2, false], [1, 2, false], [RpgSprite.ANIM_JUMP, 0]],  # 13 sAnim_GoFasterNorth
	[[7, 2, false], [2, 2, false], [8, 2, false], [2, 2, false], [RpgSprite.ANIM_JUMP, 0]],  # 14 sAnim_GoFasterWest
	[[7, 2, true], [2, 2, true], [8, 2, true], [2, 2, true], [RpgSprite.ANIM_JUMP, 0]],  # 15 sAnim_GoFasterEast
	[[3, 1, false], [0, 1, false], [4, 1, false], [0, 1, false], [RpgSprite.ANIM_JUMP, 0]],  # 16 sAnim_GoFastestSouth
	[[5, 1, false], [1, 1, false], [6, 1, false], [1, 1, false], [RpgSprite.ANIM_JUMP, 0]],  # 17 sAnim_GoFastestNorth
	[[7, 1, false], [2, 1, false], [8, 1, false], [2, 1, false], [RpgSprite.ANIM_JUMP, 0]],  # 18 sAnim_GoFastestWest
	[[7, 1, true], [2, 1, true], [8, 1, true], [2, 1, true], [RpgSprite.ANIM_JUMP, 0]],  # 19 sAnim_GoFastestEast
	[[9, 4, false], [10, 4, false], [RpgSprite.ANIM_END]],  # 20 sAnim_BunnyHopBackWheelSouth
	[[13, 4, false], [14, 4, false], [RpgSprite.ANIM_END]],  # 21 sAnim_BunnyHopBackWheelNorth
	[[17, 4, false], [18, 4, false], [RpgSprite.ANIM_END]],  # 22 sAnim_BunnyHopBackWheelWest
	[[17, 4, true], [18, 4, true], [RpgSprite.ANIM_END]],  # 23 sAnim_BunnyHopBackWheelEast
	[[11, 4, false], [12, 4, false], [RpgSprite.ANIM_END]],  # 24 sAnim_BunnyHopFrontWheelSouth
	[[15, 4, false], [16, 4, false], [RpgSprite.ANIM_END]],  # 25 sAnim_BunnyHopFrontWheelNorth
	[[19, 4, false], [20, 4, false], [RpgSprite.ANIM_END]],  # 26 sAnim_BunnyHopFrontWheelWest
	[[19, 4, true], [20, 4, true], [RpgSprite.ANIM_END]],  # 27 sAnim_BunnyHopFrontWheelEast
	[[9, 4, false], [0, 4, false], [RpgSprite.ANIM_END]],  # 28 sAnim_StandingWheelieBackWheelSouth
	[[13, 4, false], [1, 4, false], [RpgSprite.ANIM_END]],  # 29 sAnim_StandingWheelieBackWheelNorth
	[[17, 4, false], [2, 4, false], [RpgSprite.ANIM_END]],  # 30 sAnim_StandingWheelieBackWheelWest
	[[17, 4, true], [2, 4, true], [RpgSprite.ANIM_END]],  # 31 sAnim_StandingWheelieBackWheelEast
	[[11, 4, false], [0, 4, false], [RpgSprite.ANIM_END]],  # 32 sAnim_StandingWheelieFrontWheelSouth
	[[15, 4, false], [1, 4, false], [RpgSprite.ANIM_END]],  # 33 sAnim_StandingWheelieFrontWheelNorth
	[[19, 4, false], [2, 4, false], [RpgSprite.ANIM_END]],  # 34 sAnim_StandingWheelieFrontWheelWest
	[[19, 4, true], [2, 4, true], [RpgSprite.ANIM_END]],  # 35 sAnim_StandingWheelieFrontWheelEast
	[[21, 4, false], [10, 4, false], [22, 4, false], [10, 4, false], [RpgSprite.ANIM_JUMP, 0]],  # 36 sAnim_MovingWheelieSouth
	[[23, 4, false], [14, 4, false], [24, 4, false], [14, 4, false], [RpgSprite.ANIM_JUMP, 0]],  # 37 sAnim_MovingWheelieNorth
	[[25, 4, false], [18, 4, false], [26, 4, false], [18, 4, false], [RpgSprite.ANIM_JUMP, 0]],  # 38 sAnim_MovingWheelieWest
	[[25, 4, true], [18, 4, true], [26, 4, true], [18, 4, true], [RpgSprite.ANIM_JUMP, 0]],  # 39 sAnim_MovingWheelieEast
]

## sAnimTable_Surfing
const SURFING: Array = [
	[[0, 16, false], [RpgSprite.ANIM_JUMP, 0]],  # 0 sAnim_FaceSouth
	[[1, 16, false], [RpgSprite.ANIM_JUMP, 0]],  # 1 sAnim_FaceNorth
	[[2, 16, false], [RpgSprite.ANIM_JUMP, 0]],  # 2 sAnim_FaceWest
	[[2, 16, true], [RpgSprite.ANIM_JUMP, 0]],  # 3 sAnim_FaceEast
	[[3, 8, false], [0, 8, false], [4, 8, false], [0, 8, false], [RpgSprite.ANIM_JUMP, 0]],  # 4 sAnim_GoSouth
	[[5, 8, false], [1, 8, false], [6, 8, false], [1, 8, false], [RpgSprite.ANIM_JUMP, 0]],  # 5 sAnim_GoNorth
	[[7, 8, false], [2, 8, false], [8, 8, false], [2, 8, false], [RpgSprite.ANIM_JUMP, 0]],  # 6 sAnim_GoWest
	[[7, 8, true], [2, 8, true], [8, 8, true], [2, 8, true], [RpgSprite.ANIM_JUMP, 0]],  # 7 sAnim_GoEast
	[[3, 4, false], [0, 4, false], [4, 4, false], [0, 4, false], [RpgSprite.ANIM_JUMP, 0]],  # 8 sAnim_GoFastSouth
	[[5, 4, false], [1, 4, false], [6, 4, false], [1, 4, false], [RpgSprite.ANIM_JUMP, 0]],  # 9 sAnim_GoFastNorth
	[[7, 4, false], [2, 4, false], [8, 4, false], [2, 4, false], [RpgSprite.ANIM_JUMP, 0]],  # 10 sAnim_GoFastWest
	[[7, 4, true], [2, 4, true], [8, 4, true], [2, 4, true], [RpgSprite.ANIM_JUMP, 0]],  # 11 sAnim_GoFastEast
	[[3, 2, false], [0, 2, false], [4, 2, false], [0, 2, false], [RpgSprite.ANIM_JUMP, 0]],  # 12 sAnim_GoFasterSouth
	[[5, 2, false], [1, 2, false], [6, 2, false], [1, 2, false], [RpgSprite.ANIM_JUMP, 0]],  # 13 sAnim_GoFasterNorth
	[[7, 2, false], [2, 2, false], [8, 2, false], [2, 2, false], [RpgSprite.ANIM_JUMP, 0]],  # 14 sAnim_GoFasterWest
	[[7, 2, true], [2, 2, true], [8, 2, true], [2, 2, true], [RpgSprite.ANIM_JUMP, 0]],  # 15 sAnim_GoFasterEast
	[[3, 1, false], [0, 1, false], [4, 1, false], [0, 1, false], [RpgSprite.ANIM_JUMP, 0]],  # 16 sAnim_GoFastestSouth
	[[5, 1, false], [1, 1, false], [6, 1, false], [1, 1, false], [RpgSprite.ANIM_JUMP, 0]],  # 17 sAnim_GoFastestNorth
	[[7, 1, false], [2, 1, false], [8, 1, false], [2, 1, false], [RpgSprite.ANIM_JUMP, 0]],  # 18 sAnim_GoFastestWest
	[[7, 1, true], [2, 1, true], [8, 1, true], [2, 1, true], [RpgSprite.ANIM_JUMP, 0]],  # 19 sAnim_GoFastestEast
	[[9, 32, false], [RpgSprite.ANIM_JUMP, 0]],  # 20 sAnim_GetOnOffSurfBlobSouth
	[[10, 32, false], [RpgSprite.ANIM_JUMP, 0]],  # 21 sAnim_GetOnOffSurfBlobNorth
	[[11, 32, false], [RpgSprite.ANIM_JUMP, 0]],  # 22 sAnim_GetOnOffSurfBlobWest
	[[11, 32, true], [RpgSprite.ANIM_JUMP, 0]],  # 23 sAnim_GetOnOffSurfBlobEast
]

## sAnimTable_FieldMove
const FIELD_MOVE: Array = [
	[[0, 4, false], [1, 4, false], [2, 4, false], [3, 4, false], [4, 8, false], [RpgSprite.ANIM_END]],  # 0 sAnim_FieldMove
]

const MOVE_DIRECTION_ANIM_NUMS: PackedByteArray = [4, 4, 5, 6, 7, 4, 4, 5, 5]
const MOVE_DIRECTION_FAST_ANIM_NUMS: PackedByteArray = [8, 8, 9, 10, 11, 8, 8, 9, 9]
const MOVE_DIRECTION_FASTER_ANIM_NUMS: PackedByteArray = [12, 12, 13, 14, 15, 12, 12, 13, 13]
const MOVE_DIRECTION_FASTEST_ANIM_NUMS: PackedByteArray = [16, 16, 17, 18, 19, 16, 16, 17, 17]
const JUMP_SPECIAL_DIRECTION_ANIM_NUMS: PackedByteArray = [20, 20, 21, 22, 23, 20, 20, 21, 21]
const ACRO_WHEELIE_DIRECTION_ANIM_NUMS: PackedByteArray = [20, 20, 21, 22, 23, 20, 20, 21, 21]
const ACRO_UNUSED_DIRECTION_ANIM_NUMS: PackedByteArray = [24, 24, 25, 26, 27, 24, 24, 25, 25]
const ACRO_END_WHEELIE_DIRECTION_ANIM_NUMS: PackedByteArray = [28, 28, 29, 30, 31, 28, 28, 29, 29]
const ACRO_UNUSED_ACTION_DIRECTION_ANIM_NUMS: PackedByteArray = [32, 32, 33, 34, 35, 32, 32, 33, 33]
const ACRO_WHEELIE_PEDAL_DIRECTION_ANIM_NUMS: PackedByteArray = [36, 36, 37, 38, 39, 36, 36, 37, 37]
const RUNNING_DIRECTION_ANIM_NUMS: PackedByteArray = [20, 20, 21, 22, 23, 20, 20, 21, 21]

## sStepAnimTables: posiciones de alternancia de pasos (todas las tablas usadas comparten {1, 3, 0, 2})
const STEP_ANIM_POS: PackedByteArray = [1, 3, 0, 2]
const STEP_ANIM_TABLES: Array = [STANDARD, BRENDAN_MAY_NORMAL, ACRO_BIKE, SURFING]
