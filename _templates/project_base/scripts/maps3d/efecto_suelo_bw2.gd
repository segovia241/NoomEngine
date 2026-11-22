@tool
class_name EfectoSueloBW2
extends Resource
## Lo que pasa al pisar un tipo de suelo en un mapa 3D (Suelo3DBW2): su animación, su sonido y su
## encuentro salvaje. Es la hierba de B2W2 (fldeff_grass.c, ActorTerrainEffect_TallGrass de
## src/ov012/field_actor_tool.c) hecha recurso, para poder añadir otras: crea un .tres con este
## script y ponlo en la lista de efectos del mapa (EfectosSueloBW2, data/efectos_suelo/bw2.tres).
##
## Se aplica a las casillas cuya clase (los 16 bits bajos del tipo de casilla de B2W2) está en
## `clases` (vacío = cualquiera) y que tienen los `flags` pedidos (los 16 bits altos; la hierba de
## B2W2 lleva 0x20, «efecto de hierba», y 0x04, «encuentros»).

## Nombre (para el editor y los registros).
@export var nombre := ""
## Clases de casilla (16 bits bajos del tipo). Vacío = cualquiera.
@export var clases := PackedInt32Array()
## Flags que tiene que tener la casilla (todos), de los 16 bits altos del tipo.
@export var flags := 0x20

@export_group("Animación")
## Animación del suelo al pisarlo, un billboard como los de B2W2. Una animación por estación
## («primavera», «verano», «otono», «invierno»; si falta la de la estación, «default» o la primera),
## con la duración de cada cuadro en fotogramas (velocidad 30 = los fotogramas de B2W2).
@export var animacion: SpriteFrames
## Cuadro en el que se queda mientras el actor sigue en la casilla (GRASS_REST_STEPS).
@export var cuadro_reposo := 3
## Dónde se dibuja, respecto a los pies del actor (B2W2: 9 hacia arriba y 2 hacia el fondo).
@export var desplazamiento := Vector3(0, 9, -2)
## Escala del billboard respecto a un personaje (B2W2: 2, la de los actores).
@export var escala := 1.0
## Al subir (hacia el norte) se lanza al terminar el paso, como ActorTerrainEffect_TallGrassUp: si
## no, se dibujaría antes de que el actor llegue.
@export var al_subir_al_terminar := true
## Se va en cuanto el actor sale de la casilla, en cualquier dirección (GRASS_ENDS_ON_LEAVE: la hierba
## muy alta). Si no, al salir hacia el norte se queda hasta que acaba el paso
## (GrassTask_IsActorOnTile): el actor aún la pisa mientras sube.
@export var acaba_al_salir := false
## Con la luz del campo (Mapa3DBW2.luz_efectos), como la hierba de B2W2 (`lights = 1`).
@export var con_luz := true

@export_group("Sonido")
## Sonido al pisarlo (B2W2 no pone ninguno en la hierba; vacío = sin sonido).
@export var sonido: AudioStream
@export_range(-40.0, 12.0) var volumen_db := 0.0

@export_group("Encuentros")
## Tipo de encuentro de la tabla del mapa (EncounterTable): "grass", "dark_grass" (combates dobles
## de B2W2)… "" = sin encuentros.
@export var encuentro := "grass"

const ESTACIONES := ["primavera", "verano", "otono", "invierno"]


## ¿Se aplica a una casilla de este tipo (32 bits de B2W2)?
func encaja(tipo: int) -> bool:
	if tipo == 0xffffffff or tipo < 0:
		return false
	if (((tipo >> 16) & 0xffff) & flags) != flags:
		return false
	return clases.is_empty() or clases.has(tipo & 0xffff)


## La animación de la estación (0 primavera … 3 invierno; RpgSeason.Season).
func animacion_de(estacion: int) -> StringName:
	if animacion == null:
		return &""
	var nombre_est: String = ESTACIONES[clampi(estacion, 0, 3)]
	if animacion.has_animation(nombre_est):
		return StringName(nombre_est)
	if animacion.has_animation(&"default"):
		return &"default"
	var nombres := animacion.get_animation_names()
	return StringName(nombres[0]) if not nombres.is_empty() else &""
