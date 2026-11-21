#!/usr/bin/env python3
"""Convierte tilesets y mapas de la decompilación de Pokémon Esmeralda (pokeemerald) al formato de
mapas de Nova (addons/nova_rpg: RpgMap con capas TileMapLayer Bottom / Middle / Top y la capa de
permisos Permissions). Guía: docs/CONVERTIR_EMERALD.md; formato y trampas: docs/guia_claude/10_tilesets_emerald.md.

Uso (la ruta de pokeemerald es siempre el primer argumento tras el modo):

  # Un par primario + secundario -> PNG en color, manifiesto JSON y TileSet .tres de Godot
  python3 tools/emerald/convert_emerald_tileset.py tileset ../pokeemerald general petalburg

  # Un layout (data/layouts/<Layout>/map.bin + border.bin) -> escena de mapa de Nova (.tscn)
  python3 tools/emerald/convert_emerald_tileset.py layout ../pokeemerald LAYOUT_PETALBURG_CITY

  # Un mapa (data/maps/<Mapa>/map.json): su layout + warps (RpgWarp, con puertas animadas),
  # carteles (ObjectEvent invisibles) y conexiones (RpgMapConnection)
  python3 tools/emerald/convert_emerald_tileset.py mapa ../pokeemerald PetalburgCity

  # Listar layouts (con su par de tilesets) o tilesets
  python3 tools/emerald/convert_emerald_tileset.py lista ../pokeemerald [filtro]

Opciones comunes:
  --proyecto RAIZ   carpeta del proyecto de Godot donde se escribe (por defecto la plantilla,
                    _templates/project_base). Las rutas res:// se refieren a esa carpeta.
  --nombre N        nombre del tileset convertido (por defecto «<primario>_<secundario>»).
  --escena RUTA     (layout/mapa) res:// de la escena (por defecto res://scenes/maps/emerald_<layout>.tscn).
  --script RUTA     (layout/mapa) script del nodo raíz (por defecto res://addons/nova_rpg/rpg_map.gd).
  --sin-jugador     (layout/mapa) no añadir el PlayerAvatar (cada mapa de Nova lleva el suyo).
  --margen N        (layout/mapa) casillas de borde (border.bin) dibujadas alrededor (8).

Qué se escribe (con --proyecto RAIZ y nombre N):
  RAIZ/graphics/tilesets/pokeemerald/N/bottom.png      capa de abajo de cada metatile (opaca), 8 por fila
  RAIZ/graphics/tilesets/pokeemerald/N/top.png         capa de arriba de cada metatile (transparente)
  RAIZ/graphics/tilesets/pokeemerald/N/anim_bottom.png los metatiles animados: una fila cada uno,
  RAIZ/graphics/tilesets/pokeemerald/N/anim_top.png    fotogramas en horizontal (agua, flores...)
  RAIZ/graphics/tilesets/pokeemerald/N/doors/*.png     animaciones de puerta (field_door.c) para RpgWarp
  RAIZ/graphics/tilesets/pokeemerald/N/tileset.json    manifiesto (metatile -> tiles de Godot, comportamiento...)
  RAIZ/data/tilesets/pokeemerald_N.tres                TileSet: fuentes 0 bottom, 1 top, 2 anim_bottom,
                                                       3 anim_top; custom data «behavior» (lo que lee
                                                       RpgMap), «metatile», «layer_type», «collision» y
                                                       «elevation» (los dos últimos: valor más usado en
                                                       los mapas de Esmeralda, como sugerencia)

Sin dependencias (solo la biblioteca estándar y tools/rpg/pngio.py)."""
import argparse, base64, json, math, os, re, struct, sys
from collections import Counter

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, 'tools', 'rpg'))
from pngio import read_png, write_png_rgba  # noqa: E402

TEMPLATE = os.path.join(ROOT, '_templates', 'project_base')

# include/fieldmap.h
NUM_TILES_IN_PRIMARY = 512
NUM_METATILES_IN_PRIMARY = 512
NUM_PALS_IN_PRIMARY = 6
# include/global.fieldmap.h
METATILE_LAYER_TYPE_NORMAL, METATILE_LAYER_TYPE_COVERED, METATILE_LAYER_TYPE_SPLIT = 0, 1, 2
LAYER_TYPE_NAMES = {0: 'NORMAL', 1: 'COVERED', 2: 'SPLIT'}
# field_camera.c, DrawMetatile: en las NORMAL, BG3 recibe la entrada 0x3014 (tile 0x14, paleta 3)
NORMAL_BG3_ENTRY = 0x3014
# Fuentes del TileSet de Godot
SRC_BOTTOM, SRC_TOP, SRC_ANIM_BOTTOM, SRC_ANIM_TOP = 0, 1, 2, 3
# Capas de Nova (RpgMap.DEFAULT_LAYER_PRIORITIES = [3, 2, 1]: BG3, BG2, BG1 del GBA)
LAYERS = ('Bottom', 'Middle', 'Top')
COLS = 8                       # metatiles por fila en bottom.png / top.png (como Porymap)
TICKS_PER_SECOND = 60.0
MAX_ANIM_FRAMES = 64
ELEVATION_DEFAULT = 3          # RpgConst.ELEVATION_DEFAULT
TRANSPARENT = (0, 0, 0, 0)

PLAYER_RES = {   # el PlayerAvatar de la plantilla (como en scenes/maps/map_test.tscn)
    'graphics': 'res://data/characters/player_normal.tres',
    'graphics_mach_bike': 'res://data/characters/brendan_mach_bike.tres',
    'graphics_acro_bike': 'res://data/characters/brendan_acro_bike.tres',
    'graphics_surfing': 'res://data/characters/brendan_surfing.tres',
    'graphics_field_move': 'res://data/characters/brendan_field_move.tres',
}


# ---------------------------------------------------------------------------------------------
# Utilidades
# ---------------------------------------------------------------------------------------------

def find_pokeemerald():
    """POKEEMERALD o la primera carpeta «pokeemerald» al lado de NoomEngine o de alguna carpeta de
    arriba (desde un worktree en .claude/worktrees/ también se encuentra)."""
    env = os.environ.get('POKEEMERALD')
    if env:
        return os.path.abspath(env)
    d = ROOT
    for _ in range(6):
        cand = os.path.join(os.path.dirname(d), 'pokeemerald')
        if os.path.isdir(os.path.join(cand, 'data', 'tilesets')):
            return cand
        d = os.path.dirname(d)
    return os.path.join(os.path.dirname(ROOT), 'pokeemerald')


