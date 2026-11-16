@tool
class_name MegaEvolution
extends Resource
## Cambio de forma en combate de un árbol de evolución: Megaevolución (Gen 6-7), Regresión
## Primigenia (Gen 6-7), Ultraexplosión (USUL) o Gigamax (Gen 8). No es una evolución: dura el
## combate. Ver docs/BATTLE_MECHANICS.md para cuándo existe cada una.

## Especie base (id de Showdown: "charizard", "rayquaza").
@export var species: String = ""
## Forma que toma ("charizardmegax", "rayquazamega", "kyogreprimal", "necrozmaultra", "charizardgmax").
@export var form: String = ""
@export_enum("mega", "primal", "ultra", "gigantamax") var kind: String = "mega"
## Objeto que tiene que llevar (Megapiedra, Prisma Azul, Ultranecrostal Z), o vacío.
@export var item: String = ""
## Movimiento que tiene que conocer (Mega-Rayquaza: Ascenso Draco), o vacío.
@export var move: String = ""
