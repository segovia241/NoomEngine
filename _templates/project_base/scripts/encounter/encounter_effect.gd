@tool
class_name EncounterEffect
extends Resource
## Una transición de entrada al combate (la de Black 2 / White 2, pokebw2 src/ov036/enceff*.c).
## Todas empiezan igual: destellos blancos sobre el mapa y una captura de la pantalla; luego la
## captura se anima según `kind` y la pantalla se funde a `end_color`. Los tiempos van en
## fotogramas de 60 por segundo, como en la DS.
##   MODEL    plano con huesos texturizado con la captura (graphics/encounter/models/<x>/model.glb)
##            que mueve su animación (data/encounter/anims/<x>.json): hierba, entrenador, fuerte...
##   RIPPLE   la captura se ondula como el agua desde el centro (gotas)          (encounter_effect_ripple.c)
##   CELLS    se parte en cuadros de 32 px que giran uno a uno y desaparecen      (encounter_effect_cells.c)
##   COLUMNS  cuadros de 16 px que giran por columnas                             (encounter_effect_columns.c)
##   SPREAD   cuadros de 16 px que salen volando en ondas desde tres puntos       (encounter_effect_spread.c)
##   FADE     solo los destellos y un fundido

enum Kind { MODEL, RIPPLE, CELLS, COLUMNS, SPREAD, FADE }

@export var kind: Kind = Kind.MODEL
## Nombre para mostrar (menú de prueba).
@export var title := ""

@export_group("Destellos")
## Destellos blancos antes de capturar la pantalla (B2W2: 2).
@export_range(0, 6) var flashes := 2
## Fotogramas de cada mitad del destello (de nada a blanco y vuelta; B2W2: 16).
@export_range(1, 60) var flash_frames := 16
@export var flash_color := Color.WHITE

@export_group("Final")
## Color al que acaba fundida la pantalla (B2W2: blanco o negro según el efecto).
@export var end_color := Color.WHITE
## Fotogramas del fundido final.
@export_range(1, 120) var end_fade_frames := 16
## Color de fondo detrás de la captura mientras se mueve (el clearColor de la DS: negro en los
## modelos y las celdas, blanco en columnas y expansión, gris 16/31 en el agua).
@export var background_color := Color.BLACK
## Velocidad (1 = la de la DS).
@export_range(0.1, 4.0, 0.05) var speed := 1.0
## Sonido al empezar el efecto (opcional).
@export var sound: AudioStream

@export_group("Modelo (MODEL)")
## Carpeta del efecto: graphics/encounter/models/<model_name>/model.glb y data/encounter/anims/<model_name>.json
@export var model_name := "wild_grass"
## El fundido final empieza estos fotogramas antes de acabar la animación (B2W2: 20).
@export var fade_before_end := 20
## Ángulo de visión de la cámara (B2W2: 40°) y su distancia en unidades del modelo.
@export var camera_fov := 40.0

@export_group("Agua (RIPPLE)")
@export var drops := 7
## Fotogramas entre gota y gota.
@export var drop_interval := 8
## Altura de cada gota (en unidades de la DS: 1 = FX16_ONE).
@export var drop_height := 0.25
## Fotogramas que el agua se sigue moviendo tras la última gota.
@export var settle_frames := 0
## El fundido empieza a estos fotogramas del comienzo.
@export var fade_delay := 50

@export_group("Cuadros (CELLS, COLUMNS, SPREAD)")
## Tamaño de los cuadros en tiles de 8 px de la DS (CELLS 4, COLUMNS y SPREAD 2).
@export var cell_tiles := 4


## Rutas del modelo y su animación.
func model_path() -> String:
	return "res://graphics/encounter/models/%s/model.glb" % model_name


func animation_path() -> String:
	return "res://data/encounter/anims/%s.json" % model_name
