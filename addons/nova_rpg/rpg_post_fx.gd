class_name RpgPostFX
extends CanvasLayer
## Posprocesado del mapa (shaders de pantalla completa) por encima del mapa y por debajo de los
## textos y menús del mapa (capa 6: sobre la vista de la cámara, capa 5; bajo la caja de
## mensajes, 10). Cada efecto es un shader con su flag de GameFlags (menú DEBUG > Shaders):
##   shader_overworld           acabado moderno del mapa (res://addons/nova_rpg/shaders/overworld_modern.gdshader)
##   shader_overworld_strength  su intensidad (0..100)
## RpgMap lo pone y lo quita solo (refresh_post_fx). Los parámetros del shader se cambian en el
## material (`material`) o con `RpgMap.post_fx_material` (un ShaderMaterial propio).

const SHADER := "res://addons/nova_rpg/shaders/overworld_modern.gdshader"

var rect: ColorRect
var material: ShaderMaterial


func _init(custom: ShaderMaterial = null) -> void:
	name = "PostFX"
	layer = 6
	rect = ColorRect.new()
	rect.name = "Overworld"
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	if custom != null:
		material = custom
	else:
		material = ShaderMaterial.new()
		material.shader = load(SHADER)
	rect.material = material
	add_child(rect)


func _ready() -> void:
	get_viewport().size_changed.connect(refresh)
	refresh()


## Aplica la intensidad del flag y el tamaño de la pantalla.
func refresh() -> void:
	var vs := get_viewport().get_visible_rect().size if is_inside_tree() else Vector2(640, 360)
	material.set_shader_parameter("pixel_size", Vector2(1.0 / vs.x, 1.0 / vs.y))
	material.set_shader_parameter("strength", GameFlags.value("shader_overworld_strength") / 100.0)
