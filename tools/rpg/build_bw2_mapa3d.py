#!/usr/bin/env python3
"""Mapa 3D de Black 2 / White 2 (pokebw2) a la plantilla de Nova, tal cual lo dibuja el juego.

Por cada trozo de la matriz (32×32 casillas de 16 unidades) que toca la zona y sus vecinos:
  - copia su modelo (`res/field/maps/models/<trozo>/model.glb`) y las texturas que usa, con la misma
    estructura de carpetas para que las rutas relativas del GLB sigan valiendo;
  - resuelve los objetos del mapa (props: casas, carteles, cielo...) que el GLB coloca como nodos
    vacíos `bw2_prop_NNNN_id_XXXXX`, con el lote de props del área (`areas/<área>.json`), y copia
    sus modelos y texturas;
  - convierte el terreno (`terrain_0.csv` + `terrain_0_splits.csv`) a planos con las tablas de
    `src/ov036/field_map_chunk_height.c`, como FieldChunkAccessor_GetTerrainCore.
  - copia la sombra de los actores (`effects/field_effect/047/kage.png`, la textura que carga
    FldeffShadow_CreateSlot de `src/ov036/fldeff_shadow.c`) a `graphics/bw2_campo/effects/kage.png`.
Escribe `data/mapas3d/<zona>.json` (terreno, trozos, cámara, color de fondo, llegada) y la escena
`scenes/maps3d/<zona>.tscn` con los trozos y los props ya colocados (script Mapa3DBW2).

Unidades: las de B2W2 (una casilla = 16; 1 unidad de Godot = 1 unidad de la DS).

  python3 tools/rpg/build_bw2_mapa3d.py                 # Ciudad Hiún (aspertia_city)
  python3 tools/rpg/build_bw2_mapa3d.py --zona aspertia_city --vecinos 1
  python3 tools/rpg/build_bw2_mapa3d.py --solo-lugar     # solo música, cartel y clima (ver abajo)

Lugar (lo que en el 2D son las propiedades del grupo «Lugar» de RpgMap), de la zona de B2W2
(`res/field/zones/<zona>.json`):
  - música: `bgm` (SEQ_BGM_...) tocada con tools/rpg/nds_sseq.py a `audio/bgm/field/<zona>.ogg` con
    su RpgMusicTrack (`data/music/<zona>.tres`, con el punto de bucle); en el JSON, `musica` (el
    nombre de B2W2) y `pista_musica` (la ruta del .tres). Necesita ffmpeg.
  - cartel: `place_display` -> `cartel` (0 nunca, 1 siempre, 2 solo al continuar, 3 nunca al
    continuar: CheckPopupPlaceNameDispAuto de src/ov036/field_place_name.c) y `name_icon` ->
    `icono_nombre` (el escudo: archivo name_icon + 2 de res/graphics/field_place_name, como
    place_name_letter.c).
  - clima: `weather` (include/system/zone_weather.h) -> `clima`, el nombre de RpgWeather.Kind.
`--solo-lugar` hace solo eso y lo añade al JSON que ya hay sin regenerar lo demás (conserva lo
editado en Nova).

La escena se edita después con el editor de mapas 3D de Nova (pestaña Mapas > Vista 3D,
docs/EDITOR_MAPAS_3D.md): si ya existe, este script no la toca (--sobrescribir la vuelve a generar
desde pokebw2 y pierde lo editado), y en el JSON conserva los modos de repetición que haya
apuntado el editor para los modelos importados.
"""
import argparse
import csv
import json
import os
import re
import shutil
import struct
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bw2_biblioteca as bib  # noqa: E402
from nds_sseq import render as tocar_musica  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
# pokebw2 al lado del repositorio (o donde diga POKEBW2, p. ej. desde un worktree).
BW2 = Path(os.environ.get("POKEBW2", RAIZ.parent / "pokebw2"))
CAMPO = BW2 / "res" / "field"
PLANTILLA = RAIZ / "_templates" / "project_base"
GRAFICOS = "graphics/bw2_campo"  # dentro de la plantilla
TROZO = 512  # 32 casillas × 16 unidades
PROP = re.compile(r"bw2_prop_(\d+)_id_(\d+)(?:\.\d+)?$")
# Llegada de cada zona (casilla de la matriz): la de Vuelo de su zona, mirando al sur.
NOMBRES = {"aspertia_city": "Ciudad Hiún"}
# Clima de las zonas de B2W2 (WEATHER_*, include/system/zone_weather.h) -> RpgWeather.Kind de Nova.
# Del 9 al 14 son los de tinte (niebla de colores): todos FOG.
CLIMAS = {0: "CLEAR", 1: "SNOW", 2: "RAIN", 3: "SANDSTORM", 4: "BLIZZARD", 5: "FLUTTER",
          6: "THUNDERSTORM", 7: "GUSTY_RAIN", 8: "DIAMOND_DUST"}


