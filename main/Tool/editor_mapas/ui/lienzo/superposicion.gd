extends Node2D
## La superposición del lienzo (paquete 1A; la regla y la vista del jugador las añade 4D): rejilla,
## límite del mapa, números de elevación y comportamiento, vista previa de la herramienta, contorno
## y cursor de casilla / pincel. UNA sola capa que dibuja en píxeles de pantalla y solo lo que se ve:
## la rejilla es una línea cada N casillas cuando el zoom es bajo (o ninguna), la vista previa se
## recorta al rectángulo visible y los números solo salen con zoom alto.
## Los colores son datos de dibujo (no estilo de controles): salen de la paleta de NovaEstilo.
## La crea LienzoMapa (lienzo_mapa.gd); no tiene class_name.

## Separación mínima entre líneas de la rejilla, en píxeles de pantalla.
const MIN_PX_LINEA := 6.0
## Más allá de este salto (casillas por línea) no se dibuja la rejilla.
const MAX_SALTO_REJILLA := 64
## Tamaño mínimo de casilla en pantalla para poner números (elevación, comportamiento).
const MIN_PX_NUMEROS := 22.0
const MAX_NUMEROS := 6000
## Elementos de vista previa como mucho por dibujo (los que se ven).
const MAX_VISTA_PREVIA := 20000

const COLOR_REJILLA := Color(1, 1, 1, 0.13)
const COLOR_REJILLA_GRUESA := Color(1, 1, 1, 0.28)
const COLOR_LIMITE := Color(1, 1, 1, 0.6)
const COLOR_SOMBRA := Color(0, 0, 0, 0.55)
const ALFA_VISTA_PREVIA := 0.65

var lienzo: Control      # LienzoMapa

# Estadísticas del último dibujo (las lee la prueba de rendimiento).
var ultimo_dibujo_us: int = 0
var lineas_rejilla: int = 0
var salto_rejilla: int = 0
var elementos_vista_previa: int = 0
var numeros_dibujados: int = 0
var dibujos: int = 0


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = RenderingServer.CANVAS_ITEM_Z_MAX
	z_as_relative = false


func _draw() -> void:
	var t0 := Time.get_ticks_usec()
	lineas_rejilla = 0
	salto_rejilla = 0
	elementos_vista_previa = 0
	numeros_dibujados = 0
	dibujos += 1
	var m: MapaDoc = lienzo.mapa if lienzo != null else null
	if m == null:
		ultimo_dibujo_us = Time.get_ticks_usec() - t0
		return
	var pantalla := Rect2(Vector2.ZERO, lienzo.size)
	var r_mapa := _a_pantalla(Rect2i(Vector2i.ZERO, m.tamano), Vector2i(MapaDoc.TILE, MapaDoc.TILE))
	if lienzo.opcion(&"rejilla"):
		_rejilla(m, pantalla)
	_numeros(m, pantalla)
	draw_rect(r_mapa.grow(1.0), COLOR_SOMBRA, false, 1.0)
	draw_rect(r_mapa, COLOR_LIMITE, false, 1.0)
	_vista_previa(m, pantalla)
	_contorno()
	_cursor()
	ultimo_dibujo_us = Time.get_ticks_usec() - t0


# --- Rejilla ---------------------------------------------------------------------------------------

