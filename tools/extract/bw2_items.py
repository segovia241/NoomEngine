#!/usr/bin/env python3
"""Iconos de los objetos de Black 2 / White 2 (pokebw2) -> PNG para Nova.

Los iconos están en res/items/<objeto>/: `icon.png` (32 × 32, indexado de 16 colores; el 0
transparente) y `icon.pal` (JASC-PAL). Pero un objeto no siempre usa los suyos: la tabla
ITEM_GRAPHICS_CHARS_AND_PALETTES de src/system/pml_item.c le da a cada objeto un dibujo y una paleta,
que pueden ser de otro (Despertar: [ITEM_AWAKENING] = { ITEM_ICON_BURN_HEAL, ITEM_ICON_PALETTE_AWAKENING },
el dibujo de Antiquemar con su propia paleta; las MT comparten el disco). Las rutas de cada constante
son las de member_path de tools/data/item_icon_data.py. Se escriben como RGBA en <salida>/<id>.png, con el id de Showdown / de Nova
(poke_ball -> pokeball, light_ball -> lightball), que es donde los busca GameItem.get_icon()
(res://graphics/items/<id>.png).

Uso como módulo: extract(pokebw2, out[, ids]) -> ids escritos.
"""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(ROOT, "tools", "rpg"))
import bw2_trainers as tr  # noqa: E402
from bw2_pokemon import read_jasc  # noqa: E402
from png_rgba import write_png_rgba  # noqa: E402

# Nombres de B2W2 que en Showdown / Nova son otros (los ids de data/items/ de la plantilla).
ALIASES = {
    "blkapricorn": "blackapricorn", "bluapricorn": "blueapricorn", "grnapricorn": "greenapricorn",
    "pnkapricorn": "pinkapricorn", "whtapricorn": "whiteapricorn", "ylwapricorn": "yellowapricorn",
    "dowsingmchn": "dowsingmachine", "parlyzheal": "paralyzeheal", "stick": "leek",
    "xdefend": "xdefense", "xdefend2": "xdefense2", "xdefend3": "xdefense3", "xdefend6": "xdefense6",
    "xspecial": "xspatk", "xspecial2": "xspatk2", "xspecial3": "xspatk3", "xspecial6": "xspatk6",
    "cleverwing": "cleverfeather", "geniuswing": "geniusfeather", "healthwing": "healthfeather",
    "musclewing": "musclefeather", "prettywing": "prettyfeather", "resistwing": "resistfeather",
    "swiftwing": "swiftfeather", "dnasplicersfuse": "dnasplicers", "dnasplicersseparate": "dnasplicersused",
}
# Carpetas de res/items que no son objetos de verdad.
SKIP = {"none", "dummy"} | {"unused_%d" % n for n in range(1000)}


def sid(name):
    """Id de Showdown / Nova de un objeto de B2W2 (light_ball -> lightball; x_defend -> xdefense)."""
    s = re.sub(r"[^a-z0-9]", "", name.lower())
    return ALIASES.get(s, s)


def member_path(root, constant):
    """El archivo de una constante ITEM_ICON_* (como member_path de tools/data/item_icon_data.py)."""
    name = constant.removeprefix("ITEM_ICON_")
    suffix = ".pal" if name.startswith("PALETTE_") else ".png"
    name = name.removeprefix("PALETTE_")
    if name == "RETURN":
        return os.path.join(root, "shared", "return_icon" + suffix)
    if name.startswith("UNUSED_MEMBER_"):
        return os.path.join(root, "shared", "unused_icons", name.removeprefix("UNUSED_MEMBER_") + suffix)
    if name.endswith("_LAUNCHER"):
        return os.path.join(root, name.removesuffix("_LAUNCHER").lower(), "launcher_icon" + suffix)
    return os.path.join(root, name.lower(), "icon" + suffix)


def icon_table(pokebw2):
    """{objeto (carpeta de res/items): (icon.png, icon.pal)} de ITEM_GRAPHICS_CHARS_AND_PALETTES."""
    src = open(os.path.join(pokebw2, "src", "system", "pml_item.c"), encoding="utf-8").read()
    body = re.search(r"ITEM_GRAPHICS_CHARS_AND_PALETTES\[\]\[2\] = \{(.*?)\n\};", src, re.S).group(1)
    root = os.path.join(pokebw2, "res", "items")
    out = {}
    for item, icon, pal in re.findall(r"\[ITEM_(\w+)\]\s*=\s*\{\s*(\w+),\s*(\w+)\s*\}", body):
        out[item.lower()] = (member_path(root, icon), member_path(root, pal))
    return out


def write_icon_from(png, pal_path, out_path):
    if not os.path.isfile(png):
        return False
    w, h, px, plte = tr.read_indexed_png(png)
    pal = read_jasc(pal_path) if os.path.isfile(pal_path) else plte
    rows = [[(0, 0, 0, 0) if px[y * w + x] == 0 else tuple(pal[px[y * w + x]]) + (255,) for x in range(w)]
            for y in range(h)]
    write_png_rgba(out_path, w, h, rows)
    return True


def extract(pokebw2, out, ids=None):
    os.makedirs(out, exist_ok=True)
    done = []
    for name, (png, pal) in sorted(icon_table(pokebw2).items()):
        item_id = sid(name)
        if name in SKIP or (ids and item_id not in ids):
            continue
        if write_icon_from(png, pal, os.path.join(out, item_id + ".png")):
            done.append(item_id)
    return done
