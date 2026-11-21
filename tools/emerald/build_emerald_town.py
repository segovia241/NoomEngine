#!/usr/bin/env python3
"""Pueblo Esmeralda: un pueblo de prueba de diseño propio hecho con los tiles de pokeemerald
convertidos por tools/emerald/convert_emerald_tileset.py, para probar lo integrado en Nova.
   python3 tools/emerald/build_emerald_town.py [ruta a pokeemerald] [--proyecto RAIZ]

Escribe en la plantilla (o en RAIZ):
  graphics/tilesets/pokeemerald/{general_petalburg,building_pokemon_center,building_shop}/  (convertidos)
  data/tilesets/pokeemerald_*.tres
  scenes/maps/emerald_town.tscn        el pueblo (30x26): Centro Pokémon y tienda con puerta
                                       animada, estanque para Surf, hierba alta con encuentros,
                                       salientes, flores animadas, cartel, PNJ, entrenador y objetos;
                                       conectado al sur de map_test.tscn (RpgMapConnection)
  scenes/maps/emerald_pokecenter.tscn  el Centro Pokémon de Esmeralda (LAYOUT_POKEMON_CENTER_1F) con
                                       la enfermera (special HealPlayerParty)
  scenes/maps/emerald_mart.tscn        la tienda de Esmeralda (LAYOUT_MART) con el dependiente (pokemart)
Los scripts de eventos están en scripts/maps/emerald_town.pks (a mano). La conexión de vuelta
(map_test -> emerald_town, al sur) está en scenes/maps/map_test.tscn (a mano).

El diseño no copia ningún mapa: se compone con «sellos» (rectángulos de bloques con su colisión y
elevación) sacados de Pueblo Escaso (Oldale), Ciudad Petalia (Petalburg) y la Ruta 102."""
import os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import convert_emerald_tileset as cv  # noqa: E402

W, H = 30, 26
GRASS, TALL_GRASS, FLOWER, SIGN = 0x001, 0x00D, 0x004, 0x003
TREE = (0x1D4, 0x1D5, 0x1DC, 0x1DD)          # árbol de 2x2 (Oldale)
PATH = {'c': 0x1D9, 'tl': 0x1D0, 't': 0x1D1, 'tr': 0x1D2, 'l': 0x1D8, 'r': 0x1DA, 'bl': 0x1E0, 'b': 0x1E1, 'br': 0x1E2}
WATER = {'tl': 0x0B0, 't': 0x0B1, 'tr': 0x0B2, 'l': 0x0B8, 'c': 0x0A1, 'r': 0x0BA, 'bank': 0x002}
LEDGE_L, LEDGE, LEDGE_R = 0x0D5, 0x087, 0x0D6  # MB_JUMP_SOUTH (Ruta 102)
ELEV, ELEV_WATER = 3, 1

# Sitios del pueblo (casillas)
PC_AT, PC_DOOR = (4, 6), (5, 9)
MART_AT, MART_DOOR = (19, 6), (20, 9)
HOUSE_AT = (22, 13)
POND = (3, 14, 8, 6)          # x, y, ancho, alto de agua (más la orilla debajo)
GRASS_RECT = (17, 19, 10, 4)  # hierba alta
LEDGE_ROW = (17, 18, 6)       # x, y, largo
ENTRANCE = (12, 4)            # x inicial y ancho del camino que sube a map_test (norte)
MAP_TEST_OFFSET = 21          # x del pueblo respecto a map_test (el camino de la entrada cae en x 33..36)

SCRIPT = 'res://scripts/maps/map_test.gd'
PKS = 'res://scripts/maps/emerald_town.pks'
TOWN = 'res://scenes/maps/emerald_town.tscn'
PC = 'res://scenes/maps/emerald_pokecenter.tscn'
MART = 'res://scenes/maps/emerald_mart.tscn'
NPC_A = 'res://data/characters/pokedestiny_player_ow.tres'
NPC_B = 'res://data/characters/pokedestiny_player_ow_b.tres'
BALL = 'res://data/characters/item_ball.tres'


def block(mid, col=0, elev=ELEV):
    return mid | (col << 10) | (elev << 12)


