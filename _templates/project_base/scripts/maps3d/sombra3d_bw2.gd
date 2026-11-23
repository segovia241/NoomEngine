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
##   detrás de los personajes. Aquí su profundidad es la de un plano vertical por el pie (`PLANO`,
##   Billboard3DBW2.VERTEX_PLANO), la mitad de adelantado que el de los actores; además se acerca un
##   poco a la cámara y se encoge en la misma proporción (se ve en el mismo sitio y del mismo tamaño).
## Se esconde mientras el actor no puede tenerla (FldeffShadow_Update; aquí, al surfear).

const TEXTURA := "res://graphics/bw2_campo/effects/kage.png"
## FldeffShadow_Init: alpha 19 (de 31).
const OPACIDAD := 19.0 / 31.0
## Adelanto hacia la cámara de la sombra (va tumbada en el suelo): lo justo para no pelearse con él,
## y menos que el plano de profundidad del actor (Jugador3DBW2.PROFUNDIDAD), que queda delante de ella.
const ADELANTO := Jugador3DBW2.PROFUNDIDAD / 4.0
## Plano de profundidad de la sombra (Billboard3DBW2.VERTEX_PLANO): vertical por el pie y la mitad de
## adelantado que el de los actores, como B2W2 dibuja los efectos (objectProjectionMatrixOffset / 2).
## Queda por delante del suelo de alrededor (si no, con solo `ADELANTO` el suelo la tapaba a trozos
## donde no es plano) y por detrás del plano del actor (Jugador3DBW2.PROFUNDIDAD), que la tapa.
const PLANO := Jugador3DBW2.PROFUNDIDAD / 2.0
## Lado del cuadro tumbado, en unidades (FIELD_EFFECT_SCALE 8 × ±1).
const LADO := 16.0
## FldeffShadow_Draw: pos.y += FX32_ONE.
const ALTURA := 1.0
## Cuánto se lleva hacia atrás (alejándose de la cámara, en horizontal), en unidades. B2W2 la centra
## en los pies y la elipse (9 de fondo) asoma por delante de ellos; en Nova se prefiere detrás: con
## 2,5 el borde de delante de la elipse queda 2 píxeles por delante de los pies. 0 = como B2W2.
@export var atras := 2.5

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
	# La dirección de la cámara en horizontal, la misma para todas las sombras (BillboardActorScene_Draw
	# gira FACE_CAMERA_Y_FLAT con camPos − target, no hacia cada actor): si se girara hacia la cámara
	# desde cada actor, las de los NPC a un lado de la pantalla saldrían torcidas.
	var horizontal := cam.global_basis.z
	horizontal.y = 0.0
	if horizontal.length() < 0.001:
		horizontal = Vector3.BACK
	horizontal = horizontal.normalized()
	var punto := pie + Vector3.UP * ALTURA - horizontal * atras
	var hacia_cam := cam.global_position - punto
	var dist := hacia_cam.length()
	if dist < 1.0:
		return
	# Hacia la cámara `ADELANTO` y encogida en la misma proporción: la misma imagen, más delante.
	var k := 1.0 - minf(ADELANTO, dist * 0.5) / dist
	var centro := cam.global_position - hacia_cam * k
	# FACE_CAMERA_Y_FLAT: girada solo en horizontal hacia la cámara y tumbada (el cuadro, en XY,
	# pasa a XZ con la cara hacia arriba).
	poner_plano(_material, pie, PLANO)
	var yaw := atan2(horizontal.x, horizontal.z)
	var b := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -PI / 2.0)
	global_transform = Transform3D(b.scaled_local(Vector3(LADO * k, LADO * k, 1.0)), centro)
