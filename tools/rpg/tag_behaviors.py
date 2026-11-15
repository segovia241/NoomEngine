#!/usr/bin/env python3
"""Etiqueta el comportamiento (MB_*) de cada casilla de 16x16 de un atlas de tiles comparándola
con los metatiles reales de pokeemerald (data/tilesets: tiles 4bpp + paletas + metatiles.bin +
metatile_attributes.bin). Una casilla coincide con un metatile si sus píxeles son iguales (en
color de 15 bits del GBA) a la composición de sus dos capas, a la capa de abajo o a la de arriba.
   python3 tools/rpg/tag_behaviors.py ATLAS.png SALIDA.json [ruta a pokeemerald]
Salida: {"cols": n, "tiles": {"x,y": behavior, ...}, "unmatched": [...], "ambiguous": {...}}"""
import json, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from pngio import read_png

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
atlas_path, out_path = sys.argv[1], sys.argv[2]
PE = sys.argv[3] if len(sys.argv) > 3 else os.path.join(ROOT, '..', 'pokeemerald')
TS = os.path.join(PE, 'data/tilesets')


def snake(name):
    return re.sub(r'(?<!^)(?=[A-Z])', '_', name).lower()


def load_pal(path):
    lines = open(path).read().split('\n')
    return [tuple(int(v) >> 3 for v in l.split()) for l in lines[3:19]]


def load_tileset(kind, name):
    d = os.path.join(TS, kind, name)
    if not os.path.isdir(d):
        return None
    png = read_png(os.path.join(d, 'tiles.png'))
    tiles = []
    for ty in range(png.h // 8):
        for tx in range(png.w // 8):
            tiles.append([png.rows[ty * 8 + y][tx * 8:tx * 8 + 8] for y in range(8)])
    pals = [load_pal(os.path.join(d, 'palettes', '%02d.pal' % i)) for i in range(16)]
    mt = open(os.path.join(d, 'metatiles.bin'), 'rb').read()
    at = open(os.path.join(d, 'metatile_attributes.bin'), 'rb').read()
    metatiles = [[mt[i * 16 + 2 * k] | (mt[i * 16 + 2 * k + 1] << 8) for k in range(8)] for i in range(len(mt) // 16)]
    attrs = [at[2 * i] | (at[2 * i + 1] << 8) for i in range(len(at) // 2)]
    return {'tiles': tiles, 'pals': pals, 'metatiles': metatiles, 'attrs': attrs}


def render(entries, tiles_of, pal_of):
    """entries: 4 entradas de tile (2x2). Devuelve 16x16 de (r,g,b) o None (transparente)."""
    out = [[None] * 16 for _ in range(16)]
    for k, e in enumerate(entries):
        idx, hf, vf, pal = e & 0x3FF, (e >> 10) & 1, (e >> 11) & 1, e >> 12
        t = tiles_of(idx)
        if t is None:
            continue
        p = pal_of(pal)
        ox, oy = (k % 2) * 8, (k // 2) * 8
        for y in range(8):
            for x in range(8):
                c = t[7 - y if vf else y][7 - x if hf else x]
                if c != 0:
                    out[oy + y][ox + x] = p[c]
    return out


def compose(a, b):
    return [[b[y][x] if b[y][x] is not None else a[y][x] for x in range(16)] for y in range(16)]


def key(px):
    return tuple(tuple(r) for r in px)


# firma -> {"comp"|"bottom"|"top": set de behaviors}. El comportamiento es del metatile entero:
# una casilla que solo coincide con la capa de arriba de un metatile (copas de árbol, tejados)
# no hereda su comportamiento.
sigs = {}


def add(px, behavior, kind):
    c = sigs.setdefault(key(px), {}).setdefault(kind, {})
    c[behavior] = c.get(behavior, 0) + 1


layouts = json.load(open(os.path.join(PE, 'data/layouts/layouts.json')))['layouts']
pairs = sorted({(l['primary_tileset'], l['secondary_tileset']) for l in layouts if 'primary_tileset' in l})
cache = {}
def ts(kind, name):
    k = (kind, name)
    if k not in cache:
        cache[k] = load_tileset(kind, name)
    return cache[k]

for prim_name, sec_name in pairs:
    prim = ts('primary', snake(prim_name.replace('gTileset_', '')))
    sec = ts('secondary', snake(sec_name.replace('gTileset_', '')))
    if prim is None or sec is None:
        continue
    def tiles_of(i, prim=prim, sec=sec):
        if i < 512:
            return prim['tiles'][i] if i < len(prim['tiles']) else None
        i -= 512
        return sec['tiles'][i] if i < len(sec['tiles']) else None
    def pal_of(p, prim=prim, sec=sec):
        return prim['pals'][p] if p < 6 else sec['pals'][p]
    for src, base in ((prim, 0), (sec, 512)):
        for i, m in enumerate(src['metatiles']):
            beh = src['attrs'][i] & 0xFF if i < len(src['attrs']) else 0
            bottom = render(m[:4], tiles_of, pal_of)
            top = render(m[4:], tiles_of, pal_of)
            add(compose(bottom, top), beh, 'comp')
            add(bottom, beh, 'bottom')
            if any(v is not None for r in top for v in r):
                add(top, beh, 'top')

atlas = read_png(atlas_path)
cols, rows_n = atlas.w // 16, atlas.h // 16
tiles, unmatched, ambiguous = {}, [], {}
for cy in range(rows_n):
    for cx in range(cols):
        px = []
        empty = True
        for y in range(16):
            r = []
            for x in range(16):
                p = atlas.rows[cy * 16 + y][cx * 16 + x]
                if p[3] < 128:
                    r.append(None)
                else:
                    r.append((p[0] >> 3, p[1] >> 3, p[2] >> 3))
                    empty = False
            px.append(r)
        if empty:
            continue
        kinds = sigs.get(key(px))
        name = '%d,%d' % (cx, cy)
        if not kinds:
            unmatched.append(name)
            continue
        # Votos: coincidencias completas (capas juntas) pesan más que solo la capa de abajo.
        votes = {}
        for kind, weight in (('comp', 4), ('bottom', 1)):
            for b, n in kinds.get(kind, {}).items():
                votes[b] = votes.get(b, 0) + n * weight
        if not votes:
            tiles[name] = 0   # solo capa superior (copas, tejados): sin comportamiento
            continue
        best = max(votes.items(), key=lambda kv: (kv[1], kv[0] != 0))
        tiles[name] = best[0]
        if len(votes) > 1:
            ambiguous[name] = {str(b): n for b, n in sorted(votes.items())}
json.dump({'cols': cols, 'tiles': tiles, 'unmatched': unmatched, 'ambiguous': ambiguous}, open(out_path, 'w'))
total = len(tiles) + len(unmatched)
print('%s: %d casillas, %d identificadas (%d con comportamiento), %d sin identificar, %d ambiguas' % (
    os.path.basename(atlas_path), total, len(tiles), sum(1 for v in tiles.values() if v), len(unmatched), len(ambiguous)))
