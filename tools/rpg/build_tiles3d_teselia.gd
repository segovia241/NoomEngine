extends SceneTree
## Genera el tileset 3D «Teselia» de la plantilla (data/tiles3d/teselia.json y graphics/tiles3d/teselia/)
## con texturas SUELTAS de pokebw2 (nada de trozos horneados ni modelos de mapa: una textura = una pieza),
## pasadas por GeneradorTiles3D (lo mismo que «Nuevo tile…» de Nova). docs/EDITOR_MAPAS_3D_TILES.md,
## «Recursos de pokebw2 (tileset Teselia)».
##
## De dónde sale cada cosa (pokebw2, solo lectura):
##   res/field/maps/textures/<juego>/<textura>.png        texturas de los mapas (las comunes de todas las
##       áreas, del juego de Ciudad Hiún, y las de zonas concretas: el bosque Azulino (entree_forest), el
##       bosque Lostlorn (lostlorn_forest), la playa (shared_dansa01a_102));
##   res/field/props/exterior/textures/aspertia_city/     texturas de los props: carteles, roca, la casa
##       (fachada y tejado), la puerta y la madera de los postes;
##   las flores animadas (hana01.1-4), del paquete de animaciones de patrón 0
##       (res/field/maps/pattern_animations/0, ya pasado a RGBA por tools/rpg/build_bw2_mapa3d.py en
##       graphics/bw2_campo/mapas/animaciones_patron/0/ de la plantilla).
## Si pokebw2 no está al lado del repositorio (un worktree), se busca hacia arriba o se dice con POKEBW2=<ruta>.
##   godot --headless --path . --script res://tools/rpg/build_tiles3d_teselia.gd

const BASE := "res://_templates/project_base"
const NOMBRE := "teselia"
const PATRONES := "graphics/bw2_campo/mapas/animaciones_patron/0"
const NATURALEZA := "res://graphics/bw2_campo/props/naturaleza/%s/model.glb"

var tex := ""
var props := ""


## Dónde va cada puerta respecto al centro de su casilla (x, y, z), medido en el hueco del modelo de su casa:
## el de la casa de tejado azul va de x = -17 a 1 desde el origen de la casa, con el marco en z = 18-23; el
## de la casa de ladrillo, de x = -1 a 17, con el marco en z = 11-17 (la bisagra de la puerta es su origen).
const PUERTA_AZUL := [8, 0, -4]
const PUERTA_MADERA := [9, 0, -11]

