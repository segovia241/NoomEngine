#!/usr/bin/env python3
"""Árboles, hierba alta, flores y jardineras de B2W2 como modelos sueltos para el editor de mapas 3D.

En B2W2 la vegetación no son props: va dentro del modelo de cada trozo del mapa
(`res/field/maps/models/<trozo>/model.glb`). Un árbol de Ciudad Hiún son tres capas horizontales de
32×32 (sombra `ki02c`, copa `ki03bx` y `ki03dx`) y dos planos verticales cruzados (`ki03ax`); un
bosquecillo entero es una sola capa grande con la textura repetida cada 32 unidades. La hierba alta
son tres capas horizontales (`kusa_ec3`, `kusa_ec2`, `kusa_ec1`, a 2, 6 y 8 sobre el suelo) con la
textura cada 16 unidades, 2 unidades más al sur que la casilla.

Este script recorta de un trozo los triángulos de unos materiales dentro de una caja (cortando los
polígonos por los lados de la caja e interpolando posición, UV, color y normal, así que una capa
grande da justo la parte de un árbol con las mismas UV), los centra con el origen en el suelo y
escribe cada uno como un GLB independiente:

  graphics/bw2_campo/props/naturaleza/<nombre>/model.glb   (+ data.json: celda del pincel, origen)
  graphics/bw2_campo/props/naturaleza/textures/*.png       (las del juego de texturas de Ciudad Hiún)

con los mismos materiales (sin iluminación, color de vértice, modo de transparencia) y sus samplers
(modo de repetición de cada eje), así que se ven igual que en el mapa. El catálogo del editor
(CatalogoModelos3D) los enseña en la categoría «Naturaleza».

  python3 tools/rpg/build_bw2_naturaleza.py
  godot --headless --editor --path . --script res://tools/battle/build_template.gd

Ojo: la hierba alta es solo lo que se ve; los encuentros salen del tipo de casilla del terreno.
"""
import json
import shutil
import struct
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
# ../pokebw2 junto al repositorio (también desde un worktree en .claude/worktrees/).
CAMPO = next((p / "pokebw2" / "res" / "field" for p in RAIZ.parents if (p / "pokebw2" / "res" / "field").is_dir()),
             RAIZ.parent / "pokebw2" / "res" / "field")
PLANTILLA = RAIZ / "_templates" / "project_base"
SALIDA = PLANTILLA / "graphics" / "bw2_campo" / "props" / "naturaleza"
# El juego de texturas con el que se dibujan (el de Ciudad Hiún, como los trozos de la plantilla).
JUEGO_TEXTURAS = "aspertia_city"

# Cada modelo: el trozo, los materiales, la caja (coordenadas del trozo: x0, x1, z0, z1, y0, y1),
# el origen (centro de la huella, en el suelo) y la celda del pincel del editor (16 = una casilla).
MODELOS = [
    {
        "nombre": "arbol",
        "descripcion": "Árbol de Ciudad Hiún (un árbol de un bosquecillo)",
        "trozo": "overworld_2_map01_22",
        "materiales": ["ki02c", "ki03ax", "ki03bx", "ki03dx"],
        "caja": [-364, -332, -176, -144, 140, 220],
        "origen": [-348, 144, -160],
        "celda": 32,
    },
    {
        "nombre": "arbol_monte",
        "descripcion": "Árbol pequeño de los montes de la Ruta 19",
        "trozo": "overworld_2_map01_21",
        "materiales": ["C12_ki01", "C12_ki02"],
        "caja": [-570, -530, -12, 30, 110, 170],
        "origen": None,  # el centro de la sombra (C12_ki02) a su altura
        "celda": 32,
    },
    {
        "nombre": "hierba_alta",
        "descripcion": "Hierba alta de la Ruta 19 (una casilla; los encuentros los da el tipo de casilla)",
        "trozo": "overworld_2_map01_21",
        "materiales": ["kusa_ec1", "kusa_ec2", "kusa_ec3"],
        "caja": [192, 208, 34, 50, 16.5, 40],
        "origen": [200, 16, 40],
        "celda": 16,
    },
    {
        "nombre": "flores",
        "descripcion": "Flores de temporada de Ciudad Hiún (una casilla)",
        "trozo": "overworld_2_map01_22",
        "materiales": ["kisetu_hana"],
        "caja": [0, 16, 144, 160, 16.5, 30],
        "origen": [8, 16, 152],
        "celda": 16,
    },
    {
        "nombre": "flores_ruta",
        "descripcion": "Flores de la Ruta 19 (una casilla)",
        "trozo": "overworld_2_map01_21",
        "materiales": ["hana01_1"],
        "caja": [160, 176, 192, 208, 16.5, 30],
        "origen": [168, 16, 200],
        "celda": 16,
    },
    {
        "nombre": "jardinera",
        "descripcion": "Jardinera con flores de Ciudad Hiún",
        "trozo": "overworld_2_map01_22",
        "materiales": ["C12_kadan01", "C12_kadan02"],
        "caja": [16, 32, 150, 184, 16.5, 40],
        "origen": [24, 16, 167],
        "celda": 16,
    },
]

