class_name SummaryPageMoves
extends SummaryPage
## Página 3 de la ficha: movimientos (como p_sta_skill.c de B2W2): las cuatro casillas arriba, en dos
## columnas (1 y 2 a la izquierda, 3 y 4 a la derecha), y debajo, a lo ancho, el detalle del elegido:
## el icono del Pokémon, su tipo, categoría, potencia, precisión y PP a la izquierda y su descripción a
## la derecha. Escena: scenes/ui/summary/summary_page_moves.tscn.
##
## Vista general: se ve el primero (o el último elegido); arriba / abajo cambian de Pokémon. A entra
## en la página: arriba / abajo eligen movimiento en orden (1, 2, 3, 4), izquierda / derecha pasan de
## columna, X reordena (marca uno, elige otro y X o A los
## cambia), A es la acción del movimiento (&"mov_elegido": por defecto, nada; p. ej. un recordador de
## movimientos), B vuelve. Acciones: &"mov_elegido", &"mov_reordenar", &"mov_cambiados".

@export var texto_reordenar := "Reordenar"
@export var texto_cambiar := "Cambiar aquí"

var cursor := 0
var marcado := -1
var _t := 0.0


func _ready() -> void:
	if botones_interaccion.is_empty():
		botones_interaccion = [["X", texto_reordenar]]


func _slots() -> Array:
	return [%Mov0, %Mov1, %Mov2, %Mov3]


func _mostrar(p: PartyPokemon) -> void:
	%Cabecera.mostrar(p)
	cursor = clampi(cursor, 0, maxi(p.moves.size() - 1, 0))
	var s := _slots()
	for i in s.size():
		s[i].mostrar(p, i)
		# El cursor solo se ve dentro de la página.
		s[i].seleccionada = interactuando and i == cursor
		s[i].marcada = i == marcado
	_icono(p)
	_detalle()


## El icono del Pokémon (StorageSlot.icon_frames: el de menú o su sprite), que alterna sus cuadros.
func _icono(p: PartyPokemon) -> void:
	var cuadros := StorageSlot.icon_frames(p)
	%Icono.set_meta("cuadros", cuadros)
	%Icono.texture = cuadros[0] if not cuadros.is_empty() else null


func _process(delta: float) -> void:
	if not visible or not %Icono.has_meta("cuadros"):
		return
	var cuadros: Array = %Icono.get_meta("cuadros")
	if cuadros.size() > 1:
		_t += delta
		%Icono.texture = cuadros[int(_t * 4.0) % cuadros.size()]


func _detalle() -> void:
	if pokemon == null:
		return
	var id := pokemon.moves[cursor] if cursor < pokemon.moves.size() else ""
	var mv: BattleMove = BattleDex.get_move(id) if not id.is_empty() else null
	%Detalle.visible = mv != null
	if mv == null:
		return
	%NombreMov.text = mv.name
	%TipoMov.tipo = String(mv.type.id) if mv.type != null else "normal"
	%Categoria.tipo = "categoria:" + mv.category.to_lower()
	%TextoCategoria.text = String(SummaryData.CATEGORIAS.get(mv.category, mv.category))
	%Potencia.text = str(mv.base_power) if mv.base_power > 0 else "-"
	%Precision.text = "-" if mv.always_hits else str(mv.accuracy)
	%PPMov.text = str(pokemon.move_max_pp(cursor))
	var desc := SummaryData.descripcion_movimiento(id)
	%DescripcionMov.text = String(dato(&"descripcion_movimiento", desc if not desc.is_empty() else "-"))


func puede_interactuar() -> bool:
	return pokemon != null and not pokemon.moves.is_empty()


func empezar_interaccion() -> void:
	super()
	marcado = -1
	if pokemon != null:
		_mostrar(pokemon)


func terminar_interaccion() -> void:
	super()
	marcado = -1
	if pokemon != null:
		_mostrar(pokemon)


func entrada(nuevas: int) -> bool:
	if pokemon == null:
		return false
	var n := pokemon.moves.size()
	if nuevas & (RpgInput.UP | RpgInput.DOWN) and n > 0:
		cursor = wrapi(cursor + (1 if nuevas & RpgInput.DOWN else -1), 0, n)
		sonido(&"cursor")
		_mostrar(pokemon)
		return true
	if nuevas & (RpgInput.LEFT | RpgInput.RIGHT) and n > 2:
		# La otra columna, en la misma fila (si allí no hay movimiento, el último).
		var otro := cursor + 2 if cursor < 2 else cursor - 2
		cursor = mini(otro, n - 1)
		sonido(&"cursor")
		_mostrar(pokemon)
		return true
	if marcado >= 0:
		if nuevas & (RpgInput.X | RpgInput.A):
			if marcado != cursor:
				_cambiar(marcado, cursor)
			marcado = -1
			botones_interaccion = [["X", texto_reordenar]]
			actualizar_botones()
			_mostrar(pokemon)
		return true
	if nuevas & RpgInput.X:
		if not hacer(&"mov_reordenar", cursor) and n > 1:
			marcado = cursor
			botones_interaccion = [["X", texto_cambiar]]
			actualizar_botones()
			_mostrar(pokemon)
		return true
	if nuevas & RpgInput.A:
		hacer(&"mov_elegido", cursor)
		return true
	return true


## Cambia dos movimientos de sitio con sus PP y Más PP.
func _cambiar(a: int, b: int) -> void:
	var p := pokemon
	var m := p.moves[a]
	p.moves[a] = p.moves[b]
	p.moves[b] = m
	if p.move_pp.size() > maxi(a, b):
		var x := p.move_pp[a]
		p.move_pp[a] = p.move_pp[b]
		p.move_pp[b] = x
	if p.pp_ups.size() > maxi(a, b):
		var y := p.pp_ups[a]
		p.pp_ups[a] = p.pp_ups[b]
		p.pp_ups[b] = y
	sonido(&"cambio")
	hacer(&"mov_cambiados", [a, b])
