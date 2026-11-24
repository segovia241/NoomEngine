class_name SelectorDex
extends BattleSearchPicker
## Botón con lista filtrable de especies, movimientos, objetos o habilidades del Dex de combate
## (el de Battle Lab: BattleTeamEditor.catalog). El catálogo se carga al abrir la lista por
## primera vez, no al crear el formulario.

## "species", "moves", "items" o "abilities".
var tabla: String = "species"
var generacion: int = 9


static func crear(tabla_dex: String, valor: String, vacio := "(ninguno)", al_elegir := Callable()) -> SelectorDex:
	var s := SelectorDex.new()
	s.tabla = tabla_dex
	s.empty_text = vacio
	s.set_value(valor)
	if al_elegir.is_valid():
		s.picked.connect(al_elegir)
	return s


func _init() -> void:
	super._init()
	pressed.disconnect(_open)
	pressed.connect(func() -> void:
		if entries.is_empty():
			entries = BattleTeamEditor.catalog(generacion).get(tabla, [])
		_open())
	custom_minimum_size = Vector2(150, 0)