class Grid:
    def __init__(self, w, h, fill):
        self.w, self.h = w, h
        self.b = [fill] * (w * h)

    def set(self, x, y, v):
        if 0 <= x < self.w and 0 <= y < self.h:
            self.b[y * self.w + x] = v

    def get(self, x, y):
        return self.b[y * self.w + x]

    def stamp(self, pe, layout, rect, at):
        """Copia un rectángulo de bloques (metatile, colisión y elevación) de un layout de pokeemerald."""
        l = cv.find_layout(pe, layout)
        src = cv.read_blocks(pe, l['blockdata_filepath'])
        x0, y0, w, h = rect
        for y in range(h):
            for x in range(w):
                self.set(at[0] + x, at[1] + y, src[(y0 + y) * l['width'] + x0 + x])


def path_rects(g, rects):
    """Camino de tierra clara con sus bordes (los del bloque 1D0..1E2 de Oldale)."""
    cells = set()
    for x0, y0, w, h in rects:
        cells |= {(x, y) for x in range(x0, x0 + w) for y in range(y0, y0 + h)}
    for x, y in cells:
        n, s, e, o = (x, y - 1) in cells or y == 0, (x, y + 1) in cells, (x + 1, y) in cells, (x - 1, y) in cells
        k = ('t' if not n else 'b' if not s else '') + ('l' if not o else 'r' if not e else '')
        g.set(x, y, block(PATH.get(k or 'c', PATH['c'])))


def build_town(pe):
    g = Grid(W, H, block(GRASS))
    # Árboles alrededor (2x2, alternando), con la entrada del norte abierta
    for y in range(H):
        for x in range(W):
            edge = x < 2 or x >= W - 2 or y < 2 or y >= H - 2
            if edge and not (y < 2 and ENTRANCE[0] <= x < ENTRANCE[0] + ENTRANCE[1]):
                g.set(x, y, block(TREE[(x & 1) + 2 * (y & 1)], 1, 0))
    # Caminos: la entrada que baja desde el norte y la calle de los edificios
    path_rects(g, [(ENTRANCE[0], 0, ENTRANCE[1], 13), (3, 10, 22, 3), (ENTRANCE[0], 13, 2, 9)])
    # Edificios (sellos de Pueblo Escaso: Centro Pokémon, tienda y casa)
    g.stamp(pe, 'LAYOUT_OLDALE_TOWN', (5, 13, 4, 4), PC_AT)
    g.stamp(pe, 'LAYOUT_OLDALE_TOWN', (13, 3, 4, 4), MART_AT)
    g.stamp(pe, 'LAYOUT_OLDALE_TOWN', (4, 4, 4, 4), HOUSE_AT)
    # En Oldale la esquina del tejado de la tienda (0x285) lleva un trozo de árbol: la de sin árbol.
    g.set(MART_AT[0] + 3, MART_AT[1], block(0x02B))
    # Estanque (agua de Petalia a elevación 1: se hace Surf) con su orilla
    px, py, pw, ph = POND
    for y in range(ph):
        for x in range(pw):
            k = ('t' if y == 0 else '') + ('l' if x == 0 else 'r' if x == pw - 1 else '')
            g.set(px + x, py + y, block(WATER.get(k or 'c', WATER['t'] if y == 0 else WATER['c']), 0, ELEV_WATER))
    for x in range(pw):
        g.set(px + x, py + ph, block(WATER['bank']))
    # Salientes hacia el sur (Ruta 102) y la hierba alta debajo
    lx, ly, ll = LEDGE_ROW
    for i in range(ll):
        g.set(lx + i, ly, block(LEDGE_L if i == 0 else LEDGE_R if i == ll - 1 else LEDGE, 1, 0))
    gx, gy, gw, gh = GRASS_RECT
    for y in range(gh):
        for x in range(gw):
            g.set(gx + x, gy + y, block(TALL_GRASS))
    # Flores (animadas) y cartel
    for x, y in ((3, 4), (4, 3), (9, 4), (10, 3), (17, 3), (25, 4), (26, 3), (16, 14), (17, 15), (11, 22)):
        g.set(x, y, block(FLOWER))
    g.set(16, 4, block(SIGN, 1))
    return g


