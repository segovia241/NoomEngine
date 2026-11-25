class_name ReflejoAgua3D
extends Node
## El reflejo del agua nativa (AguaTiles3D): la escena vista por una cámara espejo de la del juego respecto
## al plano del agua, dibujada en un SubViewport pequeño que el shader del agua muestrea por pantalla. Es un
## reflejo plano de verdad (árboles, casas, personajes, cielo), barato: una segunda pasada a ESCALA del
## tamaño. Vale para un plano de agua (una altura): el del primer nodo de agua que refleje.
##
## Desde debajo del agua el suelo taparía la vista: va en una capa de dibujo que la cámara espejo no mira.
## La cámara espejo lleva la base a derechas (si no, se invertirían las caras): su imagen queda volteada en
## horizontal y el shader la muestrea con la u al revés.
## La crea CapaTiles3D en el juego si algún tile de agua nativa pide `reflejo`; en el editor no hay.

## Capa de dibujo del suelo de los tiles y del agua: la cámara espejo no la ve (el suelo se dibuja por las
## dos caras y, desde debajo, lo taparía todo). Las demás cámaras la ven como cualquier otra.
const CAPA_SUELO := 1 << 9
## Tamaño del reflejo respecto a la pantalla.
const ESCALA := 0.5

## Altura del plano del agua.
var altura := 0.0
## Materiales del agua que lo usan: {ShaderMaterial: cuánto reflejan}.
var materiales := {}

var _vista: SubViewport
var _camara: Camera3D


func _ready() -> void:
	_vista = SubViewport.new()
	_vista.name = "Vista"
	_vista.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_vista.msaa_3d = Viewport.MSAA_DISABLED
	add_child(_vista)
	_camara = Camera3D.new()
	_camara.name = "Espejo"
	_vista.add_child(_camara)
	_camara.current = true
	# Después de que el juego mueva su cámara.
	process_priority = 1000
	for m: ShaderMaterial in materiales:
		m.set_shader_parameter("reflejo", _vista.get_texture())
		m.set_shader_parameter("reflexion", float(materiales[m]))


func _exit_tree() -> void:
	for m: ShaderMaterial in materiales:
		m.set_shader_parameter("reflexion", 0.0)


func _process(_delta: float) -> void:
	var vp := get_viewport()
	var cam := vp.get_camera_3d() if vp != null else null
	if cam == null:
		return
	if _vista.world_3d != vp.find_world_3d():
		_vista.world_3d = vp.find_world_3d()
	var tam := Vector2i((vp.get_visible_rect().size * ESCALA).max(Vector2(16, 16)))
	if _vista.size != tam:
		_vista.size = tam
	_camara.projection = cam.projection
	_camara.fov = cam.fov
	_camara.size = cam.size
	_camara.near = cam.near
	_camara.far = cam.far
	_camara.keep_aspect = cam.keep_aspect
	_camara.h_offset = cam.h_offset
	_camara.v_offset = cam.v_offset
	_camara.environment = cam.environment
	_camara.cull_mask = cam.cull_mask & ~CAPA_SUELO
	_camara.global_transform = espejo(cam.global_transform, altura)


## La cámara `t` reflejada en el plano horizontal de altura `h`, con la base a derechas.
static func espejo(t: Transform3D, h: float) -> Transform3D:
	var p := t.origin
	p.y = 2.0 * h - p.y
	var y := t.basis.y
	y.y = -y.y
	var z := t.basis.z
	z.y = -z.y
	return Transform3D(Basis(y.cross(z).normalized(), y.normalized(), z.normalized()), p)
