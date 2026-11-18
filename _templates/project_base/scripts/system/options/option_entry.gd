@tool
class_name OptionEntry
extends Resource
## Una fila de las Opciones (OptionsMenu.entries): un ajuste de GameSettings, con su nombre, su
## explicación (la de abajo, como en B2W2) y sus valores:
##   CHOICE  valores a elegir con ←/→ (`choices`, los textos; `values`, lo que se guarda: si está
##           vacío, el número de la opción 0, 1, 2...)
##   SLIDER  un número de `min_value` a `max_value` en pasos de `step` (los volúmenes)
## Los textos pueden ser claves de res://translations/nova.csv.

enum Kind { CHOICE, SLIDER }

## Nombre del ajuste en GameSettings (GameSettings.define para los propios).
@export var setting := ""
@export var label := ""
@export_multiline var description := ""
@export var kind: Kind = Kind.CHOICE
@export_group("Valores a elegir")
@export var choices: PackedStringArray = []
@export var values: Array = []
@export_group("Barra")
@export var min_value := 0
@export var max_value := 100
@export var step := 10
@export var suffix := "%"


func choice_count() -> int:
	return choices.size()


## Lo que se guarda para la opción `i` (CHOICE).
func value_at(i: int) -> Variant:
	return values[i] if i < values.size() else i


## La opción que corresponde a un valor (CHOICE; 0 si no está).
func index_of(v: Variant) -> int:
	for i in choices.size():
		var w: Variant = value_at(i)
		if typeof(w) == typeof(v) and w == v:
			return i
		if (w is int or w is float) and (v is int or v is float) and is_equal_approx(float(w), float(v)):
			return i
	return 0


## El valor siguiente (dir = -1 o 1) a partir de `v`.
func stepped(v: Variant, dir: int) -> Variant:
	if kind == Kind.SLIDER:
		return clampi(int(v) + dir * step, min_value, max_value)
	if choices.is_empty():
		return v
	return value_at(clampi(index_of(v) + dir, 0, choices.size() - 1))


static func make_choice(setting_name: String, text: String, help: String, texts: PackedStringArray, vals: Array = []) -> OptionEntry:
	var e := OptionEntry.new()
	e.setting = setting_name
	e.label = text
	e.description = help
	e.choices = texts
	e.values = vals
	return e


static func make_slider(setting_name: String, text: String, help: String, lo := 0, hi := 100, by := 10) -> OptionEntry:
	var e := OptionEntry.new()
	e.setting = setting_name
	e.label = text
	e.description = help
	e.kind = Kind.SLIDER
	e.min_value = lo
	e.max_value = hi
	e.step = by
	return e
