class_name ModeloGlb
extends RefCounted
## Modelos .glb de un proyecto para el editor de mapas 3D: los carga desde el disco (sin importarlos
## en Nova, con GLTFDocument), les pone el material de la DS (el texel exacto con el modo de
## repetición de cada eje, como Mapa3DBW2.material_ds en el juego) y lee del GLB lo que Godot no
## conserva al importar (el modo de repetición de cada material: repetir, espejo o recortar).

const REPETIR := 10497
const ESPEJO := 33648
const RECORTAR := 33071

static var _escenas: Dictionary = {}   # {ruta_abs: [fecha, Node3D plantilla]}
static var _shaders: Dictionary = {}


## La parte JSON de un .glb (vacío si no es un GLB válido).
static func leer_json(ruta_abs: String) -> Dictionary:
	var f := FileAccess.open(ruta_abs, FileAccess.READ)
	if f == null or f.get_length() < 20:
		return {}
	if f.get_buffer(4).get_string_from_ascii() != "glTF":
		return {}
	f.get_32()
	f.get_32()
	var largo := f.get_32()
	if f.get_buffer(4).get_string_from_ascii() != "JSON":
		return {}
	var parsed: Variant = JSON.parse_string(f.get_buffer(largo).get_string_from_utf8())
	return parsed if parsed is Dictionary else {}


