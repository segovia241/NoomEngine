class_name TransicionBW2
extends RefCounted
## Las transiciones de pantalla de B2W2 al pasar por un warp (src/ov036/field_transition.c): el
## fundido a negro o a blanco, el del edificio y las cortinillas («wipes» de src/system/wipe_sub.c)
## hacia donde mira el jugador. Salen sobre el fundido de RpgMapTravel (que sobrevive al cambio de
## escena): al acabar una salida la pantalla se queda en negro con RpgMapTravel.set_black(true), y
## una entrada empieza desde ese negro.
##
## Tipos (FIELD_TRANSITION_*, include/field/field_event.h), los de las tablas de Warps3DBW2:
##   0 FUNDIDO_NEGRO, 1 FUNDIDO_BLANCO, 2 EDIFICIO, 3 ESTACION, 4 CORTINILLA, 5-8 CORTINILLA_ARRIBA /
##   ABAJO / IZQUIERDA / DERECHA, 9 CORTINILLA_MIRANDO (la de la dirección del jugador).
##
## Las cortinillas (GFL_WipeSet(WIPE_MODE_MAIN, patrón, patrón, negro, 6, 1)) mueven su borde en 6
## pasos de un fotograma (a 30 por segundo):
##   mirando arriba    salir 2 (LinesDownOut): el negro baja desde arriba; entrar 3 (LinesDownIn):
##                     se descubre de arriba abajo.
##   mirando abajo     salir 4 / entrar 5: lo mismo desde abajo.
##   mirando izquierda salir 10 (GrowRightOut): el negro crece de izquierda a derecha; entrar 7
##                     (GrowRightIn): se descubre de izquierda a derecha.
##   mirando derecha   salir 6 (ShrinkLeftOut): lo visible se encoge hacia la izquierda; entrar 11
##                     (ShrinkLeftIn): el negro se encoge hacia la izquierda.
## Los fundidos (GFL_FadeSet(..., 0, 16, -1)) bajan 2 de 16 pasos por fotograma: 8 fotogramas.

enum { FUNDIDO_NEGRO, FUNDIDO_BLANCO, EDIFICIO, ESTACION, CORTINILLA, CORTINILLA_ARRIBA,
	CORTINILLA_ABAJO, CORTINILLA_IZQUIERDA, CORTINILLA_DERECHA, CORTINILLA_MIRANDO }

const FPS := 30.0
const PASOS_CORTINILLA := 6
const FOTOGRAMAS_FUNDIDO := 8
## Capa de la cortinilla: encima del fundido de RpgMapTravel (90).
const CAPA := 91

## La cortinilla que se está viendo (lo miran las pruebas): «» si no hay; si no, «salir arriba»…
static var actual := ""


## Segundos de un fundido de B2W2.
static func segundos_fundido() -> float:
	return FOTOGRAMAS_FUNDIDO / FPS


## La transición de salida `tipo` mirando hacia `dir` (RpgConst.DIR_*). Corrutina: al acabar la
## pantalla está en negro (o en blanco con FUNDIDO_BLANCO).
static func salir(tipo: int, dir: int) -> void:
	match tipo:
		FUNDIDO_BLANCO:
			await RpgMapTravel.fade_to(Color.WHITE, 1.0, segundos_fundido()).finished
		CORTINILLA_ARRIBA, CORTINILLA_ABAJO, CORTINILLA_IZQUIERDA, CORTINILLA_DERECHA, CORTINILLA_MIRANDO, CORTINILLA:
			await _cortinilla(true, _direccion(tipo, dir))
		_:
			# Negro, el del edificio (la pantalla capturada se funde a negro) y el de la estación.
			await RpgMapTravel.fade(1.0, segundos_fundido()).finished


## La transición de entrada `tipo` mirando hacia `dir`, desde el negro. Corrutina.
static func entrar(tipo: int, dir: int) -> void:
	match tipo:
		CORTINILLA_ARRIBA, CORTINILLA_ABAJO, CORTINILLA_IZQUIERDA, CORTINILLA_DERECHA, CORTINILLA_MIRANDO, CORTINILLA:
			await _cortinilla(false, _direccion(tipo, dir))
		_:
			await RpgMapTravel.fade(0.0, segundos_fundido()).finished


## La dirección de la cortinilla: la del tipo, o la del jugador con CORTINILLA_MIRANDO
## (EventGameTransition_StartFadeOutByFacing; izquierda por defecto). CORTINILLA (el círculo, que los
## warps no usan) va como la de arriba.
static func _direccion(tipo: int, dir: int) -> int:
	match tipo:
		CORTINILLA_ARRIBA, CORTINILLA:
			return RpgConst.DIR_NORTH
		CORTINILLA_ABAJO:
			return RpgConst.DIR_SOUTH
		CORTINILLA_IZQUIERDA:
			return RpgConst.DIR_WEST
		CORTINILLA_DERECHA:
			return RpgConst.DIR_EAST
	return dir if dir in [RpgConst.DIR_NORTH, RpgConst.DIR_SOUTH, RpgConst.DIR_EAST] else RpgConst.DIR_WEST


## La parte tapada de la pantalla (0..1) en el paso `k` de PASOS_CORTINILLA, como WipeLineRange_Apply
## y WipeRect: Rect2 en fracciones de la pantalla.
static func zona_tapada(salida: bool, dir: int, k: int) -> Rect2:
	var f := float(k) / PASOS_CORTINILLA
	match dir:
		RpgConst.DIR_NORTH:
			return Rect2(0, 0, 1, f) if salida else Rect2(0, f, 1, 1.0 - f)
		RpgConst.DIR_SOUTH:
			return Rect2(0, 1.0 - f, 1, f) if salida else Rect2(0, 0, 1, 1.0 - f)
		RpgConst.DIR_EAST:
			return Rect2(1.0 - f, 0, f, 1) if salida else Rect2(0, 0, 1.0 - f, 1)
	# Izquierda.
	return Rect2(0, 0, f, 1) if salida else Rect2(f, 0, 1.0 - f, 1)


static func _cortinilla(salida: bool, dir: int) -> void:
	var arbol := Engine.get_main_loop() as SceneTree
	var capa := CanvasLayer.new()
	capa.name = "CortinillaBW2"
	capa.layer = CAPA
	var negro := ColorRect.new()
	negro.color = Color.BLACK
	negro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(negro)
	arbol.root.add_child(capa)
	actual = ("salir " if salida else "entrar ") + {RpgConst.DIR_NORTH: "arriba", RpgConst.DIR_SOUTH: "abajo",
		RpgConst.DIR_WEST: "izquierda", RpgConst.DIR_EAST: "derecha"}[dir]
	var tam := capa.get_viewport().get_visible_rect().size
	if not salida:
		# Se empieza tapado por la cortinilla, ya sin el negro del fundido.
		negro.position = Vector2.ZERO
		negro.size = tam
		RpgMapTravel.set_black(false)
	for k in range(1, PASOS_CORTINILLA + 1):
		await arbol.create_timer(1.0 / FPS).timeout
		tam = capa.get_viewport().get_visible_rect().size
		var r := zona_tapada(salida, dir, k)
		negro.position = r.position * tam
		negro.size = r.size * tam
	await arbol.create_timer(1.0 / FPS).timeout
	if salida:
		RpgMapTravel.set_black(true)
	capa.queue_free()
	actual = ""
