#!/usr/bin/env python3
"""El decorado de un mapa de B2W2 (barandillas, farolas, bancos, jardineras, vallas, piedras, las calcas del
suelo, el fondo…) como modelos sueltos, para rehacer el mapa con tiles 3D y para el editor de mapas 3D.

En B2W2 todo eso no son props: va dentro del modelo de cada trozo (`res/field/maps/models/<trozo>/model.glb`),
junto con el suelo, las paredes y los árboles. Los tiles 3D generan el suelo y las paredes
(docs/EDITOR_MAPAS_3D_TILES.md) y los árboles ya son modelos (tools/rpg/build_bw2_naturaleza.py); este
script saca LO DEMÁS:

  1. Junta los triángulos de los materiales de cada familia (FAMILIAS) de todos los trozos del mapa, en
     coordenadas del mundo.
  2. Los separa en piezas: los triángulos que comparten vértices son una pieza (una farola, un tramo de
     barandilla, una jardinera, una sombra…), aunque crucen de un trozo a otro.
  3. Las piezas iguales (la misma geometría y las mismas UV, también girada un cuarto, media o tres cuartos
     de vuelta) son UN modelo puesto varias veces: `farola_00` sale una vez y se coloca en cada farola.
  4. Escribe cada modelo como un GLB independiente, con el origen en el centro de su base:

       graphics/bw2_campo/props/decorado/<familia>_<NN>/model.glb   (+ data.json)
       graphics/bw2_campo/props/decorado/textures/*.png

     con los mismos materiales (sin iluminación, color de vértice, transparencia y modo de repetición), así
     que se ven igual que en el mapa. El catálogo del editor (CatalogoModelos3D) los enseña en «decorado».
  5. Escribe dónde va cada uno (para tools/rpg/build_mapa_hiun_tiles.gd):

       tools/rpg/datos/<zona>_decorado.json   [{"modelo", "familia", "posicion": [x, y, z], "giro"}, …]

     `posicion` en coordenadas del mundo de B2W2 y `giro` en cuartos de vuelta alrededor de Y.

  python3 tools/rpg/build_bw2_decorado.py            # Ciudad Hiún (aspertia_city)
  godot --headless --editor --path . --script res://tools/battle/build_template.gd
"""
import json
import shutil
import struct
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_bw2_naturaleza as nat  # leer_glb, accesor, CAMPO, PLANTILLA, JUEGO_TEXTURAS

RAIZ = nat.RAIZ
SALIDA = nat.PLANTILLA / "graphics" / "bw2_campo" / "props" / "decorado"
DATOS = RAIZ / "tools" / "rpg" / "datos"
ZONA = "aspertia_city"
PREFIJO_DATOS = "hiun"

# Familia: (nombre, descripción, materiales). Lo que no está aquí lo generan los tiles (suelo, paredes,
# orillas, hierba alta, flores) o es un árbol (build_bw2_naturaleza.py).
# Fuera queda la nieve (kisetu_yuki: 106 piezas que solo tienen dibujo con las texturas de invierno, y los
# mapas 3D usan siempre el mismo juego de texturas).
FAMILIAS = [
    # Los árboles, donde están en B2W2: los sueltos son todos el mismo modelo; los bosquecillos, que B2W2
    # dibuja con capas de copa compartidas, salen enteros (una pieza por bosquecillo).
    ("arbol", "Árbol o bosquecillo de Ciudad Hiún", ["ki02c", "ki03ax", "ki03bx", "ki03dx"]),
    ("arbol_monte", "Árbol de monte", ["C12_ki01", "C12_ki02"]),
    ("farola", "Farola de Ciudad Hiún", ["C12_ight", "C12_l_hikari"]),
    ("barandilla", "Barandilla de la plaza de Ciudad Hiún", ["c12_tesuri", "c12_tesuri02"]),
    ("jardinera", "Jardinera de Ciudad Hiún", ["C12_kadan01", "C12_kadan02", "c12_flower"]),
    ("banco", "Banco de Ciudad Hiún", ["nagaisu"]),
    ("valla", "Valla de madera", ["saku01a", "out_65_saku", "C12_saku01", "C12_saku02"]),
    ("poste", "Poste de Ciudad Hiún", ["c12_post01"]),
    ("piedra", "Piedras del río", ["C12_isi01", "C12_isi02", "C12_isi03"]),
    ("huerto", "Huerto de Ciudad Hiún", ["C12_saien01", "C12_saien02", "C12_saien03", "C12_saien04", "C12_saien05"]),
    ("fondo", "Fondo de Ciudad Hiún (montañas, bruma, borde del bosque, agua de abajo)",
     ["C12_yama001", "C12_yama002", "C12_yama003", "C12_yama004", "c12_air", "C12_mori_hasi", "mizu_sita2"]),
    ("sombra", "Sombra horneada", ["kage_out"]),
    ("mata", "Mata de hierba", ["ue_grass00", "ue_grass01"]),
    ("hojas", "Flores u hojas de temporada", ["kisetu_hana"]),
    ("desgaste", "Desgaste del camino", ["michi_hage", "michi_hage02", "michi_hibi", "michi_isi"]),
    ("suelo_bosque", "Suelo bajo los árboles", ["t02_ki_sita"]),
    ("escalon", "Escalón y remates del suelo", ["dansa01a", "out_65_dan_2", "gake1_0"]),
    # Suelos cuyos bordes no caen en las líneas de casilla (los tiles no los pueden seguir): van como
    # calcas encima de los tiles, que quedan debajo para la altura, la colisión y la edición.
    ("camino", "Camino de tierra (calca del suelo, con su borde)", ["michi01a", "michi01b"]),
    ("pavimento", "Pavimento de Ciudad Hiún (calca del suelo)",
     ["C12_tile", "C12_tile02", "C12_tile02_b", "C12_tile03", "C12_tile04", "C12_tile06", "C12_tile06_b",
      "C12_tile07", "C12_tile07_b"]),
]


