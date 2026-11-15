class_name RpgMovementTables
extends RefCounted
## Tablas de los tipos de movimiento de pokeemerald.
## GENERADO por tools/rpg/gen_movement_tables.py; no editar a mano.

## gInitialMovementTypeFacingDirections
const INITIAL_FACING: PackedByteArray = [1, 1, 1, 2, 1, 3, 4, 2, 1, 3, 4, 1, 1, 1, 3, 2, 2, 1, 1, 1, 1, 2, 1, 1, 1, 2, 1, 3, 4, 2, 4, 1, 3, 2, 3, 1, 4, 3, 2, 4, 1, 4, 2, 3, 1, 2, 1, 3, 4, 2, 1, 3, 4, 2, 1, 3, 4, 1, 1, 2, 1, 3, 4, 1, 1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4, 1, 1, 2, 3, 4]

## MovementType_WalkSequence*: tipo -> [direcciones, índice que se salta al volver al eje, eje]
const WALK_SEQUENCES: Dictionary = {
	29: [[2, 4, 3, 1], 2, "x"],  # UpRightLeftDown
	30: [[4, 3, 1, 2], 1, "x"],  # RightLeftDownUp
	31: [[1, 2, 4, 3], 1, "y"],  # DownUpRightLeft
	32: [[3, 1, 2, 4], 2, "y"],  # LeftDownUpRight
	33: [[2, 3, 4, 1], 2, "x"],  # UpLeftRightDown
	34: [[3, 4, 1, 2], 1, "x"],  # LeftRightDownUp
	35: [[1, 2, 3, 4], 1, "y"],  # DownUpLeftRight
	36: [[4, 1, 2, 3], 2, "y"],  # RightDownUpLeft
	37: [[3, 2, 1, 4], 2, "y"],  # LeftUpDownRight
	38: [[2, 1, 4, 3], 1, "y"],  # UpDownRightLeft
	39: [[4, 3, 2, 1], 1, "x"],  # RightLeftUpDown
	40: [[1, 4, 3, 2], 2, "x"],  # DownRightLeftUp
	41: [[4, 2, 1, 3], 2, "y"],  # RightUpDownLeft
	42: [[2, 1, 3, 4], 1, "y"],  # UpDownLeftRight
	43: [[3, 4, 2, 1], 1, "x"],  # LeftRightUpDown
	44: [[1, 3, 4, 2], 2, "x"],  # DownLeftRightUp
	45: [[2, 3, 1, 4], 2, "y"],  # UpLeftDownRight
	46: [[1, 4, 2, 3], 2, "y"],  # DownRightUpLeft
	47: [[3, 1, 4, 2], 2, "x"],  # LeftDownRightUp
	48: [[4, 2, 3, 1], 2, "x"],  # RightUpLeftDown
	49: [[2, 4, 1, 3], 2, "y"],  # UpRightDownLeft
	50: [[1, 3, 2, 4], 2, "y"],  # DownLeftUpRight
	51: [[3, 2, 4, 1], 2, "x"],  # LeftUpRightDown
	52: [[4, 1, 3, 2], 2, "x"],  # RightDownLeftUp
}

## MovementType_LookAround / Face*And*: tipo -> [direcciones, máscara de Random(), RUNFOLLOW]
const FACE_RANDOM_TYPES: Dictionary = {
	1: [[1, 2, 3, 4], 3, 0],  # MovementType_LookAround, RUNFOLLOW_ANY
	13: [[1, 2], 1, 1],  # MovementType_FaceDownAndUp, RUNFOLLOW_NORTH_SOUTH
	14: [[3, 4], 1, 2],  # MovementType_FaceLeftAndRight, RUNFOLLOW_EAST_WEST
	15: [[2, 3], 1, 3],  # MovementType_FaceUpAndLeft, RUNFOLLOW_NORTH_WEST
	16: [[2, 4], 1, 4],  # MovementType_FaceUpAndRight, RUNFOLLOW_NORTH_EAST
	17: [[1, 3], 1, 5],  # MovementType_FaceDownAndLeft, RUNFOLLOW_SOUTH_WEST
	18: [[1, 4], 1, 6],  # MovementType_FaceDownAndRight, RUNFOLLOW_SOUTH_EAST
	19: [[2, 1, 3, 1], 3, 7],  # MovementType_FaceDownUpAndLeft, RUNFOLLOW_NORTH_SOUTH_WEST
	20: [[1, 2, 4, 1], 3, 8],  # MovementType_FaceDownUpAndRight, RUNFOLLOW_NORTH_SOUTH_EAST
	21: [[2, 3, 4, 2], 3, 9],  # MovementType_FaceUpRightAndLeft, RUNFOLLOW_NORTH_EAST_WEST
	22: [[3, 4, 1, 1], 3, 10],  # MovementType_FaceDownRightAndLeft, RUNFOLLOW_SOUTH_EAST_WEST
}
