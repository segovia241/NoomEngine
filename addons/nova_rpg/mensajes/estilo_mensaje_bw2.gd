@tool
class_name EstiloMensajeBW2
extends Resource
## Cómo se ve y se comporta una caja de mensajes (RpgMessageBox), como las de B2W2
## (src/ov036/talkmsgwin.c, field_msgbg.c, src/system/printsys.c). La plantilla trae las de B2W2 en
## data/mensajes/ (dialogo, grito, pensamiento, cartel_0…3, sistema); para otra, un .tres más con este
## script (y, si quieres, tus propias imágenes: el marco es una tira de piezas de 8×8).
##
## Medidas en píxeles de la DS (la caja se dibuja a ×`escala`; Nova pone la DS a ×2 en 640×360).

## Cómo se colocan las piezas del marco.
enum Marco {
	DIALOGO_NORMAL, ## Diálogo de B2W2: 1 esquina, 3 arriba, 4 lado (el resto, volteadas).
	DIALOGO_PINCHOS, ## Grito: 9 esquina, 0xa y 0xb junto a ella, 6 arriba, 7 lado.
	DIALOGO_ONDULADO, ## Pensamiento: 0xc esquina, 0x11 y 0x12 junto a ella, 0xe arriba, 0xf lado.
	CARTEL, ## Carteles: 6×3 piezas, bordes laterales de 2 piezas (field_msgbg.c MsgBGPrinter_DrawBgWinFrame).
	NUEVE, ## Ventanas del sistema: 3×3 piezas (esquinas, bordes y centro).
}

## Dónde va la caja.
enum Posicion {
	ABAJO,
	ARRIBA,
	## Como ActorMsgWin_CreateAtAutoPos: abajo si quien habla está en la mitad de arriba de la
	## pantalla; si no, arriba. Sin nadie que hable, abajo.
	AUTO,
}

@export_group("Marco")
## La tira de piezas de 8×8 del marco (graphics/ui/mensajes/marco_dialogo.png, cartel_N.png…).
@export var textura_marco: Texture2D
@export var marco: Marco = Marco.DIALOGO_NORMAL
## Color del interior de la caja.
@export var color_fondo := Color(1, 1, 1)
## Cola hacia quien habla (los diálogos de B2W2 la tienen).
@export var con_cola := true
@export var textura_cola: Texture2D
## Color del borde de la cola (la cola es blanca con el borde gris del marco).
@export var color_borde_cola := Color(0.643, 0.643, 0.643)

@export_group("Texto")
## Fuente de mapa de bits con la letra en rojo, la sombra en verde y el tercer color en azul
## (graphics/ui/mensajes/fuente_bw2.fnt, la de B2W2); el material la pinta con estos colores.
@export var fuente: Font
@export var color_letra := Color8(90, 82, 82)
@export var color_sombra := Color8(164, 164, 172)
@export var color_extra := Color8(0, 0, 0)
## Líneas que caben (B2W2: 2, de 16 píxeles).
@export_range(1, 6) var lineas := 2
@export var alto_linea := 16
## Margen del texto dentro de la caja (izquierda, arriba).
@export var margen := Vector2i(1, 0)

@export_group("Caja")
@export var posicion: Posicion = Posicion.AUTO
## Ancho en piezas de 8 (0 = toda la pantalla menos 1 pieza a cada lado, como B2W2).
@export var ancho_piezas := 0
## Separación del borde de la pantalla, en piezas (B2W2: 1).
@export var separacion_piezas := 1

@export_group("Animación")
## Se abre creciendo desde la punta de la cola (B2W2: 8 fotogramas a 30) y se cierra (4).
@export var abrir_creciendo := true
@export var fotogramas_abrir := 8
@export var fotogramas_cerrar := 4
## Entra y sale deslizándose desde abajo (los carteles de B2W2: 12 píxeles por fotograma a 30).
@export var deslizar := false
@export var velocidad_deslizar := 12

@export_group("Flecha")
## El cursor de «pulsa A» (graphics/ui/mensajes/flecha.png), en la esquina de abajo a la derecha
## del texto, que sube y baja 0, 1 y 2 píxeles cada 4 fotogramas (MsgBGCursor de field_msgbg.c).
@export var flecha: Texture2D

@export_group("Sonido")
## Sonido al pulsar A para seguir (vacío = ninguno; B2W2 no pone).
@export var sonido_seguir: AudioStream
