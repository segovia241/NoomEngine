class_name RpgMapNamePopup
extends CanvasLayer
## Cartel del nombre del lugar de Pokémon Black 2 / White 2 (pokebw2 src/ov036/field_place_name.c y
## place_name_letter.c; docs/NOMBRE_LUGAR.md). Son dos bandas:
##   - la de ARRIBA (PLACE_NAME_LETTER_TEXT): la placa, el escudo de la zona y el nombre;
##   - la de ABAJO (PLACE_NAME_LETTER_FRAME): la placa y el icono de la estación.
## Como en B2W2, la placa es un fondo QUIETO que solo se ve dentro de la forma de cada banda (la ventana
## de OBJ): al entrar y salir se mueve la forma (y el escudo, el nombre y la estación), no la textura.
## En Godot: `%VentanaSuperior` / `%VentanaInferior` recortan a sus hijos (clip_children) y la placa
## de dentro se mueve al revés para quedarse en su sitio.
##
## La animación se calcula fotograma a fotograma como en B2W2 (a 30 por segundo; el mapa de B2W2 va a
## 30): preparar 14, entrar 10 (el 60 % desplazándose en línea recta y el 40 % con un balanceo de seno,
## 3 px), quieto hasta pasar 30, salir en 12 (la de arriba sube 64 px, la de abajo baja 32) y oculto 5.
## Pedir otro nombre mientras se ve hace salir el que hay (PlaceName_Interrupt) y luego entra el nuevo.
##
## Escena: scenes/ui/map_name_popup.tscn (gráficos de tools/rpg/build_place_name.py). Todo está en
## `%Escenario`, en píxeles de la pantalla de Nova (320×180) dibujados a ×2.
## RpgMap la usa con show_name(nombre, escudo) al entrar en un mapa con otro nombre.

## Al acabar de irse (vuelve al reposo tras enseñar un nombre).
signal finished

enum Version { B2, W2 }
## Los modos de field_place_name.c (PLACE_NAME_MODE_*).
enum Modo { REPOSO, PREPARAR, ENTRAR, ESPERAR, LANZAR, ATERRIZAR, OCULTAR }

## Versión del juego: cambia la placa (B2 oscura, W2 clara) y el color del nombre.
@export var version := Version.B2:
	set(v):
		version = v
		if is_node_ready():
			_aplicar_version()

@export_group("Texturas")
## Placas (el fondo BG3 de cada versión en las filas de cada banda).
@export var placa_superior_b2: Texture2D
@export var placa_superior_w2: Texture2D
@export var placa_inferior_b2: Texture2D
@export var placa_inferior_w2: Texture2D
## Iconos de la estación (primavera, verano, otoño, invierno: las secuencias 2-5 de 006.nanr).
@export var texturas_estacion: Array[Texture2D] = []
## Esquina de cada icono respecto a su ancla (el origen de su celda de 007.ncer).
@export var origenes_estacion := PackedVector2Array([Vector2(-32, -16), Vector2(-40, -16), Vector2(-40, -16), Vector2(-32, -16)])
## Ancla del icono de la estación dentro de `%Inferior` (B2W2: 226, 188; aquí 64 px más a la derecha
## porque la pantalla de Nova es 64 px más ancha y la banda se alarga por la izquierda).
@export var ancla_estacion := Vector2(290, 188)
## Escudo si el mapa no tiene (B2W2: el name_icon 15, que está vacío). null = sin escudo.
@export var emblema_generico: Texture2D

@export_group("Texto")
## Colores del nombre (010.pal; B2: 0x440 = letra 1 y sombra 2; W2: 0x3c40 = letra 15 y sombra 2).
@export var letra_b2 := Color8(255, 255, 255)
@export var sombra_b2 := Color8(115, 115, 115)
@export var letra_w2 := Color8(0, 0, 0)
@export var sombra_w2 := Color8(115, 115, 115)

@export_group("Tiempos")
## Fotogramas por segundo de los fotogramas de abajo (los del mapa de B2W2).
@export var fotogramas_por_segundo := 30.0
## Desde que se pide hasta que empieza a entrar: los pasos de PLACE_NAME_MODE_PREPARE (cargar el
## nombre, la pantalla, la ventana...) y los de imprimirlo (PlaceNameText_Print). 0 = enseguida.
@export var fotogramas_preparar := 14
## Lo que tarda en entrar (PlaceName_SlideInLetters): el 60 % se desplaza y el 40 % se balancea.
@export var fotogramas_entrada := 10
## Quieto (PlaceName_StateFadeInWait: hasta que el contador pasa de este número).
@export var fotogramas_espera := 30
## Lo que tarda en salir (PlaceName_SlideOutLetters).
@export var fotogramas_salida := 12
## Ya fuera, hasta volver al reposo (PlaceName_StateFadeOut).
@export var fotogramas_oculto := 5

