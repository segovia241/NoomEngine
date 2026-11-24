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
##
## Modo olvidar (PSTATUS_MODE_FORGET_MOVE de B2W2, p_sta_skill.c; lo abre SummaryScreen con la opción
## "olvidar"): una quinta casilla (%MovNuevo) con el movimiento que quiere aprender, donde empieza el
## cursor. A sobre uno de los cuatro lo marca (PLATE_ANIM_HELD), el cursor pasa al nuevo y A otra vez
## lo olvida (B quita la marca); A sobre el nuevo (o B sin marca) es no olvidar ninguno. Los de MO no se
## pueden elegir (texto_mo) salvo con `puede_olvidar_mo` (PSTATUS_MODE_FORGET_HM).
## Acción: &"mov_olvidar" (datos: el índice, o -1 si no olvida ninguno).

@export var texto_reordenar := "Reordenar"
@export var texto_cambiar := "Cambiar aquí"
@export_group("Modo olvidar")
@export var texto_elegir_olvido := "Elegir"
@export var texto_olvidar := "Olvidar"
## PokemonSummary_Text_HmMovesCantForgotten.
@export var texto_mo := "Los movimientos de MO no se pueden olvidar ahora."
## La disposición en este modo (las casillas, más bajas, dejan sitio a la del movimiento nuevo).
@export var olvidar_alto_casilla := 32.0
@export var olvidar_filas: PackedFloat32Array = [38.0, 74.0]
@export var olvidar_y_nuevo := 110.0
@export var olvidar_y_detalle := 146.0

var cursor := 0
var marcado := -1
## Modo olvidar: el movimiento que quiere aprender ("" = ficha normal).
var nuevo := ""
var puede_olvidar_mo := false
## Lo decidido en el modo olvidar: el índice del que se olvida, o -1 (ninguno).
var olvido := -1
var _t := 0.0
var _rects := {}
var _aviso := ""


func _ready() -> void:
	if botones_interaccion.is_empty():
		botones_interaccion = [["X", texto_reordenar]]


func _slots() -> Array:
	return [%Mov0, %Mov1, %Mov2, %Mov3]


func modo_olvidar() -> bool:
	return not nuevo.is_empty()


## La casilla del movimiento nuevo (en la escena, %MovNuevo; si una escena propia no la trae, se crea).
func _casilla_nueva() -> SummaryMoveSlot:
	var c := get_node_or_null("%MovNuevo") as SummaryMoveSlot
	if c == null:
		c = get_node_or_null("MovNuevo") as SummaryMoveSlot
	if c == null:
		c = (load("res://scenes/ui/summary/summary_move_slot.tscn") as PackedScene).instantiate()
		c.name = "MovNuevo"
		c.visible = false
		add_child(c)
		var m0: Control = %Mov0
		c.position = Vector2((size.x - m0.size.x) / 2.0, olvidar_y_nuevo)
		c.size = Vector2(m0.size.x, olvidar_alto_casilla)
	return c


## Entra en el modo olvidar con el movimiento `mv` (o sale con ""): coloca las casillas.
func poner_modo_olvidar(mv: String, con_mo := false) -> void:
	nuevo = BattleUtils.to_id(mv) if not mv.is_empty() else ""
	puede_olvidar_mo = con_mo
	marcado = -1
	_aviso = ""
	var nodos: Array = _slots() + [%Detalle]
	if _rects.is_empty():
		for n in nodos:
			_rects[n] = Rect2((n as Control).position, (n as Control).size)
	var cn := _casilla_nueva()
	cn.visible = modo_olvidar()
	if not modo_olvidar():
		for n in nodos:
			(n as Control).position = _rects[n].position
			(n as Control).size = _rects[n].size
		botones_interaccion = [["X", texto_reordenar]]
		return
	var s := _slots()
	for i in s.size():
		var r: Rect2 = _rects[s[i]]
		(s[i] as Control).position = Vector2(r.position.x, olvidar_filas[i % 2])
		(s[i] as Control).size = Vector2(r.size.x, olvidar_alto_casilla)
	(%Detalle as Control).position.y = olvidar_y_detalle
	cn.movimiento = nuevo
	var mvd := BattleDex.get_move(nuevo)
	var pp := mvd.pp if mvd != null else 0
	cn.pp = Vector2i(pp, pp)
	cursor = 4
	botones_interaccion = [["A", texto_elegir_olvido]]


