#!/usr/bin/env python3
"""Biblioteca de recursos de mapas de B2W2 (pokebw2 res/field) ordenada por carpetas.

Una sola organización para todo: la biblioteca completa (extraido/bw2/mapas3d/, sin versionar,
`extraer_bw2_mapas.py`), la plantilla (graphics/bw2_campo/, `build_bw2_mapa3d.py`) y los modelos
que el editor de mapas 3D de Nova copia a un proyecto al usarlos. Las rutas son relativas a la raíz
(la carpeta que en un proyecto es graphics/bw2_campo/):

  props/exterior/<carpeta>/<nombre>/model.glb    props de fuera (casas, carteles, puertas…)
  props/interior/<carpeta>/<nombre>/model.glb    props de dentro (muebles, máquinas…)
  props/<tipo>/texturas/<lote>/*.png             sus texturas (las del lote de pokebw2)
  mapas/<carpeta>/<trozo>/model.glb              trozos de mapa (terreno), por juego de texturas
  mapas/texturas/<juego>/*.png                   sus texturas

<carpeta> de un prop: un TIPO si el nombre lo dice (puertas, carteles, rocas, arboles, warps,
cielo, mobiliario, vallas); «comunes» si el mismo modelo (igual geometría y texturas) está en
varios lugares; «compartidos» si es de un lote compartido de pokebw2 (shared_pc_01_N…); si no,
el lugar (el lote: aspertia_city…). Los modelos repetidos se
guardan una vez. La paleta del editor enseña esa carpeta entre paréntesis.
"""
import hashlib
import json
import re
import shutil
import struct
from pathlib import Path

RAIZ_NOVA = Path(__file__).resolve().parents[2]
CAMPO = RAIZ_NOVA.parent / "pokebw2" / "res" / "field"

# (carpeta, patrón del nombre en minúsculas). El primero que encaja.
TIPOS = [
    ("cielo", r"(sky|cloud)"),
    ("puertas", r"(^door|_door|door\d|^d\d*door|elevator)"),
    ("carteles", r"(^sign|sign\d|board|^poster)"),
    ("rocas", r"(^rock|searock|^drock|bigrock|rock_\d|monolith|bigicicle)"),
    ("arboles", r"(^ptree|^dtree|^stump|^plant|^tree|tree\d)"),
    ("warps", r"(^outwarp|^pwarp|^warp)"),
    ("vallas", r"(^gate|^rgate|^jagate|^badgegate|^wbtgate|^tg_|fence|saku)"),
    ("mobiliario", r"(^o_|chair|table|desk|shelf|^bed|^tv|sink|vase|cabin|bench|parasol|piano|drumset|"
                   r"globe|monitor|^mat\b|cashier|^reji|^ref\b|^box|chushion|^art|bottle|fireplace|"
                   r"fountain|roadcone|sandbag|^drum|^cart|trailer|^pc_|^pc\d|^pcev|machine|vender)"),
]


def leer_glb(ruta: Path) -> tuple[dict, bytes]:
    datos = ruta.read_bytes()
    largo = struct.unpack("<I", datos[12:16])[0]
    return json.loads(datos[20:20 + largo]), datos[20 + largo:]


def escribir_glb(destino: Path, gltf: dict, resto: bytes) -> None:
    js = json.dumps(gltf, separators=(",", ":")).encode()
    js += b" " * (-len(js) % 4)
    nuevo = struct.pack("<4sII", b"glTF", 2, 20 + len(js) + len(resto)) + struct.pack("<I4s", len(js), b"JSON") + js + resto
    destino.parent.mkdir(parents=True, exist_ok=True)
    if not destino.exists() or destino.read_bytes() != nuevo:
        destino.write_bytes(nuevo)


def tipo_de(nombre: str) -> str:
    n = nombre.lower()
    for carpeta, patron in TIPOS:
        if re.search(patron, n):
            return carpeta
    return ""


def _huella(glb: Path) -> str:
    """Geometría + contenido de las texturas: dos modelos con la misma huella se ven igual."""
    gltf, resto = leer_glb(glb)
    h = hashlib.sha256(resto)
    for img in gltf.get("images", []):
        uri = img.get("uri", "")
        png = (glb.parent / uri).resolve()
        h.update(Path(uri).name.encode())
        if png.exists():
            h.update(hashlib.sha256(png.read_bytes()).digest())
    return h.hexdigest()


