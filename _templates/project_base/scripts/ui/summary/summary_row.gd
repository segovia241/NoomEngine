@tool
class_name SummaryRow
extends Control
## Una fila de datos de la ficha: el nombre a la izquierda, el valor en `columna_valor` y una línea
## fina debajo. El valor es texto, o lo que se ponga como hijo del nodo `%Valor` (una etiqueta de tipo,
## una barra...). Escena: scenes/ui/summary/summary_row.tscn.

@export var nombre := "Nombre":
	set(v): nombre = v; _actualizar()
@export var valor := "":
	set(v): valor = v; _actualizar()
## Dónde empieza el valor (píxeles desde la izquierda).
@export var columna_valor := 72.0:
	set(v): columna_valor = v; _actualizar()
## Valor a la derecha de la fila (los números).
@export var valor_a_la_derecha := false:
	set(v): valor_a_la_derecha = v; _actualizar()
@export var linea := true:
	set(v): linea = v; queue_redraw()
## El nombre sobre una franja oscura inclinada de `ancho_nombre` (la lista de estadísticas).
@export var nombre_oscuro := false:
	set(v): nombre_oscuro = v; _actualizar()
@export var ancho_nombre := 66.0:
	set(v): ancho_nombre = v; _actualizar()
@export var color_franja := SummaryStyle.OSCURO_2
## Fondo resaltado de la fila (alfa 0 = ninguno): la estadística que sube la naturaleza.
@export var color_resalte := Color(0, 0, 0, 0):
	set(v): color_resalte = v; queue_redraw()
@export var color_linea := SummaryStyle.LINEA
@export var color_nombre := SummaryStyle.TEXTO
@export var color_valor := SummaryStyle.TEXTO
## Color del valor resaltado (`resaltar`): el de la naturaleza que sube, por ejemplo.
@export var sombra := SummaryStyle.TEXTO_SOMBRA

var _nombre: Label
var _valor: Label


func _ready() -> void:
	_nombre = get_node_or_null("Nombre") as Label
	if _nombre == null:
		_nombre = SummaryStyle.etiqueta()
		_nombre.name = "Nombre"
		add_child(_nombre)
	_valor = get_node_or_null("Valor") as Label
	if _valor == null:
		_valor = SummaryStyle.etiqueta()
		_valor.name = "Valor"
		_valor.unique_name_in_owner = true
		add_child(_valor)
	resized.connect(_actualizar)
	_actualizar()


## Pone el valor con un color (p. ej. el de la naturaleza).
func poner(texto: String, letra := Color(0, 0, 0, 0)) -> void:
	valor = texto
	if _valor != null:
		SummaryStyle.estilo(_valor, letra if letra.a > 0.0 else color_valor, sombra)


func nodo_valor() -> Control:
	return _valor


func _actualizar() -> void:
	if _nombre == null:
		return
	if nombre_oscuro:
		SummaryStyle.estilo(_nombre, SummaryStyle.TEXTO_CLARO if color_nombre == SummaryStyle.TEXTO else color_nombre, SummaryStyle.TEXTO_CLARO_SOMBRA)
	else:
		SummaryStyle.estilo(_nombre, color_nombre, sombra)
	_nombre.text = nombre
	_nombre.position = Vector2(8 if nombre_oscuro else 2, (size.y - 16) / 2.0)
	_valor.text = valor
	if _valor.material == null:
		SummaryStyle.estilo(_valor, color_valor, sombra)
	_valor.position = Vector2(columna_valor, (size.y - 16) / 2.0)
	if valor_a_la_derecha:
		_valor.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_valor.size = Vector2(size.x - columna_valor - 2, 16)
	else:
		_valor.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	queue_redraw()


func _draw() -> void:
	if color_resalte.a > 0.0:
		draw_rect(Rect2(ancho_nombre if nombre_oscuro else 0.0, 1, size.x - (ancho_nombre if nombre_oscuro else 0.0), size.y - 2), color_resalte)
	if nombre_oscuro:
		draw_colored_polygon(PackedVector2Array([Vector2(0, 1), Vector2(ancho_nombre + 8, 1), Vector2(ancho_nombre, size.y - 1),
			Vector2(0, size.y - 1)]), color_franja)
		draw_rect(Rect2(0, 1, 3, size.y - 2), SummaryStyle.AZUL)
	if linea:
		draw_line(Vector2(0, size.y - 0.5), Vector2(size.x, size.y - 0.5), color_linea, 1.0)
