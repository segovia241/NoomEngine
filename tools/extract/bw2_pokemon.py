#!/usr/bin/env python3
"""Sprites de las especies de Black 2 / White 2 (pokebw2) -> hojas de fotogramas para Nova.

En B2W2 el sprite de combate de un Pokémon es una marioneta de MCSS (src/system/mcss.c), igual que los
de entrenador (tools/extract/bw2_trainers.py, de donde sale el simulador): trozos de `front.png` /
`back.png` (256×128, indexadas; el 0 transparente) movidos cada uno por su animación. Por especie, en
res/pokemon/<especie>/ (y sus formas en form_N/):

  {front,back}.png                   las piezas (con la paleta normal; normal.pal es la misma)
  {front,back}_female.png            las piezas de la hembra, si es distinta (mismas celdas)
  shiny.pal                          la paleta variocolor (JASC-PAL)
  {front,back}_multi_animations.nmar qué pose se ve y cuánto
  {front,back}_multi_cells.nmcr      cada pose: sus piezas y la secuencia de cada una
  {front,back}_animations.nanr.lz11  el movimiento de cada pieza (comprimido LZ11)
  {front,back}_info.bin              MCSSBin con cola: el quad de cada celda (y los nodos «idle»)
  icon.png                           el icono de menú: 32×64, dos fotogramas de 32×32 uno encima de otro

Las formas que solo cambian de color (Arceus) traen en form_N/ únicamente normal.pal y shiny.pal: lo
demás se toma de la especie.

Se hornea cada lado como los entrenadores: se simula la multi-animación a 60 fotogramas por segundo
(MCSSSys_Draw / MCSS_DrawQuad), se pinta cada estado distinto y se escribe una hoja con los
fotogramas únicos en una cuadrícula **de celdas iguales y con el mismo origen** (todos los fotogramas
caben y el Pokémon no salta), más la línea de tiempo. Por especie (id de Showdown; las formas con el
suyo: rotomwash, deoxysattack, unownb...):

  animated/<id>/front.png             fotogramas, de izquierda a derecha y de arriba abajo
  animated/<id>/front_shiny.png       los mismos con shiny.pal
  animated/<id>/front_female.png      (y _female_shiny) si la hembra es distinta
  animated/<id>/front.json            la geometría y la línea de tiempo, comunes a las variantes:
      {"fps": 60, "frame_size": [ancho, alto], "columns": c, "frame_count": n,
       "origin": [x, y]   (el origen de MCSS dentro de cada celda),
       "sequences": [{"loop": bool, "loop_start": i, "frames": [[fotograma, ticks], ...]}]}
  animated/<id>/back*.png, back.json  lo mismo de espaldas
  icons/<id>.png                      el icono a ×2 (como los de Essentials y la interfaz de Nova):
                                      128×64, dos fotogramas de 64×64 en fila

La secuencia 0 es la que se ve en combate (una sola en casi todas las especies). La salida tiene la
misma forma que res://graphics/pokemon/ de un proyecto: basta copiarla encima (SpeciesSprites la lee).

Uso como módulo: extract(pokebw2, out[, ids], jobs) / bake_species(pokebw2, entry, out).
"""
import json
import math
import os
import re
import sys
from concurrent.futures import ProcessPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(ROOT, "tools", "rpg"))
import bw2_trainers as tr  # noqa: E402
from png_rgba import write_png_rgba  # noqa: E402

# Una vuelta de la multi-animación (casi todas duran 100-1000 ticks); tope por si alguna es enorme.
TICKS_CAP = 1800
# Lado máximo de una textura en Godot.
MAX_TEXTURE = 16384
# Escala de los iconos: la interfaz de Nova dibuja la DS a ×2 (los iconos de 32 px quedan de 64).
ICON_SCALE = 2
# Carpetas de res/pokemon que no son especies.
SKIP = {"bad_egg", "none"}

# Formas de B2W2 (res/pokemon/forms.json y form_N/): N -> sufijo del id de Showdown.
_ARCEUS = ["fighting", "flying", "poison", "ground", "rock", "bug", "ghost", "steel", "fire", "water", "grass",
           "electric", "psychic", "ice", "dragon", "dark"]
