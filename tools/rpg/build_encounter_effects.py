#!/usr/bin/env python3
"""Transiciones de entrada al combate de Black 2 / White 2 (pokebw2) para la plantilla de Nova.

pokebw2 (src/ov036/enceff.c, enceff_data.c, src/ov149/encounter_effect_model.c) elige el efecto por
el terreno que pisa el jugador. Los de modelo son un plano con huesos, texturizado con una captura
de la pantalla, que una animación de huesos (.nsbca) deforma, empuja hacia la cámara y escala:
  07 + 06  hierba (salvaje)           09 + 08  hierba alta en dobles
  05 + 04  entrenador                 03 + 02  entrenador en el agua
  01 + 00  Pokémon fuerte / legendario (y las sacudidas de hierba)
Copia cada modelo (res/field/effects/encount_effect_model/NN/model.glb) a
graphics/encounter/models/<efecto>.glb y pasa su animación (nitro_bca.py) a
data/encounter/anims/<efecto>.json: fotogramas y, por hueso (por su nombre en el .glb), la
posición, la base (3x3 en columnas de Godot) y la escala de cada fotograma.

Las pistas de la animación se emparejan con los huesos del .glb por su pose en el fotograma 0
(el .glb de Apicula no conserva el orden de los huesos de la DS).

Uso: python3 tools/rpg/build_encounter_effects.py [--src RUTA/pokebw2] [--dest RUTA_DEL_PROYECTO]
"""
import argparse
import json
import math
import os
import shutil
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from nitro_bca import read_bca  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
DEFAULT_SRC = os.path.join(os.path.dirname(ROOT), "pokebw2")
DEFAULT_DEST = os.path.join(ROOT, "_templates", "project_base")
# efecto -> (modelo, animación)
EFFECTS = {
    "wild_grass": ("07", "06"),
    "wild_grass_double": ("09", "08"),
    "trainer": ("05", "04"),
    "trainer_water": ("03", "02"),
    "strong": ("01", "00"),
}


def read_glb(path):
    b = open(path, "rb").read()
    n = struct.unpack("<I", b[12:16])[0]
    return json.loads(b[20:20 + n])


def quat_to_rows(q):
    x, y, z, w = q
    return [[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
            [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
            [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]]


def ds_to_godot(m):
    """Matriz de la DS (vector fila * M) -> columnas de la base de Godot (M traspuesta: filas = columnas)."""
    return [m[0][0], m[0][1], m[0][2], m[1][0], m[1][1], m[1][2], m[2][0], m[2][1], m[2][2]]


def rest_of(node):
    t = node.get("translation", [0, 0, 0])
    r = quat_to_rows(node.get("rotation", [0, 0, 0, 1]))   # por columnas de vector columna
    # En columnas (Godot): basis.x = columna 0 de R -> como lista "columnas" = traspuesta por filas.
    cols = [r[0][0], r[1][0], r[2][0], r[0][1], r[1][1], r[2][1], r[0][2], r[1][2], r[2][2]]
    s = node.get("scale", [1, 1, 1])
    return t, cols, s


def frame0(j):
    t = j["t"][0] if j["t"] else [0, 0, 0]
    r = ds_to_godot(j["r"][0]) if j["r"] else [1, 0, 0, 0, 1, 0, 0, 0, 1]
    s = j["s"][0] if j["s"] else [1, 1, 1]
    return t, r, s


def dist(a, b):
    return sum((x - y) ** 2 for x, y in zip(a, b))


def build(src, dest):
    model_dir = os.path.join(src, "res", "field", "effects", "encount_effect_model")
    out_models = os.path.join(dest, "graphics", "encounter", "models")
    out_anims = os.path.join(dest, "data", "encounter", "anims")
    os.makedirs(out_models, exist_ok=True)
    os.makedirs(out_anims, exist_ok=True)
    for key, (mdl, anm) in EFFECTS.items():
        glb_path = os.path.join(model_dir, mdl, "model.glb")
        gl = read_glb(glb_path)
        # El .glb apunta a direct.png: van juntos en una carpeta por efecto.
        d = os.path.join(out_models, key)
        os.makedirs(d, exist_ok=True)
        shutil.copyfile(glb_path, os.path.join(d, "model.glb"))
        shutil.copyfile(os.path.join(model_dir, mdl, "direct.png"), os.path.join(d, "direct.png"))
        joints = [gl["nodes"][i] for i in gl["skins"][0]["joints"]]
        anim = read_bca(os.path.join(model_dir, anm + ".nsbca"))[0]
        used = set()
        bones = {}
        for j in anim["joints"]:
            if j["flags"] & 1:
                continue   # identidad todo el rato: igual que su pose de reposo
            t0, r0, s0 = frame0(j)
            best, best_d = None, None
            for k, node in enumerate(joints):
                if k in used:
                    continue
                t, r, s = rest_of(node)
                dd = dist(t, t0) + dist(r, r0) * 100 + dist(s, s0) * 100
                if best_d is None or dd < best_d - 1e-6:
                    best, best_d = k, dd
            used.add(best)
            name = joints[best]["name"]
            n = anim["frames"]
            bones[name] = {
                "t": [[round(v, 4) for v in (j["t"][f] if j["t"] else [0, 0, 0])] for f in range(n)],
                "b": [[round(v, 5) for v in (ds_to_godot(j["r"][f]) if j["r"] else [1, 0, 0, 0, 1, 0, 0, 0, 1])]
                      for f in range(n)],
                "s": [[round(v, 4) for v in (j["s"][f] if j["s"] else [1, 1, 1])] for f in range(n)],
            }
        data = {"source": "pokebw2 encount_effect_model %s + %s.nsbca (%s)" % (mdl, anm, anim["name"]),
                "frames": anim["frames"], "fps": 60, "bones": bones}
        with open(os.path.join(out_anims, key + ".json"), "w") as f:
            json.dump(data, f, separators=(",", ":"))
        print("%-18s %d fotogramas, huesos %s" % (key, anim["frames"], list(bones)))
    # Pantalla de ejemplo para la demostración: la de la textura de prueba de los modelos (256×192).
    sys.path.insert(0, os.path.join(os.path.dirname(HERE), "battle"))
    from build_b2w2_hud import write_png_rgba
    from build_evolution_assets import read_rgba
    w, h, rows = read_rgba(os.path.join(model_dir, "07", "direct.png"))
    write_png_rgba(os.path.join(dest, "graphics", "encounter", "demo_screen.png"), 256, 192,
                   [[tuple(p) for p in r] for r in rows[:192]])


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--src", default=DEFAULT_SRC)
    ap.add_argument("--dest", default=DEFAULT_DEST)
    a = ap.parse_args()
    build(a.src, a.dest)


if __name__ == "__main__":
    main()
