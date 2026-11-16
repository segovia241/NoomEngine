@tool
class_name BattleCameraSettings
extends Resource
## Ajustes de la cámara dinámica de combate (estilo Pokémon Black 2 / White 2). Todo es
## opcional: un BattleStage sin ajustes usa estos valores por defecto.
##
## La cámara trabaja con encuadres: el encuadre de referencia (el normal del combate), acercarse
## al que ataca, al que recibe, alejarse para ver todo el campo (dobles, ataques a varios) y la
## presentación. Cada cambio es una transición suave y al final vuelve al encuadre normal.

## Escala del encuadre normal. 1 = píxeles exactos (el fondo de 512 px se completa a los lados
## con su reflejo); 1.25 = el fondo ocupa justo los 640 px de ancho, pero corta el cielo y la
## cabeza de los Pokémon rivales grandes.
@export var base_zoom := 1.0
## Encuadre normal automático: centrado en el fondo y con su borde de abajo justo encima de la
## caja de mensajes. Si se desactiva, el centro es base_center.
@export var auto_frame := true
## Punto del escenario (coordenadas de Essentials, fondo 512×288) en el centro de la pantalla.
@export var base_center := Vector2(256, 210)

@export_group("Encuadres (multiplican el zoom normal)")
## Acercamiento al Pokémon que usa el movimiento.
@export var user_zoom := 1.15
## Acercamiento al Pokémon que recibe el movimiento.
@export var target_zoom := 1.25
## Alejamiento para ver todo el campo (ataques a varios, dobles y triples).
@export var wide_zoom := 0.92
## Acercamiento inicial de la presentación (sobre el rival).
@export var intro_zoom := 1.6

@export_group("B2W2")
## Encuadres de B2W2 (btlv_effvm.c, presets SINGLE_ENEMY/SINGLE_PLAYER): al enfocar al rival la
## cámara avanza y lo ve ×1,5; al enfocar al lado del jugador retrocede un poco (×0,91).
@export var foe_zoom := 1.5
@export var player_zoom := 0.91
## Píxeles por unidad 3D de B2W2, para la amplitud de los temblores (CameraShake).
@export var shake_px_per_unit := 41.0
## Vuelta al encuadre normal al acabar un movimiento (CameraMovePreset 1, 8, 16, 0, 8).
@export var return_frames := 16
@export var return_brake := 8
## Pausa en cada encuadre de un movimiento (donde B2W2 reproduce la animación del ataque).
@export var shot_hold := 0.25

@export_group("Tiempos (segundos)")
## Duración de cada transición de encuadre.
@export var move_duration := 0.35
## Tiempo que se mantiene cada encuadre de un ataque.
@export var hold_duration := 0.3
## Duración de la vuelta al encuadre normal.
@export var return_duration := 0.45
## Duración de la presentación (del rival al encuadre normal).
@export var intro_duration := 1.4
## Curva de las transiciones.
@export var transition: Tween.TransitionType = Tween.TRANS_SINE
@export var easing: Tween.EaseType = Tween.EASE_IN_OUT

@export_group("Reposo")
## Balanceo lento de la cámara mientras se eligen acciones (píxeles; 0 = quieta). En B2W2 no
## está confirmado que exista, por eso viene apagado.
@export var idle_sway := 0.0
## Periodo del balanceo, en segundos.
@export var idle_period := 6.0
