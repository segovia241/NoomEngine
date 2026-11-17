#!/usr/bin/env python3
"""Hojas de los Pokémon en el mapa (seguidores), a juego con sus sprites de combate.

Cada especie (y forma) recibe en graphics/pokemon/overworld/<id>/ las mismas variantes que tiene en
combate (graphics/pokemon/animated/<id>/):
  ow.png               normal             <- front.png
  ow_shiny.png         variocolor         <- front_shiny.png
  ow_female.png        hembra             <- front_female.png (si la especie lo tiene)
  ow_female_shiny.png  hembra variocolor  <- front_female_shiny.png
Formato de Nova: 6 fotogramas cuadrados en fila (32×32, o 64×64 los Pokémon grandes):
  abajo 0, abajo 1, arriba 0, arriba 1, izquierda 0, izquierda 1  (la derecha es la izquierda volteada)

Fuentes:
  - PokemonGodotPersonal (animatedPokemonSprites/<especie>/overworld.png y overworld_shiny.png):
    todas las generaciones, normal y variocolor, ya en el orden de Nova.
  - pokebw2 (res/field/actors/pokemon/<especie>_female/sprite.png + sprite.pal, la tabla TPOKE de
    HGSS/B2W2): las hembras con sprite propio (Pikachu, Garchomp, Hippowdon...). Vienen con
    arriba antes que abajo y se reordenan. Su variocolor se pinta con los colores que cambia la
    hoja variocolor del macho (pixel a pixel entre overworld.png y overworld_shiny.png).
Si falta una variante en las fuentes se copia la más cercana (hembra -> normal, variocolor ->
normal), para que siempre haya las mismas hojas que en combate. Las formas con sprite de combate
pero sin hoja de mapa (las gorras de Pikachu...) copian la de su especie base; las formas que solo
existen en combate (Mega, Gigamax, Primigenia) no salen al mapa y no la llevan.

Uso:
  python3 tools/rpg/import_overworld_sprites.py                       # especies de la plantilla
  python3 tools/rpg/import_overworld_sprites.py --dest RUTA_DEL_PROYECTO # las que tengan sprites de combate
  python3 tools/rpg/import_overworld_sprites.py --dest RUTA --all        # todas las de las fuentes
"""
import argparse
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(os.path.dirname(HERE), "battle"))
from build_b2w2_hud import read_jasc, read_png_indexed, write_png_rgba  # noqa: E402
from build_evolution_assets import read_rgba  # noqa: E402
from import_animated_sprites import DEFAULT_DEST, DEFAULT_SRC, form_id, sid  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
BW2 = os.path.join(os.path.dirname(ROOT), "pokebw2", "res", "field", "actors", "pokemon")
FRAMES = 6
# Formas que solo existen en combate: no salen al mapa.
BATTLE_ONLY = ("mega", "megax", "megay", "gmax", "primal")


