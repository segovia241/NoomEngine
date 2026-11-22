extends SceneTree
## Genera las escenas de la ficha del Pokémon (SummaryScreen) de la plantilla: un .tscn por componente
## (scenes/ui/summary/summary_<componente>.tscn), las cuatro páginas con sus componentes colocados
## (summary_page_*.tscn) y la pantalla (summary_screen.tscn), con el perfil por defecto
## (data/resumen/perfil_nova.tres). Se ejecuta dentro de un proyecto creado desde la plantilla (lo hace
## tools/ui/build_summary_scenes_runner.gd) y las escenas vuelven a _templates/project_base.
##
## Después, las escenas se editan a mano o en el editor: volver a generarlas pierde esos cambios.

const DIR := "res://scenes/ui/summary/"
const SCRIPTS := "res://scripts/ui/summary/"
const S := preload("res://scripts/ui/summary/summary_style.gd")
## El recuadro con el que se escala el sprite del Pokémon: el mismo en todas las páginas.
const CAJA_SPRITE := Vector2(112, 112)

const COMPONENTES := {
	"panel": ["summary_panel.gd", Vector2(200, 100)],
	"row": ["summary_row.gd", Vector2(220, 18)],
	"type_badge": ["summary_type_badge.gd", Vector2(32, 16)],
	"header": ["summary_header.gd", Vector2(440, 22)],
	"bar": ["summary_bar.gd", Vector2(80, 8)],
	"art": ["summary_art.gd", Vector2(150, 150)],
	"hexagon": ["summary_hexagon.gd", Vector2(170, 150)],
	"markings": ["summary_markings.gd", Vector2(80, 12)],
	"move_slot": ["summary_move_slot.gd", Vector2(170, 32)],
	"tabs": ["summary_tabs.gd", Vector2(266, 18)],
	"page_dots": ["summary_page_dots.gd", Vector2(104, 8)],
	"button_hints": ["summary_button_hints.gd", Vector2(620, 30)],
}

var raiz: Node


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	for c in COMPONENTES:
		_componente(c)
	_perfil()
	_pagina_info()
	_pagina_stats()
	_pagina_moves()
	_pagina_origin()
	_pantalla()
	print("Escenas de la ficha generadas en ", DIR)
	quit()


# --- Utilidades ------------------------------------------------------------------

func _guardar(n: Node, ruta: String) -> void:
	var ps := PackedScene.new()
	if ps.pack(n) != OK:
		push_error("no se pudo empaquetar " + ruta)
	ResourceSaver.save(ps, ruta)
	n.free()


func _componente(nombre: String) -> void:
	var datos: Array = COMPONENTES[nombre]
	var n := Control.new()
	n.set_script(load(SCRIPTS + String(datos[0])))
	n.name = "Summary" + nombre.to_pascal_case()
	n.size = datos[1]
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_guardar(n, DIR + "summary_%s.tscn" % nombre)


