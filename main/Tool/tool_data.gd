extends Resource
class_name ToolData


@export var title: String
@export var icon: Texture2D
@export var scene: PackedScene
## Mostrar la pestaña en la barra de herramientas. Una herramienta oculta sigue en la lista
## (y su escena y código siguen funcionando); solo no se ve su pestaña.
@export var visible: bool = true
