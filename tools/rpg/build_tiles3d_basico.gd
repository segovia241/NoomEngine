extends SceneTree
## Genera el tileset 3D «Básico» de la plantilla (data/tiles3d/basico.json y graphics/tiles3d/basico/)
## con GeneradorTiles3D (lo mismo que hace «Nuevo tile…» en Nova) a partir de texturas de B2W2 de Ciudad
## Hiún que ya trae la plantilla: hierba, hierba alta, flores, camino y arena (con la hierba que asoma),
## baldosa con bordillo, agua animada con su orilla, montaña, roca, árbol, pino, valla y peña.
## docs/EDITOR_MAPAS_3D_TILES.md.
##   godot --headless --path . --script res://tools/rpg/build_tiles3d_basico.gd

const BASE := "res://_templates/project_base"
const TEXTURAS := "graphics/bw2_campo/mapas/texturas/aspertia_city"


func _init() -> void:
	var raiz := ProjectSettings.globalize_path(BASE)
	var src := raiz.path_join(TEXTURAS)
	var png := func(n: String) -> String: return src.path_join(n + ".png")
	# Desde cero: lo generado no se edita a mano.
	var carpeta := raiz.path_join(Tileset3D.CARPETA_GRAFICOS).path_join("basico")
	if DirAccess.dir_exists_absolute(carpeta):
		for f in DirAccess.get_files_at(carpeta):
			DirAccess.remove_absolute(carpeta.path_join(f))
	var ts := GeneradorTiles3D.nuevo_tileset(raiz, "basico", "Básico (B2W2)")
	GeneradorTiles3D.poner_por_defecto(ts, png.call("yamagake01"), png.call("gake1_1"), png.call("kaidan01a"), png.call("dansa01a"))
	var hierba := GeneradorTiles3D.anadir_suelo(ts, {"nombre": "Hierba", "tapa": png.call("grass01ax")})
	var alta := GeneradorTiles3D.anadir_suelo(ts, {"nombre": "Hierba alta", "tapa": png.call("grass01ax"),
			"capas": [[png.call("kusa_ec2"), 3.0], [png.call("kusa_ec1"), 6.0]], "tipo": Tileset3D.TIPO_HIERBA_ALTA})
	var flores := GeneradorTiles3D.anadir_suelo(ts, {"nombre": "Flores", "tapa": png.call("grass01ax"),
			"capas": [[png.call("hana01.1"), 0.25]]})
	var camino := GeneradorTiles3D.anadir_suelo(ts, {"nombre": "Camino", "tapa": png.call("michi01b"),
			"borde": [[png.call("michi01a"), 8]], "cornisa": png.call("gake1_3")})
	var arena := GeneradorTiles3D.anadir_suelo(ts, {"nombre": "Arena", "tapa": png.call("out65_zimen1"),
			"borde": [[png.call("michi01a"), 5]], "tipo": Tileset3D.TIPO_ARENA})
	var baldosa := GeneradorTiles3D.anadir_suelo(ts, {"nombre": "Baldosa", "tapa": png.call("C12_tile"),
			"borde": [[png.call("C12_tile04"), 4]]})
	# El agua: ike01 desplazándose (4 fotogramas) y la orilla como en los trozos de B2W2: la sombra
	# kawa_fuchi (6 de ancho) y encima la piedra shore01 (4).
	var agua := GeneradorTiles3D.anadir_suelo(ts, {"nombre": "Agua", "tapa": png.call("ike01"), "desplazar": 4, "fps": 3.0,
			"borde": [[png.call("kawa_fuchi.1"), 6], [png.call("shore01"), 4]]}, true)
	var montana := GeneradorTiles3D.anadir_suelo(ts, {"nombre": "Montaña", "tapa": png.call("yamagrs01"),
			"pared": png.call("yamagake01"), "cornisa": png.call("gake1_1")})
	var roca := GeneradorTiles3D.anadir_suelo(ts, {"nombre": "Roca", "tapa": png.call("gake01a"), "tipo": Tileset3D.TIPO_BLOQUEA})
	# Hierba, hierba alta y flores se unen sin borde; el camino y la arena tampoco ponen borde entre ellos.
	for id in [hierba, alta, flores]:
		ts.tiles[id]["une_con"] = [hierba, alta, flores, montana]
	ts.tiles[camino]["une_con"] = [arena, baldosa]
	ts.tiles[arena]["une_con"] = [camino, baldosa]
	ts.tiles[montana]["une_con"] = [hierba, alta, flores]
	GeneradorTiles3D.anadir_objeto(ts, {"nombre": "Árbol", "sprite": png.call("C12_ki01"), "forma": "cruz", "bloquea": true})
	GeneradorTiles3D.anadir_objeto(ts, {"nombre": "Pino", "sprite": png.call("ki02ax"), "forma": "cruz", "bloquea": true})
	GeneradorTiles3D.anadir_objeto(ts, {"nombre": "Valla", "sprite": png.call("fence_01"), "forma": "plano", "bloquea": true, "alto": 16.0})
	GeneradorTiles3D.anadir_objeto(ts, {"nombre": "Peña", "sprite": png.call("gake01a"), "forma": "bloque", "bloquea": true, "alto": 16.0,
			"tapa": png.call("gake01a"), "pared": png.call("yamagake01")})
	var err := ts.guardar()
	print("Tileset Básico: %d tiles en %s (%s)" % [ts.orden.size(), ts.ruta, error_string(err)])
	quit(0 if err == OK and not [hierba, alta, flores, camino, arena, baldosa, agua, montana, roca].has(0) else 1)