@export_group("Recorridos")
## En píxeles de la DS (los de la escena): de dónde entra, cuánto se balancea y adónde sale
## (PLACE_NAME_LETTER_TEXT_ANIM_IN, FRAME_ANIM_IN, TEXT_MOVE_OUT y FRAME_MOVE_OUT).
@export var superior_desde := -32
@export var superior_balanceo := -3
@export var superior_hasta := -64
@export var inferior_desde := 32
@export var inferior_balanceo := 3
@export var inferior_hasta := 32

## false = no avanza sola (para las pruebas: se llama a paso()).
var avanzar_solo := true
## El último nombre pedido.
var ultimo_nombre := ""
## Estación del cartel que se ve (0..3).
var estacion := 0
var modo := Modo.REPOSO
## Contador del modo (wk->timer: sube al principio de cada fotograma y vuelve a 0 al cambiar de modo).
var contador := 0
var superior: Banda
var inferior: Banda

var _paso_modo := 0
var _pedido := {}
var _actual := {}
var _acumulado := 0.0
var _casa_superior := Vector2.ZERO
var _casa_inferior := Vector2.ZERO
var _casa_placa_superior := Vector2.ZERO
var _casa_placa_inferior := Vector2.ZERO


func _ready() -> void:
	superior = Banda.new(superior_desde, superior_balanceo, superior_hasta)
	inferior = Banda.new(inferior_desde, inferior_balanceo, inferior_hasta)
	var n := _nodo("%Superior")
	if n != null:
		_casa_superior = n.position
	n = _nodo("%Inferior")
	if n != null:
		_casa_inferior = n.position
	n = _nodo("%PlacaSuperior")
	if n != null:
		_casa_placa_superior = n.position
	n = _nodo("%PlacaInferior")
	if n != null:
		_casa_placa_inferior = n.position
	var nombre := _nodo("%Name")
	if nombre != null and nombre.material != null:
		nombre.material = nombre.material.duplicate()
	_aplicar_version()
	_colocar()


func _process(delta: float) -> void:
	if not avanzar_solo:
		return
	if modo == Modo.REPOSO and _pedido.is_empty():
		_acumulado = 0.0
		return
	_acumulado += delta * fotogramas_por_segundo
	var n := 0
	while _acumulado >= 1.0 and n < 4:
		_acumulado -= 1.0
		n += 1
		paso()
	_acumulado = minf(_acumulado, 1.0)


## Enseña el cartel con un nombre, un escudo (null = emblema_generico) y una estación (0..3;
## -1 = la del mundo, RpgSeason.current()). Si ya se ve otro, sale primero (PlaceName_Interrupt).
func show_name(text: String, icon: Texture2D = null, season := -1) -> void:
	ultimo_nombre = text
	_interrumpir()
	_pedido = {"texto": text, "icono": icon if icon != null else emblema_generico,
		"estacion": season if season >= 0 else RpgSeason.current()}


## ¿Se ve (o está a punto de verse)?
func is_showing() -> bool:
	return modo != Modo.REPOSO or not _pedido.is_empty()


## Lo quita enseguida, sin animación.
func ocultar() -> void:
	_pedido = {}
	_cambiar_modo(Modo.REPOSO)
	superior.actualizar()
	inferior.actualizar()
	_colocar()


## Un fotograma de B2W2 (PlaceName_Main): sube el contador, hace el modo y mueve las bandas.
func paso() -> void:
	contador += 1
	match modo:
		Modo.REPOSO:
			if not _pedido.is_empty():
				_cambiar_modo(Modo.PREPARAR)
		Modo.PREPARAR:
			if contador == 1:
				# PLACE_NAME_PREPARE_LOAD_MESSAGE: el nombre (sin nombre, no hay cartel) y la estación.
				_actual = _pedido
				_pedido = {}
				if String(_actual.get("texto", "")).is_empty():
					_cambiar_modo(Modo.REPOSO)
			if modo == Modo.PREPARAR and contador >= maxi(1, fotogramas_preparar):
				_preparar_bandas()
				_cambiar_modo(Modo.ENTRAR)
		Modo.ENTRAR:
			if _paso_modo == 0:
				superior.entrar(contador, fotogramas_entrada)
				inferior.entrar(contador, fotogramas_entrada)
				_paso_modo = 1
			elif contador > fotogramas_entrada and _todas_quietas():
				_cambiar_modo(Modo.ESPERAR)
		Modo.ESPERAR:
			if contador > fotogramas_espera:
				_cambiar_modo(Modo.LANZAR)
		Modo.LANZAR:
			if _paso_modo == 0:
				_paso_modo = 1
			else:
				_cambiar_modo(Modo.ATERRIZAR)
		Modo.ATERRIZAR:
			if _paso_modo == 0:
				superior.salir(0, fotogramas_salida)
				inferior.salir(0, fotogramas_salida)
				_paso_modo = 1
			elif contador > fotogramas_salida and _todas_quietas():
				_cambiar_modo(Modo.OCULTAR)
		Modo.OCULTAR:
			if contador > fotogramas_oculto:
				_cambiar_modo(Modo.REPOSO)
				finished.emit()
	superior.actualizar()
	inferior.actualizar()
	_colocar()


