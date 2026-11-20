#!/usr/bin/env python3
"""Entrenadores de Black 2 / White 2 (pokebw2) -> archivos fáciles de usar en Godot.

En B2W2 el sprite de combate de un entrenador es una marioneta de MCSS (src/system/mcss.c): trozos de
una imagen, `sheet.png` (256×128, indexada con `normal.pal`, el 0 transparente), cada uno movido por
su propia animación. Se dibuja a través de cuatro archivos (docs/cells-and-animations.md de pokebw2):

  multi_animations.nmar   qué pose (multi-cell) se ve y cuánto, con un SRT de toda la figura
  multi_cells.nmcr        una pose: sus piezas (nodos), cada una con una secuencia de animations.nanr
  animations.nanr         el movimiento de una pieza: qué celda, movida, girada y escalada
  mcss.bin                cada celda: el rectángulo (quad) de sheet.png que dibuja, y dónde

El `mcss.bin` de los entrenadores es MCSSBin sin cola: u32 count, u16 ancho, u16 alto, s16 offsetX,
s16 offsetY y `count` celdas de 48 bytes (quad y quad2: x, y, ancho, alto, s, t en fx32 = 1/4096 px).

Aquí se «hornea» cada secuencia de la multi-animación: se simula a 60 fotogramas por segundo como
MCSSSys_Draw / MCSS_DrawQuad (el nodo 0 delante; quad2 delante de quad), se pinta cada estado
distinto en una cuadrícula de fotogramas y se escribe la línea de tiempo en JSON. Lo que sale por
sprite (en <salida>/front/<sprite>/ o <salida>/back/<sprite>/):

  frames.png   todos los fotogramas distintos, recortados y empaquetados (RGBA, fondo transparente)
  anim.json    {"fps": 60, "frame_count": n,
                "frames": [{"rect": [x, y, w, h] (en frames.png),
                            "offset": [dx, dy] (su esquina respecto al origen de MCSS, los pies)}],
                "sequences": [{"loop": bool, "loop_start": i, "frames": [[fotograma, ticks], ...]}]}
               Para dibujarlo: región `rect` de frames.png en (posición + offset); cada fotograma
               dura `ticks` a 60 por segundo.
               La secuencia 0 es la de aparecer (y la quieta, si solo hay una); en las espaldas
               del jugador la 1 es la de lanzar la Poké Ball (efecto BTLV_EFFECT_FIRST+3,
               McssPlayAnim 8, 1).
  portrait.png el retrato de 80×80 fuera del combate (single.png), si el sprite lo tiene

Y en <salida>/classes.json, de src/system/tr_tool.c (TRAINER_CLASS_RESOURCES y
TRAINER_CLASS_BACK_SPRITES) y res/trainers/classes/*.json: por clase, su nombre, sexo, sprite de
frente, sprite de espalda y música de «te ha visto» (SEQ_BGM_EYE_*).

Uso como módulo: bake_sprite(dir) / write_sprite(dir, out) / extract(pokebw2, out[, nombres]).
"""
import json
import math
import os
import re
import struct
import sys
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, "tools", "rpg"))
from png_rgba import write_png_rgba  # noqa: E402

F = 4096.0
TICKS_CAP = 600   # una secuencia en bucle se hornea una vuelta; tope por si alguna es enorme


# ---------------------------------------------------------------------------
# Lectura de los archivos
# ---------------------------------------------------------------------------

def _nitro_reader(pokebw2):
    """read_file de tools/data/nitro_cells.py de pokebw2 (solo lectura): NCER/NANR/NMCR/NMAR -> dict."""
    if pokebw2 not in sys.path:
        sys.path.insert(0, pokebw2)
    from tools.data.nitro_cells import read_nitro  # noqa: E402
    return read_nitro