COMPONENTES = {5126: ("f", 4), 5121: ("B", 1), 5123: ("H", 2), 5125: ("I", 4), 5120: ("b", 1), 5122: ("h", 2)}
TAMANOS = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}
EPS = 1e-4


def leer_glb(ruta: Path) -> tuple[dict, bytes]:
    datos = ruta.read_bytes()
    largo = struct.unpack("<I", datos[12:16])[0]
    gltf = json.loads(datos[20:20 + largo])
    inicio = 20 + largo
    largo_bin = struct.unpack("<I", datos[inicio:inicio + 4])[0]
    return gltf, datos[inicio + 8:inicio + 8 + largo_bin]


def accesor(gltf: dict, binario: bytes, i: int) -> list:
    """Los valores de un accesor (tuplas; normalizados a 0..1 si lo pide el accesor)."""
    a = gltf["accessors"][i]
    vista = gltf["bufferViews"][a["bufferView"]]
    formato, tam = COMPONENTES[a["componentType"]]
    n = TAMANOS[a["type"]]
    paso = vista.get("byteStride", tam * n)
    base = vista.get("byteOffset", 0) + a.get("byteOffset", 0)
    maximo = {5121: 255, 5123: 65535, 5120: 127, 5122: 32767}.get(a["componentType"], 1)
    out = []
    for k in range(a["count"]):
        v = struct.unpack_from("<" + formato * n, binario, base + k * paso)
        if a.get("normalized"):
            v = tuple(x / maximo for x in v)
        out.append(v if n > 1 else v[0])
    return out


def recortar(poligono: list[dict], eje: int, valor: float, encima: bool) -> list[dict]:
    """Sutherland-Hodgman contra el plano pos[eje] = valor (se queda el lado `encima` o el de abajo)."""
    def dentro(v: dict) -> bool:
        return v["pos"][eje] >= valor - EPS if encima else v["pos"][eje] <= valor + EPS

    def corte(a: dict, b: dict) -> dict:
        t = (valor - a["pos"][eje]) / (b["pos"][eje] - a["pos"][eje])
        return {k: tuple(x + (y - x) * t for x, y in zip(a[k], b[k])) for k in a}

    out = []
    for i, actual in enumerate(poligono):
        anterior = poligono[i - 1]
        if dentro(actual):
            if not dentro(anterior):
                out.append(corte(anterior, actual))
            out.append(actual)
        elif dentro(anterior):
            out.append(corte(anterior, actual))
    return out


