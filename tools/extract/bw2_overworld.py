#!/usr/bin/env python3
"""Sprites del mapa (overworld) de Black 2 / White 2 (pokebw2) -> hojas PNG en el orden de Nova.

En B2W2 cada personaje u objeto del mapa es un «código de objeto» (OBJ_CODE_*, generated/obj_codes.txt)
con su carpeta en res/field/actors/<código>/ (tools/data/field_actor_data.py de pokebw2):

  data.json    su registro de la tabla de modelos (FieldActorConfig): "type" (sprite, model o none),
               "billboard_size" (0: 32×32, 2: 64×64) y "sprite_controller_type", que es el número del
               juego de animaciones (FIELD_BILLBOARD_ANIM_SETS, src/ov036/field_actor_drawdata.c)
  sprite.png   sus fotogramas cuadrados EN FILA (32 o 64 px), indexado; el índice 0 es transparente
  sprite.pal   la paleta (JASC, 16 colores), que es la que manda (palette_indices de nitro_2d.py)

El orden de los fotogramas no está en la imagen sino en el juego de animaciones: la animación d
(0..3) es «mirar» en la dirección d, con las direcciones de la DS en el orden ARRIBA, ABAJO,
IZQUIERDA, DERECHA; las 4..7, «andar» (un ciclo paso, quieto, paso, quieto); en el del jugador
(juego 1), las 40..43, correr. Cada paso es {fotograma, volteo horizontal, volteo vertical, ticks}.

Nova (addons/nova_rpg/rpg_object_graphics.gd, from_sheet_3x4) usa hojas de 3 columnas × 4 filas:
filas arriba, abajo, izquierda, derecha; columna 0 quieto y 1 y 2 los dos pasos. Aquí se sacan así
(con el volteo ya aplicado: los PNJ de 7 fotogramas no tienen derecha propia, es la izquierda volteada):

  andar.png           3×4  el ciclo de andar: fila d = [quieto, paso 1, paso 2] de la animación 4+d
                           (sus pasos 1, 0 y 2: paso, quieto, paso)
  correr.png          3×4  (solo el jugador) las animaciones 40..43
  andar_correr.png    3×8  andar encima y correr debajo: la hoja del jugador de Nova
  quieto.png          1×4  la pose de «mirar» (animaciones 0..3) cuando no es la de andar (la bici:
                           parado con el pie en el suelo)
  direcciones.png     n×4  juegos que solo tienen una animación por dirección (surf, pescar, equilibrio):
                           fila d = los fotogramas distintos de la animación d, por orden de aparición
  ow.png              Pokémon que pasean (pokemon/<especie>/): el orden de los seguidores de Nova
                           (OverworldSprites): abajo 0, abajo 1, arriba 0, arriba 1, izquierda 0,
                           izquierda 1 y, si B2W2 tiene derecha propia (juego 14), derecha 0, derecha 1
  original.png        siempre: la tira de pokebw2 tal cual (para animaciones especiales)

Y overworld.json (el índice) con, por sprite: código, valor, tamaño de celda, juego de animaciones,
sexo, de qué es (persona, jugador, pokémon, objeto), sus hojas (archivo, columnas, filas y de qué
fotograma de pokebw2 sale cada celda: [fotograma, volteado]); las formas del jugador (Nate y Rosa:
PLAYER_SPRITE_MAP de src/ov036/field_player.c) y los juegos de animaciones enteros
(animaciones_bw2.json).

Uso como módulo: extract(pokebw2, salida[, nombres]) / write_actor(...).
"""
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, "tools", "rpg"))
from png_rgba import write_png_rgba  # noqa: E402