func _mostrar(p: PartyPokemon) -> void:
	%Cabecera.mostrar(p)
	cursor = clampi(cursor, 0, 4 if modo_olvidar() else maxi(p.moves.size() - 1, 0))
	var s := _slots()
	for i in s.size():
		s[i].mostrar(p, i)
		# El cursor solo se ve dentro de la página.
		s[i].seleccionada = interactuando and i == cursor
		s[i].marcada = i == marcado
	if modo_olvidar():
		var cn := _casilla_nueva()
		cn.seleccionada = cursor == 4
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
	if modo_olvidar() and cursor == 4:
		id = nuevo
	var mv: BattleMove = BattleDex.get_move(id) if not id.is_empty() else null
	%Detalle.visible = mv != null
	if mv == null:
		return
	%NombreMov.text = mv.name
	%TipoMov.tipo = String(mv.type.id) if mv.type != null else "normal"
	%Categoria.tipo = "categoria:" + mv.category.to_lower()
	%Potencia.text = str(mv.base_power) if mv.base_power > 0 else "-"
	%Precision.text = "-" if mv.always_hits else str(mv.accuracy)
	%PPMov.text = str(mv.pp if cursor >= pokemon.moves.size() else pokemon.move_max_pp(cursor))
	var desc := SummaryData.descripcion_movimiento(id)
	%DescripcionMov.text = String(dato(&"descripcion_movimiento", desc if not desc.is_empty() else "-"))
	if not _aviso.is_empty():
		%DescripcionMov.text = _aviso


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
	if modo_olvidar():
		return _entrada_olvidar(nuevas)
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


## El modo olvidar (PStaSkill_HandleForgetKeys): devuelve false cuando se ha decidido (la pantalla lee
## `olvido`).
func _entrada_olvidar(nuevas: int) -> bool:
	var n := pokemon.moves.size()
	if nuevas & RpgInput.B:
		if marcado < 0:
			olvido = -1
			sonido(&"cerrar")
			return false
		# Quita la marca y el cursor vuelve a ella.
		cursor = marcado
		marcado = -1
		botones_interaccion = [["A", texto_elegir_olvido]]
		actualizar_botones()
		sonido(&"cerrar")
		_mostrar(pokemon)
		return true
	if nuevas & RpgInput.A:
		if marcado >= 0:
			olvido = marcado
			hacer(&"mov_olvidar", olvido)
			sonido(&"marcar")
			return false
		if cursor >= n:
			olvido = -1
			hacer(&"mov_olvidar", -1)
			sonido(&"marcar")
			return false
		if not puede_olvidar_mo and GameItem.es_movimiento_mo(pokemon.moves[cursor]):
			_aviso = texto_mo
			sonido(&"error")
			_detalle()
			return true
		marcado = cursor
		cursor = 4
		botones_interaccion = [["A", texto_olvidar]]
		actualizar_botones()
		sonido(&"marcar")
		_mostrar(pokemon)
		return true
	if nuevas & (RpgInput.UP | RpgInput.DOWN):
		if marcado >= 0:
			return true   # marcado, el cursor se queda en el nuevo hasta A o B
		# En orden 1, 2, 3, 4 y el nuevo (PStaSkill_MoveCursor con PLATE_COUNT).
		var orden: Array = range(n) + [4]
		var k := orden.find(cursor)
		cursor = orden[wrapi(k + (1 if nuevas & RpgInput.DOWN else -1), 0, orden.size())]
		_aviso = ""
		sonido(&"cursor")
		_mostrar(pokemon)
		return true
	if nuevas & (RpgInput.LEFT | RpgInput.RIGHT) and marcado < 0 and cursor < 4 and n > 2:
		cursor = mini(cursor + 2 if cursor < 2 else cursor - 2, n - 1)
		_aviso = ""
		sonido(&"cursor")
		_mostrar(pokemon)
	return true