# Compuestos: (nombre del modelo, descripción, familia de la que se juntan las piezas de un mismo sitio).
COMPUESTOS = [
    ("buzon_entero", "Buzón de Ciudad Hiún (caja y poste)", "poste"),
    ("farola_entera", "Farola de Ciudad Hiún (pie, farol y halo)", "farola"),
]


def trozos_de(zona: str) -> list[dict]:
    datos = json.loads((nat.PLANTILLA / "data" / "mapas3d" / f"{zona}.json").read_text())
    return [{"nombre": t["nombre"], "centro": t["centro"]} for t in datos["trozos"]]


def triangulos(zona: str) -> tuple[dict, dict]:
    """({material: [triángulos]}, {material: (gltf, definición)}) de todos los trozos, en el mundo."""
    de_familia = {m for _, _, mats in FAMILIAS for m in mats}
    tris: dict[str, list] = {}
    info: dict[str, tuple] = {}
    for trozo in trozos_de(zona):
        gltf, binario = nat.leer_glb(nat.CAMPO / "maps" / "models" / trozo["nombre"] / "model.glb")
        cx, cy, cz = trozo["centro"]
        for prim in gltf["meshes"][0]["primitives"]:
            definicion = gltf["materials"][prim["material"]]
            mat = definicion["name"]
            if mat not in de_familia:
                continue
            info.setdefault(mat, (gltf, definicion, trozo["nombre"]))
            at = prim["attributes"]
            pos = nat.accesor(gltf, binario, at["POSITION"])
            uv = nat.accesor(gltf, binario, at["TEXCOORD_0"])
            col = nat.accesor(gltf, binario, at["COLOR_0"]) if "COLOR_0" in at else [(1.0, 1.0, 1.0)] * len(pos)
            nor = nat.accesor(gltf, binario, at["NORMAL"]) if "NORMAL" in at else [(0.0, 1.0, 0.0)] * len(pos)
            ind = nat.accesor(gltf, binario, prim["indices"])
            for i in range(0, len(ind), 3):
                tri = [{"pos": (pos[k][0] + cx, pos[k][1] + cy, pos[k][2] + cz), "uv": uv[k],
                        "color": tuple(col[k][:3]), "normal": nor[k], "mat": mat} for k in ind[i:i + 3]]
                if nat.area(*(v["pos"] for v in tri)) > 1e-3:
                    tris.setdefault(mat, []).append(tri)
    return tris, info


def piezas(lista: list) -> list[list]:
    """Los triángulos, agrupados por los que comparten vértices (unión-búsqueda por posición)."""
    padre: dict = {}

    def raiz(a):
        while padre[a] != a:
            padre[a] = padre[padre[a]]
            a = padre[a]
        return a

    claves = []
    for tri in lista:
        ks = [tuple(round(c, 2) for c in v["pos"]) for v in tri]
        for k in ks:
            padre.setdefault(k, k)
        for k in ks[1:]:
            ra, rb = raiz(ks[0]), raiz(k)
            if ra != rb:
                padre[rb] = ra
        claves.append(ks[0])
    grupos: dict = {}
    for tri, k in zip(lista, claves):
        grupos.setdefault(raiz(k), []).append(tri)
    return list(grupos.values())


def origen_de(pieza: list) -> tuple:
    vs = [v["pos"] for t in pieza for v in t]
    return ((min(v[0] for v in vs) + max(v[0] for v in vs)) / 2, min(v[1] for v in vs),
            (min(v[2] for v in vs) + max(v[2] for v in vs)) / 2)