class Indice:
    """Dónde va cada modelo de pokebw2 en la biblioteca."""

    def __init__(self) -> None:
        # (tipo, lote, nombre) -> ruta relativa del model.glb en la biblioteca
        self.props: dict[tuple[str, str, str], str] = {}
        # carpeta del trozo en maps/models -> ruta relativa
        self.trozos: dict[str, str] = {}
        self._indexar_props()
        self._indexar_trozos()

    def _indexar_props(self) -> None:
        for tipo in ("exterior", "interior"):
            base = CAMPO / "props" / tipo / "models"
            if not base.is_dir():
                continue
            grupos: dict[tuple[str, str], list[tuple[str, Path]]] = {}
            for glb in sorted(base.glob("*/*/model.glb")):
                lote, nombre = glb.parent.parent.name, glb.parent.name
                grupos.setdefault((nombre, _huella(glb)), []).append((lote, glb))
            usados: set[str] = set()
            for (nombre, _), copias in sorted(grupos.items()):
                lotes = sorted({lote for lote, _ in copias})
                lugar = "compartidos" if lotes[0].startswith("shared") else lotes[0]
                carpeta = tipo_de(nombre) or ("comunes" if len(lotes) > 1 else lugar)
                rel_nombre = nombre
                if f"{carpeta}/{rel_nombre}" in usados:
                    rel_nombre = f"{nombre}_{lotes[0]}"
                usados.add(f"{carpeta}/{rel_nombre}")
                rel = f"props/{tipo}/{carpeta}/{rel_nombre}/model.glb"
                for lote, _ in copias:
                    self.props[(tipo, lote, nombre)] = rel

    def _indexar_trozos(self) -> None:
        base = CAMPO / "maps" / "models"
        for d in sorted(base.iterdir()) if base.is_dir() else []:
            if not (d / "model.glb").exists():
                continue
            datos = json.loads((d / "data.json").read_text()) if (d / "data.json").exists() else {}
            juego = datos.get("texture_set") or datos.get("texture_preview") or "sin_texturas"
            juego = juego.removeprefix("MAP_TEXTURE_SET_").lower()
            self.trozos[d.name] = f"mapas/{juego}/{d.name}/model.glb"

    def origen_prop(self, rel: str) -> Path:
        for (tipo, lote, nombre), r in self.props.items():
            if r == rel:
                return CAMPO / "props" / tipo / "models" / lote / nombre / "model.glb"
        raise KeyError(rel)


def copiar_modelo(origen: Path, rel: str, destino_raiz: Path, juego_texturas: str = "") -> list[str]:
    """Copia un GLB de pokebw2 a destino_raiz/rel con sus texturas en la carpeta de texturas de su
    tipo (props/<tipo>/texturas/<lote>/ o mapas/texturas/<juego>/), cambiando las rutas del GLB.
    Con `juego_texturas`, las imágenes que también estén en ese juego de texturas de mapa se toman
    de él (B2W2 dibuja los trozos cargados con el juego del área). Devuelve las texturas (rel)."""
    gltf, resto = leer_glb(origen)
    destino = destino_raiz / rel
    profundidad = rel.count("/")  # model.glb -> raíz
    partes = rel.split("/")
    carpeta_tex = "/".join(partes[:2]) + "/texturas" if partes[0] == "props" else "mapas/texturas"
    usadas = []
    for img in gltf.get("images", []):
        uri = img.get("uri")
        if not uri:
            continue
        png = (origen.parent / uri).resolve()
        if juego_texturas:
            otro = CAMPO / "maps" / "textures" / juego_texturas / png.name
            if otro.exists():
                png = otro
        if not png.exists():
            continue
        tex_rel = f"{carpeta_tex}/{png.parent.name}/{png.name}"
        tex_dest = destino_raiz / tex_rel
        tex_dest.parent.mkdir(parents=True, exist_ok=True)
        if not tex_dest.exists() or tex_dest.stat().st_size != png.stat().st_size:
            shutil.copyfile(png, tex_dest)
        img["uri"] = "../" * profundidad + tex_rel
        usadas.append(tex_rel)
    escribir_glb(destino, gltf, resto)
    # data.json (celda del pincel, etc.) si lo hay junto al original
    return usadas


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