func _rejilla(m: MapaDoc, pantalla: Rect2) -> void:
	var paso: Vector2i = lienzo.tam_rejilla()
	var z: float = lienzo.vista.zoom
	var salto := 1
	while minf(paso.x, paso.y) * z * salto < MIN_PX_LINEA:
		salto *= 2
		if salto > MAX_SALTO_REJILLA:
			return
	salto_rejilla = salto
	# Celdas (de la rejilla) del mapa y de lo visible.
	var celdas_mapa := Vector2i(ceili(float(m.tamano.x * MapaDoc.TILE) / paso.x), ceili(float(m.tamano.y * MapaDoc.TILE) / paso.y))
	var vis: Rect2 = lienzo.vista.rect_visible(pantalla.size)
	var x0 := maxi(1, floori(vis.position.x / paso.x))
	var x1 := mini(celdas_mapa.x - 1, ceili(vis.end.x / paso.x))
	var y0 := maxi(1, floori(vis.position.y / paso.y))
	var y1 := mini(celdas_mapa.y - 1, ceili(vis.end.y / paso.y))
	var arriba: float = lienzo.vista.mundo_a_pantalla(Vector2.ZERO).y
	var abajo: float = lienzo.vista.mundo_a_pantalla(Vector2(0, celdas_mapa.y * paso.y)).y
	var izq: float = lienzo.vista.mundo_a_pantalla(Vector2.ZERO).x
	var der: float = lienzo.vista.mundo_a_pantalla(Vector2(celdas_mapa.x * paso.x, 0)).x
	arriba = maxf(arriba, 0.0)
	abajo = minf(abajo, pantalla.size.y)
	izq = maxf(izq, 0.0)
	der = minf(der, pantalla.size.x)
	var finas := PackedVector2Array()
	var gruesas := PackedVector2Array()
	# Con salto 1 y zoom suficiente, cada 8 casillas (de 16 px) una línea más marcada.
	var cada_gruesa := 8 * MapaDoc.TILE / paso.x if salto == 1 else 0
	var x := x0 - posmod(x0, salto)
	while x <= x1:
		if x >= 1:
			var sx := floorf(lienzo.vista.mundo_a_pantalla(Vector2(x * paso.x, 0)).x) + 0.5
			var lista := gruesas if cada_gruesa > 0 and x % cada_gruesa == 0 else finas
			lista.append(Vector2(sx, arriba))
			lista.append(Vector2(sx, abajo))
		x += salto
	var y := y0 - posmod(y0, salto)
	while y <= y1:
		if y >= 1:
			var sy := floorf(lienzo.vista.mundo_a_pantalla(Vector2(0, y * paso.y)).y) + 0.5
			var lista := gruesas if cada_gruesa > 0 and y % cada_gruesa == 0 else finas
			lista.append(Vector2(izq, sy))
			lista.append(Vector2(der, sy))
		y += salto
	if not finas.is_empty():
		draw_multiline(finas, COLOR_REJILLA, 1.0)
	if not gruesas.is_empty():
		draw_multiline(gruesas, COLOR_REJILLA_GRUESA, 1.0)
	lineas_rejilla = (finas.size() + gruesas.size()) / 2


# --- Números de elevación y comportamiento ---------------------------------------------------------

func _numeros(m: MapaDoc, pantalla: Rect2) -> void:
	var elev: bool = lienzo.ver_elevacion and m.permisos != null
	var comp: bool = lienzo.ver_comportamientos and m.es_de_metatiles()
	if not elev and not comp:
		return
	var lado: float = MapaDoc.TILE * lienzo.vista.zoom
	if lado < MIN_PX_NUMEROS:
		return
	var r: Rect2i = lienzo.rect_casillas_visible().intersection(Rect2i(Vector2i.ZERO, m.tamano))
	if r.size.x <= 0 or r.size.y <= 0 or r.size.x * r.size.y > MAX_NUMEROS:
		return
	var fuente: Font = lienzo.get_theme_font(&"font", &"Label")
	var tam := clampi(int(lado * 0.36), 8, NovaEstilo.TAM_TEXTO_PEQUENO)
	for cy in range(r.position.y, r.end.y):
		for cx in range(r.position.x, r.end.x):
			var c := Vector2i(cx, cy)
			var p: Vector2 = lienzo.casilla_a_pixel(c)
			if elev:
				var v := m.permisos.celda(c)
				if v.x >= 0:
					_texto(fuente, p + Vector2(2, tam + 1), "%X" % v.z, tam, NovaEstilo.TEXTO)
					numeros_dibujados += 1
			if comp:
				var b: int = lienzo.comportamiento_en(c)
				if b > 0:
					_texto(fuente, p + Vector2(2, lado - 3), "%02X" % b, tam, NovaEstilo.AVISO)
					numeros_dibujados += 1