def lugar(zona: str, info_zona: dict) -> dict:
    """Música (la toca y escribe su RpgMusicTrack), cartel y clima de la zona, para el JSON del mapa."""
    bgm = info_zona.get("bgm", "")
    salida = {
        "musica": bgm,
        "pista_musica": "",
        "cartel": int(info_zona.get("place_display", 1)),
        "icono_nombre": int(info_zona.get("name_icon", 15)),
        "clima": CLIMAS.get(int(info_zona.get("weather", 0)), "FOG"),
    }
    if bgm.startswith("SEQ_BGM_"):
        ogg = PLANTILLA / "audio" / "bgm" / "field" / f"{zona}.ogg"
        ogg.parent.mkdir(parents=True, exist_ok=True)
        bucle = tocar_musica(str(BW2 / "res" / "sound"), bgm[len("SEQ_BGM_"):].lower(), str(ogg))
        pista = PLANTILLA / "data" / "music" / f"{zona}.tres"
        pista.write_text(
            '[gd_resource type="Resource" script_class="RpgMusicTrack" format=3]\n\n'
            '[ext_resource type="Script" path="res://addons/nova_rpg/rpg_music_track.gd" id="1"]\n'
            f'[ext_resource type="AudioStream" path="res://audio/bgm/field/{zona}.ogg" id="2"]\n\n'
            f'[resource]\nscript = ExtResource("1")\nstream = ExtResource("2")\nloop_offset = {bucle:.4f}\n'
            f'title = "{NOMBRES.get(zona, zona)} (pokebw2 {bgm})"\n', encoding="utf-8")
        salida["pista_musica"] = f"res://data/music/{zona}.tres"
        print(f"  música {bgm} -> {ogg.relative_to(RAIZ)} (bucle en {bucle:.2f} s)")
    return salida


def leer_glb(ruta: Path) -> dict:
    datos = ruta.read_bytes()
    largo = struct.unpack("<I", datos[12:16])[0]
    return json.loads(datos[20:20 + largo])


def tabla_c(fuente: str, nombre: str) -> list[int]:
    m = re.search(nombre + r"\[\] = \{(.*?)\};", fuente, re.S)
    if not m:
        raise SystemExit(f"no encuentro {nombre} en field_map_chunk_height.c")
    return [int(v, 0) for v in re.findall(r"-?0x[0-9a-fA-F]+|-?\d+", m.group(1))]


def constante(nombre: str, prefijo: str) -> str:
    """AREA_ASPERTIA_CITY -> aspertia_city."""
    return nombre[len(prefijo):].lower()


class Planos:
    """Tabla de planos únicos [nx, ny, nz, desplazamiento] (como los usa GetTerrainCore)."""

    def __init__(self, pendientes: list[int], alturas: list[int]):
        self.pendientes = pendientes
        self.alturas = alturas
        self.lista: list[list[float]] = []
        self.indice: dict[tuple, int] = {}

    def plano(self, pendiente: int, altura: int) -> int:
        s = pendiente * 3
        # VEC_Fx16Set(normal, s[0], s[1], -s[2]); fx16 y fx32 con 4096 = 1
        clave = (self.pendientes[s], self.pendientes[s + 1], -self.pendientes[s + 2], self.alturas[altura])
        if clave not in self.indice:
            self.indice[clave] = len(self.lista)
            self.lista.append([round(v / 4096, 6) for v in clave])
        return self.indice[clave]


