#!/usr/bin/env python3
"""Pruebas del convertidor de pokeemerald (tools/emerald/convert_emerald_tileset.py). Convierten
general + petalburg en una carpeta temporal y comparan con los datos de pokeemerald leídos aparte
(tiles.png indexado + .pal + metatiles.bin), sin pasar por las funciones del convertidor.
   python3 tools/emerald/test_convert_emerald_tileset.py [ruta a pokeemerald]
(la ruta también puede ir en POKEEMERALD; si no, se busca una carpeta pokeemerald al lado). Sale con 0 si todo pasa."""
import base64, json, os, re, struct, sys, tempfile, unittest

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import convert_emerald_tileset as cv  # noqa: E402
from pngio import read_png  # noqa: E402

PE = cv.find_pokeemerald()
TMP = tempfile.mkdtemp(prefix='nova_emerald_')
MB_TALL_GRASS, MB_POND_WATER, MB_ANIMATED_DOOR, MB_JUMP_SOUTH = 2, 16, 105, 59
M = {}


def setUpModule():
    M['manifest'] = cv.convert_tileset(PE, 'general', 'petalburg', TMP, verbose=False)
    d = os.path.join(TMP, 'graphics', 'tilesets', 'pokeemerald', 'general_petalburg')
    M['bottom'] = read_png(os.path.join(d, 'bottom.png'))
    M['top'] = read_png(os.path.join(d, 'top.png'))
    M['anim_bottom'] = read_png(os.path.join(d, 'anim_bottom.png'))
    M['anim_top'] = read_png(os.path.join(d, 'anim_top.png'))


def raw_tileset(kind, name):
    """Lectura independiente: índices de tiles.png, paletas JASC y entradas de metatiles.bin."""
    d = os.path.join(PE, 'data', 'tilesets', kind, name)
    png = read_png(os.path.join(d, 'tiles.png'))
    pals = []
    for i in range(16):
        lines = open(os.path.join(d, 'palettes', '%02d.pal' % i)).read().split('\n')
        pals.append([tuple(int(v) for v in l.split()) for l in lines[3:19]])
    data = open(os.path.join(d, 'metatiles.bin'), 'rb').read()
    mts = [struct.unpack('<8H', data[i:i + 16]) for i in range(0, len(data), 16)]
    return png, pals, mts


