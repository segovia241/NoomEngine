#!/usr/bin/env python3
"""Prepara los gráficos del RPG base en _templates/project_base/graphics/ (van a cada proyecto):
  - De PokeDestiny: tilesets emerald (Outside, Inside, Special) y los dos personajes 3x4.
  - De pokeemerald: Brendan (andar+correr, bicis, surf, pose de movimiento), efectos de campo
    (Pokémon de surf, sombras, polvo, salpicaduras) y el tileset general renderizado por capas.
  - De Porymap: la imagen de permisos (colisión x elevación).
  - Comportamientos de tile (MB_*) en tools/rpg/data/*.json (tag_behaviors.py y metatile_attributes).
Las imágenes indexadas del GBA se convierten a RGBA con el color 0 transparente.
   python3 tools/rpg/build_assets.py"""
import json, os, shutil, subprocess, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from pngio import read_png, write_png_rgba

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
GH = os.path.dirname(ROOT)
PE = os.path.join(GH, 'pokeemerald')
PD = os.path.join(GH, 'PokeDestiny', 'Pkm_Framework', 'graphics')
PM = os.path.join(GH, 'porymap', 'resources', 'images')
OUT = os.path.join(ROOT, '_templates', 'project_base', 'graphics')
DATA = os.path.join(ROOT, 'tools', 'rpg', 'data')


def rgba_rows(png, palette=None):
    pal = palette or png.palette
    rows = []
    for r in png.rows:
        if png.indexed:
            rows.append([(0, 0, 0, 0) if i == 0 else pal[i] + (255,) for i in r])
        else:
            rows.append(list(r))
    return rows


def save(rel, w, h, rows):
    path = os.path.join(OUT, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    write_png_rgba(path, w, h, rows)


def convert(src, rel):
    p = read_png(src)
    save(rel, p.w, p.h, rgba_rows(p))


def hconcat(srcs, rel):
    imgs = [read_png(s) for s in srcs]
    rows = [sum((rgba_rows(i)[y] for i in imgs), []) for y in range(imgs[0].h)]
    save(rel, sum(i.w for i in imgs), imgs[0].h, rows)


def load_pal(path):
    lines = open(path).read().split('\n')
    return [tuple(int(v) for v in l.split()) for l in lines[3:19]]


# --- Personajes de pokeemerald (Brendan)
B = os.path.join(PE, 'graphics/object_events/pics/people/brendan')
hconcat([os.path.join(B, 'walking.png'), os.path.join(B, 'running.png')], 'characters/brendan/normal.png')
for name in ('mach_bike', 'acro_bike', 'surfing', 'field_move'):
    convert(os.path.join(B, name + '.png'), 'characters/brendan/%s.png' % name)

# --- Efectos de campo
FE = os.path.join(PE, 'graphics/field_effects/pics')
for name in ('surf_blob', 'shadow_small', 'shadow_medium', 'shadow_large', 'shadow_extra_large', 'ground_impact_dust',
             'jump_small_splash', 'jump_big_splash', 'jump_tall_grass', 'jump_long_grass'):
    convert(os.path.join(FE, name + '.png'), 'field_effects/%s.png' % name)

# --- Permisos (Porymap): 2 columnas (pasable / bloqueado) x 16 elevaciones
p = read_png(os.path.join(PM, 'collisions.png'))
save('tilesets/permissions.png', p.w, p.h, rgba_rows(p))

# --- PokeDestiny: tilesets y personajes (ya son RGBA)
for name in ('Outside', 'Inside', 'Special'):
    dst = os.path.join(OUT, 'tilesets/emerald', name + '.png')
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    shutil.copyfile(os.path.join(PD, 'tilesets/emerald', name + '.png'), dst)
os.makedirs(os.path.join(OUT, 'characters/pokedestiny'), exist_ok=True)
for name in ('test_player_ow', 'test_player_ow_b'):
    shutil.copyfile(os.path.join(PD, 'ow/test', name + '.png'), os.path.join(OUT, 'characters/pokedestiny', name + '.png'))

# --- Comportamientos de los tilesets de PokeDestiny (coincidencia con los metatiles de pokeemerald)
os.makedirs(DATA, exist_ok=True)
for name in ('Outside', 'Inside', 'Special'):
    subprocess.run([sys.executable, os.path.join(ROOT, 'tools/rpg/tag_behaviors.py'),
                    os.path.join(PD, 'tilesets/emerald', name + '.png'), os.path.join(DATA, 'behaviors_%s.json' % name.lower()), PE], check=True)

# --- Tileset general de pokeemerald por capas (8 metatiles por fila), con comportamiento exacto
G = os.path.join(PE, 'data/tilesets/primary/general')
tiles_png = read_png(os.path.join(G, 'tiles.png'))
tiles = []
for ty in range(tiles_png.h // 8):
    for tx in range(tiles_png.w // 8):
        tiles.append([tiles_png.rows[ty * 8 + y][tx * 8:tx * 8 + 8] for y in range(8)])
pals = [load_pal(os.path.join(G, 'palettes', '%02d.pal' % i)) for i in range(16)]
mt = open(os.path.join(G, 'metatiles.bin'), 'rb').read()
at = open(os.path.join(G, 'metatile_attributes.bin'), 'rb').read()
count = len(mt) // 16
cols = 8
rows_n = (count + cols - 1) // cols
bottom = [[(0, 0, 0, 0)] * (cols * 16) for _ in range(rows_n * 16)]
top = [[(0, 0, 0, 0)] * (cols * 16) for _ in range(rows_n * 16)]
behaviors = {}
for i in range(count):
    entries = [mt[i * 16 + 2 * k] | (mt[i * 16 + 2 * k + 1] << 8) for k in range(8)]
    attr = at[2 * i] | (at[2 * i + 1] << 8)
    behaviors['%d,%d' % (i % cols, i // cols)] = attr & 0xFF
    layer_type = (attr >> 12) & 0xF   # 0 normal, 1 covered, 2 split
    ox, oy = (i % cols) * 16, (i // cols) * 16
    for layer in (0, 1):
        dst = bottom if (layer == 0 or layer_type == 1) else top
        for k, e in enumerate(entries[layer * 4:layer * 4 + 4]):
            idx, hf, vf, pal = e & 0x3FF, (e >> 10) & 1, (e >> 11) & 1, e >> 12
            if idx >= len(tiles):
                continue
            t = tiles[idx]
            for y in range(8):
                for x in range(8):
                    c = t[7 - y if vf else y][7 - x if hf else x]
                    if c != 0:
                        dst[oy + (k // 2) * 8 + y][ox + (k % 2) * 8 + x] = pals[pal][c] + (255,)
save('tilesets/emerald_general/bottom.png', cols * 16, rows_n * 16, bottom)
save('tilesets/emerald_general/top.png', cols * 16, rows_n * 16, top)
json.dump({'cols': cols, 'tiles': behaviors}, open(os.path.join(DATA, 'behaviors_emerald_general.json'), 'w'))
print('gráficos listos en', OUT)
