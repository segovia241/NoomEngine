class_name Sombra3DBW2
extends Billboard3DBW2
## La sombra de un actor en un mapa 3D de B2W2 (fldeff_shadow.c de pokebw2): la textura `kage`
## (recurso 47 del archivo de efectos del campo, 16×16: una elipse de 14×9 gris oscuro) a opacidad
## 19/31, **tumbada en el suelo** bajo los pies del actor. Como B2W2:
## - Tipo BILLBOARD_ACTOR_TYPE_FACE_CAMERA_Y_FLAT (FldeffShadow_Init, el 3 de
##   BillboardActorSys_ExecActorRequests): plana en el suelo, solo girada en horizontal hacia la cámara
##   (BillboardActorScene_Draw: vértices (x, 0, z), G3_Scale(scaleX, 1, scaleY)). Antes se dibujaba de
##   pie mirando a la cámara, como un sprite: la elipse subía por detrás de las piernas y los
##   personajes parecían flotar.
## - Tamaño: escala 1 en la escena de efectos (FIELD_EFFECT_SCALE 8) con el cuadro de ±1: 16 × 16
##   unidades, una casilla (un texel por unidad).
## - Altura: los pies + 1 (FldeffShadow_Draw: pos.y += FX32_ONE).
## - Profundidad: la escena de efectos se dibuja con la mitad del adelanto de los actores
##   (FieldRenderPhase2_Fieldmap: objectProjectionMatrixOffset / 2): por delante del suelo, por
##   detrás de los personajes. Aquí se acerca a la cámara y se encoge en la misma proporción, así
##   que se ve en el mismo sitio y del mismo tamaño.
## Se esconde mientras el actor no puede tenerla (FldeffShadow_Update; aquí, al surfear).

const TEXTURA := "res://graphics/bw2_campo/effects/kage.png"
## FldeffShadow_Init: alpha 19 (de 31).
const OPACIDAD := 19.0 / 31.0
## La mitad del adelanto de los actores (objectProjectionMatrixOffset / 2).
const ADELANTO := Jugador3DBW2.ADELANTO / 2.0
## Lado del cuadro tumbado, en unidades (FIELD_EFFECT_SCALE 8 × ±1).
const LADO := 16.0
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


## Tumbada en el suelo bajo los pies (`pie`, en el suelo) del actor, girada en horizontal hacia
## la cámara. `alto` y `escala` no se usan (la sombra va en perspectiva, como en la DS); están para
## que se llame igual que Billboard3DBW2.colocar.
func seguir(cam: Camera3D, _alto: float, pie: Vector3, _escala: int) -> void:
	if cam == null or not is_inside_tree():
		return
	var punto := pie + Vector3.UP * ALTURA
	var hacia_cam := cam.global_position - punto
	var dist := hacia_cam.length()
	if dist < 1.0:
		return
	# Hacia la cámara `ADELANTO` y encogida en la misma proporción: la misma imagen, más delante.
	var k := 1.0 - minf(ADELANTO, dist * 0.5) / dist
	var centro := cam.global_position - hacia_cam * k
	# FACE_CAMERA_Y_FLAT: girada solo en horizontal hacia la cámara y tumbada (el cuadro, en XY,
	# pasa a XZ con la cara hacia arriba).
	var yaw := atan2(hacia_cam.x, hacia_cam.z)
	var b := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -PI / 2.0)
	global_transform = Transform3D(b.scaled_local(Vector3(LADO * k, LADO * k, 1.0)), centro)