## PlaceName_Interrupt: lo que se está enseñando sale ya (o se descarta si aún se preparaba).
func _interrumpir() -> void:
	var nuevo: Modo
	var t := 0
	match modo:
		Modo.REPOSO, Modo.OCULTAR:
			return
		Modo.ESPERAR, Modo.LANZAR, Modo.ATERRIZAR:
			nuevo = Modo.ATERRIZAR
		Modo.ENTRAR:
			nuevo = Modo.ATERRIZAR
			t = int(float(fotogramas_salida) * (1.0 - contador / float(maxi(1, fotogramas_entrada))))
		Modo.PREPARAR:
			nuevo = Modo.REPOSO
	_cambiar_modo(nuevo)
	contador = t


## PlaceName_SetState: cambia de modo y pone el contador a 0; en reposo esconde las bandas.
func _cambiar_modo(m: Modo) -> void:
	modo = m
	contador = 0
	_paso_modo = 0
	if m == Modo.REPOSO:
		superior.ocultar()
		inferior.ocultar()


func _todas_quietas() -> bool:
	return not superior.cambiado and not inferior.cambiado


## PlaceName_SetupLetters: el nombre y el escudo en la de arriba, la estación en la de abajo.
func _preparar_bandas() -> void:
	var nombre := _nodo("%Name") as Label
	if nombre != null:
		nombre.text = String(_actual.get("texto", ""))
	var emblema := _nodo("%Icon") as TextureRect
	if emblema != null:
		emblema.texture = _actual.get("icono") as Texture2D
	estacion = posmod(int(_actual.get("estacion", 0)), 4)
	var icono := _nodo("%Estacion") as TextureRect
	if icono != null:
		icono.texture = texturas_estacion[estacion] if estacion < texturas_estacion.size() else null
		var origen := origenes_estacion[estacion] if estacion < origenes_estacion.size() else Vector2.ZERO
		icono.position = ancla_estacion + origen
		if icono.texture != null:
			icono.size = icono.texture.get_size()


func _aplicar_version() -> void:
	var w2 := version == Version.W2
	var placa := _nodo("%PlacaSuperior") as TextureRect
	if placa != null:
		var t := placa_superior_w2 if w2 else placa_superior_b2
		if t != null:
			placa.texture = t
	placa = _nodo("%PlacaInferior") as TextureRect
	if placa != null:
		var t := placa_inferior_w2 if w2 else placa_inferior_b2
		if t != null:
			placa.texture = t
	var nombre := _nodo("%Name")
	if nombre != null and nombre.material is ShaderMaterial:
		var m := nombre.material as ShaderMaterial
		m.set_shader_parameter("letra", letra_w2 if w2 else letra_b2)
		m.set_shader_parameter("sombra", sombra_w2 if w2 else sombra_b2)


## Pone cada banda en su sitio: la forma (y lo que lleva) se mueve y su placa se queda quieta.
func _colocar() -> void:
	var escenario := _nodo("%Escenario")
	if escenario != null:
		escenario.visible = superior.visible or inferior.visible
	for b in [[superior, "%Superior", "%PlacaSuperior", _casa_superior, _casa_placa_superior],
			[inferior, "%Inferior", "%PlacaInferior", _casa_inferior, _casa_placa_inferior]]:
		var banda: Banda = b[0]
		var nodo := _nodo(b[1])
		if nodo != null:
			nodo.visible = banda.visible
			nodo.position = b[3] + Vector2(0, banda.y)
		var placa := _nodo(b[2])
		if placa != null:
			placa.position = b[4] - Vector2(0, banda.y)


func _nodo(ruta: String) -> Control:
	return get_node_or_null(ruta) as Control


## FX_SinIdx de la DS: el seno de un ángulo de 0..0xffff con la tabla de 4096 valores en 4.12.
static func seno_ds(indice: int) -> int:
	return roundi(sin(((indice & 0xffff) >> 4) * TAU / 4096.0) * 4096.0)