def read_indexed_png(path):
    """PNG indexado de 8 bits -> (ancho, alto, índices, paleta RGB)."""
    d = open(path, "rb").read()
    i = 8
    idat = b""
    plte = []
    w = h = 0
    while i < len(d):
        n = struct.unpack(">I", d[i:i + 4])[0]
        t = d[i + 4:i + 8]
        c = d[i + 8:i + 8 + n]
        i += 12 + n
        if t == b"IHDR":
            w, h, bd, ct = struct.unpack(">IIBB", c[:10])
            if bd != 8 or ct != 3:
                raise ValueError(f"{path}: se esperaba un PNG indexado de 8 bits")
        elif t == b"PLTE":
            plte = [tuple(c[j:j + 3]) for j in range(0, len(c), 3)]
        elif t == b"IDAT":
            idat += c
    raw = zlib.decompress(idat)
    out = bytearray(w * h)
    prev = bytearray(w)
    p = 0
    for y in range(h):
        f = raw[p]
        p += 1
        line = bytearray(raw[p:p + w])
        p += w
        for x in range(w):
            a = line[x - 1] if x else 0
            b = prev[x]
            c = prev[x - 1] if x else 0
            if f == 1:
                line[x] = (line[x] + a) & 255
            elif f == 2:
                line[x] = (line[x] + b) & 255
            elif f == 3:
                line[x] = (line[x] + (a + b) // 2) & 255
            elif f == 4:
                pa, pb, pc = abs(b - c), abs(a - c), abs(a + b - 2 * c)
                line[x] = (line[x] + (a if pa <= pb and pa <= pc else b if pb <= pc else c)) & 255
        out[y * w:(y + 1) * w] = line
        prev = line
    return w, h, bytes(out), plte


def read_mcss(path):
    """mcss.bin de un entrenador (MCSSBin): las celdas con sus quads en píxeles."""
    d = open(path, "rb").read()
    count, w, h, ox, oy = struct.unpack_from("<IHHhh", d, 0)
    cells = []
    for k in range(count):
        v = struct.unpack_from("<12i", d, 12 + k * 48)
        quads = []
        for q in (v[6:12], v[0:6]):   # quad2 se dibuja antes (delante); se omite si no tiene ancho
            if q[2] != 0:
                # MCSS_DrawQuad: G3_Translate(x, y) va antes de G3_Scale(ancho, alto) sobre vértices de
                # 0x100 (1/16): una unidad son 16 píxeles, así que x e y se pasan a píxeles ×16; ancho,
                # alto, s y t ya son píxeles (texels).
                quads.append((q[0] * 16 / F, q[1] * 16 / F) + tuple(x / F for x in q[2:]))
        cells.append(quads)
    return {"size": (w, h), "offset": (ox, oy), "cells": cells}


# ---------------------------------------------------------------------------
# Línea de tiempo (NNS_G2d: forward, forward_loop, reverse, reverse_loop)
# ---------------------------------------------------------------------------

def _expand(seq):
    """Los fotogramas de una vuelta: en reverse, ida y vuelta (sin repetir los extremos)."""
    frames = seq["frames"]
    if seq["play_mode"].startswith("reverse") and len(frames) > 1:
        frames = frames + frames[-2:0:-1]
    return frames


def _length(seq):
    return sum(f["duration"] for f in _expand(seq))


def _content_at(seq, t):
    """El contenido de la secuencia a los t ticks de empezar."""
    frames = _expand(seq)
    total = sum(f["duration"] for f in frames)
    loop = seq["play_mode"].endswith("loop")
    if total <= 0:
        return frames[0]["content"]
    if t >= total:
        if not loop:
            return frames[-1]["content"]
        start = sum(f["duration"] for f in frames[:seq.get("loop_start", 0)])
        span = total - start
        t = start + (t - start) % span if span > 0 else total - 1
    for f in frames:
        if t < f["duration"]:
            return f["content"]
        t -= f["duration"]
    return frames[-1]["content"]


def _srt(c):
    return (c.get("x", 0), c.get("y", 0), c.get("rotation", 0), c.get("scale_x", 4096), c.get("scale_y", 4096))


def _state(mc_bank, cell_seqs, mseq, t, mc_started):
    """Lo que se ve a los t ticks: (pose, srt de la pose, ((celda, srt de la celda, pos del nodo), ...))."""
    c = _content_at(mseq, t)
    mc = mc_bank[c["index"]]
    nodes = []
    for node in mc["nodes"]:
        # "continue": la animación de la pieza sigue su tiempo; "reset": empieza con la pose.
        tc = t if node.get("play_mode", "reset") == "continue" else t - mc_started
        cc = _content_at(cell_seqs[node["sequence"]], max(0, tc))
        nodes.append((cc["index"], _srt(cc), (node["x"], node["y"])))
    return (c["index"], _srt(c), tuple(nodes))


# ---------------------------------------------------------------------------
# Dibujo (MCSS_DrawQuad en coordenadas de pantalla, y hacia abajo)
# ---------------------------------------------------------------------------

def _affines(state, mcss):
    """Cada quad de un estado como (a, b, c, d, tx, ty, ancho, alto, s, t): (u, v) del quad -> pantalla
    = (a·u + b·v + tx, c·u + d·v + ty). Delante primero."""
    _, (mx, my, mrot, msx, msy), nodes = state
    out = []
    m_th = mrot / 65536.0 * 2 * math.pi
    for cell, (cx, cy, crot, csx, csy), (nx, ny) in nodes:
        c_th = crot / 65536.0 * 2 * math.pi
        for (qx, qy, qw, qh, qs, qt) in mcss["cells"][cell]:
            # pieza: T(nodo + celda) · R(celda) · S(celda) · T(qx, -qy)
            ca, sa = math.cos(c_th), math.sin(c_th)
            kx, ky = csx / F, csy / F
            p_a, p_b, p_c, p_d = ca * kx, -sa * ky, sa * kx, ca * ky
            p_tx = nx + cx + p_a * qx + p_b * -qy
            p_ty = ny + cy + p_c * qx + p_d * -qy
            # figura: T(pose) · R(pose) · S(pose)
            cm, sm = math.cos(m_th), math.sin(m_th)
            gx, gy = msx / F, msy / F
            g_a, g_b, g_c, g_d = cm * gx, -sm * gy, sm * gx, cm * gy
            a = g_a * p_a + g_b * p_c
            b = g_a * p_b + g_b * p_d
            c = g_c * p_a + g_d * p_c
            d = g_c * p_b + g_d * p_d
            tx = g_a * p_tx + g_b * p_ty + mx
            ty = g_c * p_tx + g_d * p_ty + my
            out.append((a, b, c, d, tx, ty, qw, qh, qs, qt))
    return out


def _corners(q):
    a, b, c, d, tx, ty, w, h = q[:8]
    return [(a * u + b * v + tx, c * u + d * v + ty) for u, v in ((0, 0), (w, 0), (0, h), (w, h))]


def _paint(canvas, cw, ch, ox, oy, q, sheet, sw, sh, colors):
    """Pinta un quad sobre `canvas` (bytearray RGBA cw×ch, origen en ox, oy), muestreando el centro
    de cada píxel (vecino más cercano), y solo los índices opacos."""
    a, b, c, d, tx, ty, w, h, s0, t0 = q
    det = a * d - b * c
    if abs(det) < 1e-9:
        return
    ia, ib, ic, id_ = d / det, -b / det, -c / det, a / det
    pts = _corners(q)
    x0 = max(0, int(math.floor(min(p[0] for p in pts) + ox)))
    x1 = min(cw, int(math.ceil(max(p[0] for p in pts) + ox)))
    y0 = max(0, int(math.floor(min(p[1] for p in pts) + oy)))
    y1 = min(ch, int(math.ceil(max(p[1] for p in pts) + oy)))
    s0i, t0i = int(round(s0)), int(round(t0))
    for Y in range(y0, y1):
        py = Y + 0.5 - oy - ty
        for X in range(x0, x1):
            px = X + 0.5 - ox - tx
            u = ia * px + ib * py
            v = ic * px + id_ * py
            if u < 0 or v < 0 or u >= w or v >= h:
                continue
            sx, sy = s0i + int(u), t0i + int(v)
            if sx >= sw or sy >= sh:
                continue
            k = sheet[sy * sw + sx]
            if k == 0:
                continue
            r, g, bb = colors[k]
            o = (Y * cw + X) * 4
            canvas[o:o + 4] = bytes((r, g, bb, 255))


# ---------------------------------------------------------------------------
# Horneado de un sprite
# ---------------------------------------------------------------------------

def bake_sprite(sprite_dir, read_nitro):
    """Devuelve {"frames": [estado...], "sequences": [...], "quads": {estado: [quads]}} de un sprite."""
    def nitro(name):
        return read_nitro(open(os.path.join(sprite_dir, name), "rb").read())
    manims = nitro("multi_animations.nmar")["sequences"]
    mcells = nitro("multi_cells.nmcr")["multi_cells"]
    cells_anims = nitro("animations.nanr")["sequences"]
    mcss = read_mcss(os.path.join(sprite_dir, "mcss.bin"))
    states = []
    index = {}
    sequences = []
    for mseq in manims:
        total = min(_length(mseq), TICKS_CAP)
        timeline = []
        last_mc = None
        mc_started = 0
        for t in range(max(1, total)):
            mc_index = _content_at(mseq, t)["index"]
            if mc_index != last_mc:
                last_mc, mc_started = mc_index, t
            st = _state(mcells, cells_anims, mseq, t, mc_started)
            if st not in index:
                index[st] = len(states)
                states.append(st)
            k = index[st]
            if timeline and timeline[-1][0] == k:
                timeline[-1][1] += 1
            else:
                timeline.append([k, 1])
        loop = mseq["play_mode"].endswith("loop")
        # loop_start en fotogramas de la línea horneada: el que está activo al tick de vuelta.
        loop_start = 0
        if loop and mseq.get("loop_start", 0):
            tick = sum(f["duration"] for f in _expand(mseq)[:mseq["loop_start"]])
            acc = 0
            for i, (_, n) in enumerate(timeline):
                if acc >= tick:
                    loop_start = i
                    break
                acc += n
        sequences.append({"loop": loop, "loop_start": loop_start, "frames": timeline})
    quads = {st: _affines(st, mcss) for st in states}
    return {"states": states, "sequences": sequences, "quads": quads}


def _trim(canvas, w, h, ox, oy):
    """Recorta un lienzo RGBA a sus píxeles opacos: (píxeles, ancho, alto, x, y respecto al origen)."""
    xs, ys = [], []
    for y in range(h):
        row = canvas[y * w * 4:(y + 1) * w * 4]
        for x in range(w):
            if row[x * 4 + 3]:
                xs.append(x)
                ys.append(y)
    if not xs:
        return bytes(4), 1, 1, 0, 0
    x0, x1, y0, y1 = min(xs), max(xs) + 1, min(ys), max(ys) + 1
    tw, th = x1 - x0, y1 - y0
    out = bytearray(tw * th * 4)
    for y in range(th):
        o = ((y0 + y) * w + x0) * 4
        out[y * tw * 4:(y + 1) * tw * 4] = canvas[o:o + tw * 4]
    return bytes(out), tw, th, ox + x0, oy + y0


def _pack(sizes, pad=1):
    """Empaqueta rectángulos en estantes (los más altos primero). Devuelve (ancho, alto, posiciones)."""
    if not sizes:
        return 1, 1, []
    area = sum((w + pad) * (h + pad) for w, h in sizes)
    width = max(max(w for w, _ in sizes) + pad, int(math.ceil(math.sqrt(area) * 1.15)))
    order = sorted(range(len(sizes)), key=lambda i: -sizes[i][1])
    pos = [None] * len(sizes)
    x = y = shelf = 0
    for i in order:
        w, h = sizes[i]
        if x + w > width:
            x, y, shelf = 0, y + shelf + pad, 0
        pos[i] = (x, y)
        x += w + pad
        shelf = max(shelf, h)
    return width, y + shelf, pos


def write_sprite(sprite_dir, out_dir, read_nitro):
    """Hornea un sprite y escribe frames.png, anim.json y portrait.png en out_dir."""
    baked = bake_sprite(sprite_dir, read_nitro)
    sw, sh, sheet, plte = read_indexed_png(os.path.join(sprite_dir, "sheet.png"))
    # Cada estado se pinta en su propio lienzo y se recorta a lo opaco.
    images = []
    for st in baked["states"]:
        pts = [p for q in baked["quads"][st] for p in _corners(q)] or [(0, 0), (1, 1)]
        min_x = math.floor(min(p[0] for p in pts))
        min_y = math.floor(min(p[1] for p in pts))
        cw = max(1, int(math.ceil(max(p[0] for p in pts))) - min_x)
        ch = max(1, int(math.ceil(max(p[1] for p in pts))) - min_y)
        canvas = bytearray(cw * ch * 4)
        # Detrás primero: el nodo 0 (y su quad2) queda delante.
        for q in reversed(baked["quads"][st]):
            _paint(canvas, cw, ch, -min_x, -min_y, q, sheet, sw, sh, plte)
        images.append(_trim(canvas, cw, ch, min_x, min_y))
    atlas_w, atlas_h, rects = _pack([(im[1], im[2]) for im in images])
    atlas = bytearray(atlas_w * atlas_h * 4)
    frames = []
    for (px, w, h, dx, dy), (ax, ay) in zip(images, rects):
        for y in range(h):
            o = ((ay + y) * atlas_w + ax) * 4
            atlas[o:o + w * 4] = px[y * w * 4:(y + 1) * w * 4]
        frames.append({"rect": [ax, ay, w, h], "offset": [dx, dy]})
    os.makedirs(out_dir, exist_ok=True)
    write_png_rgba(os.path.join(out_dir, "frames.png"), atlas_w, atlas_h,
                   [[tuple(atlas[(y * atlas_w + x) * 4:(y * atlas_w + x) * 4 + 4]) for x in range(atlas_w)]
                    for y in range(atlas_h)])
    info = {"fps": 60, "frame_count": len(frames), "frames": frames, "sequences": baked["sequences"]}
    with open(os.path.join(out_dir, "anim.json"), "w", encoding="utf-8") as f:
        json.dump(info, f, separators=(",", ":"))
    single = os.path.join(sprite_dir, "single.png")
    if os.path.exists(single):
        w, h, px, pal = read_indexed_png(single)
        write_png_rgba(os.path.join(out_dir, "portrait.png"), w, h,
                       [[(0, 0, 0, 0) if px[y * w + x] == 0 else pal[px[y * w + x]] + (255,) for x in range(w)]
                        for y in range(h)])
    return info


# ---------------------------------------------------------------------------
# Clases de entrenador (tr_tool.c)
# ---------------------------------------------------------------------------

# btl_setup.c (BtlSetup_LoadTrainer): la victoria según el grupo de música de la clase; el resto, WIN2.
WIN_BY_GROUP = {0: "win3", 1: "win3", 5: "win4", 9: "win4", 8: "win5", 14: "win5", 7: "win6", 10: "win6"}


def _special_music(pokebw2, src):
    """{clase: (combate, victoria)} de las clases especiales (tr_tool.c SPECIAL_TRAINER_CLASSES: su
    grupo de música; enceff.c SPECIAL_TRAINER_BGM: la de combate de cada grupo)."""
    enceff = open(os.path.join(pokebw2, "src", "ov036", "enceff.c"), encoding="utf-8").read()
    table = re.search(r"SPECIAL_TRAINER_BGM\[\d+\]\s*=\s*\{(.*?)\}", enceff, re.S)
    bgm = [b.lower() for b in re.findall(r"SEQ_BGM_(\w+)", table.group(1))] if table else []
    special = re.search(r"SPECIAL_TRAINER_CLASSES\[\w+\]\s*=\s*\{(.*?)\};", src, re.S)
    out = {}
    for cls, group in re.findall(r"\{\s*TRAINER_CLASS_(\w+),\s*(\d+),\s*\d+\s*\}", special.group(1) if special else ""):
        g = int(group)
        out[cls.lower()] = (bgm[g] if g < len(bgm) else "vs_trainer", WIN_BY_GROUP.get(g, "win2"))
    return out


def _class_money(pokebw2):
    """{CLASE: dinero base} (res/trainers/data/*.json, TRAINER_PARAM_MONEY): el que más se repite
    entre los entrenadores de la clase. El premio es nivel del último Pokémon × base × 4
    (BtlCalc_GetTrainerPrizeMoney)."""
    from collections import Counter
    counts = {}
    d = os.path.join(pokebw2, "res", "trainers", "data")
    for f in sorted(os.listdir(d)) if os.path.isdir(d) else []:
        try:
            t = json.load(open(os.path.join(d, f), encoding="utf-8"))
        except (ValueError, OSError):
            continue
        for one in t if isinstance(t, list) else [t]:   # hay archivos con varios
            if not isinstance(one, dict):
                continue
            cls = str(one.get("class", "")).removeprefix("TRAINER_CLASS_")
            if cls and isinstance(one.get("money"), int):
                counts.setdefault(cls, Counter())[one["money"]] += 1
    return {c: n.most_common(1)[0][0] for c, n in counts.items()}


def read_classes(pokebw2):
    """Por clase: nombre, sexo, sprite de frente y de espalda, y su música: «te ha visto»
    (TRAINER_CLASS_RESOURCES), de combate (EventBattleCall_DecideEnvTrainer: la de su grupo o
    vs_trainer) y de victoria (BtlSetup_LoadTrainer: win2 a win6); y su dinero base."""
    src = open(os.path.join(pokebw2, "src", "system", "tr_tool.c"), encoding="utf-8").read()
    backs = dict(re.findall(r"\{\s*TRAINER_CLASS_(\w+),\s*TRAINER_BACK_SPRITE_(\w+)\s*\}", src))
    special = _special_music(pokebw2, src)
    money = _class_money(pokebw2)
    classes = {}
    for cls, sprite, sex, eye in re.findall(
            r"\[TRAINER_CLASS_(\w+)\]\s*=\s*\{\s*TRAINER_SPRITE_(\w+),\s*(\d+),\s*SEQ_BGM_(\w+)\s*\}", src):
        name = cls.lower()
        meta = {}
        path = os.path.join(pokebw2, "res", "trainers", "classes", name + ".json")
        if os.path.exists(path):
            meta = json.load(open(path, encoding="utf-8"))
        # GetTrSpriteBaseDatID: sin espalda propia, la del jugador del otro sexo (como el juego).
        back = backs.get(cls, "PKMN_TRAINER_NATE" if sex == "1" else "PKMN_TRAINER_ROSA")
        classes[name] = {"name": meta.get("name", "").replace("⒆⒇", "PKMN"), "sex": "female" if sex == "1" else "male",
                         "front": sprite.lower(), "back": back.lower(), "eye_music": eye.lower(),
                         "battle_music": special.get(name, ("vs_trainer",))[0],
                         "win_music": special.get(name, (None, "win2"))[1],
                         "money": money.get(cls, 0)}
    return classes


def extract(pokebw2, out_root, names=None, log=print):
    """Hornea todos los sprites (o los de `names`, «front/hiker», «back/pkmn_trainer_nate») y escribe
    classes.json. Devuelve {"front/x": info}."""
    read_nitro = _nitro_reader(pokebw2)
    base = os.path.join(pokebw2, "res", "trainers", "sprites")
    done = {}
    for side in ("front", "back"):
        for sprite in sorted(os.listdir(os.path.join(base, side))):
            key = f"{side}/{sprite}"
            if names and key not in names:
                continue
            info = write_sprite(os.path.join(base, side, sprite), os.path.join(out_root, side, sprite), read_nitro)
            done[key] = info
            log(f"  {key}: {info['frame_count']} fotogramas, {len(info['sequences'])} secuencias")
    os.makedirs(out_root, exist_ok=True)
    with open(os.path.join(out_root, "classes.json"), "w", encoding="utf-8") as f:
        json.dump(read_classes(pokebw2), f, indent=1, ensure_ascii=False)
    return done