DIRS = ["arriba", "abajo", "izquierda", "derecha"]   # el orden de la DS y de las filas de Nova
# Juegos de animaciones con una animación por dirección (0..3) y sin ciclo de andar.
DIRECTIONAL_SETS = {5, 10, 12}
POKEMON_SETS = {13, 14}
# Formas del jugador (índice de PLAYER_SPRITE_MAP): nombre de la hoja en Nova y qué es.
PLAYER_FORMS = {
    0: ("normal", "andar y correr"),
    1: ("bici", "en bici"),
    2: ("surf", "haciendo surf"),
    3: ("buceo", "buceando (el mismo sprite que el surf)"),
    # En el orden de PLAYER_SPRITE_MAP (4..9 = OBJ_CODE_234, 235, 236, 238, 239, 237 / 243..248). Qué
    # es cada una sale de quién la pide: PlayerSetSpecialSequence N (bit i -> forma del índice i de
    # PLAYER_EXSTATE_CHANGE_VTABLES, src/ov036/field_player_core.c) en los scripts de res/field/scripts.
    4: ("objeto", "alzar el objeto encontrado (2 fotogramas, juego 7; PlayerSetSpecialSequence 16 en la Poké "
                  "Ball del suelo de global_7000, movimiento 154)"),
    5: ("forma_5", "pose especial (2 fotogramas, juego 9)"),
    6: ("mostrador", "entregar los Pokémon en el mostrador (5 fotogramas, juego 8; PlayerSetSpecialSequence 64 "
                     "en el Centro Pokémon, global_2000 / global_2100)"),
    7: ("brazos", "brazos abiertos por dirección (16 fotogramas, juego 12)"),
    8: ("pescar", "pescar con la caña (64×64, juego 10)"),
    9: ("mo", "sacar la Poké Ball para usar una MO (4 fotogramas, juego 11; PlayerSetSpecialSequence 128 "
              "antes de PlayHMCutInEffect en global_10000, movimiento 162)"),
}
PLAYER_NAMES = ["nate", "rosa"]


def _pokebw2_modules(pokebw2):
    """nitro_2d y field_actor_data de pokebw2 (solo lectura; sin escribir .pyc en su árbol)."""
    sys.dont_write_bytecode = True
    for p in (os.path.join(pokebw2, "tools", "data"), pokebw2):   # nitro_btx importa sus vecinos sin paquete
        if p not in sys.path:
            sys.path.insert(0, p)
    from tools.data import field_actor_data, nitro_2d  # noqa: E402
    return nitro_2d, field_actor_data


# ---------------------------------------------------------------------------
# Juegos de animaciones (src/ov036/field_actor_drawdata.c)
# ---------------------------------------------------------------------------

def read_anim_sets(pokebw2):
    """{juego: [animación: [[fotograma, volteo_h, ticks] | ["GOTO"|"END"|..., arg]]]}."""
    src = open(os.path.join(pokebw2, "src", "ov036", "field_actor_drawdata.c"), encoding="utf-8").read()
    anims = {}
    for m in re.finditer(r"static const BillboardActorAnimStep (sBillboardSet\d+Anim\d+)\[\] = \{(.*?)\};", src, re.S):
        steps = []
        for f, fs, _ft, arg in re.findall(r"\{\s*([A-Z_0-9]+)\s*,\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*\}", m.group(2)):
            if f.isdigit():
                steps.append([int(f), bool(int(fs)), int(arg)])
            else:
                steps.append([f.replace("BILLBOARD_ACTOR_ANIM_CMD_", ""), int(arg)])
        anims[m.group(1)] = steps
    sets = {}
    for m in re.finditer(r"sBillboardSet(\d+)Animations\[\] = \{(.*?)\};", src, re.S):
        sets[int(m.group(1))] = [anims[a] for a in re.findall(r"sBillboardSet\d+Anim\d+", m.group(2))]
    return sets


def _frames_of(anim):
    return [(s[0], s[1]) for s in anim if isinstance(s[0], int)]


def _walk_cycle(anim):
    """[quieto, paso 1, paso 2] de un ciclo «paso, quieto, paso, quieto» (o None)."""
    f = _frames_of(anim)
    if len(f) != 4 or f[1] != f[3]:
        return None
    return [f[1], f[0], f[2]]