## Una instancia del componente `nombre` en `padre`, con nombre único y propiedades.
func c(padre: Node, nombre: String, nodo: String, pos: Vector2, tam: Vector2, props := {}) -> Control:
	var n := (load(DIR + "summary_%s.tscn" % nombre) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Control
	n.name = nodo
	padre.add_child(n)
	n.owner = raiz
	n.unique_name_in_owner = true
	n.position = pos
	n.size = tam
	for k in props:
		n.set(k, props[k])
	return n


func etiqueta(padre: Node, nodo: String, texto: String, pos: Vector2, tam := Vector2.ZERO, letra := S.TEXTO,
		sombra := S.TEXTO_SOMBRA, ajuste := false) -> Label:
	var l := Label.new()
	l.name = nodo
	l.text = texto
	S.estilo(l, letra, sombra)
	padre.add_child(l)
	l.owner = raiz
	l.unique_name_in_owner = true
	l.position = pos
	if tam != Vector2.ZERO:
		l.size = tam
	if ajuste:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.clip_text = true
	return l


func imagen(padre: Node, nodo: String, pos: Vector2, tam: Vector2, tex: Texture2D = null) -> TextureRect:
	var t := TextureRect.new()
	t.name = nodo
	t.texture = tex
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(t)
	t.owner = raiz
	t.unique_name_in_owner = true
	t.position = pos
	t.size = tam
	return t


func contenedor(padre: Node, nodo: String, pos: Vector2, tam: Vector2) -> Control:
	var n := Control.new()
	n.name = nodo
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(n)
	n.owner = raiz
	n.unique_name_in_owner = true
	n.position = pos
	n.size = tam
	return n


func pagina(script: String, titulo: String, props := {}) -> Control:
	raiz = Control.new()
	raiz.name = script.get_basename().to_pascal_case()
	raiz.set_script(load(SCRIPTS + script))
	raiz.size = Vector2(456, 320)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.set("titulo", titulo)
	for k in props:
		raiz.set(k, props[k])
	# Cabecera y puntos de página (todas igual).
	c(raiz, "page_dots", "Paginador", Vector2(176, 0), Vector2(104, 8), {"paginas": 4})
	c(raiz, "header", "Cabecera", Vector2(8, 10), Vector2(444, 22), {"con_numero": true})
	return raiz


func panel(padre: Node, nodo: String, pos: Vector2, tam: Vector2, props := {}) -> Control:
	return c(padre, "panel", nodo, pos, tam, props)


func fila(padre: Node, nodo: String, nombre: String, pos: Vector2, tam: Vector2, props := {}) -> Control:
	var p := {"nombre": nombre}
	p.merge(props)
	return c(padre, "row", nodo, pos, tam, p)


func arte(padre: Node, pos: Vector2, tam: Vector2, props := {}) -> Control:
	var p := {"caja_referencia": CAJA_SPRITE}
	p.merge(props)
	return c(padre, "art", "Arte", pos, tam, p)


func _perfil() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://data/resumen"))
	ResourceSaver.save(SummaryProfile.new(), "res://data/resumen/perfil_nova.tres")


# --- Páginas ---------------------------------------------------------------------

func _pagina_info() -> void:
	pagina("summary_page_info.gd", "INFORMACIÓN", {"texto_entrar": "Marcas",
		"botones": [["X", "Detalles"], ["Y", "Vista"], ["SELECT", "Grito"]],
		"botones_interaccion": [["A", "Marcar"]]})
	var datos := panel(raiz, "Datos", Vector2(8, 38), Vector2(284, 274), {"cortes": Vector4(0, 0, 14, 0)})
	var y := 4.0
	for f in [["Especie", "Nº 000"], ["Tipos", "Tipo"], ["PS", "PS"], ["Habilidad", "Habilidad"],
			["Objeto", "Objeto"], ["Naturaleza", "Naturaleza"], ["Caracteristica", "Carácter"],
			["Teratipo", "Teratipo"], ["Dinamax", "Nivel Dinamax"], ["Gigamax", "Factor Gigamax"]]:
		fila(datos, f[0], f[1], Vector2(8, y), Vector2(268, 20), {"columna_valor": 110.0})
		y += 22.0
	var tipos := HBoxContainer.new()
	tipos.name = "TiposCaja"
	tipos.add_theme_constant_override("separation", 4)
	datos.get_node("Tipos").add_child(tipos)
	tipos.owner = raiz
	tipos.unique_name_in_owner = true
	tipos.position = Vector2(110, 2)
	c(datos.get_node("PS"), "bar", "BarraPS", Vector2(186, 6), Vector2(78, 8))
	imagen(datos.get_node("Objeto"), "IconoObjeto", Vector2(236, -4), Vector2(24, 24))
	c(datos.get_node("Teratipo"), "type_badge", "TeraTipo", Vector2(110, 2), Vector2(32, 16))
	c(datos.get_node("Dinamax"), "bar", "BarraDinamax", Vector2(160, 6), Vector2(104, 8), {"modo": SummaryBar.Modo.SEGMENTOS})
	panel(datos, "EtiquetaMarcas", Vector2(8, 232), Vector2(80, 20), {"titulo": "Marcas", "fondo": S.OSCURO_2,
		"alto_cabecera": 20.0, "cortes": Vector4(0, 8, 0, 0), "borde": S.OSCURO_3, "sombra": Vector2.ZERO})
	c(datos, "markings", "Marcas", Vector2(104, 236), Vector2(80, 12))
	arte(raiz, Vector2(300, 38), Vector2(152, 274))
	var desc := panel(raiz, "Descripcion", Vector2(20, 150), Vector2(420, 96), {"titulo": "Detalles"})
	desc.visible = false
	etiqueta(desc, "TextoDescripcion", "", Vector2(10, 24), Vector2(400, 68), S.TEXTO, S.TEXTO_SOMBRA, true)
	_guardar(raiz, DIR + "summary_page_info.tscn")


func _pagina_stats() -> void:
	pagina("summary_page_stats.gd", "ESTADÍSTICAS", {"botones": [["SELECT", "Estad. / IVs / EVs"]]})
	var ph := panel(raiz, "PanelHex", Vector2(8, 38), Vector2(200, 202), {"cortes": Vector4(10, 0, 10, 0)})
	etiqueta(ph, "Vista", "ESTADÍSTICAS", Vector2(10, 4), Vector2(180, 16), S.AZUL_OSCURO)
	c(ph, "hexagon", "Hexagono", Vector2(0, 14), Vector2(200, 188), {"radio": 54.0})
	var nombres := {"hp": "PS", "atk": "Ataque", "def": "Defensa", "spa": "At. Esp.", "spd": "Def. Esp.", "spe": "Velocidad"}
	var y := 38.0
	for s in ["hp", "atk", "def", "spa", "spd", "spe"]:
		fila(raiz, "Fila_" + s, nombres[s], Vector2(216, y), Vector2(120, 20), {"nombre_oscuro": true,
			"ancho_nombre": 70.0, "columna_valor": 72.0, "valor_a_la_derecha": true})
		y += 22.0
	arte(raiz, Vector2(340, 38), Vector2(112, 130))
	fila(raiz, "Naturaleza", "Naturaleza", Vector2(216, 176), Vector2(236, 20), {"columna_valor": 100.0})
	etiqueta(raiz, "EtiquetaCaracteristica", "Característica", Vector2(218, 200))
	etiqueta(raiz, "TextoCaracteristica", "", Vector2(218, 218), Vector2(234, 16))
	var pe := panel(raiz, "PanelExp", Vector2(8, 246), Vector2(444, 66), {"cortes": Vector4(0, 0, 10, 0)})
	fila(pe, "Exp", "Puntos Exp.", Vector2(8, 4), Vector2(210, 20), {"columna_valor": 100.0, "valor_a_la_derecha": true})
	fila(pe, "Siguiente", "Siguiente Nv.", Vector2(226, 4), Vector2(210, 20), {"columna_valor": 100.0, "valor_a_la_derecha": true})
	c(pe, "bar", "BarraExp", Vector2(12, 38), Vector2(420, 10), {"modo": SummaryBar.Modo.EXPERIENCIA})
	_guardar(raiz, DIR + "summary_page_stats.tscn")


func _pagina_moves() -> void:
	pagina("summary_page_moves.gd", "MOVIMIENTOS", {"texto_entrar": "Elegir"})
	for i in 4:
		c(raiz, "move_slot", "Mov%d" % i, Vector2(16, 44 + i * 46), Vector2(172, 36))
	var d := panel(raiz, "Detalle", Vector2(198, 38), Vector2(254, 274), {"cortes": Vector4(0, 12, 0, 0)})
	panel(d, "CabMov", Vector2(0, 0), Vector2(180, 22), {"fondo": S.OSCURO_2, "cortes": Vector4(0, 10, 0, 0),
		"borde": S.OSCURO_3, "sombra": Vector2.ZERO})
	etiqueta(d, "NombreMov", "", Vector2(10, 3), Vector2(160, 16), S.TEXTO_CLARO, S.TEXTO_CLARO_SOMBRA)
	imagen(d, "Icono", Vector2(186, -8), Vector2(64, 64))
	c(d, "type_badge", "TipoMov", Vector2(10, 30), Vector2(32, 16))
	c(d, "type_badge", "Categoria", Vector2(48, 30), Vector2(32, 16), {"tipo": "categoria:special"})
	etiqueta(d, "TextoCategoria", "", Vector2(86, 30), Vector2(96, 16), S.AZUL_OSCURO)
	var x := 10.0
	for t in [["Potencia", "Potencia"], ["Precision", "Precisión"], ["PPMov", "PP"]]:
		etiqueta(d, "Cab" + t[0], t[1], Vector2(x, 58), Vector2(76, 16), S.TEXTO_CLARO_SOMBRA)
		etiqueta(d, t[0], "-", Vector2(x, 76), Vector2(76, 16))
		x += 80.0
	etiqueta(d, "DescripcionMov", "", Vector2(10, 104), Vector2(236, 164), S.TEXTO, S.TEXTO_SOMBRA, true)
	_guardar(raiz, DIR + "summary_page_moves.tscn")


func _pagina_origin() -> void:
	pagina("summary_page_origin.gd", "ORIGEN", {"texto_entrar": "Elegir"})
	arte(raiz, Vector2(8, 38), Vector2(150, 150))
	var en := panel(raiz, "Entrenador", Vector2(166, 38), Vector2(286, 90), {"titulo": "Entrenador original", "ancho_cabecera": 200.0})
	fila(en, "EntNombre", "Nombre", Vector2(6, 22), Vector2(200, 20), {"columna_valor": 80.0})
	fila(en, "EntID", "ID", Vector2(6, 44), Vector2(200, 20), {"columna_valor": 80.0})
	fila(en, "EntIdioma", "Idioma", Vector2(6, 66), Vector2(200, 20), {"columna_valor": 80.0})
	imagen(en, "EntSprite", Vector2(212, 20), Vector2(64, 64))
	var enc := panel(raiz, "Encuentro", Vector2(166, 134), Vector2(286, 178), {"titulo": "Encuentro", "ancho_cabecera": 140.0})
	var y := 24.0
	for f in [["Lugar", "Lugar"], ["Fecha", "Fecha"], ["NivelEncuentro", "Nivel"], ["BallEncuentro", "Ball"],
			["Juego", "Juego"], ["Region", "Región"]]:
		fila(enc, f[0], f[1], Vector2(6, y), Vector2(274, 20), {"columna_valor": 80.0})
		y += 24.0
	imagen(enc.get_node("BallEncuentro"), "IconoBall", Vector2(240, -8), Vector2(32, 32))
	var hu := panel(raiz, "Huevo", Vector2(8, 196), Vector2(150, 64), {"titulo": "Huevo", "ancho_cabecera": 80.0})
	fila(hu, "HuevoLugar", "Lugar", Vector2(4, 22), Vector2(142, 18), {"columna_valor": 52.0})
	fila(hu, "HuevoFecha", "Fecha", Vector2(4, 42), Vector2(142, 18), {"columna_valor": 52.0})
	_guardar(raiz, DIR + "summary_page_origin.tscn")


# --- Pantalla -------------------------------------------------------------------

func _pantalla() -> void:
	raiz = Control.new()
	raiz.name = "SummaryScreen"
	raiz.set_script(load(SCRIPTS + "summary_screen.gd"))
	raiz.size = Vector2(640, 360)
	var paginas: Array[PackedScene] = []
	for p in ["info", "stats", "moves", "origin"]:
		paginas.append(load(DIR + "summary_page_%s.tscn" % p))
	raiz.set("paginas", paginas)
	raiz.set("perfil", load("res://data/resumen/perfil_nova.tres"))
	var fondo := Parallax2D.new()
	fondo.name = "Fondo"
	fondo.repeat_size = Vector2(256, 256)
	fondo.repeat_times = 4
	fondo.ignore_camera_scroll = true
	fondo.autoscroll = Vector2(-12, 12)
	raiz.add_child(fondo)
	fondo.owner = raiz
	fondo.unique_name_in_owner = true
	var cuad := Sprite2D.new()
	cuad.name = "Cuadricula"
	cuad.texture = load("res://graphics/ui/resumen/fondo.png")
	cuad.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cuad.centered = false
	fondo.add_child(cuad)
	cuad.owner = raiz
	var esc := contenedor(raiz, "Escenario", Vector2.ZERO, Vector2(640, 360))
	var lat := contenedor(esc, "Lateral", Vector2(0, 0), Vector2(176, 330))
	panel(lat, "BandaTitulo", Vector2(4, 8), Vector2(26, 316), {"fondo": S.BLANCO, "cortes": Vector4(0, 0, 0, 10),
		"borde": S.LINEA, "sombra": Vector2.ZERO})
	var tv := etiqueta(lat, "TituloVertical", "POKéMON SUMMARY", Vector2(9, 312), Vector2(300, 16), S.OSCURO, S.TEXTO_SOMBRA)
	tv.rotation = -PI / 2.0
	c(lat, "tabs", "Pestanas", Vector2(36, 14), Vector2(136, 210), {"vertical": true, "separacion": 6.0,
		"textos": PackedStringArray(["INFORMACIÓN", "ESTADÍSTICAS", "MOVIMIENTOS", "ORIGEN"])})
	panel(esc, "Marco", Vector2(176, 4), Vector2(460, 324), {"fondo": S.BLANCO, "cortes": Vector4(16, 0, 0, 16),
		"borde": S.LINEA, "color_sombra": Color(0, 0, 0, 0.4), "sombra": Vector2(3, 3)})
	contenedor(esc, "Contenido", Vector2(178, 6), Vector2(456, 320))
	var abajo := ColorRect.new()
	abajo.name = "Abajo"
	abajo.color = S.OSCURO
	abajo.position = Vector2(0, 330)
	abajo.size = Vector2(640, 30)
	esc.add_child(abajo)
	abajo.owner = raiz
	c(esc, "button_hints", "Botones", Vector2(8, 330), Vector2(624, 30))
	_guardar(raiz, DIR + "summary_screen.tscn")
