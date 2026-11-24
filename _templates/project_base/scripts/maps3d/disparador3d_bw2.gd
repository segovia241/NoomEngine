class_name Disparador3DBW2
extends Node3D
## Una casilla (o un rectángulo de casillas) que corre un script .pks al pisarla, como los disparadores
## de casillas de los mapas 2D (RpgCoordEvent) y los POS_EVENT de B2W2. Va en la escena del mapa 3D bajo
## «Disparadores»; lo corre Campo3DBW2 al acabar el paso del jugador. Para que salga una vez, el script
## lo apunta (setflag / goto_if_set). Lo pone el editor de mapas 3D de Nova (herramienta Disparadores).

## Casilla del mundo de la esquina noroeste.
@export var en_casilla := Vector2i.ZERO
@export_range(1, 32) var ancho := 1
@export_range(1, 32) var alto := 1
## El .pks (vacío: el del mapa, scripts/maps3d/<zona>.pks) y la etiqueta que corre.
@export_file("*.pks") var script_pks := ""
@export var etiqueta := ""


func cubre(c: Vector2i) -> bool:
	return Rect2i(en_casilla, Vector2i(ancho, alto)).has_point(c)