def obj(w, name, tile, props):
    w.node(name, 'Node2D', 'Objects', [('position', 'Vector2(%d, %d)' % (tile[0] * 16, tile[1] * 16)),
                                       ('script', w.ext_res('Script', 'res://addons/nova_rpg/object_event.gd'))] + props)


def warp(w, wid, kind, tile, target, target_warp, enter, exit_dir, door=None):
    p = [('position', 'Vector2(%d, %d)' % (tile[0] * 16, tile[1] * 16)),
         ('script', w.ext_res('Script', 'res://addons/nova_rpg/rpg_warp.gd')),
         ('id', '&"%s"' % wid), ('kind', str(cv.KIND_VALUES[kind])), ('target_map', cv.gd_str(target)),
         ('target_warp', '&"%s"' % target_warp), ('enter_direction', str(enter)), ('exit_direction', str(exit_dir))]
    if door:
        p += [('door_frames', w.ext_res('Texture2D', door['png'])), ('door_size', 'Vector2i(16, 32)'),
              ('sound_open', w.ext_res('AudioStream', 'res://audio/sfx/field/door_auto.ogg' if door['sound'] == 'sliding'
                                       else 'res://audio/sfx/field/door_open.ogg'))]
    w.node('Warp_' + wid, 'Node2D', 'Warps', p)


def res(w, kind, path):
    return w.ext_res(kind, path)


def write_town(pe, project, manifest):
    g = build_town(pe)
    border = cv.read_blocks(pe, cv.find_layout(pe, 'LAYOUT_OLDALE_TOWN')['border_filepath'])
    w = cv.Tscn()
    conn_script = w.ext_res('Script', 'res://addons/nova_rpg/rpg_map_connection.gd')
    conn = w.sub_res('Resource', [('script', conn_script), ('direction', '2'),   # NORTH
                                  ('map', cv.gd_str('res://scenes/maps/map_test.tscn')), ('offset', str(-MAP_TEST_OFFSET))])
    props = [('script_file', cv.gd_str(PKS)), ('map_name', cv.gd_str('Pueblo Esmeralda')),
             ('name_icon', res(w, 'Texture2D', 'res://graphics/ui/place_name/icon_city.png')),
             ('music', res(w, 'Resource', 'res://data/music/nuvema_town.tres')),
             ('connections', 'Array[%s]([%s])' % (conn_script, conn)),
             ('encounter_table', res(w, 'Resource', 'res://data/encounters/pueblo_prueba.tres'))]
    cv.map_scene(manifest, W, H, g.b, border, 'EmeraldTown', SCRIPT, props, 8, ('north',), player_tile=(13, 3), w=w)
    pc_door = manifest['doors'][str(0x061)]
    mart_door = manifest['doors'][str(0x041)]
    warp(w, 'pc_door', 'DOOR', PC_DOOR, PC, 'exit', 2, 1, pc_door)
    warp(w, 'mart_door', 'DOOR', MART_DOOR, MART, 'exit', 2, 1, mart_door)
    obj(w, 'Cartel', (16, 4), [('movement_type', '76'),
        ('message', cv.gd_str('PUEBLO ESMERALDA\nHecho con los tiles de Pokémon Esmeralda\nconvertidos por tools/emerald.'))])
    obj(w, 'Vecina', (10, 11), [('graphics', res(w, 'Resource', NPC_B)), ('movement_type', '27'), ('range_x', '2'),
        ('local_id', '1'), ('script_label', '"EmeraldTown_EventScript_Vecina"')])
    obj(w, 'Pescador', (6, 21), [('graphics', res(w, 'Resource', NPC_A)), ('movement_type', '7'),
        ('local_id', '2'), ('script_label', '"EmeraldTown_EventScript_Pescador"')])
    obj(w, 'Entrenadora', (16, 20), [('graphics', res(w, 'Resource', NPC_B)), ('movement_type', '10'),   # FACE_RIGHT
        ('trainer_type', '1'), ('trainer_range', '4'), ('local_id', '3'),
        ('script_label', '"EmeraldTown_EventScript_Entrenadora"')])
    obj(w, 'Vecino', (24, 17), [('graphics', res(w, 'Resource', NPC_A)), ('movement_type', '1'),
        ('local_id', '4'), ('message', cv.gd_str('Esta casa es la mía. Los salientes de ahí al lado\nse saltan hacia abajo, pero no se suben.'))])
    obj(w, 'SuperBall', (25, 21), [('graphics', res(w, 'Resource', BALL)), ('local_id', '5'),
        ('script_label', '"EmeraldTown_EventScript_SuperBall"'), ('event_flag', '"FLAG_EMERALDTOWN_ITEM_SUPERBALL"')])
    obj(w, 'ObjetoOculto', (10, 20), [('local_id', '6'), ('script_label', '"EmeraldTown_EventScript_Oculto"'),
        ('event_flag', '"FLAG_EMERALDTOWN_ITEM_OCULTO"')])
    path = cv.escribir_escena_nueva(project, TOWN, w.text_scene())
    if path:
        print('pueblo ->', path)
    return g