_UNOWN = [chr(c) for c in range(ord("b"), ord("z") + 1)] + ["exclamation", "question"]
FORM_SUFFIXES = {
    "deoxys": ["attack", "defense", "speed"],
    "burmy": ["sandy", "trash"],
    "wormadam": ["sandy", "trash"],
    "shaymin": ["sky"],
    "giratina": ["origin"],
    "rotom": ["heat", "wash", "frost", "fan", "mow"],
    "castform": ["sunny", "rainy", "snowy"],
    "cherrim": ["sunshine"],
    "shellos": ["east"],
    "gastrodon": ["east"],
    "basculin": ["bluestriped"],
    "darmanitan": ["zen"],
    "deerling": ["summer", "autumn", "winter"],
    "sawsbuck": ["summer", "autumn", "winter"],
    "meloetta": ["pirouette"],
    "kyurem": ["white", "black"],
    "keldeo": ["resolute"],
    "tornadus": ["therian"],
    "thundurus": ["therian"],
    "landorus": ["therian"],
    "genesect": ["douse", "shock", "burn", "chill"],
    "arceus": _ARCEUS,
    "unown": _UNOWN,
}


def sid(name):
    """Id de Showdown de una carpeta de pokebw2: mr_mime -> mrmime, nidoran_f -> nidoranf."""
    return re.sub(r"[^a-z0-9]", "", name.lower())


def entries(pokebw2):
    """[(id, carpeta de la especie, carpeta de la forma o None)] de todas las especies y formas."""
    base = os.path.join(pokebw2, "res", "pokemon")
    out = []
    for name in sorted(os.listdir(base)):
        d = os.path.join(base, name)
        if name in SKIP or not os.path.isfile(os.path.join(d, "front.png")):
            continue
        out.append((sid(name), d, None))
        suffixes = FORM_SUFFIXES.get(sid(name), [])
        n = 1
        while os.path.isdir(os.path.join(d, "form_%d" % n)):
            suf = suffixes[n - 1] if n - 1 < len(suffixes) else "form%d" % n
            out.append((sid(name) + suf, d, os.path.join(d, "form_%d" % n)))
            n += 1
    return out


def _pick(entry, name):
    """El archivo `name` de la forma o, si no lo tiene, de la especie (o None)."""
    _, base, form = entry
    for d in ([form] if form else []) + [base]:
        p = os.path.join(d, name)
        if os.path.isfile(p):
            return p
    return None


def _geometry_dir(entry, side):
    """Carpeta con las celdas del lado: la forma si trae las suyas, si no la especie."""
    _, base, form = entry
    if form and os.path.isfile(os.path.join(form, side + "_info.bin")):
        return form
    return base


def read_jasc(path):
    """Paleta JASC-PAL -> [(r, g, b)]."""
    lines = open(path, encoding="ascii").read().split()
    n = int(lines[2])
    return [tuple(int(v) for v in lines[3 + i * 3:6 + i * 3]) for i in range(n)]


def _palettes(entry, png_plte):
    """(normal, variocolor): las de la forma si las trae; la normal de la especie es la del PNG."""
    _, base, form = entry
    normal = png_plte
    if form and os.path.isfile(os.path.join(form, "normal.pal")):
        normal = read_jasc(os.path.join(form, "normal.pal"))
    shiny_p = _pick(entry, "shiny.pal")
    shiny = read_jasc(shiny_p) if shiny_p else normal
    return normal, shiny


# ---------------------------------------------------------------------------
# Horneado de un lado (front / back)
# ---------------------------------------------------------------------------

def _bake_timeline(gdir, side, read_file):
    """Estados y secuencias de un lado: como bw2_trainers.bake_sprite, con los nombres de las especies."""
    from pathlib import Path
    manims = read_file(Path(gdir, side + "_multi_animations.nmar"))["sequences"]
    mcells = read_file(Path(gdir, side + "_multi_cells.nmcr"))["multi_cells"]
    cells_anims = read_file(Path(gdir, side + "_animations.nanr.lz11"))["sequences"]
    mcss = tr.read_mcss(os.path.join(gdir, side + "_info.bin"))
    states, index, sequences = [], {}, []
    for mseq in manims:
        total = min(tr._length(mseq), TICKS_CAP)
        timeline = []
        last_mc, mc_started = None, 0
        for t in range(max(1, total)):
            mc_index = tr._content_at(mseq, t)["index"]
            if mc_index != last_mc:
                last_mc, mc_started = mc_index, t
            st = tr._state(mcells, cells_anims, mseq, t, mc_started)
            if st not in index:
                index[st] = len(states)
                states.append(st)
            k = index[st]
            if timeline and timeline[-1][0] == k:
                timeline[-1][1] += 1
            else:
                timeline.append([k, 1])
        loop = mseq["play_mode"].endswith("loop")
        loop_start = 0
        if loop and mseq.get("loop_start", 0):
            tick = sum(f["duration"] for f in tr._expand(mseq)[:mseq["loop_start"]])
            acc = 0
            for i, (_, n) in enumerate(timeline):
                if acc >= tick:
                    loop_start = i
                    break
                acc += n
        sequences.append({"loop": loop, "loop_start": loop_start, "frames": timeline})
    quads = [tr._affines(st, mcss) for st in states]
    return states, sequences, quads