## Reescribe la parte JSON de un .glb (el binario no cambia).
static func escribir_json(origen_abs: String, destino_abs: String, gltf: Dictionary) -> Error:
	var datos := FileAccess.get_file_as_bytes(origen_abs)
	if datos.size() < 20:
		return ERR_FILE_CORRUPT
	var largo := datos.decode_u32(12)
	var resto := datos.slice(20 + largo)
	var js := JSON.stringify(gltf).to_utf8_buffer()
	while js.size() % 4 != 0:
		js.append(0x20)
	var out := PackedByteArray()
	out.resize(20)
	out.encode_u32(0, 0x46546C67)   # «glTF»
	out.encode_u32(4, 2)
	out.encode_u32(8, 20 + js.size() + resto.size())
	out.encode_u32(12, js.size())
	out.encode_u32(16, 0x4E4F534A)  # «JSON»
	out.append_array(js)
	out.append_array(resto)
	var f := FileAccess.open(destino_abs, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_buffer(out)
	return OK


## {nombre del material: [wrapS, wrapT]} según los samplers del GLB.
static func repeticion(gltf: Dictionary) -> Dictionary:
	var out := {}
	var texturas: Array = gltf.get("textures", [])
	var samplers: Array = gltf.get("samplers", [])
	for m: Dictionary in gltf.get("materials", []):
		var tex: Variant = m.get("pbrMetallicRoughness", {}).get("baseColorTexture")
		if not tex is Dictionary:
			continue
		var i := int(tex.get("index", -1))
		if i < 0 or i >= texturas.size():
			continue
		var s: Variant = texturas[i].get("sampler")
		var sm: Dictionary = samplers[int(s)] if s != null and int(s) < samplers.size() else {}
		out[str(m.get("name", ""))] = [int(sm.get("wrapS", REPETIR)), int(sm.get("wrapT", REPETIR))]
	return out


## Una instancia nueva del modelo, con los materiales de la DS (null si no se pudo cargar). Las
## mallas se comparten entre instancias (se cachea por ruta y fecha del archivo).
static func instanciar(ruta_abs: String) -> Node3D:
	var fecha := FileAccess.get_modified_time(ruta_abs)
	var cache: Variant = _escenas.get(ruta_abs)
	if cache == null or int(cache[0]) != fecha:
		var doc := GLTFDocument.new()
		var estado := GLTFState.new()
		# Las texturas van dentro del GLB (data:) y se carga de un búfer: con append_from_file,
		# GLTFDocument abre cada PNG con ResourceLoader, que por su .import la busca en la caché de
		# importación de Nova (res://.godot/imported/…), no la encuentra y llena el registro de errores.
		var buf := con_texturas_dentro(ruta_abs)
		if buf.is_empty() or doc.append_from_buffer(buf, "", estado) != OK:
			return null
		var raiz := doc.generate_scene(estado) as Node3D
		if raiz == null:
			return null
		aplicar_materiales(raiz, repeticion(leer_json(ruta_abs)))
		cache = [fecha, raiz]
		_escenas[ruta_abs] = cache
	return (cache[1] as Node3D).duplicate() as Node3D


## El .glb con sus imágenes externas metidas como data: (base64) en la parte JSON.
static func con_texturas_dentro(ruta_abs: String) -> PackedByteArray:
	var datos := FileAccess.get_file_as_bytes(ruta_abs)
	var gltf := leer_json(ruta_abs)
	if datos.size() < 20 or gltf.is_empty():
		return PackedByteArray()
	var base := ruta_abs.get_base_dir()
	for img: Dictionary in gltf.get("images", []):
		var uri := str(img.get("uri", ""))
		if uri.is_empty() or uri.begins_with("data:"):
			continue
		var png := base.path_join(uri.uri_decode()).simplify_path()
		var bytes := FileAccess.get_file_as_bytes(png)
		if bytes.is_empty():
			continue
		var tipo := "image/jpeg" if png.get_extension().to_lower() in ["jpg", "jpeg"] else "image/png"
		img["uri"] = "data:%s;base64,%s" % [tipo, Marshalls.raw_to_base64(bytes)]
	var largo := datos.decode_u32(12)
	var resto := datos.slice(20 + largo)
	var js := JSON.stringify(gltf).to_utf8_buffer()
	while js.size() % 4 != 0:
		js.append(0x20)
	var out := PackedByteArray()
	out.resize(20)
	out.encode_u32(0, 0x46546C67)
	out.encode_u32(4, 2)
	out.encode_u32(8, 20 + js.size() + resto.size())
	out.encode_u32(12, js.size())
	out.encode_u32(16, 0x4E4F534A)
	out.append_array(js)
	out.append_array(resto)
	return out


static func vaciar_cache() -> void:
	for v: Array in _escenas.values():
		(v[1] as Node).free()
	_escenas.clear()


## Pone el material de la DS en todas las superficies de `raiz` (modos: {material: [wrapS, wrapT]}).
static func aplicar_materiales(raiz: Node, modos: Dictionary) -> void:
	var hechos := {}
	for mi: MeshInstance3D in raiz.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null:
			continue
		for s in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(s) as BaseMaterial3D
			if m == null:
				continue
			if not hechos.has(m):
				var w: Array = modos.get(m.resource_name, [REPETIR, REPETIR])
				hechos[m] = material_ds(m, int(w[0]), int(w[1]))
			mi.mesh.surface_set_material(s, hechos[m])


## Igual que Mapa3DBW2.material_ds (plantilla, scripts/maps3d/mapa3d_bw2.gd).
static func material_ds(base: BaseMaterial3D, wrap_s: int, wrap_t: int) -> ShaderMaterial:
	var mezcla := base.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA \
			or base.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
	var dos_caras := base.cull_mode == BaseMaterial3D.CULL_DISABLED
	var mat := ShaderMaterial.new()
	mat.resource_name = base.resource_name
	mat.shader = _shader(mezcla, dos_caras)
	mat.set_shader_parameter("textura", base.albedo_texture)
	mat.set_shader_parameter("con_textura", base.albedo_texture != null)
	mat.set_shader_parameter("color", base.albedo_color)
	mat.set_shader_parameter("repeticion", Vector2i(_modo(wrap_s), _modo(wrap_t)))
	mat.set_shader_parameter("corte", 0.5 if base.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR else 0.02)
	return mat


static func _modo(gl: int) -> int:
	match gl:
		RECORTAR: return 0
		ESPEJO: return 2
	return 1


static func _shader(mezcla: bool, dos_caras: bool) -> Shader:
	var clave := "%s_%s" % [mezcla, dos_caras]
	if _shaders.has(clave):
		return _shaders[clave]
	var modos := "unshaded, %s, %s" % ["cull_disabled" if dos_caras else "cull_back",
			"blend_mix, depth_draw_opaque" if mezcla else "depth_draw_opaque"]
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode %s;
uniform sampler2D textura : source_color, filter_nearest;
uniform bool con_textura = true;
uniform vec4 color : source_color = vec4(1.0);
uniform ivec2 repeticion = ivec2(1, 1);
uniform float corte = 0.5;

int envolver(int i, int n, int modo) {
	if (modo == 0) return clamp(i, 0, n - 1);
	if (modo == 1) return ((i %% n) + n) %% n;
	int m = ((i %% (2 * n)) + 2 * n) %% (2 * n);
	return m < n ? m : 2 * n - 1 - m;
}

void fragment() {
	vec4 c = color * COLOR;
	if (con_textura) {
		ivec2 tam = textureSize(textura, 0);
		ivec2 t = ivec2(floor(UV * vec2(tam)));
		c *= texelFetch(textura, ivec2(envolver(t.x, tam.x, repeticion.x), envolver(t.y, tam.y, repeticion.y)), 0);
	}
	if (c.a < corte) discard;
	ALBEDO = c.rgb;
	%s
}
""" % [modos, "ALPHA = c.a;" if mezcla else ""]
	_shaders[clave] = sh
	return sh


## Caja (en el espacio de `nodo`) que envuelve todas sus mallas.
static func caja(nodo: Node3D) -> AABB:
	var total := AABB()
	var hay := false
	var inv := nodo.global_transform.affine_inverse() if nodo.is_inside_tree() else Transform3D.IDENTITY
	for mi: MeshInstance3D in nodo.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null:
			continue
		var t := (inv * mi.global_transform) if nodo.is_inside_tree() else _relativa(nodo, mi)
		var c := t * mi.mesh.get_aabb()
		total = c if not hay else total.merge(c)
		hay = true
	return total if hay else AABB(Vector3(-8, 0, -8), Vector3(16, 16, 16))


static func _relativa(raiz: Node3D, n: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	var x: Node = n
	while x != null and x != raiz:
		if x is Node3D:
			t = (x as Node3D).transform * t
		x = x.get_parent()
	return t
