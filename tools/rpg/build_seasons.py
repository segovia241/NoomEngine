#!/usr/bin/env python3
"""Recursos de las estaciones del año de Black 2 / White 2 (RpgSeason, docs/SEASONS.md).

1. Cartel de cada estación (pokebw2 res/graphics/season_banner, ARCID_SEASON_BANNER; lo carga
   EventSeasonBanner_LoadGraphics de src/ov035/event_season_banner.c):
     NN.pal (paleta JASC) + NN+1.png (hoja de tiles 4bpp) + NN+2.nscr (pantalla 256x256)
     00-02 primavera, 03-05 verano, 06-08 otoño, 09-11 invierno
   -> graphics/ui/season_banner/{spring,summer,autumn,winter}.png (256x192: lo que se ve de la
      pantalla de la DS; el fondo negro es el color 1 de la paleta, opaco).

2. Variantes por estación de los tilesets 2D de la plantilla. B2W2 no tiene mapas 2D: sus mapas
   son 3D y cada zona con estaciones (AreaData_HasSeasons: áreas 2..0x119) tiene cuatro registros
   de área seguidos (área + estación, AreaData_Create en src/system/area_data.c), cada uno con su
   juego de texturas (res/field/maps/textures/<juego>/, los mismos nombres de textura en los cuatro).
   De esos juegos se aprende cómo cambia cada color de una estación a otra (píxel a píxel entre
   texturas del mismo nombre) y se aplica a los tilesets de la plantilla, que son dibujos de fans
   al estilo de BW (no vienen de pokebw2):
     graphics/tilesets/unova/outside.png   (Outside.png que dejó el usuario; el pueblo y la Ruta 1)
     graphics/tilesets/emerald/Outside.png (el Outside de PokeDestiny: suelo del pueblo, hierba alta)
   -> <mismo directorio>/<nombre>_<estación>.png, para las tres estaciones que no son la del dibujo.
   La estación del dibujo se detecta sola (la que tiene los colores de vegetación más parecidos);
   para estos dos tilesets sale verano (la hierba turquesa de BW). RpgSeason busca esas variantes
   por el nombre (outside.png -> outside_autumn.png); sin variante usa la imagen original.

   Qué juego de texturas es cada estación: se comprobó con las texturas de la hierba que se mueve
   (fldeff_grass.c, GRASS_TEXTURES[kind][season]: archivos 1-4 de res/field/effects/field_effect,
   que van por estación según el código) y con el contenido (kisetu_yuki, la nieve, solo tiene
   dibujo en invierno; kisetu_hana tiene flores rosas en primavera y hojas naranjas en otoño).
   Los JSON de res/field/areas/ asignan los juegos a las estaciones de otra forma (p. ej.
   route_1.json, la primavera, nombra SHARED_DANSA01A_3, que es el verano): se usa el orden de los
   identificadores de los juegos (consecutivos: primavera, verano, otoño, invierno), que es el que
   cuadra con las texturas.

   Solo se tocan los píxeles de vegetación (tono verde-turquesa-amarillo, con algo de saturación);
   caminos, agua, tejados y paredes quedan igual.

Uso: python3 tools/rpg/build_seasons.py [ruta de pokebw2]      (Python puro, sin dependencias)
"""
import colorsys
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(os.path.dirname(HERE), "battle"))
from png_rgba import read_png_rgba, write_png_rgba  # noqa: E402
from nitro_screen import render as render_screen  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
BW2 = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(ROOT), "pokebw2")
BASE = os.path.join(ROOT, "_templates", "project_base")
BANNER = os.path.join(BW2, "res", "graphics", "season_banner")
TEXTURES = os.path.join(BW2, "res", "field", "maps", "textures")

SEASONS = ["spring", "summer", "autumn", "winter"]   # SEASON_SPRING..SEASON_WINTER (system/season.h)

# Juegos de texturas de un mismo sitio, por estación (primavera, verano, otoño, invierno).
# Ruta 1 (área AREA_ROUTE_1..+3) y Ciudad Virbank/Aspertia (AREA_ASPERTIA_CITY..+3).
TEXTURE_GROUPS = [
    ["shared_dansa01a_2", "shared_dansa01a_3", "shared_dansa01a_4", "shared_dansa01a_5"],
    ["aspertia_city", "shared_dansa01a_180", "shared_dansa01a_181", "shared_dansa01a_182"],
]

