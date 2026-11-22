class_name Sombra3DBW2
extends Billboard3DBW2
## La sombra de un actor en un mapa 3D de B2W2 (fldeff_shadow.c de pokebw2): un billboard de la
## textura `kage` (recurso 47 del archivo de efectos del campo, 16×16: una elipse de 14×9 gris
## oscuro) a opacidad 19/31, que sigue al actor un poco por encima de sus pies (pos.y + 1,
## FldeffShadow_Draw) y se esconde mientras el actor no puede tenerla (FldeffShadow_Update; aquí,
## al surfear). Va un poco por detrás del sprite del actor (`ADELANTO`), así que el sprite la tapa
## donde se cruzan y la sombra asoma por debajo de los pies.

const TEXTURA := "res://graphics/bw2_campo/effects/kage.png"
## FldeffShadow_Init: alpha 19 (de 31).
const OPACIDAD := 19.0 / 31.0
## El sprite del actor va a 28 (Jugador3DBW2.ADELANTO): la sombra, justo detrás.
const ADELANTO := 24.0
## FldeffShadow_Draw: pos.y += FX32_ONE.
const ALTURA := 1.0

static var _textura: Texture2D


func _init() -> void:
	super(textura(), Vector2i(16, 16), OPACIDAD)
	name = "Sombra"
	ancla = Vector2(0.5, 0.5)


static func textura() -> Texture2D:
	if _textura == null and ResourceLoader.exists(TEXTURA):
		_textura = load(TEXTURA) as Texture2D
	return _textura


## Bajo los pies (`pie`, en el suelo) del actor, a `escala` píxeles de pantalla por píxel.
func seguir(cam: Camera3D, alto: float, pie: Vector3, escala: int) -> void:
	colocar(cam, alto, pie + Vector3.UP * ALTURA, ADELANTO, escala)