def area(a, b, c) -> float:
    u = [b[i] - a[i] for i in range(3)]
    v = [c[i] - a[i] for i in range(3)]
    x = (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
    return (x[0] ** 2 + x[1] ** 2 + x[2] ** 2) ** 0.5 / 2


def extraer(spec: dict) -> dict:
    """{material: [triángulos de vértices {pos, uv, color, normal}]} dentro de la caja del modelo."""
    gltf, binario = leer_glb(CAMPO / "maps" / "models" / spec["trozo"] / "model.glb")
    for nodo in gltf["nodes"]:
        if "mesh" in nodo and any(k in nodo for k in ("translation", "rotation", "scale", "matrix")):
            raise SystemExit(f"{spec['trozo']}: la malla tiene transformación; este script no la aplica")
    x0, x1, z0, z1, y0, y1 = spec["caja"]
    out: dict[str, list] = {}
    for prim in gltf["meshes"][0]["primitives"]:
        mat = gltf["materials"][prim["material"]]["name"]
        if mat not in spec["materiales"]:
            continue
        at = prim["attributes"]
        pos = accesor(gltf, binario, at["POSITION"])
        uv = accesor(gltf, binario, at["TEXCOORD_0"])
        col = accesor(gltf, binario, at["COLOR_0"]) if "COLOR_0" in at else [(1.0, 1.0, 1.0)] * len(pos)
        nor = accesor(gltf, binario, at["NORMAL"]) if "NORMAL" in at else [(0.0, 1.0, 0.0)] * len(pos)
        ind = accesor(gltf, binario, prim["indices"])
        for i in range(0, len(ind), 3):
            pol = [{"pos": pos[k], "uv": uv[k], "color": tuple(col[k][:3]), "normal": nor[k]} for k in ind[i:i + 3]]
            for eje, valor, encima in ((0, x0, True), (0, x1, False), (2, z0, True), (2, z1, False), (1, y0, True), (1, y1, False)):
                pol = recortar(pol, eje, valor, encima)
                if len(pol) < 3:
                    break
            for k in range(1, len(pol) - 1):
                tri = [pol[0], pol[k], pol[k + 1]]
                if area(*(v["pos"] for v in tri)) > 1e-3:
                    out.setdefault(mat, []).append(tri)
    faltan = [m for m in spec["materiales"] if m not in out]
    if faltan:
        raise SystemExit(f"{spec['nombre']}: no hay triángulos de {faltan} en la caja de {spec['trozo']}")
    return gltf, out


def origen_de(spec: dict, tris: dict) -> list[float]:
    if spec["origen"] is not None:
        return spec["origen"]
    # El centro de la capa más baja (la sombra) a su altura.
    vs = [v["pos"] for m in tris for t in tris[m] for v in t]
    suelo = min(v[1] for v in vs)
    bajos = [v for v in vs if v[1] < suelo + 0.5]
    return [(min(v[0] for v in bajos) + max(v[0] for v in bajos)) / 2, suelo,
            (min(v[2] for v in bajos) + max(v[2] for v in bajos)) / 2]


def escribir(spec: dict, gltf: dict, tris: dict) -> Path:
    o = origen_de(spec, tris)
    binario = bytearray()
    vistas, accesores, primitivas = [], [], []
    materiales, texturas, imagenes, samplers = [], [], [], []
    mapa_sampler: dict[int, int] = {}

    def vista(datos: bytes, objetivo: int) -> int:
        while len(binario) % 4:
            binario.append(0)
        vistas.append({"buffer": 0, "byteOffset": len(binario), "byteLength": len(datos), "target": objetivo})
        binario.extend(datos)
        return len(vistas) - 1

    def flotantes(vals: list, tipo: str, minmax: bool = False) -> int:
        n = TAMANOS[tipo]
        datos = b"".join(struct.pack("<" + "f" * n, *v) for v in vals)
        a = {"bufferView": vista(datos, 34962), "componentType": 5126, "count": len(vals), "type": tipo}
        if minmax:
            a["min"] = [min(v[i] for v in vals) for i in range(n)]
            a["max"] = [max(v[i] for v in vals) for i in range(n)]
        accesores.append(a)
        return len(accesores) - 1

    for mat in spec["materiales"]:
        lista = tris[mat]
        vs = [v for t in lista for v in t]
        pos = [tuple(round(v["pos"][i] - o[i], 4) for i in range(3)) for v in vs]
        prim = {
            "attributes": {
                "POSITION": flotantes(pos, "VEC3", True),
                "NORMAL": flotantes([v["normal"] for v in vs], "VEC3"),
                "TEXCOORD_0": flotantes([v["uv"] for v in vs], "VEC2"),
                "COLOR_0": flotantes([v["color"] for v in vs], "VEC3"),
            },
            "material": len(materiales),
        }
        indices = struct.pack("<" + "H" * len(vs), *range(len(vs)))
        accesores.append({"bufferView": vista(indices, 34963), "componentType": 5123, "count": len(vs), "type": "SCALAR"})
        prim["indices"] = len(accesores) - 1
        primitivas.append(prim)
        # Material: el mismo, con su textura (copiada) y su sampler.
        origen_mat = next(m for m in gltf["materials"] if m["name"] == mat)
        nuevo = json.loads(json.dumps(origen_mat))
        tex = origen_mat.get("pbrMetallicRoughness", {}).get("baseColorTexture")
        if tex is not None:
            t = gltf["textures"][tex["index"]]
            uri = Path(gltf["images"][t["source"]]["uri"]).name
            png = CAMPO / "maps" / "textures" / JUEGO_TEXTURAS / uri
            if not png.exists():
                png = (CAMPO / "maps" / "models" / spec["trozo"] / gltf["images"][t["source"]]["uri"]).resolve()
            destino = SALIDA / "textures" / png.name
            destino.parent.mkdir(parents=True, exist_ok=True)
            if not destino.exists() or destino.read_bytes() != png.read_bytes():
                shutil.copyfile(png, destino)
            imagenes.append({"uri": f"../textures/{png.name}"})
            s = t.get("sampler")
            if s is not None and s not in mapa_sampler:
                mapa_sampler[s] = len(samplers)
                samplers.append(gltf["samplers"][s])
            textura = {"source": len(imagenes) - 1}
            if s is not None:
                textura["sampler"] = mapa_sampler[s]
            texturas.append(textura)
            nuevo["pbrMetallicRoughness"]["baseColorTexture"] = {"index": len(texturas) - 1}
        materiales.append(nuevo)

    salida = {
        "asset": {"version": "2.0", "generator": "NoomEngine tools/rpg/build_bw2_naturaleza.py"},
        "extensionsUsed": ["KHR_materials_unlit"],
        "scene": 0,
        "scenes": [{"name": spec["nombre"], "nodes": [0]}],
        "nodes": [{"name": spec["nombre"], "mesh": 0}],
        "meshes": [{"name": spec["nombre"], "primitives": primitivas}],
        "materials": materiales,
        "textures": texturas,
        "images": imagenes,
        "samplers": samplers,
        "accessors": accesores,
        "bufferViews": vistas,
        "buffers": [{"byteLength": len(binario)}],
    }
    while len(binario) % 4:
        binario.append(0)
    salida["buffers"][0]["byteLength"] = len(binario)
    js = json.dumps(salida, separators=(",", ":")).encode()
    js += b" " * (-len(js) % 4)
    glb = struct.pack("<4sII", b"glTF", 2, 12 + 8 + len(js) + 8 + len(binario))
    glb += struct.pack("<I4s", len(js), b"JSON") + js + struct.pack("<I4s", len(binario), b"BIN\x00") + bytes(binario)
    carpeta = SALIDA / spec["nombre"]
    carpeta.mkdir(parents=True, exist_ok=True)
    (carpeta / "model.glb").write_bytes(glb)
    datos = {
        "nombre": spec["nombre"],
        "descripcion": spec["descripcion"],
        "celda": spec["celda"],
        "fuente": f"pokebw2 res/field/maps/models/{spec['trozo']}/model.glb",
        "materiales": spec["materiales"],
        "caja": spec["caja"],
        "origen": [round(v, 4) for v in o],
    }
    (carpeta / "data.json").write_text(json.dumps(datos, ensure_ascii=False, indent=1) + "\n")
    return carpeta / "model.glb"


def main() -> int:
    if not CAMPO.is_dir():
        raise SystemExit(f"no encuentro {CAMPO}")
    for spec in MODELOS:
        gltf, tris = extraer(spec)
        ruta = escribir(spec, gltf, tris)
        n = sum(len(t) for t in tris.values())
        print(f"  {spec['nombre']}: {n} triángulos de {spec['trozo']} -> {ruta.relative_to(RAIZ)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
