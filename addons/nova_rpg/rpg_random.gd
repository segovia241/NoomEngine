class_name RpgRandom
extends RefCounted
## Port de pokeemerald/src/random.c: el generador lineal congruente de Random()
## (gRngValue = 1103515245 * gRngValue + 24691; devuelve los 16 bits altos).
## Lo usan los tipos de movimiento de los NPC (esperas y direcciones al azar).

static var rng_value: int = 0


## SeedRng(seed)
static func seed(value: int) -> void:
	rng_value = value & 0xFFFFFFFF


## Random(): 16 bits pseudoaleatorios.
static func next() -> int:
	rng_value = (1103515245 * rng_value + 24691) & 0xFFFFFFFF
	return rng_value >> 16
