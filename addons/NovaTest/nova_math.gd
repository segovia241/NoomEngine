@tool
class_name NovaMath
extends RefCounted


static func hello() -> String:
	return "Hola desde NovaMath"


static func clamp_int(value: int, min_value: int, max_value: int) -> int:
	return max(min_value, min(value, max_value))


static func lerp_unclamped(from: float, to: float, weight: float) -> float:
	return from + (to - from) * weight