def write_interior(pe, project, layout, scene, name, exits, town_warp, objects, music):
    l = cv.find_layout(pe, layout)
    p, s = cv.layout_pair_names(l)
    manifest = cv.load_or_convert(pe, p, s, project)
    blocks = cv.read_blocks(pe, l['blockdata_filepath'])
    w = cv.Tscn()
    cv.map_scene(manifest, l['width'], l['height'], blocks, None, name, SCRIPT,
                 [('script_file', cv.gd_str(PKS)), ('environment', '"indoor"'), ('post_fx', 'false'),
                  ('map_name', cv.gd_str('Pueblo Esmeralda')), ('show_map_name', 'false'),
                  ('music', res(w, 'Resource', music))], 0, player_tile=exits[0], w=w)
    # Fondo negro alrededor (como el Centro Pokémon de la plantilla)
    w.nodes.insert(1, ('Void', 'ColorRect', '.', [('z_index', '-1'), ('offset_left', '-400.0'), ('offset_top', '-400.0'),
                                                  ('offset_right', '%d.0' % (l['width'] * 16 + 400)),
                                                  ('offset_bottom', '%d.0' % (l['height'] * 16 + 400)),
                                                  ('color', 'Color(0, 0, 0, 1)')]))
    for i, t in enumerate(exits):
        warp(w, 'exit' if i == 0 else 'exit_%d' % (i + 1), 'ARROW', t, TOWN, town_warp, 1, 2)
    for o in objects:
        obj(w, o[0], o[1], [(k, res(w, 'Resource', v[4:]) if isinstance(v, str) and v.startswith('res:res://') else v)
                            for k, v in o[2]])
    path = cv.escribir_escena_nueva(project, scene, w.text_scene())
    if path:
        print(layout, '->', path)


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    pe = os.path.abspath(args[0]) if args else cv.find_pokeemerald()
    project = cv.TEMPLATE
    if '--proyecto' in sys.argv:
        project = sys.argv[sys.argv.index('--proyecto') + 1]
        args = [a for a in args if a != project]
    manifest = cv.convert_tileset(pe, 'general', 'petalburg', project)
    cv.convert_tileset(pe, 'building', 'pokemon_center', project)
    cv.convert_tileset(pe, 'building', 'shop', project)
    write_town(pe, project, manifest)
    music = 'res://data/music/pokemon_center.tres'
    write_interior(pe, project, 'LAYOUT_POKEMON_CENTER_1F', PC, 'EmeraldPokemonCenter', [(7, 8), (6, 8)], 'pc_door', [
        ('Enfermera', (7, 2), [('graphics', 'res:' + NPC_B), ('local_id', '1'), ('script_label', '"EmeraldTown_EventScript_Enfermera"')]),
        ('Caballero', (4, 4), [('graphics', 'res:' + NPC_A), ('movement_type', '8'), ('local_id', '2'),
                               ('message', cv.gd_str('Este Centro Pokémon es el de Esmeralda, convertido\ntal cual desde LAYOUT_POKEMON_CENTER_1F.'))]),
    ], music)
    write_interior(pe, project, 'LAYOUT_MART', MART, 'EmeraldMart', [(3, 7), (4, 7)], 'mart_door', [
        ('Dependiente', (1, 3), [('graphics', 'res:' + NPC_A), ('movement_type', '10'), ('local_id', '1'),
                                 ('script_label', '"EmeraldTown_EventScript_Dependiente"')]),
    ], music)


if __name__ == '__main__':
    main()