# Tilesets de la plantilla que tienen variantes (ruta relativa a project_base) y la estación de su
# dibujo: los dos tienen la hierba turquesa (tono ~150-156°, saturación ~0,4) de la textura del suelo
# de verano (grass01ax del juego de verano: 150°, 0,37; la de primavera es verde, ~100°). El script
# también lo adivina (guess_season) y avisa si no coincide.
TILESETS = [
    ("graphics/tilesets/unova/outside.png", "summer"),
    ("graphics/tilesets/emerald/Outside.png", "summer"),
]

# Texturas de la hierba del suelo (para adivinar la estación del dibujo de un tileset).
GROUND_TEXTURES = ["grass01ax", "ue_grass00", "ue_grass01", "yamagrs01"]

K_NEAREST = 6        # colores del corpus que se mezclan para cada color del tileset
NEAR = 40.0          # distancia RGB hasta la que el cambio se aplica entero
FAR = 90.0           # ... y desde la que ya no se aplica


# --------------------------------------------------------------------------- Cartel

def banners():
    out = os.path.join(BASE, "graphics", "ui", "season_banner")
    os.makedirs(out, exist_ok=True)
    for i, name in enumerate(SEASONS):
        pal, chars, scr = ("%02d.pal" % (i * 3), "%02d.png" % (i * 3 + 1), "%02d.nscr" % (i * 3 + 2))
        w, h, img = render_screen(os.path.join(BANNER, scr), os.path.join(BANNER, chars),
                                  os.path.join(BANNER, pal), opaque_index0=True)
        write_png_rgba(os.path.join(out, name + ".png"), 256, 192, img[:192])
        print("Cartel %-7s %s + %s + %s" % (name, pal, chars, scr))


# --------------------------------------------------------------------------- Colores

def is_vegetation(c):
    """Verde o turquesa con algo de color (de 61° a 191°: la hierba, los árboles, las hojas). Deja
    fuera la arena y los caminos amarillos (tono de unos 45°-55°)."""
    h, s, v = colorsys.rgb_to_hsv(c[0] / 255.0, c[1] / 255.0, c[2] / 255.0)
    return 0.17 <= h <= 0.53 and s >= 0.14 and v >= 0.12


def corpus(src_season, dst_season):
    """{color de src_season: {color de dst_season: veces}} de todos los grupos de texturas."""
    pairs = {}
    for group in TEXTURE_GROUPS:
        a_dir = os.path.join(TEXTURES, group[src_season])
        b_dir = os.path.join(TEXTURES, group[dst_season])
        for name in sorted(os.listdir(a_dir)):
            if not name.endswith(".png") or not os.path.exists(os.path.join(b_dir, name)):
                continue
            wa, ha, ra = read_png_rgba(os.path.join(a_dir, name))
            wb, hb, rb = read_png_rgba(os.path.join(b_dir, name))
            if (wa, ha) != (wb, hb):
                continue
            for y in range(ha):
                for x in range(wa):
                    pa, pb = ra[y][x], rb[y][x]
                    if pa[3] < 128 or pb[3] < 128 or not is_vegetation(pa):
                        continue
                    d = pairs.setdefault(pa[:3], {})
                    d[pb[:3]] = d.get(pb[:3], 0) + 1
    return pairs


def deltas(pairs):
    """Lista de (color origen, cambio medio (dr, dg, db), veces)."""
    out = []
    for src, dsts in pairs.items():
        n = sum(dsts.values())
        dr = sum((c[0] - src[0]) * k for c, k in dsts.items()) / n
        dg = sum((c[1] - src[1]) * k for c, k in dsts.items()) / n
        db = sum((c[2] - src[2]) * k for c, k in dsts.items()) / n
        out.append((src, (dr, dg, db), n))
    return out


def dist2(a, b):
    return (a[0] - b[0]) ** 2 + (a[1] - b[1]) ** 2 + (a[2] - b[2]) ** 2


def hue_bins(pairs):
    """El cambio medio por tono (36 franjas de 10°): giro de tono, factor de saturación y de brillo.
    Para los colores del tileset que no se parecen a ninguno del corpus (p. ej. los verdes de sus
    árboles, distintos de los turquesa de B2W2). Las franjas sin datos toman la más cercana."""
    acc = [[0.0, 0.0, 0.0, 0.0] for _ in range(36)]
    for src, dsts in pairs.items():
        hs, ss, vs = colorsys.rgb_to_hsv(*(c / 255.0 for c in src))
        for dst, n in dsts.items():
            hd, sd, vd = colorsys.rgb_to_hsv(*(c / 255.0 for c in dst))
            dh = (hd - hs + 0.5) % 1.0 - 0.5
            a = acc[min(35, int(hs * 36))]
            a[0] += dh * n
            a[1] += (sd / ss if ss > 0.05 else 1.0) * n
            a[2] += (vd / vs if vs > 0.05 else 1.0) * n
            a[3] += n
    bins = [(a[0] / a[3], a[1] / a[3], a[2] / a[3]) if a[3] > 0 else None for a in acc]
    known = [i for i, b in enumerate(bins) if b is not None]
    return [bins[i] if bins[i] is not None else bins[min(known, key=lambda k: min(abs(k - i), 36 - abs(k - i)))]
            for i in range(36)]