def terreno(dir_trozo: Path, planos: Planos) -> dict:
    filas = list(csv.DictReader((dir_trozo / "terrain_0.csv").open()))
    cortes = {int(r["index"]): r for r in csv.DictReader((dir_trozo / "terrain_0_splits.csv").open())}
    ancho = max(int(r["x"]) for r in filas) + 1
    alto = max(int(r["z"]) for r in filas) + 1
    p0, p1, diag, tipo = [], [], [], []
    for r in sorted(filas, key=lambda r: (int(r["z"]), int(r["x"]))):
        forma = int(r["shape"])
        if forma == 0:
            p0.append(planos.plano(int(r["slope"]), int(r["offset"])))
            p1.append(-1)
        elif forma == 2:
            c = cortes[int(r["offset"])]
            p0.append(planos.plano(int(c["slope0"]), int(c["offset0"])))
            p1.append(planos.plano(int(c["slope1"]), int(c["offset1"])))
        else:  # forma sin uso: plano horizontal a altura 0
            p0.append(-2)
            p1.append(-1)
        diag.append(int(r["diagonal"]))
        tipo.append(int(r["tile_type"]))
    return {"ancho": ancho, "alto": alto, "plano0": p0, "plano1": p1, "diagonal": diag, "tipo": tipo}


def copiar(origen: Path, destino: Path) -> None:
    destino.parent.mkdir(parents=True, exist_ok=True)
    if not destino.exists() or destino.read_bytes() != origen.read_bytes():
        shutil.copyfile(origen, destino)


def escribir_glb(destino: Path, origen: Path, gltf: dict) -> None:
    """Reescribe el trozo JSON de un GLB (el binario no cambia)."""
    datos = origen.read_bytes()
    largo = struct.unpack("<I", datos[12:16])[0]
    resto = datos[20 + largo:]
    js = json.dumps(gltf, separators=(",", ":")).encode()
    js += b" " * (-len(js) % 4)
    nuevo = struct.pack("<4sII", b"glTF", 2, 12 + 8 + len(js) + len(resto)) + struct.pack("<I4s", len(js), b"JSON") + js + resto
    destino.parent.mkdir(parents=True, exist_ok=True)
    if not destino.exists() or destino.read_bytes() != nuevo:
        destino.write_bytes(nuevo)


# Modo de repetición de cada material de cada modelo copiado: res:// -> {material: [wrapS, wrapT]}
# (los códigos de glTF: 10497 repetir, 33648 espejo, 33071 recortar). Godot no tiene el modo espejo,
# que la DS usa mucho (una copa de árbol es un cuarto de círculo reflejado), así que Mapa3DBW2 lo
# aplica con su propio material.
REPETICION: dict[str, dict[str, list[int]]] = {}


def repeticion(gltf: dict) -> dict[str, list[int]]:
    out = {}
    for m in gltf.get("materials", []):
        tex = m.get("pbrMetallicRoughness", {}).get("baseColorTexture")
        if tex is None:
            continue
        sampler = gltf["textures"][tex["index"]].get("sampler")
        sm = gltf.get("samplers", [])[sampler] if sampler is not None else {}
        out[m.get("name", "")] = [sm.get("wrapS", 10497), sm.get("wrapT", 10497)]
    return out


_INDICE = None


def copiar_modelo(glb: Path, juego_texturas: str = "") -> str:
    """Copia el GLB y sus texturas a la plantilla con la organización de la biblioteca
    (tools/rpg/bw2_biblioteca.py: props por carpeta de tipo, comunes o lugar; trozos por juego de
    texturas). Devuelve su res://.

    Con `juego_texturas` (carpeta de maps/textures), cada imagen que también esté en ese juego se toma
    de él: B2W2 dibuja todos los trozos cargados con el juego de texturas del área del jugador."""
    global _INDICE
    if _INDICE is None:
        _INDICE = bib.Indice()
    partes = glb.relative_to(CAMPO).parts
    if partes[0] == "maps":
        rel = _INDICE.trozos[glb.parent.name]
    else:
        rel = _INDICE.props[(partes[1], glb.parent.parent.name, glb.parent.name)]
    bib.copiar_modelo(glb, rel, PLANTILLA / GRAFICOS, juego_texturas)
    ruta = f"res://{GRAFICOS}/{rel}"
    REPETICION[ruta] = repeticion(leer_glb(glb))
    return ruta