func _init() -> void:
	var bw2 := _pokebw2()
	if bw2.is_empty():
		push_error("No se encuentra pokebw2 (dilo con POKEBW2=<ruta>).")
		quit(1)
		return
	tex = bw2.path_join("res/field/maps/textures")
	props = bw2.path_join("res/field/props/exterior/textures/aspertia_city")
	var raiz := ProjectSettings.globalize_path(BASE)
	var carpeta := raiz.path_join(Tileset3D.CARPETA_GRAFICOS).path_join(NOMBRE)
	if DirAccess.dir_exists_absolute(carpeta):
		for f in DirAccess.get_files_at(carpeta):
			DirAccess.remove_absolute(carpeta.path_join(f))
	var ts := GeneradorTiles3D.nuevo_tileset(raiz, NOMBRE, "Teselia (B2W2)")
	# Los bordes como B2W2: pared yamagake01, labio gake1_1, pie gake01a y cuesta baja gake01a2.
	GeneradorTiles3D.poner_por_defecto(ts, _t("yamagake01"), _t("gake1_1"), _t("kaidan01a"), _t("gake01a"), _t("gake01a2"))
	var ids := {}
	var suelo := func(nombre: String, op: Dictionary, agua := false) -> void:
		op["nombre"] = nombre
		ids[nombre] = GeneradorTiles3D.anadir_suelo(ts, op, agua)
	var objeto := func(nombre: String, op: Dictionary) -> void:
		op["nombre"] = nombre
		ids[nombre] = GeneradorTiles3D.anadir_objeto(ts, op)
	# Suelos (texturas comunes de todas las áreas, del juego de Ciudad Hiún).
	suelo.call("Hierba", {"tapa": _t("grass01ax")})
	suelo.call("Hierba alta", {"tapa": _t("grass01ax"), "capas": [[_t("kusa_ec2"), 3.0], [_t("kusa_ec1"), 6.0]],
			"tipo": Tileset3D.TIPO_HIERBA_ALTA})
	var flores: Array = []
	for i in range(1, 5):
		flores.append(raiz.path_join(PATRONES).path_join("hana01.%d.png" % i))
	suelo.call("Flores", {"tapa": _t("grass01ax"), "capas": [[flores, 0.25, 4.0]]})
	suelo.call("Hierba del bosque", {"tapa": _t("out25_kusa01", "entree_forest")})
	suelo.call("Camino", {"tapa": _t("michi01b"), "borde": [[_t("michi01a"), 8]], "cornisa": _t("gake1_3")})
	suelo.call("Camino de piedra", {"tapa": _t("michi02b"), "borde": [[_t("michi02a"), 8]]})
	suelo.call("Sendero", {"tapa": _t("michi03b"), "borde": [[_t("michi03a"), 6]]})
	suelo.call("Arena", {"tapa": _t("sea_jimen", "shared_dansa01a_102"), "tipo": Tileset3D.TIPO_ARENA, "cornisa": _t("gake1_2")})
	# Las baldosas de Ciudad Hiún, de obra, con lo que usa B2W2 en sus cantos: la losa gris (C12_tile05, la
	# de los lados de las escaleras y el canto de la plaza) arriba, la roca de la plaza (c12_gake01: la plaza
	# se apoya en un acantilado, no en un muro) debajo, y los peldaños blancos (c12_step) en sus escaleras.
	# Las escaleras, con las medidas de B2W2: dos peldaños (un ancho de c12_step) cada 12,15 en planta, su alto
	# cada 30 a lo ancho, y un bordillo de 11 con la losa gris a cada lado (y en el muro de sus costados).
	var obra := {"cornisa": _t("C12_tile05"), "pared": _t("c12_gake01"), "escalon": _t("c12_step"),
			"escalon_paso": 12.15, "escalon_ancho": 30.0, "bordillo": _t("C12_tile05"), "bordillo_ancho": 11.0}
	suelo.call("Baldosa", {"tapa": _t("C12_tile"), "borde": [[_t("C12_tile04"), 4]]}.merged(obra))
	# Las otras baldosas de la plaza de Ciudad Hiún (sin borde: van juntas).
	for par in [["Baldosa gris", "C12_tile02"], ["Baldosa clara", "C12_tile03"], ["Baldosa de plaza", "C12_tile05"], ["Baldosa oscura", "C12_tile07"], ["Baldosa lisa", "C12_tile06"]]:
		suelo.call(par[0], {"tapa": _t(par[1])}.merged(obra))
	suelo.call("Puente", {"tapa": _t("hashi01a"), "cornisa": _viga_puente()})
	suelo.call("Montaña", {"tapa": _t("yamagrs01"), "pared": _t("yamagake01"), "cornisa": _t("gake1_1")})
	suelo.call("Roca", {"tapa": _t("gake01a"), "tipo": Tileset3D.TIPO_BLOQUEA})
	# Aguas (Surf): animadas desplazando la textura, con su orilla (autotile de 47).
	var orilla := [[_t("kawa_fuchi.1"), 8]]
	suelo.call("Lago", {"tapa": _t("ike01"), "desplazar": 4, "fps": 3.0, "borde": orilla}, true)
	suelo.call("Río", {"tapa": _t("kawa01b"), "desplazar": 4, "fps": 6.0, "borde": orilla}, true)
	suelo.call("Mar", {"tapa": _t("sea_mizu1"), "desplazar": 4, "fps": 3.0, "borde": [[_t("sea_zanami2"), 6]]}, true)
	# Se unen sin borde: la hierba con la hierba alta, las flores y la montaña; las aguas entre sí; los
	# caminos entre sí y con el puente.
	var verdes := [ids["Hierba"], ids["Hierba alta"], ids["Flores"], ids["Hierba del bosque"], ids["Montaña"]]
	var aguas := [ids["Lago"], ids["Río"], ids["Mar"]]
	var caminos := [ids["Camino"], ids["Camino de piedra"], ids["Sendero"], ids["Arena"], ids["Baldosa"], ids["Puente"],
			ids["Baldosa gris"], ids["Baldosa clara"], ids["Baldosa de plaza"], ids["Baldosa oscura"], ids["Baldosa lisa"]]
	for grupo: Array in [verdes, aguas, caminos]:
		for id: int in grupo:
			ts.tiles[id]["une_con"] = grupo
	# Objetos.
	objeto.call("Árbol", {"sprite": _t("C12_ki01"), "forma": "cruz", "bloquea": true})
	# Los árboles de Ciudad Hiún como en B2W2: sus modelos 3D recortados de los trozos
	# (tools/rpg/build_bw2_naturaleza.py), de 2 × 2 casillas. El sprite es el icono de la paleta.
	objeto.call("Árbol de Hiún", {"forma": "modelo", "modelo": NATURALEZA % "arbol", "huella": 2,
			"sprite": _t("ki03ax"), "bloquea": true})
	objeto.call("Árbol de monte", {"forma": "modelo", "modelo": NATURALEZA % "arbol_monte", "huella": 2,
			"sprite": _t("C12_ki01"), "bloquea": true})
	objeto.call("Árbol redondo", {"sprite": _t("ki03ax"), "forma": "cruz", "bloquea": true})
	objeto.call("Pino", {"sprite": _t("ki02ax"), "forma": "cruz", "bloquea": true})
	objeto.call("Pino alto", {"sprite": _t("ki00a2", "lostlorn_forest"), "forma": "cruz", "bloquea": true})
	objeto.call("Arbusto", {"sprite": _t("out25_ki01", "entree_forest"), "forma": "cruz", "bloquea": true, "alto": 20.0})
	objeto.call("Flores rosas", {"sprite": _t("out25_hana01", "entree_forest"), "forma": "cruz", "bloquea": false, "alto": 12.0})
	objeto.call("Valla", {"sprite": _t("fence_01"), "forma": "plano", "bloquea": true, "alto": 16.0})
	objeto.call("Roca grande", {"sprite": props.path_join("rock01.png"), "forma": "plano", "bloquea": true, "alto": 18.0})
	objeto.call("Peña", {"sprite": _t("gake01a"), "forma": "bloque", "bloquea": true, "alto": 16.0,
			"tapa": _t("gake01a"), "pared": _t("yamagake01")})
	objeto.call("Cartel", {"sprite": _cartel(), "forma": "plano", "bloquea": true, "alto": 16.0})
	objeto.call("Pared de casa", {"sprite": props.path_join("c12_b_01_kabe.png"), "forma": "bloque", "bloquea": true,
			"alto": 32.0, "pared": props.path_join("c12_b_01_kabe.png"), "tapa": props.path_join("c12_b_01_yane.png")})
	objeto.call("Puerta de casa", {"sprite": props.path_join("door_n_01.png"), "forma": "bloque", "bloquea": true,
			"alto": 32.0, "pared": props.path_join("door_n_01.png"), "tapa": props.path_join("c12_b_01_yane.png")})
	# Los puentes y las baldosas son de obra: sus esquinas no se achaflanan ni se redondean.
	for n in ["Puente", "Baldosa", "Baldosa gris", "Baldosa clara", "Baldosa de plaza", "Baldosa oscura", "Baldosa lisa"]:
		ts.tiles[ids[n]]["esquinas_rectas"] = true
	# Al final (para no mover los ids de los mapas ya hechos): la tierra de los huertos de Ciudad Hiún.
	suelo.call("Tierra", {"tapa": _t("out65_zimen1")})
	# Edificios y mobiliario de B2W2 como objetos «modelo» (se pintan como cualquier tile; Villa Raíz los usa).
	# La huella de las casas es 2: su origen cae en la esquina sureste de la casilla pintada, y la puerta, una
	# casilla al sur (a su izquierda en la casa de tejado azul; en su misma columna en las de Arenisca).
	var ext := "res://graphics/bw2_campo/props/exterior/%s/model.glb"
	var dec := "res://graphics/bw2_campo/props/decorado/%s/model.glb"
	var icono := props.path_join("c12_b_01_kabe.png")
	objeto.call("Casa de tejado azul", {"forma": "modelo", "modelo": ext % "aspertia_city/c12_build_01", "huella": 2, "sprite": icono, "bloquea": true})
	objeto.call("Casa de Arenisca", {"forma": "modelo", "modelo": ext % "compartidos/t06_house_01", "huella": 2, "sprite": icono, "bloquea": true})
	objeto.call("Casa de ladrillo", {"forma": "modelo", "modelo": ext % "compartidos/t06_house_02", "huella": 2, "sprite": icono, "bloquea": true})
	objeto.call("Cartel de madera", {"forma": "modelo", "modelo": ext % "carteles/sign01", "huella": 1, "sprite": _cartel(), "bloquea": true})
	objeto.call("Letrero", {"forma": "modelo", "modelo": ext % "carteles/sign03", "huella": 1, "sprite": _cartel(), "bloquea": true})
	objeto.call("Buzón", {"forma": "modelo", "modelo": dec % "buzon_entero", "huella": 1, "sprite": _cartel(), "bloquea": true})
	objeto.call("Banco", {"forma": "modelo", "modelo": dec % "banco_00", "huella": 1, "sprite": _t("fence_01"), "bloquea": true})
	objeto.call("Jardinera", {"forma": "modelo", "modelo": dec % "jardinera_02", "huella": 1, "sprite": _t("fence_01"), "bloquea": true})
	# Las puertas de esas casas (en B2W2 son un modelo aparte, con la bisagra en su origen): se pintan en la
	# casilla de la puerta y `desplazamiento` las lleva a su marco.
	objeto.call("Puerta azul", {"forma": "modelo", "modelo": ext % "puertas/door_c12_01", "huella": 1, "sprite": icono, "bloquea": true, "desplazamiento": PUERTA_AZUL})
	objeto.call("Puerta de madera", {"forma": "modelo", "modelo": ext % "puertas/door_normal01", "huella": 1, "sprite": icono, "bloquea": true, "desplazamiento": PUERTA_MADERA})
	objeto.call("Farola", {"forma": "modelo", "modelo": dec % "farola_entera", "huella": 1, "sprite": _cartel(), "bloquea": true})
	# Agua nativa: ni la superficie ni la orilla son del tile sino de AguaTiles3D (una malla con shader): orilla
	# redonda con su talud de tierra, ondas, espuma y el reflejo de la escena. La tapa (arena) queda de fondo.
	suelo.call("Estanque", {"tapa": _t("sea_jimen", "shared_dansa01a_102"), "agua_nativa": true,
			"agua": {"radio": 8.0, "reflejo": 0.55}}, true)
	objeto.call("Peñasco", {"forma": "modelo", "modelo": ext % "rocas/rock_01", "huella": 1, "sprite": _t("gake01a"), "bloquea": true})
	objeto.call("Piedra", {"forma": "modelo", "modelo": ext % "rocas/rock_02", "huella": 1, "sprite": _t("gake01a"), "bloquea": true})
	var err := ts.guardar()
	var fallos := ids.keys().filter(func(k: String) -> bool: return int(ids[k]) == 0)
	print("Tileset Teselia: %d tiles en %s (%s)%s" % [ts.orden.size(), ts.ruta, error_string(err),
			"" if fallos.is_empty() else " FALTAN: %s" % [fallos]])
	quit(0 if err == OK and fallos.is_empty() else 1)


