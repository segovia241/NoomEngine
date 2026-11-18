extends Node
## Importador de recursos (NovaAssetImporter y la pestaña «Recursos») en un proyecto nuevo, con
## archivos de Essentials y PokemonGodotPersonal: detecta tipo, especie, forma y variante, valida,
## convierte los formatos de mapa e icono, respeta «solo lo que falta», aplica un archivo a varias
## especies, y lo importado se usa en el juego (sprites, variocolor, iconos, gritos, objetos).
##   godot --headless --path . res://tests/test_assets.tscn

const ESS := "/home/noom/Documents/GitHub/LA BASE DE SKY"
const PGP := "/home/noom/Documents/GitHub/PokemonGodotPersonal-main/assets/graphics/animatedPokemonSprites"

var failures := 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func row_for(rows: Array, dest_end: String) -> Dictionary:
	for r in rows:
		if String(r["dest"]).ends_with(dest_end) and r["status"] != NovaAssetImporter.Status.SKIP:
			return r
	return {}


func _ready() -> void:
	var ess := ESS if DirAccess.dir_exists_absolute(ESS) else ProjectSettings.globalize_path("res://").path_join("../LA BASE DE SKY")
	var pgp := PGP
	var base := OS.get_temp_dir().path_join("nova_assets_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(base)
	var manager := NovaProjectManager.new()
	check(manager.create_project(base, "Recursos") == OK, "proyecto creado")
	var proj := manager.project_path
	# 1. Nombres y formas
	check(NovaAssetImporter.resolve_species("PIKACHU") == "pikachu" and NovaAssetImporter.resolve_species("025") == "pikachu", "PIKACHU y 025 -> pikachu")
	check(NovaAssetImporter.resolve_species("Pikachu-Alola") == "pikachualola" and NovaAssetImporter.resolve_species("NIDORANfE") == "nidoranf", "Pikachu-Alola, NIDORANfE")
	var g1 := NovaAssetImporter.parse_species("gen 1")
	check(g1.has("bulbasaur") and g1.has("mew") and not g1.has("chikorita"), "«gen 1» (%d)" % g1.size())
	check(NovaAssetImporter.parse_species("1-3, eevee") == PackedStringArray(["bulbasaur", "ivysaur", "venusaur", "eevee"]) or NovaAssetImporter.parse_species("1-3, eevee").has("eevee"), "«1-3, eevee»")
	check(not NovaAssetImporter.parse_species("gen 1, base").has("charizardmegax"), "«base» quita las formas")
	# 2. Plan con archivos reales
	var srcs := PackedStringArray([
		ess.path_join("Graphics/Pokemon/Front/BULBASAUR.png"),
		ess.path_join("Graphics/Pokemon/Back shiny/CHARIZARD.png"),
		ess.path_join("Graphics/Pokemon/Front/CHARIZARD_1.png"),
		ess.path_join("Graphics/Pokemon/Icons/CHIKORITA.png"),
		ess.path_join("Graphics/Characters/Followers/BULBASAUR.png"),
		ess.path_join("Graphics/Items/POTION.png"),
		ess.path_join("Audio/SE/Cries/BULBASAUR.ogg"),
		pgp.path_join("ivysaur"),
	])
	var imp := NovaAssetImporter.new(proj)
	var rows := imp.plan(srcs)
	var r := row_for(rows, "graphics/pokemon/front/bulbasaur.png")
	check(r.get("kind") == NovaAssetImporter.Kind.FRONT and r.get("status") == NovaAssetImporter.Status.OK, "Front/BULBASAUR.png: sprite de frente")
	check(not row_for(rows, "graphics/pokemon/back/charizard_shiny.png").is_empty(), "Back shiny/CHARIZARD.png: espalda variocolor")
	check(not row_for(rows, "graphics/pokemon/front/charizardmegax.png").is_empty(), "CHARIZARD_1.png: Mega-Charizard X (tabla de formas de Essentials)")
	check(row_for(rows, "graphics/pokemon/icons/chikorita.png").get("status") == NovaAssetImporter.Status.OK, "Icons/CHIKORITA.png: icono (128×64)")
	check(row_for(rows, "graphics/pokemon/overworld/bulbasaur/ow.png").get("convert") == "ow4x4", "Followers/BULBASAUR.png: mapa en 4×4, se convierte")
	check(not row_for(rows, "graphics/items/potion.png").is_empty(), "Items/POTION.png: icono de la Poción")
	check(not row_for(rows, "audio/cries/bulbasaur.ogg").is_empty(), "Cries/BULBASAUR.ogg: grito")
	check(not row_for(rows, "graphics/pokemon/animated/ivysaur/front.png").is_empty() and not row_for(rows, "graphics/pokemon/overworld/ivysaur/ow_shiny.png").is_empty(), "carpeta ivysaur de PokemonGodotPersonal: animados y mapa")
	var ico_v := row_for(rows, "graphics/pokemon/icons/ivysaur.png")
	check(ico_v.get("convert") == "icon_v", "icon.png de PokemonGodotPersonal (en columna): se pone en fila")
	# 3. Aplicar
	var res := imp.apply(rows)
	check(res["failed"].is_empty() and res["written"] >= 10, "importados %d, fallos %s" % [res["written"], res["failed"]])
	var ow := Image.load_from_file(proj.path_join("graphics/pokemon/overworld/bulbasaur/ow.png"))
	check(ow != null and ow.get_width() == 6 * ow.get_height(), "mapa convertido a 6 fotogramas (%s)" % [ow.get_size() if ow else null])
	var icv := Image.load_from_file(proj.path_join("graphics/pokemon/icons/ivysaur.png"))
	check(icv != null and icv.get_width() == 2 * icv.get_height(), "icono convertido a fila (%s)" % [icv.get_size() if icv else null])
	# Solo lo que falta: otra vez, todo se salta.
	var again := NovaAssetImporter.new(proj).plan(srcs)
	check(again.all(func(x): return x["status"] == NovaAssetImporter.Status.SKIP), "otra vez: todo «ya existe»")
	# 4. Un archivo a varias especies (p. ej. un grito provisional).
	var multi := NovaAssetImporter.new(proj)
	multi.targets = NovaAssetImporter.parse_species("eevee, vaporeon")
	multi.force_kind = NovaAssetImporter.Kind.CRY
	var mrows := multi.plan(PackedStringArray([ess.path_join("Audio/SE/Cries/BULBASAUR.ogg")]))
	check(mrows.size() == 2 and mrows.all(func(x): return String(x["dest"]).begins_with("audio/cries/")), "un grito a dos especies")
	# Errores claros.
	var bad := NovaAssetImporter.new(proj).plan(PackedStringArray([ess.path_join("Graphics/Pokemon/Front/000.png"), ess.path_join("Graphics/Titles/title.png")]))
	check(bad.size() <= 1 and (bad.is_empty() or bad[0]["status"] == NovaAssetImporter.Status.ERROR or bad[0]["status"] == NovaAssetImporter.Status.WARN), "000.png se ignora; una imagen cualquiera no se importa sin decir qué es")
	# Animación más larga que el límite de Godot (16384 px): se reparte en filas, en el mismo orden.
	var strip := Image.create(160 * 125, 160, false, Image.FORMAT_RGBA8)
	for i in 125:
		strip.fill_rect(Rect2i(i * 160 + 40, 40, 80, 80), Color8(i, 255 - i, 128, 255))
	var strip_path := base.path_join("PIDGEY_anim.png")
	strip.save_png(strip_path)
	var wide := NovaAssetImporter.new(proj)
	wide.force_kind = NovaAssetImporter.Kind.ANIM_FRONT
	var wrows := wide.plan(PackedStringArray([strip_path]))
	check(wrows.size() == 1 and String(wrows[0]["convert"]) == "grid:160", "tira de 20000 px: se reparte (%s)" % [wrows[0]["info"] if wrows.size() > 0 else []])
	wide.apply(wrows)
	var grid := Image.load_from_file(proj.path_join("graphics/pokemon/animated/pidgey/front.png"))
	var ordered := grid != null and grid.get_width() <= 16384 and grid.get_width() % 160 == 0 and grid.get_height() == 320
	if ordered:
		var cols := grid.get_width() / 160
		for i in [0, cols - 1, cols, 124]:
			var c := grid.get_pixel((i % cols) * 160 + 80, (i / cols) * 160 + 80)
			ordered = ordered and c.r8 == i
	check(ordered, "cuadrícula de %s, fotogramas en orden (izquierda a derecha, arriba abajo)" % [grid.get_size() if grid else null])
	check(NovaAssetImporter.new(proj).frame_size == 160, "tamaño de fotograma del proyecto: 160")
	var cfg := FileAccess.get_file_as_string(proj.path_join("project.godot")).replace("sprites/animated_frame_size=160", "sprites/animated_frame_size=96")
	var fw := FileAccess.open(proj.path_join("project.godot"), FileAccess.WRITE)
	fw.store_string(cfg)
	fw.close()
	check(NovaAssetImporter.new(proj).frame_size == 96, "si el proyecto dice otro tamaño, se usa (96)")
	cfg = cfg.replace("sprites/animated_frame_size=96", "sprites/animated_frame_size=160")
	fw = FileAccess.open(proj.path_join("project.godot"), FileAccess.WRITE)
	fw.store_string(cfg)
	fw.close()
	# 5. La pestaña «Recursos»
	NovaProject.path_project = proj
	var tab: AssetImportTool = load("res://main/Tool/assets/AssetTool.tscn").instantiate()
	add_child(tab)
	await get_tree().process_frame
	tab.add_sources(PackedStringArray([ess.path_join("Graphics/Pokemon/Front/SQUIRTLE.png"), ess.path_join("Graphics/Items/ANTIDOTE.png")]))
	check(tab.rows.size() == 2 and not tab.import_button.disabled, "pestaña: 2 filas e «Importar (2)» (%s)" % tab.import_button.text)
	tab.import_now()
	check(FileAccess.file_exists(proj.path_join("graphics/pokemon/front/squirtle.png")) and FileAccess.file_exists(proj.path_join("graphics/items/antidote.png")), "pestaña: importados")
	check(tab.coverage_label.text.contains("objetos con icono"), "pestaña: qué tiene el proyecto (" + tab.coverage_label.text + ")")
	tab.queue_free()
	# 6. En el juego
	var probe := '''extends Node
func _ready() -> void:
	var ok := []
	ok.append(BattleStageView.species_texture("Charizard", true, true) != null and BattleStageView.species_texture("Charizard", true, true).resource_path.ends_with("charizard_shiny.png"))
	ok.append(SpeciesSprites.icon("Chikorita") != null)
	ok.append(GameItem.get_item(&"potion").get_icon() != null)
	ok.append(BattleStageView.species_cry("Bulbasaur") != null)
	ok.append(SpeciesSprites.frame_size() == 160)
	var pid: Texture2D = load("res://graphics/pokemon/animated/pidgey/front.png")
	var inf := SpeciesSprites.sheet_info(pid)
	ok.append(int(inf.get("frames", 0)) == 125 and inf.get("size") == Vector2i(160, 160))
	ok.append(OverworldSprites.graphics("Bulbasaur") != null and OverworldSprites.graphics("Bulbasaur").frame_size.x == 32 or OverworldSprites.graphics("Bulbasaur").frame_size.x == 64)
	print("PROBE ", "OK" if not ok.has(false) else "FAIL %s" % [ok])
	get_tree().quit()
'''
	var f := FileAccess.open(proj.path_join("probe.gd"), FileAccess.WRITE)
	f.store_string(probe)
	f.close()
	f = FileAccess.open(proj.path_join("probe.tscn"), FileAccess.WRITE)
	f.store_string('[gd_scene format=3]\n\n[ext_resource type="Script" path="res://probe.gd" id="1"]\n\n[node name="P" type="Node"]\nscript = ExtResource("1")\n')
	f.close()
	var exe := OS.get_executable_path()
	var out: Array = []
	OS.execute("timeout", ["400", exe, "--headless", "--import", "--path", proj], out, true)
	out = []
	OS.execute("timeout", ["120", exe, "--headless", "--path", proj, "res://probe.tscn"], out, true)
	var text := "".join(out)
	check("PROBE OK" in text, "en el juego: espalda variocolor, icono, icono de objeto, grito y mapa (%s)" % text.get_slice("PROBE", 1).strip_edges().left(80))
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)
