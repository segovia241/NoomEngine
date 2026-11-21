extends RefCounted
## Zoom y desplazamiento del lienzo del mapa (sin nodos: se prueba sola). Paquete 1A.
##
## El mundo son los píxeles del mapa (una casilla = MapaDoc.TILE = 16). La pantalla son los píxeles
## locales del lienzo. pantalla = mundo * zoom + desplazamiento. El lienzo aplica esto como escala y
## posición del Node2D que contiene las TileMapLayer: hacer zoom no reconstruye nada.
## Lo usa LienzoMapa (lienzo_mapa.gd) por preload; no tiene class_name (solo lo usa este paquete).

## Niveles de zoom de los atajos y la rueda (Ctrl++ / Ctrl+−). 1.0 = 100 %.
const NIVELES: PackedFloat32Array = [0.125, 0.1875, 0.25, 0.375, 0.5, 0.75, 1.0, 1.5, 2.0, 3.0, 4.0,
	6.0, 8.0, 12.0, 16.0]
const ZOOM_MIN := 0.125
const ZOOM_MAX := 16.0

var zoom: float = 1.0
var desplazamiento: Vector2 = Vector2.ZERO   # dónde cae el (0, 0) del mundo, en píxeles de pantalla


func mundo_a_pantalla(p: Vector2) -> Vector2:
	return p * zoom + desplazamiento


func pantalla_a_mundo(p: Vector2) -> Vector2:
	return (p - desplazamiento) / zoom


## Pone el zoom dejando quieto el punto del mundo que está bajo `punto` (pantalla). Devuelve si cambió.
func poner_zoom(nuevo: float, punto: Vector2) -> bool:
	nuevo = clampf(nuevo, ZOOM_MIN, ZOOM_MAX)
	if is_equal_approx(nuevo, zoom):
		return false
	var fijo := pantalla_a_mundo(punto)
	zoom = nuevo
	desplazamiento = (punto - fijo * zoom).round()
	return true


## El nivel siguiente (pasos > 0) o anterior (pasos < 0) de NIVELES respecto al zoom actual.
func nivel(pasos: int) -> float:
	if pasos > 0:
		for z in NIVELES:
			if z > zoom + 0.0001:
				pasos -= 1
				if pasos == 0:
					return z
		return NIVELES[NIVELES.size() - 1]
	if pasos < 0:
		for i in range(NIVELES.size() - 1, -1, -1):
			if NIVELES[i] < zoom - 0.0001:
				pasos += 1
				if pasos == 0:
					return NIVELES[i]
		return NIVELES[0]
	return zoom


func desplazar(delta: Vector2) -> void:
	desplazamiento = (desplazamiento + delta).round()


## Centra el punto del mundo `p` en una pantalla de tamaño `pantalla`.
func centrar(p: Vector2, pantalla: Vector2) -> void:
	desplazamiento = (pantalla * 0.5 - p * zoom).round()


## Zoom (de NIVELES, el mayor que cabe) y desplazamiento para ver `rect` (mundo) entero con un margen.
func ajustar(rect: Rect2, pantalla: Vector2, margen: float = 24.0) -> void:
	if rect.size.x <= 0.0 or rect.size.y <= 0.0 or pantalla.x <= 0.0 or pantalla.y <= 0.0:
		return
	var disponible := (pantalla - Vector2(margen, margen) * 2.0).max(Vector2(1, 1))
	var cabe := minf(disponible.x / rect.size.x, disponible.y / rect.size.y)
	var elegido: float = NIVELES[0]
	for z in NIVELES:
		if z <= cabe + 0.0001:
			elegido = z
	zoom = elegido
	centrar(rect.get_center(), pantalla)


## Rectángulo del mundo que se ve en una pantalla de tamaño `pantalla`.
func rect_visible(pantalla: Vector2) -> Rect2:
	return Rect2(pantalla_a_mundo(Vector2.ZERO), pantalla / zoom)