func _texto(fuente: Font, p: Vector2, t: String, tam: int, color: Color) -> void:
	draw_string_outline(fuente, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, 3, Color(0, 0, 0, 0.85))
	draw_string(fuente, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, color)


# --- Vista previa de la herramienta ----------------------------------------------------------------

func _vista_previa(m: MapaDoc, pantalla: Rect2) -> void:
	var items: Array = lienzo.vista_previa_actual()
	if items.is_empty():
		return
	var z: float = lienzo.vista.zoom
	var cat: CatalogoMetatiles = m.tileset_metatiles.catalogo() if m.es_de_metatiles() else null
	var tint := Color(1, 1, 1, ALFA_VISTA_PREVIA)
	var cache_capas: Dictionary = {}
	for it: Dictionary in items:
		if elementos_vista_previa >= MAX_VISTA_PREVIA:
			break
		var c: Vector2i = it.get("casilla", Vector2i.ZERO)
		if it.has("capa"):
			var ruta: String = it["capa"]
			if not cache_capas.has(ruta):
				cache_capas[ruta] = m.capa(ruta)
			var k: CapaDoc = cache_capas[ruta]
			if k == null or k.tileset == null:
				continue
			var t := k.tileset.tam_tile
			var r := Rect2(lienzo.vista.mundo_a_pantalla(Vector2(c * t)), Vector2(t) * z)
			if not pantalla.intersects(r):
				continue
			_tile(k.tileset, it.get("celda", CapaDoc.VACIA), r, tint)
			elementos_vista_previa += 1
		elif it.has("metatile"):
			var r := Rect2(lienzo.casilla_a_pixel(c), Vector2(MapaDoc.TILE, MapaDoc.TILE) * z)
			if not pantalla.intersects(r):
				continue
			var id: int = it["metatile"]
			if cat != null and cat.existe(id):
				_tile(cat.lector, cat.abajo(id), r, tint)
				_tile(cat.lector, cat.arriba(id), r, tint)
			else:
				draw_rect(r, Color(NovaEstilo.ERROR, 0.4))
			elementos_vista_previa += 1
		elif it.has("color"):
			var r := Rect2(lienzo.casilla_a_pixel(c), Vector2(MapaDoc.TILE, MapaDoc.TILE) * z)
			if not pantalla.intersects(r):
				continue
			draw_rect(r, it["color"])
			elementos_vista_previa += 1


func _tile(lector: LectorTileset, celda: Vector4i, r: Rect2, tint: Color) -> void:
	if lector == null or celda.x < 0:
		return
	var tex := lector.textura(celda.x)
	var reg := lector.region(celda.x, Vector2i(celda.y, celda.z))
	if tex == null or reg.size == Vector2i.ZERO:
		return
	draw_texture_rect_region(tex, r, Rect2(reg), tint)


# --- Contorno y cursor -----------------------------------------------------------------------------

func _contorno() -> void:
	var r: Rect2i = lienzo.contorno_actual()
	if r.size.x <= 0 or r.size.y <= 0:
		return
	var p := _a_pantalla(r, Vector2i(MapaDoc.TILE, MapaDoc.TILE))
	draw_rect(p.grow(1.0), COLOR_SOMBRA, false, 3.0)
	draw_rect(p, NovaEstilo.INFO, false, 1.0)


func _cursor() -> void:
	if not lienzo.cursor_visible():
		return
	var r: Rect2i = lienzo.rect_cursor()
	var p := _a_pantalla(r, lienzo.tam_rejilla())
	draw_rect(p.grow(1.0), COLOR_SOMBRA, false, 3.0)
	draw_rect(p, NovaEstilo.ACENTO_CLARO, false, 2.0)


## Rectángulo de casillas (de `paso` píxeles del mundo) → píxeles de pantalla.
func _a_pantalla(r: Rect2i, paso: Vector2i) -> Rect2:
	var a: Vector2 = lienzo.vista.mundo_a_pantalla(Vector2(r.position * paso))
	var b: Vector2 = lienzo.vista.mundo_a_pantalla(Vector2(r.end * paso))
	return Rect2(a.floor(), (b - a).round())
