class_name DatosTool
extends Control
## Pestaña «Datos» de Nova: los datos del juego sin el inspector de Godot (docs/NOVA_DATOS.md).
## Una sección por tipo de dato (Entrenadores, Encuentros, Tiendas, Objetos, Regalos), cada una con
## su lista, su formulario y Guardar, sobre los recursos del proyecto abierto (NovaProject).

## Nombre de la sección -> script (SeccionDatos).
const SECCIONES := [
	["Entrenadores", preload("res://main/Tool/datos/ui/seccion_entrenadores.gd")],
	["Encuentros", preload("res://main/Tool/datos/ui/seccion_encuentros.gd")],
	["Tiendas", preload("res://main/Tool/datos/ui/seccion_tiendas.gd")],
	["Objetos", preload("res://main/Tool/datos/ui/seccion_objetos.gd")],
	["Regalos", preload("res://main/Tool/datos/ui/seccion_regalos.gd")],
]

var proyecto: ProyectoDatos
var pestanas: TabBar
var secciones: Array[SeccionDatos] = []
var _sin_proyecto: Label
var _ruta_abierta := ""


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var margen := MarginContainer.new()
	margen.set_anchors_preset(Control.PRESET_FULL_RECT)
	for lado in ["left", "top", "right", "bottom"]:
		margen.add_theme_constant_override("margin_" + lado, 16)
	add_child(margen)
	var raiz := VBoxContainer.new()
	raiz.add_theme_constant_override("separation", 8)
	margen.add_child(raiz)
	pestanas = TabBar.new()
	pestanas.theme_type_variation = NovaEstilo.PESTANAS_SECCION
	raiz.add_child(pestanas)
	_sin_proyecto = NovaEstilo.etiqueta("Abre o crea un proyecto para editar sus datos.", NovaEstilo.TEXTO_SECUNDARIO)
	raiz.add_child(_sin_proyecto)
	for s: Array in SECCIONES:
		pestanas.add_tab(s[0])
		var sec: SeccionDatos = (s[1] as GDScript).new()
		sec.name = s[0]
		sec.hide()
		raiz.add_child(sec)
		secciones.append(sec)
	pestanas.tab_changed.connect(mostrar)
	visibility_changed.connect(func() -> void:
		if is_visible_in_tree():
			abrir_proyecto(NovaProject.path_project))
	abrir_proyecto(NovaProject.path_project)
	mostrar(0)


## Abre la carpeta de un proyecto ("" = ninguno). Si es el mismo, no hace nada (conserva los cambios).
func abrir_proyecto(ruta: String) -> void:
	if ruta == _ruta_abierta and proyecto != null:
		return
	_ruta_abierta = ruta
	proyecto = ProyectoDatos.abrir(ruta) if not ruta.is_empty() else null
	if proyecto != null and not proyecto.error.is_empty():
		proyecto = null
	_sin_proyecto.visible = proyecto == null
	for s in secciones:
		s.usar_proyecto(proyecto)


func mostrar(i: int) -> void:
	for j in secciones.size():
		secciones[j].visible = j == i
	if pestanas.current_tab != i:
		pestanas.current_tab = i


func seccion(nombre: String) -> SeccionDatos:
	for s in secciones:
		if s.name == nombre:
			return s
	return null