def frames_of(w, h, rows):
    """Lista de fotogramas (cada uno, filas de píxeles) de una hoja en fila de fotogramas cuadrados."""
    fs = h
    n = max(1, w // fs)
    return [[row[i * fs:(i + 1) * fs] for row in rows] for i in range(n)]


def sheet(frames):
    fs = len(frames[0])
    rows = [sum((f[y] for f in frames), []) for y in range(fs)]
    return len(rows[0]), fs, rows


def load_pgp(path):
    w, h, rows = read_rgba(path)
    fr = frames_of(w, h, [[tuple(p) for p in r] for r in rows])
    return (fr + fr * FRAMES)[:FRAMES]


def load_bw2(folder):
    w, h, idx = read_png_indexed(os.path.join(folder, "sprite.png"))[:3]
    pal = read_jasc(os.path.join(folder, "sprite.pal"))
    rows = [[(tuple(pal[i]) + (255,)) if i else (0, 0, 0, 0) for i in r] for r in idx]
    fr = frames_of(w, h, rows)
    fr = (fr + fr * FRAMES)[:FRAMES]
    # B2W2: arriba, arriba, abajo, abajo, izquierda, izquierda -> orden de Nova.
    return [fr[2], fr[3], fr[0], fr[1], fr[4], fr[5]]


def color_map(normal, shiny):
    """Colores que cambia la variocolor (normal -> shiny), comparando pixel a pixel."""
    m = {}
    for fa, fb in zip(normal, shiny):
        for ra, rb in zip(fa, fb):
            for a, b in zip(ra, rb):
                if a[3] and b[3] and a != b:
                    m.setdefault(a[:3], b[:3])
    return m


def recolor(frames, m):
    if not m:
        return frames
    keys = list(m.keys())

    def conv(p):
        if not p[3]:
            return p
        c = p[:3]
        if c in m:
            return m[c] + (p[3],)
        # Color que no está en la hoja del macho: el más cercano de los que cambian, si se parece.
        best = min(keys, key=lambda k: sum((k[i] - c[i]) ** 2 for i in range(3)))
        if sum((best[i] - c[i]) ** 2 for i in range(3)) < 40 ** 2:
            t = m[best]
            return tuple(max(0, min(255, c[i] + t[i] - best[i])) for i in range(3)) + (p[3],)
        return p
    return [[[conv(p) for p in row] for row in f] for f in frames]


def write(frames, path):
    w, h, rows = sheet(frames)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    write_png_rgba(path, w, h, rows)


def bw2_folders():
    out = {}
    if os.path.isdir(BW2):
        for name in os.listdir(BW2):
            out[sid(name.replace("_female", "").replace("_male", ""))
                + ("#f" if name.endswith("_female") else "#m" if name.endswith("_male") else "")] = \
                os.path.join(BW2, name)
    return out


def build(dest_root, oid, pgp_folder, bw2, battle_dir, force_female):
    """Hojas de una especie/forma. Devuelve cuántas escribió."""
    out = os.path.join(dest_root, "graphics", "pokemon", "overworld", oid)
    normal = shiny = None
    if pgp_folder and os.path.isfile(os.path.join(pgp_folder, "overworld.png")):
        normal = load_pgp(os.path.join(pgp_folder, "overworld.png"))
        sp = os.path.join(pgp_folder, "overworld_shiny.png")
        shiny = load_pgp(sp) if os.path.isfile(sp) else None
    if normal is None:
        f = bw2.get(oid) or bw2.get(oid + "#m")
        if f is None:
            return 0
        normal = load_bw2(f)
    cmap = color_map(normal, shiny) if shiny else {}
    if shiny is None:
        shiny = normal
    write(normal, os.path.join(out, "ow.png"))
    write(shiny, os.path.join(out, "ow_shiny.png"))
    n = 2
    has_female = force_female or (battle_dir and os.path.isfile(os.path.join(battle_dir, "front_female.png")))
    if has_female:
        f = bw2.get(oid + "#f")
        female = load_bw2(f) if f else normal
        female_shiny = recolor(female, cmap) if f else shiny
        write(female, os.path.join(out, "ow_female.png"))
        write(female_shiny, os.path.join(out, "ow_female_shiny.png"))
        n += 2
    return n


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--src", default=DEFAULT_SRC)
    ap.add_argument("--dest", default=DEFAULT_DEST)
    ap.add_argument("--all", action="store_true", help="todas las especies de las fuentes, aunque no tengan sprite de combate")
    a = ap.parse_args()
    bw2 = bw2_folders()
    animated = os.path.join(a.dest, "graphics", "pokemon", "animated")
    static_front = os.path.join(a.dest, "graphics", "pokemon", "front")
    have_battle = set(os.listdir(animated)) if os.path.isdir(animated) else set()
    if os.path.isdir(static_front):
        have_battle |= {f[:-4] for f in os.listdir(static_front) if f.endswith(".png")}
    sheets = done = 0
    for name in sorted(os.listdir(a.src)):
        folder = os.path.join(a.src, name)
        if not os.path.isdir(folder):
            continue
        entries = [(sid(name), folder)]
        for sub in sorted(os.listdir(folder)):
            if os.path.isdir(os.path.join(folder, sub)):
                entries.append((sid(name) + form_id(sub), os.path.join(folder, sub)))
        for oid, f in entries:
            if not a.all and oid not in have_battle:
                continue
            battle_dir = os.path.join(animated, oid)
            n = build(a.dest, oid, f, bw2, battle_dir if os.path.isdir(battle_dir) else f, False)
            if n:
                done += 1
                sheets += n
    # Formas sin hoja propia: la de su especie base, con las variantes que tienen en combate.
    ow_root = os.path.join(a.dest, "graphics", "pokemon", "overworld")
    for oid in sorted(have_battle):
        if os.path.isdir(os.path.join(ow_root, oid)) or not os.path.isdir(os.path.join(animated, oid)):
            continue
        base = next((oid[:i] for i in range(len(oid) - 1, 0, -1) if os.path.isdir(os.path.join(ow_root, oid[:i]))), "")
        if not base or oid[len(base):] in BATTLE_ONLY:
            continue
        for f in os.listdir(os.path.join(animated, oid)):
            if f.startswith("front"):
                ow = f.replace("front", "ow")
                src = os.path.join(ow_root, base, ow)
                if not os.path.isfile(src):
                    src = os.path.join(ow_root, base, "ow_shiny.png" if "shiny" in ow else "ow.png")
                os.makedirs(os.path.join(ow_root, oid), exist_ok=True)
                shutil.copyfile(src, os.path.join(ow_root, oid, ow))
                sheets += 1
        done += 1
    print("%d especies/formas, %d hojas -> %s" % (done, sheets, os.path.join(a.dest, "graphics", "pokemon", "overworld")))


if __name__ == "__main__":
    main()