def _cycles(anims, first):
    if len(anims) < first + 4:
        return None
    rows = [_walk_cycle(anims[first + d]) for d in range(4)]
    return rows if all(rows) else None


def _unique(seq):
    out = []
    for x in seq:
        if x not in out:
            out.append(x)
    return out


def layout(anim_set, anims, count, is_pokemon):
    """Hojas de Nova de un sprite: {nombre: celdas por filas [[(fotograma, volteo), ...], ...]}."""
    sheets = {}
    if is_pokemon and anim_set in POKEMON_SETS:
        u = [_unique(_frames_of(anims[d])) for d in range(4)]
        cells = u[1][:2] + u[0][:2] + u[2][:2]
        if not any(fl for _, fl in u[3]):   # derecha propia (juego 14)
            cells += u[3][:2]
        sheets["ow"] = [cells]
        return sheets
    if anim_set in DIRECTIONAL_SETS and len(anims) >= 4:
        rows = [_unique(_frames_of(anims[d])) for d in range(4)]
        n = max(len(r) for r in rows)
        sheets["direcciones"] = [r + [r[-1]] * (n - len(r)) for r in rows]
        return sheets
    walk = _cycles(anims, 4)
    if walk:
        sheets["andar"] = walk
        faces = [_frames_of(anims[d])[:1] for d in range(4)]
        if all(faces) and [f[0] for f in faces] != [r[0] for r in walk]:
            sheets["quieto"] = [f for f in faces]
        run = _cycles(anims, 40) if len(anims) >= 44 else None
        if run:
            sheets["correr"] = run
            sheets["andar_correr"] = walk + run
    return sheets


# ---------------------------------------------------------------------------
# Imagen
# ---------------------------------------------------------------------------