## Una textura de los mapas de pokebw2 (del juego de Ciudad Hiún o del que se diga).
func _t(nombre: String, juego := "aspertia_city") -> String:
	return tex.path_join(juego).path_join(nombre + ".png")


## El cartel de las rutas: el tablero de madera de sign04a sobre dos postes de plant_tex2 (las dos
## texturas del prop del cartel de B2W2), en un sprite de 24 × 24.
func _cartel() -> Image:
	var tablero := Image.load_from_file(props.path_join("sign04a.png"))
	var madera := Image.load_from_file(props.path_join("plant_tex2.png"))
	tablero.convert(Image.FORMAT_RGBA8)
	madera.convert(Image.FORMAT_RGBA8)
	tablero.resize(24, 16, Image.INTERPOLATE_NEAREST)
	var img := Image.create_empty(24, 24, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for x0 in [5, 17]:
		img.blit_rect(madera, Rect2i(0, 0, 2, 8), Vector2i(x0, 16))
	img.blit_rect(tablero, Rect2i(0, 0, 24, 16), Vector2i(0, 0))
	return img


## La viga del lado del puente (la columna de la izquierda de hashi01a, tumbada): su cornisa sobre el agua.
func _viga_puente() -> Image:
	var img := Image.load_from_file(_t("hashi01a"))
	img.convert(Image.FORMAT_RGBA8)
	var viga := img.get_region(Rect2i(0, 0, 8, 16))
	viga.rotate_90(COUNTERCLOCKWISE)
	return viga


## La carpeta de pokebw2: POKEBW2, o la primera «pokebw2» con res/field subiendo desde el repositorio.
func _pokebw2() -> String:
	var env := OS.get_environment("POKEBW2")
	if not env.is_empty() and DirAccess.dir_exists_absolute(env.path_join("res/field")):
		return env
	var dir := ProjectSettings.globalize_path("res://").trim_suffix("/")
	for i in 8:
		dir = dir.get_base_dir()
		if DirAccess.dir_exists_absolute(dir.path_join("pokebw2/res/field")):
			return dir.path_join("pokebw2")
	return ""