def girar(x: float, z: float, cuartos: int) -> tuple:
    """Giro de `cuartos` cuartos de vuelta alrededor de Y (como Basis(Vector3.UP, cuartos · 90°))."""
    for _ in range(cuartos % 4):
        x, z = z, -x
    return x, z


def firma(pieza: list, o: tuple, cuartos: int) -> tuple:
    """La geometría de la pieza respecto a su origen, girada: igual para dos piezas iguales."""
    out = []
    for tri in pieza:
        vs = []
        for v in tri:
            x, z = girar(v["pos"][0] - o[0], v["pos"][2] - o[2], cuartos)
            vs.append((v["mat"], round(x, 1) + 0.0, round(v["pos"][1] - o[1], 1) + 0.0, round(z, 1) + 0.0,
                       round(v["uv"][0], 2) % 1.0, round(v["uv"][1], 2) % 1.0))
        out.append(tuple(sorted(vs)))
    return tuple(sorted(out))


def escribir(nombre: str, descripcion: str, familia: str, pieza: list, o: tuple, info: dict) -> None:
    binario = bytearray()
    vistas, accesores, primitivas = [], [], []
    materiales, texturas, imagenes, samplers = [], [], [], []

    def vista(datos: bytes, objetivo: int) -> int:
        while len(binario) % 4:
            binario.append(0)
        vistas.append({"buffer": 0, "byteOffset": len(binario), "byteLength": len(datos), "target": objetivo})
        binario.extend(datos)
        return len(vistas) - 1

    def flotantes(vals: list, tipo: str, minmax: bool = False) -> int:
        n = nat.TAMANOS[tipo]
        datos = b"".join(struct.pack("<" + "f" * n, *v) for v in vals)
        a = {"bufferView": vista(datos, 34962), "componentType": 5126, "count": len(vals), "type": tipo}
        if minmax:
            a["min"] = [min(v[i] for v in vals) for i in range(n)]
            a["max"] = [max(v[i] for v in vals) for i in range(n)]
        accesores.append(a)
        return len(accesores) - 1

    mats = sorted({v["mat"] for t in pieza for v in t})
    for mat in mats:
        vs = [v for t in pieza for v in t if v["mat"] == mat]
        pos = [tuple(round(v["pos"][i] - o[i], 4) for i in range(3)) for v in vs]
        prim = {"attributes": {"POSITION": flotantes(pos, "VEC3", True),
                               "NORMAL": flotantes([v["normal"] for v in vs], "VEC3"),
                               "TEXCOORD_0": flotantes([v["uv"] for v in vs], "VEC2"),
                               "COLOR_0": flotantes([v["color"] for v in vs], "VEC3")},
                "material": len(materiales)}
        formato, tipo = ("H", 5123) if len(vs) < 65536 else ("I", 5125)
        indices = struct.pack("<" + formato * len(vs), *range(len(vs)))
        accesores.append({"bufferView": vista(indices, 34963), "componentType": tipo, "count": len(vs), "type": "SCALAR"})
        prim["indices"] = len(accesores) - 1
        primitivas.append(prim)
        # El mismo material, con su textura (copiada) y su sampler (el modo de repetición).
        gltf, definicion, trozo = info[mat]
        nuevo = json.loads(json.dumps(definicion))
        tex = definicion.get("pbrMetallicRoughness", {}).get("baseColorTexture")
        if tex is not None:
            t = gltf["textures"][tex["index"]]
            uri = gltf["images"][t["source"]]["uri"]
            png = nat.CAMPO / "maps" / "textures" / nat.JUEGO_TEXTURAS / Path(uri).name
            if not png.exists():
                png = (nat.CAMPO / "maps" / "models" / trozo / uri).resolve()
            destino = SALIDA / "textures" / png.name
            destino.parent.mkdir(parents=True, exist_ok=True)
            if not destino.exists() or destino.read_bytes() != png.read_bytes():
                shutil.copyfile(png, destino)
            imagenes.append({"uri": f"../textures/{png.name}"})
            textura = {"source": len(imagenes) - 1}
            if t.get("sampler") is not None:
                samplers.append(gltf["samplers"][t["sampler"]])
                textura["sampler"] = len(samplers) - 1
            texturas.append(textura)
            nuevo["pbrMetallicRoughness"]["baseColorTexture"] = {"index": len(texturas) - 1}
        materiales.append(nuevo)

    salida = {
        "asset": {"version": "2.0", "generator": "NoomEngine tools/rpg/build_bw2_decorado.py"},
        "extensionsUsed": ["KHR_materials_unlit"],
        "scene": 0,
        "scenes": [{"name": nombre, "nodes": [0]}],
        "nodes": [{"name": nombre, "mesh": 0}],
        "meshes": [{"name": nombre, "primitives": primitivas}],
        "materials": materiales, "textures": texturas, "images": imagenes, "samplers": samplers,
        "accessors": accesores, "bufferViews": vistas, "buffers": [{"byteLength": 0}],
    }
    for clave in ("textures", "images", "samplers"):
        if not salida[clave]:
            del salida[clave]
    while len(binario) % 4:
        binario.append(0)
    salida["buffers"][0]["byteLength"] = len(binario)
    js = json.dumps(salida, separators=(",", ":")).encode()
    js += b" " * (-len(js) % 4)
    glb = struct.pack("<4sII", b"glTF", 2, 12 + 8 + len(js) + 8 + len(binario))
    glb += struct.pack("<I4s", len(js), b"JSON") + js + struct.pack("<I4s", len(binario), b"BIN\x00") + bytes(binario)
    carpeta = SALIDA / nombre
    carpeta.mkdir(parents=True, exist_ok=True)
    (carpeta / "model.glb").write_bytes(glb)
    vs = [v["pos"] for t in pieza for v in t]
    datos = {
        "nombre": nombre, "descripcion": descripcion, "familia": familia, "celda": 8,
        "fuente": f"pokebw2 res/field/maps/models (trozos de {ZONA})",
        "materiales": mats, "triangulos": len(pieza),
        "tamano": [round(max(v[i] for v in vs) - min(v[i] for v in vs), 2) for i in range(3)],
    }
    (carpeta / "data.json").write_text(json.dumps(datos, ensure_ascii=False, indent=1) + "\n")


