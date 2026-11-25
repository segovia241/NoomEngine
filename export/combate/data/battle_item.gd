class_name BattleItem
extends BattleEventEffect
## Objeto (data/items.ts). res://combate/dex_data/items/<id>.tres
##
## Comportamiento: script propio (`extends BattleItem`) y/o componentes en `effects`
## (p. ej. ResidualHealEffect para Leftovers).

@export_group("Tipo de objeto")
@export var is_berry: bool = false
@export var is_gem: bool = false
@export var is_pokeball: bool = false
@export var is_choice: bool = false
@export var is_primal_orb: bool = false
@export var ignore_klutz: bool = false

@export_group("Fling / Natural Gift")
## Fling: basePower, status, volatileStatus.
@export var fling: Dictionary = {}
@export var natural_gift_power: int = 0
@export var natural_gift_type: String = ""

@export_group("Formas y mecánicas")
## Especie base -> Mega (o forma) que produce: {"Charizard": "Charizard-Mega-X"}.
@export var mega_stone: Dictionary[String, String] = {}
## Especies que pueden usarlo (Orbes, Memorias...).
@export var item_user: PackedStringArray = PackedStringArray()
## Forma que obliga a tomar (Rusted Sword, Griseous Core...).
@export var forced_forme: String = ""
## Cristal Z: nombre del movimiento Z exclusivo, o vacío si es un cristal de tipo (`z_move_type`).
@export var z_move: String = ""
@export var is_z_crystal: bool = false
@export var z_move_from: String = ""
@export var z_move_type: String = ""
## Boosts que da al consumirse (semillas de terreno, etc.).
@export var boosts: Dictionary[String, int] = {}
## Condición (volátil) que crea el objeto, p. ej. Micle Berry.
@export var condition: BattleCondition
@export var tags: PackedStringArray = PackedStringArray()


func get_effect_type() -> String:
	return "Item"