def raw_pixel(png, tile, x, y):
    per_row = png.w // 8
    return png.rows[(tile // per_row) * 8 + y][(tile % per_row) * 8 + x]


class TestColores(unittest.TestCase):
    def test_pixeles_frente_a_pokeemerald(self):
        """Píxeles de la capa de arriba de metatiles primarios: color de la paleta del .pal."""
        png, pals, mts = raw_tileset('primary', 'general')
        top = M['top']
        checked = 0
        for mid in range(0, 512, 7):
            e = mts[mid][4]                   # capa de arriba, tile de arriba a la izquierda
            tile, hf, vf, pal = e & 0x3FF, (e >> 10) & 1, (e >> 11) & 1, e >> 12
            if tile >= 512 or pal >= 6:
                continue
            for (x, y) in ((0, 0), (3, 5), (7, 7)):
                c = raw_pixel(png, tile, 7 - x if hf else x, 7 - y if vf else y)
                got = top.rows[(mid // 8) * 16 + y][(mid % 8) * 16 + x]
                if c == 0:
                    # Transparente arriba, salvo que otra entrada lo tape (no: es su cuadrante)
                    self.assertEqual(got[3], 0, 'metatile %#x (%d,%d) debería ser transparente' % (mid, x, y))
                else:
                    self.assertEqual(got, pals[pal][c] + (255,), 'metatile %#x (%d,%d)' % (mid, x, y))
                    checked += 1
        self.assertGreater(checked, 20)

    def test_volteo(self):
        """Un metatile con volteo horizontal: su cuadrante es el tile reflejado."""
        png, pals, mts = raw_tileset('primary', 'general')
        found = 0
        for mid in range(512):
            for k in range(4, 8):
                e = mts[mid][k]
                tile, hf, vf, pal = e & 0x3FF, (e >> 10) & 1, (e >> 11) & 1, e >> 12
                if not hf or tile >= 512 or pal >= 6:
                    continue
                ox, oy = ((k - 4) % 2) * 8, ((k - 4) // 2) * 8
                for y in range(8):
                    for x in range(8):
                        c = raw_pixel(png, tile, 7 - x, 7 - y if vf else y)
                        got = M['top'].rows[(mid // 8) * 16 + oy + y][(mid % 8) * 16 + ox + x]
                        if c:
                            self.assertEqual(got, pals[pal][c] + (255,), 'volteo en %#x' % mid)
                found += 1
                break
            if found >= 5:
                break
        self.assertEqual(found, 5, 'hay metatiles con volteo H en general')

    def test_capa_de_abajo_opaca_y_fondo(self):
        b = M['bottom']
        for y in range(0, 512 // 8 * 16, 5):
            for x in range(0, 128, 3):
                self.assertEqual(b.rows[y][x][3], 255)
        self.assertEqual(tuple(M['manifest']['backdrop']), raw_tileset('primary', 'general')[1][0][0])

    def test_secundario_usa_paletas_6_a_12(self):
        """Un metatile secundario (512+) con paleta >= 6 toma el color del .pal del secundario."""
        png, pals, mts = raw_tileset('secondary', 'petalburg')
        for i, m in enumerate(mts):
            e = m[0]
            tile, hf, vf, pal = e & 0x3FF, (e >> 10) & 1, (e >> 11) & 1, e >> 12
            if tile >= 512 and pal >= 6:
                c = raw_pixel(png, tile - 512, 7 if hf else 0, 7 if vf else 0)
                if not c:
                    continue
                mid = 512 + i
                got = M['bottom'].rows[(mid // 8) * 16][(mid % 8) * 16]
                lt = M['manifest']['metatiles'][str(mid)]
                if lt['bottom'][0] != cv.SRC_BOTTOM:
                    continue
                self.assertEqual(got, pals[pal][c] + (255,))
                return
        self.fail('no se encontró un metatile secundario con paleta propia')


class TestDatos(unittest.TestCase):
    def test_comportamientos(self):
        m = M['manifest']['metatiles']
        self.assertEqual(m[str(0x00D)]['behavior'], MB_TALL_GRASS)       # METATILE_General_TallGrass
        self.assertEqual(m[str(0x0A1)]['behavior'], MB_POND_WATER)       # METATILE_General_ReflectiveWater
        self.assertEqual(m[str(0x061)]['behavior'], MB_ANIMATED_DOOR)    # METATILE_General_Door_PokeCenter
        self.assertEqual(m[str(0x087)]['behavior'], MB_JUMP_SOUTH)
        self.assertEqual(m[str(0x001)]['behavior'], 0)

    def test_colision_y_elevacion_sugeridas(self):
        m = M['manifest']['metatiles']
        self.assertEqual(m[str(0x1D4)]['collision'], 1)   # árbol
        self.assertEqual(m[str(0x001)]['collision'], 0)   # hierba
        self.assertEqual(m[str(0x0A1)]['elevation'], 1)   # agua: elevación de Surf
        self.assertEqual(m[str(0x001)]['elevation'], 3)

    def test_animaciones(self):
        a = M['manifest']['anims']
        water = [k for k, v in a.items() if 'General_Water' in v['anims']]
        flower = [k for k, v in a.items() if 'General_Flower' in v['anims']]
        self.assertTrue(water and flower)
        v = a[str(0x0A1) + ':0'] if str(0x0A1) + ':0' in a else a[water[0]]
        self.assertEqual(v['frames'], 8)
        self.assertAlmostEqual(v['duration'], 16 / 60.0)
        # La flor (0x004, COVERED: la flor va en la capa de arriba, tiles 508-511): 4 pasos de 16
        # ticks (fotogramas 0, 1, 0, 2): el 0 y el 2 son el mismo dibujo y el 1 distinto
        f = a[str(0x004) + ':1']
        self.assertEqual(f['frames'], 4)
        place = M['manifest']['metatiles'][str(0x004)]['top']
        self.assertEqual(place[0], cv.SRC_ANIM_TOP)
        row = place[2]
        img = M['anim_top']
        fr = [[img.rows[row * 16 + y][i * 16:(i + 1) * 16] for y in range(16)] for i in range(4)]
        self.assertEqual(fr[0], fr[2])
        self.assertNotEqual(fr[0], fr[1])

    def test_puertas(self):
        d = M['manifest']['doors']
        self.assertIn(str(0x061), d)
        self.assertEqual(d[str(0x061)]['sound'], 'sliding')
        self.assertEqual(d[str(0x021)]['sound'], 'normal')
        png = read_png(os.path.join(TMP, d[str(0x061)]['png'][len('res://'):]))
        self.assertEqual((png.w, png.h), (16, 128))   # cerrada (vacía) + 3 fotogramas de 16x32
        self.assertTrue(all(p[3] == 0 for r in png.rows[:32] for p in r))

    def test_tres(self):
        t = open(os.path.join(TMP, 'data', 'tilesets', 'pokeemerald_general_petalburg.tres')).read()
        self.assertIn('custom_data_layer_0/name = "behavior"', t)
        self.assertEqual(len(re.findall(r'\[sub_resource type="TileSetAtlasSource"', t)), 4)
        self.assertIn('animation_frame_7/duration', t)


class TestMapas(unittest.TestCase):
    def test_capas_por_tipo(self):
        m = M['manifest']['metatiles']
        by_type = {}
        for k, v in m.items():
            by_type.setdefault(v['layer_type'], int(k))
        expect = {0: ('Middle', 'Top'), 1: ('Bottom', 'Middle'), 2: ('Bottom', 'Top')}
        for lt, mid in by_type.items():
            cells = cv.cells_for_blocks(M['manifest'], 1, 1, [mid])
            self.assertEqual(len(cells[expect[lt][0]]), 1, 'tipo %d' % lt)
            if m[str(mid)]['top'] is not None:
                self.assertEqual(len(cells[expect[lt][1]]), 1)

    def test_tile_map_data(self):
        data = cv.tile_map_data([(3, -2, 1, 5, 7)])
        raw = base64.b64decode(re.search(r'"(.*)"', data).group(1))
        self.assertEqual(struct.unpack('<HhhHHHH', raw), (0, 3, -2, 1, 5, 7, 0))

    def test_layout_a_escena(self):
        # Escena propia: la de por defecto (emerald_oldale_town.tscn) es la de test_mapa_con_warps
        layout, manifest, writer, scene = cv.convert_layout(PE, 'LAYOUT_OLDALE_TOWN', TMP,
                                                            'res://scenes/maps/prueba_layout_oldale.tscn', verbose=False)
        text = open(os.path.join(TMP, scene[len('res://'):])).read()
        for n in ('Bottom', 'Middle', 'Top', 'Permissions', 'Border', 'Objects', 'Player', 'Warps'):
            self.assertIn('[node name="%s"' % n, text)
        self.assertIn('map_size = Vector2i(20, 20)', text)
        # Permisos: el árbol de (0, 0) bloqueado a elevación 0; la hierba de (8, 0) pasable a 3
        perm = re.search(r'\[node name="Permissions"[^\]]*\]\n[^\n]*\ntile_map_data = PackedByteArray\("([^"]*)"\)', text)
        raw = base64.b64decode(perm.group(1))
        cells = {}
        for i in range(2, len(raw), 12):
            x, y, s, ax, ay, alt = struct.unpack('<hhHHHH', raw[i:i + 12])
            cells[(x, y)] = (ax, ay)
        self.assertEqual(cells[(0, 0)], (1, 0))
        self.assertEqual(cells[(8, 0)], (0, 3))

    def test_mapa_con_warps(self):
        path = cv.convert_map(PE, 'OldaleTown', TMP, verbose=False)
        text = open(path).read()
        self.assertEqual(text.count('script = ExtResource("%s")' % re.search(
            r'path="res://addons/nova_rpg/rpg_warp.gd" id="([^"]+)"', text).group(1)), 4)
        self.assertIn('door_frames', text)
        self.assertIn('emerald_route101.tscn', text)   # conexión al sur con la Ruta 101

    def test_escena_existente_no_se_reescribe(self):
        # Decisión 6 del editor de mapas: una escena que ya existe no se reescribe.
        res = 'res://scenes/maps/prueba_protegida.tscn'
        self.assertIsNotNone(cv.escribir_escena_nueva(TMP, res, '[gd_scene format=3]\n'))
        self.assertIsNone(cv.escribir_escena_nueva(TMP, res, 'otro texto'))
        self.assertEqual(open(os.path.join(TMP, res[len('res://'):])).read(), '[gd_scene format=3]\n')
        layout, manifest, writer, scene = cv.convert_layout(PE, 'LAYOUT_OLDALE_TOWN', TMP, res, verbose=False)
        self.assertEqual(open(os.path.join(TMP, res[len('res://'):])).read(), '[gd_scene format=3]\n')
        self.assertFalse(os.path.exists(os.path.join(TMP, res[len('res://'):]) + '.tmp'))


if __name__ == '__main__':
    if len(sys.argv) > 1 and not sys.argv[1].startswith('-'):
        PE = sys.argv.pop(1)
    PE = os.path.abspath(PE)
    if not os.path.isdir(os.path.join(PE, 'data', 'tilesets')):
        print('No está pokeemerald en %s' % PE)
        sys.exit(2)
    unittest.main(verbosity=2)