def read_sprite(nitro_2d, folder):
    """(celda, [fotograma: índices fila a fila], colores RGB de la .pal)."""
    from pathlib import Path
    p = Path(folder)
    w, h, px, png_colors = nitro_2d.read_indexed_png(p / "sprite.png")
    colors = nitro_2d.read_palette(p / "sprite.pal")
    idx = nitro_2d.palette_indices(p / "sprite.png", px, png_colors, colors)
    frames = [[idx[y * w + i * h: y * w + i * h + h] for y in range(h)] for i in range(w // h)]
    return h, frames, [tuple(c) for c in colors]


def _rgba(row, colors, flip):
    out = [(0, 0, 0, 0) if i == 0 else colors[i] + (255,) for i in row]
    return out[::-1] if flip else out


def write_sheet(path, cells, frames, colors, size):
    """Escribe una hoja: `cells` son filas de (fotograma, volteo)."""
    rows = []
    for row in cells:
        for y in range(size):
            line = []
            for f, flip in row:
                line += _rgba(frames[f][y], colors, flip)
            rows.append(line)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    write_png_rgba(path, len(rows[0]), len(rows), rows)


# ---------------------------------------------------------------------------
# Tabla de códigos y del jugador
# ---------------------------------------------------------------------------

def player_forms(pokebw2):
    """{"nate": {forma: código}, "rosa": {...}} de PLAYER_SPRITE_MAP (src/ov036/field_player.c)."""
    src = open(os.path.join(pokebw2, "src", "ov036", "field_player.c"), encoding="utf-8").read()
    m = re.search(r"PLAYER_SPRITE_MAP\[2\]\[PLAYER_FORM_COUNT\]\s*=\s*\{(.*?)\n\};", src, re.S)
    out = {}
    for name, block in zip(PLAYER_NAMES, re.findall(r"\{\s*((?:\{OBJ_CODE_\w+,\s*\w+\},?\s*)+)\}", m.group(1))):
        codes = re.findall(r"\{(OBJ_CODE_\w+),", block)
        out[name] = {PLAYER_FORMS[i][0]: c for i, c in enumerate(codes)}
    return out


def _kind(rel, code, player_codes):
    if rel.startswith("pokemon/"):
        return "pokemon"
    if code in player_codes:
        return "jugador"
    return "persona_u_objeto"


def write_actor(nitro_2d, folder, out_dir, sets, is_pokemon=False, original=True):
    """Escribe las hojas de un sprite y devuelve su entrada del índice (sin código ni nombre)."""
    data = json.load(open(os.path.join(folder, "data.json"), encoding="utf-8"))
    size, frames, colors = read_sprite(nitro_2d, folder)
    anim_set = data["sprite_controller_type"]
    anims = sets.get(anim_set, [])
    sheets = layout(anim_set, anims, len(frames), is_pokemon)
    entry = {"celda": size, "fotogramas": len(frames), "animacion_bw2": anim_set, "genero": data["gender"],
             "hojas": {}}
    for name, cells in sheets.items():
        write_sheet(os.path.join(out_dir, name + ".png"), cells, frames, colors, size)
        entry["hojas"][name] = {"archivo": name + ".png", "columnas": len(cells[0]), "filas": len(cells),
                                "celdas": [[[f, fl] for f, fl in row] for row in cells]}
    if original:
        write_sheet(os.path.join(out_dir, "original.png"), [[(i, False) for i in range(len(frames))]],
                    frames, colors, size)
        entry["hojas"]["original"] = {"archivo": "original.png", "columnas": len(frames), "filas": 1}
    return entry


def actors(pokebw2):
    """[(código, valor, carpeta relativa)] de los sprites, en el orden de la tabla."""
    _, fad = _pokebw2_modules(pokebw2)
    from pathlib import Path
    root = Path(pokebw2, "res", "field", "actors")
    out = []
    for code, number in fad.codes():
        path = fad.directory(root, code)
        data_path = path / "data.json"
        if not data_path.is_file():
            continue
        if json.load(open(data_path, encoding="utf-8"))["type"] != "sprite":
            continue
        out.append((code, number, path.relative_to(root).as_posix()))
    return out


def extract(pokebw2, out_root, names=None, log=print):
    """Saca todos los sprites del mapa (o los de `names`, carpetas de pokebw2: «hero», «pokemon/axew»)
    a out_root/<carpeta>/ y escribe overworld.json y animaciones_bw2.json. Devuelve el índice."""
    nitro_2d, _ = _pokebw2_modules(pokebw2)
    sets = read_anim_sets(pokebw2)
    forms = player_forms(pokebw2)
    player_codes = {c for f in forms.values() for c in f.values()}
    index = {}
    for code, number, rel in actors(pokebw2):
        if names and rel not in names:
            continue
        folder = os.path.join(pokebw2, "res", "field", "actors", rel)
        entry = write_actor(nitro_2d, folder, os.path.join(out_root, rel), sets, rel.startswith("pokemon/"))
        entry = {"codigo": code, "valor": number, "tipo": _kind(rel, code, player_codes), **entry}
        for who, f in forms.items():
            for form, c in f.items():
                if c == code:
                    entry.setdefault("jugador", []).append({"quien": who, "forma": form})
        index[rel] = entry
        log(f"  {rel}: {entry['fotogramas']} fotogramas de {entry['celda']} px, hojas "
            f"{', '.join(k for k in entry['hojas'] if k != 'original') or '(solo original)'}")
    os.makedirs(out_root, exist_ok=True)
    full = {"orden_direcciones": DIRS, "jugador": {w: {form: next((r for r, e in index.items() if e["codigo"] == c), c)
                                                      for form, c in f.items()} for w, f in forms.items()},
            "formas_jugador": {v[0]: v[1] for v in PLAYER_FORMS.values()}, "sprites": index}
    with open(os.path.join(out_root, "overworld.json"), "w", encoding="utf-8") as fh:
        json.dump(full, fh, indent=1, ensure_ascii=False)
    with open(os.path.join(out_root, "animaciones_bw2.json"), "w", encoding="utf-8") as fh:
        json.dump({str(k): v for k, v in sorted(sets.items())}, fh, separators=(",", ":"))
    return index
