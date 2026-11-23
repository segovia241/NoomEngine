class_name AnimacionesPatronBW2
extends Node
## Animaciones de patrón de las texturas del mapa, como B2W2 (FieldTerrainAnimator_LoadTexPat en
## field_ground_anime.c, GFBTP): flores que se mueven (hana01), orillas y espuma del agua (kawa_fuchi,
## sea_simi), cascadas (taki_*). Cada animación cambia la textura de los materiales que usan su
## textura base (la del mapa: «hana01.1») por la de cada clave, en bucle.
##
## Datos: res://graphics/bw2_campo/mapas/animaciones_patron/<n>/animaciones.json y sus PNG (los copia
## tools/rpg/build_bw2_mapa3d.py del paquete `pattern_animation` del área); el mapa lo pide con
## «animacion_patron» en su JSON. Mapa3DBW2 lo crea solo.

const DIR := "res://graphics/bw2_campo/mapas/animaciones_patron/"

## Fotogramas por segundo de las claves (el campo de B2W2 va a 30).
var fps := 30.0
## [{duracion, objetivos: [{materiales: Array[ShaderMaterial], claves: [[fotograma, Texture2D]], actual}]}]
var animaciones: Array = []
var _t := 0.0


## Busca en `raiz` los materiales de la DS (Mapa3DBW2.material_ds) con cada textura base del paquete
## `n` y prepara sus claves. Devuelve cuántos materiales anima.
func preparar(raiz: Node, n: int) -> int:
	animaciones.clear()
	var ruta := DIR.path_join(str(n)).path_join("animaciones.json")
	if not FileAccess.file_exists(ruta):
		return 0
	var datos = JSON.parse_string(FileAccess.get_file_as_string(ruta))
	if not (datos is Dictionary):
		return 0
	fps = float(datos.get("fps", 30))
	# Textura base («hana01.1») -> materiales que la usan.
	var por_textura := {}
	for mi: MeshInstance3D in raiz.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null:
			continue
		for s in mi.mesh.get_surface_count():
			# Los trozos llevan el material de la DS como override; la capa de terreno editable, en la malla.
			var m := mi.get_surface_override_material(s) as ShaderMaterial
			if m == null:
				m = mi.mesh.surface_get_material(s) as ShaderMaterial
			if m == null:
				continue
			var tex := m.get_shader_parameter("textura") as Texture2D
			if tex == null or tex.resource_path.is_empty():
				continue
			var nombre := tex.resource_path.get_file().get_basename()
			if not por_textura.has(nombre):
				por_textura[nombre] = []
			if not (por_textura[nombre] as Array).has(m):
				(por_textura[nombre] as Array).append(m)
	var total := 0
	for a: Dictionary in datos.get("animaciones", []):
		var objetivos := []
		for o: Dictionary in a.get("objetivos", []):
			var mats: Array = por_textura.get(String(o.get("textura", "")), [])
			if mats.is_empty():
				continue
			var claves := []
			for k: Array in o.get("claves", []):
				var p := DIR.path_join(str(n)).path_join(String(k[1]) + ".png")
				if ResourceLoader.exists(p):
					claves.append([int(k[0]), load(p)])
			if claves.is_empty():
				continue
			objetivos.append({"materiales": mats, "claves": claves, "actual": null})
			total += mats.size()
		if not objetivos.is_empty():
			animaciones.append({"duracion": maxi(1, int(a.get("duracion", 1))), "objetivos": objetivos})
	_aplicar()
	return total


## La textura que toca en el fotograma `f` (la de la última clave que ya ha empezado).
static func textura_en(claves: Array, f: int) -> Texture2D:
	var tex: Texture2D = claves[0][1]
	for k: Array in claves:
		if int(k[0]) <= f:
			tex = k[1]
	return tex


func _process(delta: float) -> void:
	if animaciones.is_empty():
		return
	_t += delta
	_aplicar()


func _aplicar() -> void:
	var fotograma := int(_t * fps)
	for a: Dictionary in animaciones:
		var f: int = fotograma % int(a["duracion"])
		for o: Dictionary in a["objetivos"]:
			var tex := textura_en(o["claves"], f)
			if tex == o["actual"]:
				continue
			o["actual"] = tex
			for m: ShaderMaterial in o["materiales"]:
				m.set_shader_parameter("textura", tex)