def indice_props() -> dict[str, dict[int, Path]]:
    """Lote de props (carpeta) -> res_id -> carpeta del modelo."""
    lotes: dict[str, dict[int, Path]] = {}
    for dato in (CAMPO / "props" / "exterior" / "models").glob("*/*/data.json"):
        lote = dato.parent.parent.name
        lotes.setdefault(lote, {})[json.loads(dato.read_text())["res_id"]] = dato.parent
    return lotes


def luz_de_efectos(periodo: dict, camara: dict) -> list:
    """La luz con la que B2W2 dibuja los efectos del campo que la llevan (la hierba: fldeff_grass.c
    `lights = 1`, la luz 0): material de BILLBOARD_ACTOR_DEFAULT_CONFIG (difuso 31, ambiente 16) y la
    normal hacia la cámara (BillboardActorScene_Draw). Por canal: color de la luz × (difuso ×
    max(0, −L·N) + ambiente), hasta 1. Sin el término especular."""
    import math
    l0 = periodo["lights"][0]
    if not l0.get("enabled", True):
        return [0.0, 0.0, 0.0]
    p = camara["pitch"] / 65536 * 2 * math.pi
    y = camara["yaw"] / 65536 * 2 * math.pi
    n = (math.sin(y) * math.cos(p), math.sin(p), math.cos(y) * math.cos(p))
    d = [l0["direction"][k] / 4096 for k in ("x", "y", "z")]
    difuso = max(0.0, -(d[0] * n[0] + d[1] * n[1] + d[2] * n[2]))
    return [round(min(1.0, l0["color"][c] / 31 * (difuso + 16 / 31)), 4) for c in ("red", "green", "blue")]


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--zona", default="aspertia_city")
    ap.add_argument("--vecinos", type=int, default=1, help="trozos vecinos que también se cargan")
    ap.add_argument("--sobrescribir", action="store_true",
                    help="volver a generar la escena aunque exista (se pierde lo editado en Nova)")
    ap.add_argument("--solo-lugar", action="store_true",
                    help="solo la música, el cartel y el clima, añadidos al JSON que ya hay")
    args = ap.parse_args()
    zona = args.zona
    if not CAMPO.is_dir():
        raise SystemExit(f"no encuentro {CAMPO}")
    info_zona = json.loads((CAMPO / "zones" / f"{zona}.json").read_text())
    datos = PLANTILLA / "data" / "mapas3d" / f"{zona}.json"
    if args.solo_lugar:
        if not datos.exists():
            raise SystemExit(f"no hay {datos.relative_to(RAIZ)}: genera antes el mapa entero")
        previo = json.loads(datos.read_text())
        previo.update(lugar(zona, info_zona))
        datos.write_text(json.dumps(previo, ensure_ascii=False, separators=(",", ":")))
        print(f"{zona}: lugar añadido a {datos.relative_to(RAIZ)}")
        return 0
    matriz = json.loads((CAMPO / "matrices" / f"{constante(info_zona['matrix'], 'MAP_MATRIX_')}.json").read_text())
    fuente_c = (BW2 / "src" / "ov036" / "field_map_chunk_height.c").read_text()
    planos = Planos(tabla_c(fuente_c, "MAP_HEIGHT_SLOPE_TABLE"), tabla_c(fuente_c, "MAP_HEIGHT_OFFSET_TABLE"))
    camara = json.loads((CAMPO / "cameras" / "setups" / f"{info_zona['camera']:03d}.json").read_text())
    area = json.loads((CAMPO / "areas" / f"{constante(info_zona['area'], 'AREA_')}.json").read_text())
    luces = json.loads((BW2 / "res" / "lighting" / "field" / f"{area['lights']:03d}.json").read_text())
    lotes = indice_props()
    # Sombra de los actores (FldeffShadow_CreateSlot: recurso 47 del archivo de efectos del campo).
    copiar(CAMPO / "effects" / "field_effect" / "047" / "kage.png", PLANTILLA / GRAFICOS / "effects" / "kage.png")
    # Como B2W2: todos los trozos cargados usan los props y las texturas del área de la zona.
    lote = constante(area["prop_bundle"], "FIELD_PROPS_EXTERIOR_")
    juego = constante(area["texture_set"], "MAP_TEXTURE_SET_")

    zona_const = "ZONE_" + zona.upper()
    celdas = [(y, x) for y, fila in enumerate(matriz["zones"]) for x, z in enumerate(fila) if z == zona_const]
    if not celdas:
        raise SystemExit(f"{zona_const} no está en la matriz")
    ys = [c[0] for c in celdas]
    xs = [c[1] for c in celdas]
    n = args.vecinos
    trozos = []
    props = []
    for y in range(max(0, min(ys) - n), min(len(matriz["maps"]), max(ys) + n + 1)):
        for x in range(max(0, min(xs) - n), min(len(matriz["maps"][y]), max(xs) + n + 1)):
            modelo = matriz["maps"][y][x]
            if not modelo:
                continue
            dir_trozo = CAMPO / "maps" / "models" / constante(modelo, "MAP_MODEL_")
            zona_trozo = matriz["zones"][y][x]
            centro = [(x + 0.5) * TROZO, 0.0, (y + 0.5) * TROZO]
            trozo = {
                "nombre": dir_trozo.name,
                "matriz": [x, y],
                "zona": zona_trozo,
                "centro": centro,
                "modelo": copiar_modelo(dir_trozo / "model.glb", juego),
                "terreno": terreno(dir_trozo, planos),
            }
            trozos.append(trozo)
            for nodo in leer_glb(dir_trozo / "model.glb")["nodes"]:
                m = PROP.fullmatch(nodo.get("name", ""))
                if not m:
                    continue
                res_id = int(m[2])
                carpeta = lotes.get(lote, {}).get(res_id)
                if carpeta is None:
                    print(f"  aviso: prop {res_id} no está en el lote {lote}", file=sys.stderr)
                    continue
                t = nodo.get("translation", [0, 0, 0])
                props.append({
                    "trozo": dir_trozo.name,
                    "nombre": carpeta.name,
                    "res_id": res_id,
                    "modelo": copiar_modelo(carpeta / "model.glb"),
                    "posicion": [centro[0] + t[0], centro[1] + t[1], centro[2] + t[2]],
                    "rotacion": nodo.get("rotation", [0, 0, 0, 1]),
                })

    # El lote de props del área entero (no solo los colocados): la paleta del editor de mapas 3D de
    # Nova los ofrece para poner más.
    for carpeta in sorted(lotes.get(lote, {}).values()):
        copiar_modelo(carpeta / "model.glb")

    # El juego de texturas del área entero (los pinceles del terreno editable pueden usar cualquiera).
    for png in sorted((CAMPO / "maps" / "textures" / juego).glob("*.png")):
        copiar(png, PLANTILLA / GRAFICOS / "mapas" / "texturas" / juego / png.name)

    # Llegada: la casilla de Vuelo de la zona (fly.x / fly.z en casillas del mundo).
    fly = info_zona.get("fly", {})
    llegada = [int(fly.get("x", xs[0] * 32 + 16)), int(fly.get("z", ys[0] * 32 + 16))]
    # Color de fondo del día: el primer periodo del tramo 1 (día) de las luces del área
    # (`end.hour` es el tramo de field_light.c: 0 mañana, 1 día, 2 tarde, 3 noche, 4 madrugada).
    dia = next(p for p in luces["periods"] if p["end"]["hour"] == 1)
    fondo = [round(dia["clear"][c] / 31, 4) for c in ("red", "green", "blue")]
    luz_efectos = luz_de_efectos(dia, camara)
    salida = {
        "zona": zona,
        "nombre": NOMBRES.get(zona, zona),
        "fuente": "pokebw2 res/field (tools/rpg/build_bw2_mapa3d.py)",
        "casilla": 16,
        "trozo": TROZO,
        "camara": {
            "distancia": camara["distance"],
            "pitch": camara["pitch"],
            "yaw": camara["yaw"],
            "fov": camara["fov"],
            "cerca": camara["z_near"] / 4096,
            "lejos": camara["z_far"] / 4096,
            "objetivo": [camara["target"][k] / 4096 for k in ("x", "y", "z")],
        },
        "fondo": fondo,
        "luz_efectos": luz_efectos,
        **lugar(zona, info_zona),
        "llegada": llegada,
        "planos": planos.lista,
        "trozos": trozos,
        "props": props,
        "repeticion": REPETICION,
    }
    datos.parent.mkdir(parents=True, exist_ok=True)
    if datos.exists():
        # Los modos de repetición que apuntó el editor de Nova (modelos importados) se conservan.
        previos = json.loads(datos.read_text()).get("repeticion", {})
        salida["repeticion"] = {**previos, **REPETICION}
    datos.write_text(json.dumps(salida, ensure_ascii=False, separators=(",", ":")))
    escena = PLANTILLA / "scenes" / "maps3d" / f"{zona}.tscn"
    if escena.exists() and not args.sobrescribir:
        print(f"  {escena.relative_to(RAIZ)} ya existe: no se toca (--sobrescribir para generarla otra vez)")
    else:
        escribir_escena(zona, salida)
    print(f"{zona}: {len(trozos)} trozos, {len(props)} props, {len(planos.lista)} planos -> {datos.relative_to(RAIZ)}")
    return 0


