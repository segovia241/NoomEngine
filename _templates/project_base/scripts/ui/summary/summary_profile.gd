class_name SummaryProfile
extends Resource
## El perfil de juego de la ficha del Pokémon: qué mecánicas se enseñan (cada una solo en los juegos que
## la tienen: Dinamax y Gigamax en Espada y Escudo, Teracristal en Escarlata y Púrpura) y los textos
## generales. SummaryScreen.perfil; data/resumen/perfil_nova.tres es el de Nova por defecto.

@export_group("Mecánicas")
@export var teracristal := true
@export var dinamax := true
@export var gigamax := true

@export_group("Textos")
## Región y juego de origen por defecto (si el Pokémon no lo trae).
@export var region := "Teselia"
@export var juego := "Pokémon Nova"