def _paint_indices(quads, sheet, sw, sh):
    """Pinta un estado en índices de paleta: (bytearray, ancho, alto, x0, y0 del lienzo respecto al origen)."""
    pts = [p for q in quads for p in tr._corners(q)] or [(0, 0), (1, 1)]
    min_x = math.floor(min(p[0] for p in pts))
    min_y = math.floor(min(p[1] for p in pts))
    cw = max(1, int(math.ceil(max(p[0] for p in pts))) - min_x)
    ch = max(1, int(math.ceil(max(p[1] for p in pts))) - min_y)
    canvas = bytearray(cw * ch)
    # La paleta «identidad»: _paint copia (r, g, b, 255); con r = índice nos quedamos con el índice.
    ident = [(k, 0, 0) for k in range(256)]
    rgba = bytearray(cw * ch * 4)
    for q in reversed(quads):   # detrás primero: el nodo 0 (y su quad2) queda delante
        tr._paint(rgba, cw, ch, -min_x, -min_y, q, sheet, sw, sh, ident)
    for i in range(cw * ch):
        if rgba[i * 4 + 3]:
            canvas[i] = rgba[i * 4]
    return canvas, cw, ch, min_x, min_y


def _bbox(canvas, cw, ch):
    xs0, ys0, xs1, ys1 = cw, ch, -1, -1
    for y in range(ch):
        row = canvas[y * cw:(y + 1) * cw]
        if any(row):
            ys0 = min(ys0, y)
            ys1 = y
            for x in range(cw):
                if row[x]:
                    xs0 = min(xs0, x)
                    break
            for x in range(cw - 1, -1, -1):
                if row[x]:
                    xs1 = max(xs1, x)
                    break
    if ys1 < 0:
        return None
    return xs0, ys0, xs1 + 1, ys1 + 1