def escribir_escena(zona: str, datos: dict) -> None:
    """scenes/maps3d/<zona>.tscn: el mapa con los trozos y los props colocados (editable en Godot)."""
    recursos: list[str] = []
    ids: dict[str, str] = {}

    def recurso(ruta: str, tipo: str = "PackedScene") -> str:
        if ruta not in ids:
            ids[ruta] = f"{len(ids) + 1}"
            recursos.append(f'[ext_resource type="{tipo}" path="{ruta}" id="{ids[ruta]}"]')
        return ids[ruta]

    script = recurso("res://scripts/maps3d/mapa3d_bw2.gd", "Script")
    nodos = [
        f'[node name="{"".join(p.capitalize() for p in zona.split("_"))}3D" type="Node3D"]',
        f'script = ExtResource("{script}")',
        f'datos = "res://data/mapas3d/{zona}.json"',
        "",
        '[node name="Trozos" type="Node3D" parent="."]',
        "",
    ]
    for t in datos["trozos"]:
        c = t["centro"]
        nodos += [f'[node name="{t["nombre"]}" parent="Trozos" instance=ExtResource("{recurso(t["modelo"])}")]',
                  f"transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, {c[0]:g}, {c[1]:g}, {c[2]:g})", ""]
    nodos += ['[node name="Props" type="Node3D" parent="."]', ""]
    for i, p in enumerate(datos["props"]):
        qx, qy, qz, qw = p["rotacion"]
        # Cuaternión -> matriz de rotación; el .tscn de Godot 4 escribe la base por filas.
        b = [
            1 - 2 * (qy * qy + qz * qz), 2 * (qx * qy - qz * qw), 2 * (qx * qz + qy * qw),
            2 * (qx * qy + qz * qw), 1 - 2 * (qx * qx + qz * qz), 2 * (qy * qz - qx * qw),
            2 * (qx * qz - qy * qw), 2 * (qy * qz + qx * qw), 1 - 2 * (qx * qx + qy * qy),
        ]
        pos = p["posicion"]
        nodos += [f'[node name="{p["nombre"]}_{i:02d}" parent="Props" instance=ExtResource("{recurso(p["modelo"])}")]',
                  "transform = Transform3D(" + ", ".join(f"{v:.6g}" for v in b + pos) + ")", ""]
    escena = PLANTILLA / "scenes" / "maps3d" / f"{zona}.tscn"
    escena.parent.mkdir(parents=True, exist_ok=True)
    escena.write_text(f"[gd_scene load_steps={len(recursos) + 1} format=3]\n\n" + "\n".join(recursos) + "\n\n" + "\n".join(nodos))


if __name__ == "__main__":
    sys.exit(main())