def transfer(color, table, bins):
    """El color de la otra estación: el cambio de los K colores más cercanos del corpus (ponderado
    por cercanía) si hay alguno cerca; si no, el de su franja de tono (hue_bins); entre NEAR y FAR,
    una mezcla de los dos."""
    best = sorted(table, key=lambda e: dist2(color, e[0]))[:K_NEAREST]
    d0 = dist2(color, best[0][0]) ** 0.5
    fall = 1.0 if d0 <= NEAR else max(0.0, 1.0 - (d0 - NEAR) / (FAR - NEAR))
    tw = 0.0
    acc = [0.0, 0.0, 0.0]
    for src, dl, n in best:
        w = (n ** 0.5) / (1.0 + dist2(color, src) ** 0.5) ** 2
        tw += w
        for i in range(3):
            acc[i] += dl[i] * w
    near = [color[i] + acc[i] / tw for i in range(3)]
    h, sat, val = colorsys.rgb_to_hsv(*(c / 255.0 for c in color))
    dh, ks, kv = bins[min(35, int(h * 36))]
    far = [c * 255.0 for c in colorsys.hsv_to_rgb((h + dh) % 1.0, min(1.0, sat * ks), min(1.0, val * kv))]
    return tuple(max(0, min(255, int(round(near[i] * fall + far[i] * (1.0 - fall))))) for i in range(3))


def season_colors():
    """Colores de la hierba del suelo de cada estación (GROUND_TEXTURES), para adivinar la estación
    del dibujo de un tileset."""
    cols = [set() for _ in SEASONS]
    for group in TEXTURE_GROUPS:
        for s, d in enumerate(group):
            for name in GROUND_TEXTURES:
                path = os.path.join(TEXTURES, d, name + ".png")
                if os.path.exists(path):
                    _, _, rows = read_png_rgba(path)
                    cols[s].update(p[:3] for r in rows for p in r if p[3] >= 128)
    return [list(c) for c in cols]


def guess_season(rows, palettes):
    """La estación cuya hierba se parece más a los colores de vegetación más usados del tileset
    (la hierba del suelo, que llena casi todo): distancia media ponderada por píxeles."""
    count = {}
    for r in rows:
        for p in r:
            if p[3] > 0 and is_vegetation(p):
                count[p[:3]] = count.get(p[:3], 0) + 1
    top = sorted(count.items(), key=lambda e: -e[1])[:6]
    total = sum(n for _, n in top)
    scores = [sum(min(dist2(c, q) for q in pal) ** 0.5 * n for c, n in top) / total for pal in palettes]
    return scores.index(min(scores)), scores


# --------------------------------------------------------------------------- Tilesets

def tilesets():
    palettes = season_colors()
    tables = {}
    for rel, drawn in TILESETS:
        path = os.path.join(BASE, rel)
        w, h, rows = read_png_rgba(path)
        veg = sorted({p[:3] for r in rows for p in r if p[3] > 0 and is_vegetation(p)})
        base = SEASONS.index(drawn)
        guess, scores = guess_season(rows, palettes)
        print("%s: %d colores de vegetación; estación del dibujo: %s (adivinada: %s; %s)" % (
            rel, len(veg), drawn, SEASONS[guess], ", ".join("%s %.1f" % (SEASONS[i], s) for i, s in enumerate(scores))))
        stem, ext = os.path.splitext(path)
        for target in range(len(SEASONS)):
            out = "%s_%s%s" % (stem, SEASONS[target], ext)
            if target == base:
                if os.path.exists(out):
                    os.remove(out)   # la estación del dibujo es la imagen original
                continue
            if (base, target) not in tables:
                pairs = corpus(base, target)
                tables[(base, target)] = (deltas(pairs), hue_bins(pairs))
            table, bins = tables[(base, target)]
            mapping = {c: transfer(c, table, bins) for c in veg}
            changed = sum(1 for c in veg if mapping[c] != c)
            img = [[(mapping[p[:3]] + (p[3],)) if p[3] > 0 and p[:3] in mapping else p for p in r] for r in rows]
            write_png_rgba(out, w, h, img)
            print("  -> %s (%d colores cambiados)" % (os.path.relpath(out, BASE), changed))


if __name__ == "__main__":
    banners()
    tilesets()