def snake(name):
    """gTileset_PokemonCenter / PokemonCenter -> pokemon_center (nombre de carpeta de data/tilesets)."""
    name = name.replace('gTileset_', '')
    return re.sub(r'(?<=[a-z0-9])(?=[A-Z])', '_', name).lower()


def camel(name):
    """pokemon_center -> PokemonCenter (prefijo de METATILE_* y de las animaciones)."""
    return ''.join(p.capitalize() for p in name.split('_'))


def load_pal(path):
    """JASC-PAL: cabecera de 3 líneas y 16 colores «r g b» de 8 bits (los de los .pal tal cual)."""
    lines = [l.strip() for l in open(path).read().split('\n')]
    assert lines[0] == 'JASC-PAL', path
    return [tuple(int(v) for v in l.split()[:3]) for l in lines[3:19]]


def tiles_from_png(path):
    """Tiles de 8x8 (índices de paleta 0..15) de un PNG indexado, por filas. Algunos PNG son de
    8 bpp (graphics/door_anims/poke_mart.png): gbagfx se queda con el índice módulo 16
    (ConvertBitDepth), y aquí igual."""
    png = read_png(path)
    if not (png.indexed or png.gray):
        raise ValueError('%s no es una imagen indexada' % path)
    out = []
    for ty in range(png.h // 8):
        for tx in range(png.w // 8):
            out.append([[v & 15 for v in png.rows[ty * 8 + y][tx * 8:tx * 8 + 8]] for y in range(8)])
    return out


def read_u16s(path):
    data = open(path, 'rb').read()
    return list(struct.unpack('<%dH' % (len(data) // 2), data))


def entry_fields(e):
    """Una entrada de tile de un metatile (mapa de BG del GBA): tile, volteo H, volteo V, paleta."""
    return e & 0x3FF, (e >> 10) & 1, (e >> 11) & 1, e >> 12


def block_fields(b):
    """Un bloque de map.bin (include/global.fieldmap.h, MAPGRID_*): metatile, colisión, elevación."""
    return b & 0x3FF, (b >> 10) & 3, b >> 12


# ---------------------------------------------------------------------------------------------
# Lectura de pokeemerald
# ---------------------------------------------------------------------------------------------

class Tileset:
    """Un tileset de data/tilesets/<primary|secondary>/<nombre>."""

    def __init__(self, pe, kind, name):
        self.kind, self.name = kind, name
        self.dir = os.path.join(pe, 'data', 'tilesets', kind, name)
        if not os.path.isdir(self.dir):
            raise FileNotFoundError('No existe el tileset %s/%s (%s)' % (kind, name, self.dir))
        self.tiles = tiles_from_png(os.path.join(self.dir, 'tiles.png'))
        self.pals = [load_pal(os.path.join(self.dir, 'palettes', '%02d.pal' % i)) for i in range(16)]
        mt = read_u16s(os.path.join(self.dir, 'metatiles.bin'))
        self.metatiles = [mt[i * 8:i * 8 + 8] for i in range(len(mt) // 8)]
        self.attrs = read_u16s(os.path.join(self.dir, 'metatile_attributes.bin'))


class Pair:
    """Primario + secundario como los ve el juego en VRAM: tiles 0..511 del primario y 512.. del
    secundario; paletas 0..5 del primario y 6..12 del secundario; metatiles 0..511 y 512..1023."""

    def __init__(self, pe, primary, secondary):
        self.pe = pe
        self.primary = Tileset(pe, 'primary', primary)
        self.secondary = Tileset(pe, 'secondary', secondary) if secondary else None

    def tile(self, idx):
        if idx < NUM_TILES_IN_PRIMARY:
            t = self.primary.tiles
        else:
            if self.secondary is None:
                return None
            t, idx = self.secondary.tiles, idx - NUM_TILES_IN_PRIMARY
        return t[idx] if idx < len(t) else None

    def pal(self, p):
        if p < NUM_PALS_IN_PRIMARY or self.secondary is None:
            return self.primary.pals[p]
        return self.secondary.pals[p]

    def backdrop(self):
        """Color de fondo del GBA (BG, paleta 0, color 0): lo que se ve donde ninguna capa pinta."""
        return self.primary.pals[0][0] + (255,)

    def metatile_ids(self):
        ids = list(range(len(self.primary.metatiles)))
        if self.secondary is not None:
            ids += [NUM_METATILES_IN_PRIMARY + i for i in range(len(self.secondary.metatiles))]
        return ids

    def metatile(self, mid):
        if mid < NUM_METATILES_IN_PRIMARY:
            return self.primary.metatiles[mid], self.primary.attrs[mid]
        i = mid - NUM_METATILES_IN_PRIMARY
        return self.secondary.metatiles[i], self.secondary.attrs[i]


def render_entries(pair, entries, dst=None, tile_override=None):
    """Dibuja 4 entradas (2x2 tiles: arriba izq., arriba der., abajo izq., abajo der.) en 16x16.
    Color 0 = transparente (no pinta). `tile_override(idx)` devuelve el tile animado si lo hay."""
    out = dst if dst is not None else [[TRANSPARENT] * 16 for _ in range(16)]
    for k, e in enumerate(entries):
        idx, hf, vf, p = entry_fields(e)
        t = tile_override(idx) if tile_override else None
        if t is None:
            t = pair.tile(idx)
        if t is None:
            continue
        pal = pair.pal(p)
        ox, oy = (k % 2) * 8, (k // 2) * 8
        for y in range(8):
            row = t[7 - y if vf else y]
            for x in range(8):
                c = row[7 - x if hf else x]
                if c:
                    out[oy + y][ox + x] = pal[c] + (255,)
    return out


def render_metatile(pair, mid, tile_override=None):
    """(abajo, arriba) de un metatile como los pinta el GBA. Abajo es opaco: la capa 0 sobre lo
    que haya debajo (en las NORMAL, el tile 0x3014 que DrawMetatile pone en BG3) y el fondo."""
    entries, attr = pair.metatile(mid)
    layer_type = (attr >> 12) & 0xF
    bottom = [[pair.backdrop()] * 16 for _ in range(16)]
    if layer_type == METATILE_LAYER_TYPE_NORMAL:
        render_entries(pair, [NORMAL_BG3_ENTRY] * 4, bottom, tile_override)
    render_entries(pair, entries[:4], bottom, tile_override)
    top = render_entries(pair, entries[4:], None, tile_override)
    return bottom, top


def is_empty(img):
    return all(p[3] == 0 for r in img for p in r)


# ---------------------------------------------------------------------------------------------
# Animaciones de tiles (src/tileset_anims.c)
# ---------------------------------------------------------------------------------------------

def _c_body(src, start):
    """Texto entre la llave que abre en `start` y su cierre."""
    i = src.index('{', start)
    depth = 0
    for j in range(i, len(src)):
        if src[j] == '{':
            depth += 1
        elif src[j] == '}':
            depth -= 1
            if depth == 0:
                return src[i + 1:j]
    raise ValueError('llave sin cerrar')


def parse_tileset_anims(pe):
    """Animaciones de tiles que sigue el patrón simple de tileset_anims.c:
        QueueAnimTiles_X(u16 timer) { i = timer % ARRAY_COUNT(arr);
            AppendTilesetAnimToBuffer(arr[i], BG_VRAM + TILE_OFFSET_4BPP(destino), N * TILE_SIZE_4BPP); }
    llamada desde TilesetAnim_Y como «if (timer % P == R) QueueAnimTiles_X(timer / P)».
    Devuelve {callback de tileset (InitTilesetAnim_*): [anim, ...]} con anim = {name, dest, count,
    period, frames: [ruta png o None]}. Las que no siguen el patrón (varios destinos, paletas que se
    mezclan) van en la lista 'skipped'."""
    path = os.path.join(pe, 'src', 'tileset_anims.c')
    src = open(path).read()
    src_nc = re.sub(r'//[^\n]*', '', src)
    src_nc = re.sub(r'/\*.*?\*/', '', src_nc, flags=re.S)
    frames = {}
    for m in re.finditer(r'const u16 (\w+)\[\]\s*=\s*INC(?:GFX|BIN)_U16\("([^"]+)"', src_nc):
        p = m.group(2)
        if p.endswith('.4bpp'):
            p = p[:-5] + '.png'
        frames[m.group(1)] = p
    arrays = {}
    for m in re.finditer(r'const u16 \*const (\w+)\[\]\s*=\s*\{(.*?)\};', src_nc, re.S):
        arrays[m.group(1)] = [s.strip() for s in m.group(2).split(',') if s.strip()]
    queues, skipped = {}, []
    for m in re.finditer(r'static void (QueueAnimTiles_\w+|BlendAnimPalette_\w+)\(([^)]*)\)\s*\{', src_nc):
        name, args = m.group(1), m.group(2)
        body = _c_body(src_nc, m.end() - 1)
        appends = re.findall(r'AppendTilesetAnimToBuffer\(\s*(\w+)\[i\]\s*,\s*\(u16 \*\)\(BG_VRAM \+ TILE_OFFSET_4BPP\(([^)]*)\)\)\s*,\s*(\d+)\s*\*\s*TILE_SIZE_4BPP\)', body)
        idx = re.search(r'i\s*=\s*timer\s*%\s*ARRAY_COUNT\((\w+)\)', body)
        if args.strip() != 'u16 timer' or len(appends) != 1 or idx is None or appends[0][0] not in arrays:
            skipped.append(name)
            continue
        arr, dest, count = appends[0]
        dest_v = eval(dest.replace('NUM_TILES_IN_PRIMARY', str(NUM_TILES_IN_PRIMARY)), {'__builtins__': {}})
        queues[name] = {'name': name.replace('QueueAnimTiles_', ''), 'dest': int(dest_v), 'count': int(count),
                        'frames': [frames.get(f) for f in arrays[arr]]}
    callbacks = {}
    for m in re.finditer(r'static void (TilesetAnim_\w+)\(u16 timer\)\s*\{', src_nc):
        body = _c_body(src_nc, m.end() - 1)
        anims = []
        for cm in re.finditer(r'if\s*\(\s*timer\s*%\s*(\d+)\s*==\s*(\d+)\s*\)', body):
            rest = body[cm.end():]
            stmt = _c_body(rest, 0) if rest.lstrip().startswith('{') else rest[:rest.index(';') + 1]
            for q in re.finditer(r'(QueueAnimTiles_\w+)\(timer\s*/\s*(\d+)\)', stmt):
                if q.group(1) in queues:
                    a = dict(queues[q.group(1)])
                    a['period'] = int(q.group(2))
                    anims.append(a)
        callbacks[m.group(1)] = anims
    inits = {}
    for m in re.finditer(r'void (InitTilesetAnim_\w+)\(void\)\s*\{', src_nc):
        body = _c_body(src_nc, m.end() - 1)
        cb = re.search(r'Tileset(?:Anim)?Callback\s*=\s*(TilesetAnim_\w+)', body)
        inits[m.group(1)] = callbacks.get(cb.group(1), []) if cb else []
    return inits, skipped


def tileset_callback(pe, kind_name):
    """El callback (InitTilesetAnim_*) del tileset gTileset_<Camel> en src/data/tilesets/headers.h."""
    text = open(os.path.join(pe, 'src', 'data', 'tilesets', 'headers.h')).read()
    m = re.search(r'gTileset_%s\s*=\s*\{(.*?)\};' % re.escape(camel(kind_name)), text, re.S)
    if not m:
        return None
    cb = re.search(r'\.callback\s*=\s*(\w+)', m.group(1))
    return cb.group(1) if cb and cb.group(1) != 'NULL' else None


def pair_anims(pe, pair):
    inits, skipped = parse_tileset_anims(pe)
    anims = []
    for ts in (pair.primary, pair.secondary):
        if ts is None:
            continue
        cb = tileset_callback(pe, ts.name)
        for a in inits.get(cb, []) if cb else []:
            a = dict(a)
            a['tiles'] = []
            for f in a['frames']:
                a['tiles'].append(tiles_from_png(os.path.join(pe, f)) if f else None)
            anims.append(a)
    return anims, skipped


def anim_frames_for(anims, tile_ids):
    """Animaciones que tocan alguno de los tiles. Devuelve (lista, paso en ticks, nº de fotogramas)."""
    used = [a for a in anims if any(a['dest'] <= t < a['dest'] + a['count'] for t in tile_ids)]
    if not used:
        return [], 0, 0
    step = 0
    cycle = 1
    for a in used:
        step = math.gcd(step, a['period'])
        n = a['period'] * len(a['frames'])
        cycle = cycle * n // math.gcd(cycle, n)
    return used, step, min(cycle // step, MAX_ANIM_FRAMES)


def anim_override(used, tick):
    """tile_override para el instante `tick`: el fotograma de cada animación en ese momento
    (índice (tick / periodo) % nº de fotogramas, como QueueAnimTiles_*(timer / P))."""
    def f(idx):
        for a in used:
            if a['dest'] <= idx < a['dest'] + a['count']:
                fr = a['tiles'][(tick // a['period']) % len(a['tiles'])]
                k = idx - a['dest']
                if fr is None or k >= len(fr):
                    return [[0] * 8 for _ in range(8)]
                return fr[k]
        return None
    return f


# ---------------------------------------------------------------------------------------------
# Puertas (src/field_door.c)
# ---------------------------------------------------------------------------------------------

def metatile_labels(pe):
    text = open(os.path.join(pe, 'include', 'constants', 'metatile_labels.h')).read()
    return {m.group(1): int(m.group(2), 0) for m in re.finditer(r'#define (METATILE_\w+)\s+(0x[0-9A-Fa-f]+|\d+)', text)}


def door_table(pe):
    """sDoorAnimGraphicsTable: [{label, sound, size, png, palettes}]."""
    text = open(os.path.join(pe, 'src', 'field_door.c')).read()
    tiles = {m.group(1): m.group(2).replace('.4bpp', '.png') for m in
             re.finditer(r'static const u8 (sDoorAnimTiles_\w+)\[\]\s*=\s*INC(?:GFX|BIN)_U8\("([^"]+)"', text)}
    pals = {m.group(1): [int(v) for v in m.group(2).split(',') if v.strip()] for m in
            re.finditer(r'static const u8 (sDoorAnimPalettes_\w+)\[\]\s*=\s*\{([^}]*)\}', text)}
    table = text[text.index('sDoorAnimGraphicsTable'):]
    table = table[:table.index('};')]
    out = []
    for m in re.finditer(r'\{(METATILE_\w+),\s*(DOOR_SOUND_\w+),\s*(\d+),\s*(\w+),\s*(\w+)\}', table):
        if m.group(4) in tiles and m.group(5) in pals:
            out.append({'label': m.group(1), 'sound': m.group(2), 'size': int(m.group(3)),
                        'png': tiles[m.group(4)], 'palettes': pals[m.group(5)]})
    return out


def render_door(pair, pe, door):
    """Hoja de la puerta para RpgWarp.door_frames: 16x32 por fotograma, en vertical. Fotograma 0
    vacío (sDoorOpenAnimFrames {4, -1}: se ve el metatile del mapa) y los 3 de la animación
    (los tiles de la puerta en la capa de abajo, con su paleta; el color 0 deja ver el fondo)."""
    tiles = tiles_from_png(os.path.join(pe, door['png']))
    frames = len(tiles) // 8
    rows = [[TRANSPARENT] * 16 for _ in range(32)]
    for f in range(frames):
        img = [[pair.backdrop()] * 16 for _ in range(32)]
        for k in range(8):
            t = tiles[f * 8 + k]
            pal = pair.pal(door['palettes'][k])
            ox, oy = (k % 2) * 8, (k // 2) * 8
            for y in range(8):
                for x in range(8):
                    c = t[y][x]
                    if c:
                        img[oy + y][ox + x] = pal[c] + (255,)
        rows += img
    return rows


# ---------------------------------------------------------------------------------------------
# Estadísticas de colisión / elevación por metatile (data/layouts)
# ---------------------------------------------------------------------------------------------

def load_layouts(pe):
    return json.load(open(os.path.join(pe, 'data', 'layouts', 'layouts.json')))['layouts']


def find_layout(pe, key):
    for l in load_layouts(pe):
        if key in (l.get('id'), l.get('name'), l.get('name', '').replace('_Layout', '')):
            return l
    raise KeyError('No hay layout «%s» en data/layouts/layouts.json' % key)


def layout_pair_names(layout):
    return snake(layout['primary_tileset']), snake(layout['secondary_tileset'])


def read_blocks(pe, rel):
    return read_u16s(os.path.join(pe, rel))


def usage_stats(pe, primary, secondary):
    """Colisión y elevación más usadas de cada metatile en los mapas de Esmeralda: los primarios en
    todos los layouts con ese primario; los secundarios, en los de ese secundario."""
    col, ele = {}, {}
    for l in load_layouts(pe):
        if 'primary_tileset' not in l:
            continue
        p, s = layout_pair_names(l)
        if p != primary:
            continue
        try:
            blocks = read_blocks(pe, l['blockdata_filepath'])
        except OSError:
            continue
        for b in blocks:
            mid, c, e = block_fields(b)
            if mid >= NUM_METATILES_IN_PRIMARY and s != secondary:
                continue
            col.setdefault(mid, Counter())[c] += 1
            ele.setdefault(mid, Counter())[e] += 1
    return ({k: v.most_common(1)[0][0] for k, v in col.items()},
            {k: v.most_common(1)[0][0] for k, v in ele.items()})


# ---------------------------------------------------------------------------------------------
# Escritura de recursos de Godot (texto .tres / .tscn)
# ---------------------------------------------------------------------------------------------

def gd_str(s):
    return '"%s"' % s.replace('\\', '\\\\').replace('"', '\\"')


def tile_map_data(cells):
    """TileMapLayer.tile_map_data: u16 versión (0) y por celda x, y (s16), fuente, atlas x, atlas y,
    alternativa (u16). cells: lista de (x, y, fuente, ax, ay)."""
    raw = bytearray(struct.pack('<H', 0))
    for x, y, s, ax, ay in cells:
        raw += struct.pack('<hhHHHH', x, y, s, ax, ay, 0)
    return 'PackedByteArray("%s")' % base64.b64encode(bytes(raw)).decode()


class Tscn:
    """Escritor mínimo de .tscn / .tres (formato 3 de Godot 4) sin UIDs (cada proyecto los pone)."""

    def __init__(self):
        self.ext, self.subs, self.nodes = [], [], []

    def ext_res(self, kind, path):
        for k, p, i in self.ext:
            if p == path:
                return 'ExtResource("%s")' % i
        i = '%d_r' % (len(self.ext) + 1)
        self.ext.append((kind, path, i))
        return 'ExtResource("%s")' % i

    def sub_res(self, kind, props):
        i = '%s_%d' % (kind, len(self.subs) + 1)
        self.subs.append((kind, i, props))
        return 'SubResource("%s")' % i

    def node(self, name, kind, parent=None, props=None):
        self.nodes.append((name, kind, parent, props or []))

    @staticmethod
    def _props(props):
        return ''.join('%s = %s\n' % (k, v) for k, v in props)

    def text_scene(self):
        out = '[gd_scene format=3]\n\n'
        out += ''.join('[ext_resource type="%s" path="%s" id="%s"]\n' % e for e in self.ext)
        for kind, i, props in self.subs:
            out += '\n[sub_resource type="%s" id="%s"]\n' % (kind, i) + self._props(props)
        for name, kind, parent, props in self.nodes:
            head = '[node name="%s" type="%s"%s]' % (name, kind, '' if parent is None else ' parent="%s"' % parent)
            out += '\n' + head + '\n' + self._props(props)
        return out

    def text_resource(self, kind, props):
        out = '[gd_resource type="%s" format=3]\n\n' % kind
        out += ''.join('[ext_resource type="%s" path="%s" id="%s"]\n' % e for e in self.ext)
        for k, i, p in self.subs:
            out += '\n[sub_resource type="%s" id="%s"]\n' % (k, i) + self._props(p)
        return out + '\n[resource]\n' + self._props(props)


# ---------------------------------------------------------------------------------------------
# Conversión de un par de tilesets
# ---------------------------------------------------------------------------------------------

CUSTOM_DATA = ['behavior', 'metatile', 'layer_type', 'collision', 'elevation']


def convert_tileset(pe, primary, secondary, project=TEMPLATE, name=None, verbose=True):
    """Convierte el par y escribe PNG, manifiesto y TileSet en `project`. Devuelve el manifiesto."""
    name = name or ('%s_%s' % (primary, secondary) if secondary else primary)
    pair = Pair(pe, primary, secondary)
    ids = pair.metatile_ids()
    rows_n = (max(ids) // COLS) + 1
    W, H = COLS * 16, rows_n * 16
    bottom = [[TRANSPARENT] * W for _ in range(H)]
    top = [[TRANSPARENT] * W for _ in range(H)]
    anims, skipped = pair_anims(pe, pair)
    collision, elevation = usage_stats(pe, primary, secondary)
    res_dir = 'res://graphics/tilesets/pokeemerald/%s' % name
    out_dir = os.path.join(project, 'graphics', 'tilesets', 'pokeemerald', name)
    os.makedirs(os.path.join(out_dir, 'doors'), exist_ok=True)

    meta = {}
    anim_bottom_rows, anim_top_rows = [], []    # [(mid, [fotogramas 16x16])]
    anim_info = {}
    for mid in ids:
        entries, attr = pair.metatile(mid)
        layer_type = (attr >> 12) & 0xF
        b, t = render_metatile(pair, mid)
        ax, ay = mid % COLS, mid // COLS
        for y in range(16):
            bottom[ay * 16 + y][ax * 16:ax * 16 + 16] = b[y]
            top[ay * 16 + y][ax * 16:ax * 16 + 16] = t[y]
        m = {'behavior': attr & 0xFF, 'layer_type': layer_type,
             'bottom': [SRC_BOTTOM, ax, ay], 'top': None if is_empty(t) else [SRC_TOP, ax, ay],
             'collision': collision.get(mid), 'elevation': elevation.get(mid)}
        # Animación: los tiles de cada capa (en las NORMAL, también el 0x3014 de BG3)
        for layer, rows_list, src in ((0, anim_bottom_rows, SRC_ANIM_BOTTOM), (1, anim_top_rows, SRC_ANIM_TOP)):
            tids = [entry_fields(e)[0] for e in entries[layer * 4:layer * 4 + 4]]
            if layer == 0 and layer_type == METATILE_LAYER_TYPE_NORMAL:
                tids.append(entry_fields(NORMAL_BG3_ENTRY)[0])
            used, step, n = anim_frames_for(anims, tids)
            if not used or n < 2 or (layer == 1 and m['top'] is None):
                continue
            frames = [render_metatile(pair, mid, anim_override(used, i * step))[layer] for i in range(n)]
            if all(f == frames[0] for f in frames):
                continue
            row = len(rows_list)
            rows_list.append((mid, frames))
            m['bottom' if layer == 0 else 'top'] = [src, 0, row]
            anim_info['%d:%d' % (mid, layer)] = {'frames': n, 'duration': step / TICKS_PER_SECOND,
                                                 'anims': [a['name'] for a in used]}
        meta[mid] = m
    write_png_rgba(os.path.join(out_dir, 'bottom.png'), W, H, bottom)
    write_png_rgba(os.path.join(out_dir, 'top.png'), W, H, top)
    for fname, rows_list in (('anim_bottom.png', anim_bottom_rows), ('anim_top.png', anim_top_rows)):
        aw = max([len(f) for _, f in rows_list] + [1]) * 16
        img = [[TRANSPARENT] * aw for _ in range(max(1, len(rows_list)) * 16)]
        for r, (_, frames) in enumerate(rows_list):
            for i, fr in enumerate(frames):
                for y in range(16):
                    img[r * 16 + y][i * 16:i * 16 + 16] = fr[y]
        write_png_rgba(os.path.join(out_dir, fname), aw, len(img), img)

    # Puertas de este par (las etiquetas METATILE_<Tileset>_* de sus dos tilesets)
    labels = metatile_labels(pe)
    doors = {}
    prefixes = {camel(primary): False, camel(secondary) if secondary else None: True}
    for d in door_table(pe):
        mid = labels.get(d['label'])
        prefix = d['label'][len('METATILE_'):].split('_')[0]
        if mid is None or prefix not in prefixes or mid not in meta:
            continue
        if (mid >= NUM_METATILES_IN_PRIMARY) != prefixes[prefix]:
            continue
        if d['size'] != 1:
            continue   # las puertas de 2 metatiles de ancho no están soportadas
        rows = render_door(pair, pe, d)
        fname = 'door_%03x.png' % mid
        write_png_rgba(os.path.join(out_dir, 'doors', fname), 16, len(rows), rows)
        doors[mid] = {'png': res_dir + '/doors/' + fname, 'label': d['label'],
                      'sound': 'sliding' if d['sound'] == 'DOOR_SOUND_SLIDING' else 'normal', 'size': [16, 32]}

    tres_path = 'res://data/tilesets/pokeemerald_%s.tres' % name
    manifest = {
        'name': name, 'primary': primary, 'secondary': secondary, 'res_dir': res_dir, 'tileset': tres_path,
        'cols': COLS, 'sources': {'bottom': SRC_BOTTOM, 'top': SRC_TOP, 'anim_bottom': SRC_ANIM_BOTTOM, 'anim_top': SRC_ANIM_TOP},
        'backdrop': list(pair.backdrop()[:3]),
        'metatiles': {str(k): v for k, v in meta.items()},
        'anims': anim_info, 'doors': {str(k): v for k, v in doors.items()},
        'skipped_anims': [s for s in skipped if not s.startswith('BlendAnimPalette')],
    }
    json.dump(manifest, open(os.path.join(out_dir, 'tileset.json'), 'w'), indent=0, sort_keys=True)
    write_tileset_tres(manifest, anim_bottom_rows, anim_top_rows, os.path.join(project, tres_path[len('res://'):]))
    if verbose:
        print('%s: %d metatiles (%d animados abajo, %d arriba), %d puertas -> %s, %s' % (
            name, len(meta), len(anim_bottom_rows), len(anim_top_rows), len(doors), out_dir, tres_path))
    return manifest


def write_tileset_tres(manifest, anim_bottom_rows, anim_top_rows, path):
    w = Tscn()
    res = manifest['res_dir']
    tex = {s: w.ext_res('Texture2D', '%s/%s.png' % (res, n)) for s, n in
           ((SRC_BOTTOM, 'bottom'), (SRC_TOP, 'top'), (SRC_ANIM_BOTTOM, 'anim_bottom'), (SRC_ANIM_TOP, 'anim_top'))}
    meta = manifest['metatiles']
    per_src = {s: [] for s in tex}
    for k in sorted(meta, key=int):
        m = meta[k]
        mid = int(k)
        for layer in ('bottom', 'top'):
            place = m[layer]
            if place is None:
                continue
            s, ax, ay = place
            props = per_src[s]
            key = '%d:%d' % (ax, ay)
            info = manifest['anims'].get('%d:%d' % (mid, 0 if layer == 'bottom' else 1))
            if info:
                for i in range(info['frames']):
                    props.append(('%s/animation_frame_%d/duration' % (key, i), '%.6g' % info['duration']))
            props.append(('%s/0' % key, '0'))
            data = {'metatile': mid, 'layer_type': m['layer_type']}
            if layer == 'bottom':
                data['behavior'] = m['behavior']
                data['collision'] = m['collision'] if m['collision'] is not None else 0
                data['elevation'] = m['elevation'] if m['elevation'] is not None else ELEVATION_DEFAULT
            for i, n in enumerate(CUSTOM_DATA):
                if data.get(n):
                    props.append(('%s/0/custom_data_%d' % (key, i), str(data[n])))
    src_ids = {}
    for s in sorted(tex):
        src_ids[s] = w.sub_res('TileSetAtlasSource', [('texture', tex[s])] + per_src[s])
    props = []
    for i, n in enumerate(CUSTOM_DATA):
        props += [('custom_data_layer_%d/name' % i, gd_str(n)), ('custom_data_layer_%d/type' % i, '2')]
    props += [('sources/%d' % s, src_ids[s]) for s in sorted(src_ids)]
    os.makedirs(os.path.dirname(path), exist_ok=True)
    open(path, 'w').write(w.text_resource('TileSet', props))


def load_or_convert(pe, primary, secondary, project, name=None, force=False):
    name = name or ('%s_%s' % (primary, secondary) if secondary else primary)
    mpath = os.path.join(project, 'graphics', 'tilesets', 'pokeemerald', name, 'tileset.json')
    if os.path.isfile(mpath) and not force:
        return json.load(open(mpath))
    return convert_tileset(pe, primary, secondary, project, name)


# ---------------------------------------------------------------------------------------------
# Mapas: de una rejilla de bloques (map.bin) a capas de Nova
# ---------------------------------------------------------------------------------------------

def cells_for_blocks(manifest, width, height, blocks, origin=(0, 0)):
    """Celdas de Bottom / Middle / Top para una rejilla de bloques (como DrawMetatile):
       NORMAL  -> abajo en Middle (BG2), arriba en Top (BG1)
       COVERED -> abajo en Bottom (BG3), arriba en Middle (BG2)
       SPLIT   -> abajo en Bottom (BG3), arriba en Top (BG1)"""
    layers = {n: [] for n in LAYERS}
    meta = manifest['metatiles']
    for y in range(height):
        for x in range(width):
            mid = block_fields(blocks[y * width + x])[0]
            m = meta.get(str(mid))
            if m is None:
                continue
            lt = m['layer_type']
            lo, hi = {METATILE_LAYER_TYPE_COVERED: ('Bottom', 'Middle'),
                      METATILE_LAYER_TYPE_SPLIT: ('Bottom', 'Top')}.get(lt, ('Middle', 'Top'))
            cx, cy = origin[0] + x, origin[1] + y
            layers[lo].append((cx, cy) + tuple(m['bottom']))
            if m['top'] is not None:
                layers[hi].append((cx, cy) + tuple(m['top']))
    return layers


def permission_cells(width, height, blocks):
    """Permissions: columna 0 pasable / 1 bloqueado, fila = elevación (como collisions.png de Porymap)."""
    out = []
    for y in range(height):
        for x in range(width):
            _, c, e = block_fields(blocks[y * width + x])
            out.append((x, y, 0, 1 if c else 0, e))
    return out


def border_cells(manifest, width, height, border, margin, skip=()):
    """Celdas del borde (border.bin, 2x2) alrededor del mapa, con el patrón de GetBorderBlockAt
    (bloque (x & 1) + 2 * (y & 1)). `skip`: lados sin borde ('north', 'south', 'west', 'east')."""
    layers = {n: [] for n in LAYERS}
    for y in range(-margin, height + margin):
        for x in range(-margin, width + margin):
            if 0 <= x < width and 0 <= y < height:
                continue
            if ('north' in skip and y < 0) or ('south' in skip and y >= height) or \
                    ('west' in skip and x < 0) or ('east' in skip and x >= width):
                continue
            b = border[(x & 1) + 2 * (y & 1)]
            part = cells_for_blocks(manifest, 1, 1, [b], (x, y))
            for n in LAYERS:
                layers[n] += part[n]
    return layers


def add_player(w, root_parent, tile):
    props = [('position', 'Vector2(%d, %d)' % (tile[0] * 16, tile[1] * 16)),
             ('script', w.ext_res('Script', 'res://addons/nova_rpg/player_avatar.gd'))]
    for k in ('graphics_mach_bike', 'graphics_acro_bike', 'graphics_surfing', 'graphics_field_move', 'graphics'):
        props.append((k, w.ext_res('Resource', PLAYER_RES[k])))
    props.append(('movement_type', '11'))   # MOVEMENT_TYPE_PLAYER
    w.node('Player', 'Node2D', root_parent, props)


def map_scene(manifest, width, height, blocks, border=None, root_name='EmeraldMap',
              script='res://addons/nova_rpg/rpg_map.gd', root_props=None, margin=8, border_skip=(),
              player_tile=None, w=None):
    """Escena de mapa de Nova (Tscn) con las capas, los permisos y el borde. Devuelve el escritor
    para que se le añadan objetos (nodos bajo «Objects» y «Warps»). `w`: un escritor con recursos
    ya declarados (los de `root_props`)."""
    w = w or Tscn()
    ts = w.ext_res('TileSet', manifest['tileset'])
    perm = w.ext_res('TileSet', 'res://data/tilesets/permissions.tres')
    props = [('script', w.ext_res('Script', script)), ('map_size', 'Vector2i(%d, %d)' % (width, height))]
    w.node(root_name, 'Node2D', None, props + list(root_props or []))
    layers = cells_for_blocks(manifest, width, height, blocks)
    for n in LAYERS:
        p = [('tile_set', ts)]
        if layers[n]:
            p.insert(0, ('tile_map_data', tile_map_data(layers[n])))
        w.node(n, 'TileMapLayer', '.', p)
    w.node('Permissions', 'TileMapLayer', '.', [('modulate', 'Color(1, 1, 1, 0.5)'),
                                                ('tile_map_data', tile_map_data(permission_cells(width, height, blocks))),
                                                ('tile_set', perm)])
    if border and margin > 0:
        # Fuera de las capas del mapa (RpgMap solo toma las TileMapLayer hijas directas): no cuenta
        # para la colisión ni viaja con el mapa cuando otro lo muestra como conexión.
        w.node('Border', 'Node2D', '.', [])
        bl = border_cells(manifest, width, height, border, margin, border_skip)
        for n, prio in zip(LAYERS, (3, 2, 1)):
            if bl[n]:
                w.node(n, 'TileMapLayer', 'Border', [('z_index', str((4 - prio) * 1000)),
                                                     ('tile_map_data', tile_map_data(bl[n])), ('tile_set', ts)])
    w.node('Objects', 'Node2D', '.', [])
    if player_tile is not None:
        add_player(w, 'Objects', player_tile)
    w.node('Warps', 'Node2D', '.', [])
    return w


def write_text(project, res_path, text):
    path = os.path.join(project, res_path[len('res://'):])
    os.makedirs(os.path.dirname(path), exist_ok=True)
    open(path, 'w').write(text)
    return path


def escribir_escena_nueva(project, res_path, text):
    """Escribe una escena solo si no existe (decisión 6 del editor de mapas: las escenas que ya
    existen se editan a mano en Nova y ninguna herramienta las reescribe). Devuelve la ruta en
    disco o None (e imprime «ya existe, no se reescribe») si ya estaba."""
    path = os.path.join(project, res_path[len('res://'):])
    if os.path.exists(path):
        print('%s ya existe, no se reescribe' % path)
        return None
    os.makedirs(os.path.dirname(path), exist_ok=True)
    tmp = path + '.tmp'
    with open(tmp, 'w') as f:
        f.write(text)
    os.replace(tmp, path)
    return path


def convert_layout(pe, key, project=TEMPLATE, scene=None, script='res://addons/nova_rpg/rpg_map.gd',
                   player=True, margin=8, name=None, verbose=True):
    layout = find_layout(pe, key)
    primary, secondary = layout_pair_names(layout)
    manifest = load_or_convert(pe, primary, secondary, project, name)
    w, h = layout['width'], layout['height']
    blocks = read_blocks(pe, layout['blockdata_filepath'])
    border = read_blocks(pe, layout['border_filepath'])
    lname = snake(layout['name'].replace('_Layout', '')).replace('__', '_')
    scene = scene or 'res://scenes/maps/emerald_%s.tscn' % lname
    indoor = primary == 'building'
    props = [('environment', '"indoor"')] if indoor else []
    writer = map_scene(manifest, w, h, blocks, border, camel(lname), script, props, margin,
                       player_tile=(w // 2, h // 2) if player else None)
    path = escribir_escena_nueva(project, scene, writer.text_scene())
    if verbose and path:
        print('%s (%dx%d, %s + %s) -> %s' % (layout['id'], w, h, primary, secondary, path))
    return layout, manifest, writer, scene


# --- Mapas con eventos (data/maps/<Mapa>/map.json) -------------------------------------------

def map_scene_path(map_const):
    """MAP_PETALBURG_CITY -> res://scenes/maps/emerald_petalburg_city.tscn (por convención)."""
    return 'res://scenes/maps/emerald_%s.tscn' % map_const.replace('MAP_', '').lower()


def warp_kind(behavior):
    """Tipo de RpgWarp según el comportamiento del metatile (field_control_avatar.c)."""
    if behavior in (0x60, 0x69):           # MB_NON_ANIMATED_DOOR, MB_ANIMATED_DOOR
        return 'DOOR', 2, 1                # entra hacia el norte, sale al sur
    arrows = {0x62: 4, 0x63: 3, 0x64: 2, 0x65: 1}   # MB_EAST/WEST/NORTH/SOUTH_ARROW_WARP
    if behavior in arrows:
        d = arrows[behavior]
        return 'ARROW', d, {1: 2, 2: 1, 3: 4, 4: 3}[d]
    return 'STEP', 0, 1


KIND_VALUES = {'DOOR': 0, 'ARROW': 1, 'STEP': 2, 'NONE': 3}
CONNECTION_DIRS = {'up': 2, 'down': 1, 'left': 3, 'right': 4}   # RpgMapConnection.Direction (SOUTH = 1...)


def convert_map(pe, map_name, project=TEMPLATE, scene=None, script='res://addons/nova_rpg/rpg_map.gd',
                player=True, margin=8, verbose=True):
    data = json.load(open(os.path.join(pe, 'data', 'maps', map_name, 'map.json')))
    layout = find_layout(pe, data['layout'])
    scene = scene or map_scene_path(data['id'])
    primary, secondary = layout_pair_names(layout)
    manifest = load_or_convert(pe, primary, secondary, project)
    width, height = layout['width'], layout['height']
    blocks = read_blocks(pe, layout['blockdata_filepath'])
    border = read_blocks(pe, layout['border_filepath'])
    props = [('map_name', gd_str(data.get('name', map_name)))]
    if primary == 'building':
        props.append(('environment', '"indoor"'))
    conns = data.get('connections') or []
    skip = set()
    conn_subs = []
    for c in conns:
        d = c.get('direction')
        if d not in CONNECTION_DIRS:
            continue
        skip.add({'up': 'north', 'down': 'south', 'left': 'west', 'right': 'east'}[d])
        conn_subs.append((CONNECTION_DIRS[d], map_scene_path(c['map']), int(c.get('offset', 0))))
    w = map_scene(manifest, width, height, blocks, border, camel(map_name), script, props, margin, skip,
                  player_tile=(width // 2, height // 2) if player else None)
    if conn_subs:
        cs = w.ext_res('Script', 'res://addons/nova_rpg/rpg_map_connection.gd')
        refs = [w.sub_res('Resource', [('script', cs), ('direction', str(d)), ('map', gd_str(m)), ('offset', str(o))])
                for d, m, o in conn_subs]
        w.nodes[0][3].append(('connections', 'Array[%s]([%s])' % (cs, ', '.join(refs))))
    meta = manifest['metatiles']
    wscript = w.ext_res('Script', 'res://addons/nova_rpg/rpg_warp.gd')
    for i, wp in enumerate(data.get('warp_events') or []):
        x, y = int(wp['x']), int(wp['y'])
        mid = block_fields(blocks[y * width + x])[0] if 0 <= x < width and 0 <= y < height else 0
        beh = meta.get(str(mid), {}).get('behavior', 0)
        kind, enter, exit_dir = warp_kind(beh)
        p = [('position', 'Vector2(%d, %d)' % (x * 16, y * 16)), ('script', wscript), ('id', '&"warp_%d"' % i),
             ('kind', str(KIND_VALUES[kind])), ('target_map', gd_str(map_scene_path(wp['dest_map']))),
             ('target_warp', '&"warp_%s"' % wp['dest_warp_id']), ('enter_direction', str(enter)),
             ('exit_direction', str(exit_dir))]
        door = manifest['doors'].get(str(mid))
        if kind == 'DOOR' and door:
            p += [('door_frames', w.ext_res('Texture2D', door['png'])), ('door_size', 'Vector2i(16, 32)')]
            if door['sound'] == 'sliding':
                p.append(('sound_open', w.ext_res('AudioStream', 'res://audio/sfx/field/door_auto.ogg')))
            else:
                p += [('sound_open', w.ext_res('AudioStream', 'res://audio/sfx/field/door_open.ogg')),
                      ('sound_close', w.ext_res('AudioStream', 'res://audio/sfx/field/door_close.ogg'))]
        w.node('Warp_%d' % i, 'Node2D', 'Warps', p)
    oscript = w.ext_res('Script', 'res://addons/nova_rpg/object_event.gd')
    for i, bg in enumerate(data.get('bg_events') or []):
        if bg.get('type') != 'sign':
            continue
        w.node('Cartel_%d' % i, 'Node2D', 'Objects', [
            ('position', 'Vector2(%d, %d)' % (int(bg['x']) * 16, int(bg['y']) * 16)), ('script', oscript),
            ('movement_type', '76'),   # MOVEMENT_TYPE_INVISIBLE
            ('message', gd_str('(%s)' % bg.get('script', '')))])
    path = escribir_escena_nueva(project, scene, w.text_scene())
    if verbose and path:
        print('%s (%s, %dx%d): %d warps, %d conexiones -> %s' % (map_name, layout['id'], width, height,
              len(data.get('warp_events') or []), len(conn_subs), path))
    return path


# ---------------------------------------------------------------------------------------------
# CLI
# ---------------------------------------------------------------------------------------------

def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split('\n\n')[0],
                                 formatter_class=argparse.RawDescriptionHelpFormatter, epilog=__doc__)
    sub = ap.add_subparsers(dest='modo', required=True)
    t = sub.add_parser('tileset', help='convierte un par primario + secundario')
    t.add_argument('pokeemerald')
    t.add_argument('primario')
    t.add_argument('secundario', nargs='?')
    for name in ('layout', 'mapa'):
        p = sub.add_parser(name, help='convierte un layout (map.bin)' if name == 'layout' else 'convierte un mapa (map.json)')
        p.add_argument('pokeemerald')
        p.add_argument('clave', help='LAYOUT_* o nombre del layout' if name == 'layout' else 'carpeta de data/maps')
        p.add_argument('--escena')
        p.add_argument('--script', default='res://addons/nova_rpg/rpg_map.gd')
        p.add_argument('--sin-jugador', action='store_true')
        p.add_argument('--margen', type=int, default=8)
    l = sub.add_parser('lista', help='lista layouts y su par de tilesets')
    l.add_argument('pokeemerald')
    l.add_argument('filtro', nargs='?', default='')
    for p in (t, sub.choices['layout'], sub.choices['mapa']):
        p.add_argument('--proyecto', default=TEMPLATE)
        p.add_argument('--nombre')
    a = ap.parse_args(argv)
    pe = os.path.abspath(a.pokeemerald)
    if a.modo == 'tileset':
        convert_tileset(pe, a.primario, a.secundario, a.proyecto, a.nombre)
    elif a.modo == 'layout':
        convert_layout(pe, a.clave, a.proyecto, a.escena, a.script, not a.sin_jugador, a.margen, a.nombre)
    elif a.modo == 'mapa':
        convert_map(pe, a.clave, a.proyecto, a.escena, a.script, not a.sin_jugador, a.margen)
    else:
        for l in load_layouts(pe):
            if 'primary_tileset' in l and a.filtro.lower() in (l['id'] + l['name']).lower():
                p, s = layout_pair_names(l)
                print('%-50s %3dx%-3d %s + %s' % (l['id'], l['width'], l['height'], p, s))


if __name__ == '__main__':
    main()