def bake_side(entry, side, read_file):
    """Hornea un lado. Devuelve (info para el .json, {variante: (ancho, alto, filas RGBA)}) o None."""
    gdir = _geometry_dir(entry, side)
    if not os.path.isfile(os.path.join(gdir, side + "_info.bin")):
        return None
    states, sequences, quads = _bake_timeline(gdir, side, read_file)
    # Las piezas: la normal y, si la hay, la de la hembra (mismas celdas, otro dibujo).
    sheets = {}
    for variant, name in (("", side + ".png"), ("_female", side + "_female.png")):
        p = os.path.join(gdir, name)
        if os.path.isfile(p):
            sheets[variant] = tr.read_indexed_png(p)
    sw, sh, _, plte = sheets[""]
    normal, shiny = _palettes(entry, plte)
    # Cada estado pintado en índices, por variante de piezas.
    painted = {v: [_paint_indices(q, s[2], s[0], s[1]) for q in quads] for v, s in sheets.items()}
    # Fotogramas únicos (dos estados que se ven igual son uno) y su caja común respecto al origen.
    uniq, remap = {}, []
    box = None
    for i in range(len(states)):
        key = tuple((bytes(painted[v][i][0]), painted[v][i][1], painted[v][i][3], painted[v][i][4])
                    for v in sorted(painted))
        if key not in uniq:
            uniq[key] = len(uniq)
            for v in painted:
                c, cw, ch, x0, y0 = painted[v][i]
                b = _bbox(c, cw, ch)
                if b:
                    bb = (b[0] + x0, b[1] + y0, b[2] + x0, b[3] + y0)
                    box = bb if box is None else (min(box[0], bb[0]), min(box[1], bb[1]),
                                                  max(box[2], bb[2]), max(box[3], bb[3]))
        remap.append(uniq[key])
    if box is None:
        box = (0, 0, 1, 1)
    first = [0] * len(uniq)
    for i in range(len(states) - 1, -1, -1):
        first[remap[i]] = i
    fw, fh = box[2] - box[0], box[3] - box[1]
    n = len(uniq)
    cols = max(1, min(n, MAX_TEXTURE // fw, int(math.ceil(math.sqrt(n * fh / fw)))))
    rows = int(math.ceil(n / cols))
    images = {}
    for v in painted:
        for pal_suffix, pal in (("", normal), ("_shiny", shiny)):
            colors = [(0, 0, 0, 0)] + [tuple(c) + (255,) for c in pal[1:]] + [(0, 0, 0, 0)] * (256 - len(pal))
            W, H = cols * fw, rows * fh
            px = [[(0, 0, 0, 0)] * W for _ in range(H)]
            for f in range(n):
                c, cw, ch, x0, y0 = painted[v][first[f]]
                cx, cy = (f % cols) * fw, (f // cols) * fh
                # Solo la parte del lienzo dentro de la caja (fuera es transparente).
                for y in range(max(0, box[1] - y0), min(ch, box[3] - y0)):
                    row = px[cy + y0 - box[1] + y]
                    base = y * cw
                    dx = cx + x0 - box[0]
                    for x in range(max(0, box[0] - x0), min(cw, box[2] - x0)):
                        k = c[base + x]
                        if k:
                            row[dx + x] = colors[k]
            images[v + pal_suffix] = (W, H, px)
    seqs = []
    for s in sequences:
        frames = []
        for k, ticks in s["frames"]:
            f = remap[k]
            if frames and frames[-1][0] == f:
                frames[-1][1] += ticks
            else:
                frames.append([f, ticks])
        seqs.append({"loop": s["loop"], "loop_start": min(s["loop_start"], max(0, len(frames) - 1)),
                     "frames": frames})
    info = {"fps": 60, "frame_size": [fw, fh], "columns": cols, "frame_count": n,
            "origin": [-box[0], -box[1]], "sequences": seqs}
    return info, images


def write_icon(entry, out_path, scale=ICON_SCALE):
    """icon.png (32×64, dos fotogramas uno encima de otro) -> en fila y a ×`scale` (128×64, como los de
    Essentials)."""
    p = _pick(entry, "icon.png")
    if not p:
        return False
    w, h, px, pal = tr.read_indexed_png(p)
    n = max(1, h // w)
    rows = []
    for y in range(w * scale):
        row = []
        for f in range(n):
            for x in range(w * scale):
                k = px[(f * w + y // scale) * w + x // scale]
                row.append((0, 0, 0, 0) if k == 0 else tuple(pal[k]) + (255,))
        rows.append(row)
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    write_png_rgba(out_path, w * n * scale, w * scale, rows)
    return True


def bake_species(pokebw2, entry, out):
    """Hornea una especie (o forma) en out/animated/<id>/ y out/icons/<id>.png. Devuelve lo escrito."""
    read_file = _reader(pokebw2)
    sp_id = entry[0]
    d = os.path.join(out, "animated", sp_id)
    written = []
    for side in ("front", "back"):
        baked = bake_side(entry, side, read_file)
        if baked is None:
            continue
        info, images = baked
        os.makedirs(d, exist_ok=True)
        for variant, (w, h, px) in images.items():
            path = os.path.join(d, side + variant + ".png")
            write_png_rgba(path, w, h, px)
            written.append(path)
        with open(os.path.join(d, side + ".json"), "w", encoding="utf-8") as f:
            json.dump(info, f, separators=(",", ":"))
    icon = os.path.join(out, "icons", sp_id + ".png")
    if write_icon(entry, icon):
        written.append(icon)
    return written


def _reader(pokebw2):
    """read_file de tools/data/nitro_cells.py de pokebw2 (solo lectura; descomprime los .lz11)."""
    if pokebw2 not in sys.path:
        sys.path.insert(0, pokebw2)
    from tools.data.nitro_cells import read_file  # noqa: E402
    return read_file


def _work(args):
    pokebw2, entry, out = args
    try:
        return entry[0], bake_species(pokebw2, entry, out), None
    except Exception as e:   # una especie rara no para las demás
        return entry[0], [], e


def extract(pokebw2, out, ids=None, jobs=4, log=print):
    """Hornea todas las especies (o las de `ids`, ids de Showdown) en `out`. Devuelve los ids hechos."""
    todo = [e for e in entries(pokebw2) if not ids or e[0] in ids]
    if ids:
        missing = sorted(set(ids) - {e[0] for e in todo})
        if missing:
            log("  no están en B2W2: " + ", ".join(missing))
    done = []
    with ProcessPoolExecutor(max_workers=max(1, jobs)) as pool:
        for sp_id, written, err in pool.map(_work, [(pokebw2, e, out) for e in todo]):
            if err is not None:
                log(f"  {sp_id}: FALLO ({type(err).__name__}: {err})")
                continue
            done.append(sp_id)
    return done