def main() -> int:
    if not nat.CAMPO.is_dir():
        raise SystemExit(f"no encuentro {nat.CAMPO}")
    solo_contar = "--contar" in sys.argv
    tris, info = triangulos(ZONA)
    if not solo_contar and SALIDA.is_dir():
        shutil.rmtree(SALIDA)
    colocados = []
    total_modelos = 0
    for familia, descripcion, mats in FAMILIAS:
        lista = [t for m in mats for t in tris.get(m, [])]
        if not lista:
            print(f"  {familia}: sin triángulos")
            continue
        grupos = piezas(lista)
        # Las grandes primero: sus nombres (…_00) son los de las piezas principales.
        grupos.sort(key=lambda p: (-len(p), origen_de(p)))
        modelos: dict = {}
        n_puestos = 0
        for pieza in grupos:
            o = origen_de(pieza)
            nombre, giro = None, 0
            for cuartos in range(4):
                f = firma(pieza, o, cuartos)
                if f in modelos:
                    # girada `cuartos` es el modelo: la pieza es el modelo girado al revés.
                    nombre, giro = modelos[f], (4 - cuartos) % 4
                    break
            if nombre is None:
                nombre = f"{familia}_{len(modelos):02d}"
                modelos[firma(pieza, o, 0)] = nombre
                if not solo_contar:
                    escribir(nombre, descripcion, familia, pieza, o, info)
            colocados.append({"modelo": f"res://graphics/bw2_campo/props/decorado/{nombre}/model.glb",
                              "familia": familia, "posicion": [round(c, 4) for c in o], "giro": giro})
            n_puestos += 1
        total_modelos += len(modelos)
        print(f"  {familia}: {len(lista)} triángulos, {n_puestos} piezas, {len(modelos)} modelos distintos")
    # Modelos compuestos: las piezas de una familia que están en el mismo sitio (la caja del buzón y su
    # poste, la farola con su pie y su halo), juntas en un solo modelo para ponerlo como un tile de objeto.
    # No se colocan en el mapa (allí ya van sus piezas).
    for nombre, descripcion, familia in COMPUESTOS:
        mats = next(m for f, _, m in FAMILIAS if f == familia)
        grupos = piezas([t for m in mats for t in tris.get(m, [])])
        if not grupos:
            continue
        grupos.sort(key=origen_de)
        base = origen_de(grupos[0])
        junta = [t for g in grupos if abs(origen_de(g)[0] - base[0]) < 10 and abs(origen_de(g)[2] - base[2]) < 10 for t in g]
        if not solo_contar:
            escribir(nombre, descripcion, familia, junta, origen_de(junta), info)
        total_modelos += 1
        print(f"  {nombre}: {len(junta)} triángulos (compuesto de «{familia}»)")
    print(f"Decorado de {ZONA}: {total_modelos} modelos, {len(colocados)} piezas colocadas")
    if not solo_contar:
        DATOS.mkdir(parents=True, exist_ok=True)
        ruta = DATOS / f"{PREFIJO_DATOS}_decorado.json"
        ruta.write_text(json.dumps(colocados, ensure_ascii=False, separators=(",", ":")) + "\n")
        print(f"  -> {SALIDA.relative_to(RAIZ)} y {ruta.relative_to(RAIZ)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