## Una banda (PlaceNameLetter): su estado y su animación, en enteros como en B2W2. Solo se mueve en y.
class Banda:
	enum Estado { NINGUNO, ENTRAR, SALIR, OCULTAR }
	var desde := 0
	var amplitud := 0
	var hasta := 0
	var estado := Estado.NINGUNO
	var paso := 0
	## letter->changed: aún tiene trabajo (PlaceNameLetter_IsFinished es lo contrario).
	var cambiado := false
	var visible := false
	var y := 0
	var _inicio := 0
	var _fotogramas := 0
	# Desplazamiento (Mover) y balanceo (Swing) de PlaceNameAnim.
	var _etapa := 0
	var _hecho := false
	var _m_cuadro := 0
	var _m_y := 0
	var _m_y0 := 0
	var _m_y1 := 0
	var _m_total := 0
	var _s_cuadro := 0
	var _s_total := 0
	var _s_seno := 0

	func _init(p_desde: int, p_amplitud: int, p_hasta: int) -> void:
		desde = p_desde
		amplitud = p_amplitud
		hasta = p_hasta

	func entrar(inicio: int, fotogramas: int) -> void:
		_inicio = inicio
		_fotogramas = fotogramas
		_estado(Estado.ENTRAR)

	func salir(inicio: int, fotogramas: int) -> void:
		_inicio = inicio
		_fotogramas = fotogramas
		_estado(Estado.SALIR)

	func ocultar() -> void:
		_estado(Estado.OCULTAR)

	func _estado(e: Estado) -> void:
		if estado != e:
			estado = e
			paso = 0
			cambiado = true

	## PlaceNameLetter_Update.
	func actualizar() -> void:
		if not cambiado:
			return
		match estado:
			Estado.ENTRAR:
				cambiado = _entrar()
			Estado.SALIR:
				cambiado = _salir()
			Estado.OCULTAR:
				visible = false
				cambiado = false
			_:
				cambiado = false

	## PlaceNameText_SlideIn / PlaceNameFrame_SlideIn.
	func _entrar() -> bool:
		match paso:
			0:
				var mover := int(_fotogramas * 0.6)
				_etapa = 0
				_hecho = false
				_mover_desde(desde, 0, _inicio, mover)
				_s_total = int(_fotogramas * 0.4)
				visible = true
				paso = 1
			1:
				_animar()
				if _hecho:
					paso = 2
			_:
				return false
		y = _m_y if _etapa == 0 else _y_balanceo()
		return true

	## PlaceNameText_SlideOut / PlaceNameFrame_SlideOut: en línea recta desde donde esté.
	func _salir() -> bool:
		match paso:
			0:
				_mover_desde(y, hasta, _inicio, _fotogramas)
				paso = 1
			1:
				_mover()
				if _m_cuadro > _m_total:
					visible = false
					paso = 2
			_:
				return false
		y = _m_y
		return true

	func _mover_desde(y0: int, y1: int, cuadro: int, total: int) -> void:
		_m_cuadro = cuadro
		_m_y = y0
		_m_y0 = y0
		_m_y1 = y1
		_m_total = total

	## PlaceNameMover_Update (división entera como en C).
	func _mover() -> void:
		var f := _m_cuadro
		_m_cuadro += 1
		if f < _m_total:
			_m_y = _m_y0 + _division((_m_y1 - _m_y0) * _m_cuadro, _m_total)
		else:
			_m_y = _m_y1

	## PlaceNameAnim_Update: primero el desplazamiento y luego el balanceo (0..0x7fff: medio seno).
	func _animar() -> void:
		match _etapa:
			0:
				_mover()
				if _m_cuadro > _m_total:
					# PlaceNameSwing_Init lee el cuadro y el seno antes de copiar su configuración: todo
					# balanceo empieza en el cuadro 0 con seno 0.
					_s_cuadro = 0
					_s_seno = 0
					_etapa = 1
			1:
				var f := _s_cuadro
				_s_cuadro += 1
				if f < _s_total:
					_s_seno = RpgMapNamePopup.seno_ds(_division(0x7fff * _s_cuadro, _s_total))
				else:
					_s_seno = RpgMapNamePopup.seno_ds(0x7fff)
				if _s_cuadro > _s_total:
					_etapa = 2
			_:
				_hecho = true

	func _y_balanceo() -> int:
		return (amplitud * _s_seno) >> 12

	static func _division(a: int, b: int) -> int:
		if b == 0:
			return 0
		var q := absi(a) / absi(b)
		return q if (a >= 0) == (b > 0) else -q
