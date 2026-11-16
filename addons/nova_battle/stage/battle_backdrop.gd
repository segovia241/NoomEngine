@tool
class_name BattleBackdrop
extends Resource
## Los 3 sprites de un escenario de combate: el fondo y los dos suelos donde se colocan los
## Pokémon. Mismo formato que los Battlebacks de Pokémon Essentials:
##   - background: 512×288 (`<nombre>_bg.png`)
##   - player_base: suelo del jugador, 512×64 (`<nombre>_base0.png`); su borde de abajo va en
##     el punto del jugador (128, 304)
##   - enemy_base: suelo del rival, 256×128 (`<nombre>_base1.png`); centrado en el punto del
##     rival (384, 176)
## Se usa como propiedad de BattleStage (BattleStage.backdrop). Otros tamaños funcionan: el fondo
## manda (la cámara no enseña nada fuera de él) y los suelos se colocan por su centro y borde.

## Imagen de fondo del escenario.
@export var background: Texture2D:
	set(v):
		background = v
		emit_changed()
## Suelo donde están los Pokémon del jugador (abajo a la izquierda, en primer plano).
@export var player_base: Texture2D:
	set(v):
		player_base = v
		emit_changed()
## Suelo donde están los Pokémon del rival (arriba a la derecha, al fondo).
@export var enemy_base: Texture2D:
	set(v):
		enemy_base = v
		emit_changed()

@export_group("Ajustes")
## Desplazamiento del suelo del jugador respecto a su posición de Essentials.
@export var player_base_offset := Vector2.ZERO:
	set(v):
		player_base_offset = v
		emit_changed()
## Desplazamiento del suelo del rival respecto a su posición de Essentials.
@export var enemy_base_offset := Vector2.ZERO:
	set(v):
		enemy_base_offset = v
		emit_changed()
## Copias en espejo del fondo a los lados, para que al alejar la cámara no se vea vacío
## (como el fondo deslizante de Essentials).
@export var mirror_edges := true:
	set(v):
		mirror_edges = v
		emit_changed()


## Tamaño del fondo (512×288 si no hay imagen).
func get_size() -> Vector2:
	return background.get_size() if background != null else Vector2(512, 288)
