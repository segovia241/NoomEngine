#!/usr/bin/env python3
"""Sprites del mapa de B2W2 (pokebw2) -> plantilla: el jugador (Nate y Rosa) y unos cuantos PNJ, en
las hojas de Nova y con su RpgObjectGraphics listo para poner en un ObjectEvent / PlayerAvatar.

Se hornean con tools/extract/bw2_overworld.py (el mismo código que el extractor general,
`tools/extract/extract_bw2.py overworld`, que saca los 968 a extraido/bw2/overworld/). Aquí:

  graphics/characters/bw2/<nombre>/andar.png        3×4 (32×32): filas arriba, abajo, izquierda,
                                                    derecha; columnas quieto, paso 1, paso 2
  graphics/characters/bw2/<jugador>/andar_correr.png  3×8: andar (filas 0-3) y correr (4-7)
  graphics/characters/bw2/<jugador>/bici.png        3×4 pedaleando (+ bici_quieto.png 1×4, parado)
  graphics/characters/bw2/<jugador>/surf.png        1×4 una pose por dirección
  graphics/characters/bw2/<jugador>/pose_mo.png     1×4 sacar la Poké Ball para usar una MO (en orden)
  graphics/characters/bw2/<jugador>/pose_objeto.png 1×2 alzar el objeto encontrado (en orden)
  data/characters/bw2/poses.json                    el ritmo de cada pose: [fotograma, ticks a 30 fps]
  graphics/characters/bw2/indice.json               de qué código de pokebw2 sale cada uno

  data/characters/bw2/<nombre>.tres                 PNJ: tabla STANDARD (andar)
  data/characters/bw2/<jugador>.tres                jugador: BRENDAN_MAY_NORMAL (andar y correr)
  data/characters/bw2/<jugador>_bici.tres           bici (graphics_mach_bike / graphics_acro_bike)
  data/characters/bw2/<jugador>_surf.tres           surf (graphics_surfing)

No cambia los gráficos que usa la plantilla por defecto (docs/EXTRACTOR_BW2.md explica cómo).

Uso: python3 tools/rpg/build_bw2_overworld.py [ruta de pokebw2]
"""
import json
import os
import shutil
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "tools", "extract"))
import bw2_overworld  # noqa: E402
from extract_bw2 import default_pokebw2  # noqa: E402

args = [a for a in sys.argv[1:] if not a.startswith("--")]
BW2 = args[0] if args else default_pokebw2()
BASE = os.path.join(ROOT, "_templates", "project_base")
GFX = os.path.join(BASE, "graphics", "characters", "bw2")
RES = os.path.join(BASE, "data", "characters", "bw2")

# Nombre en la plantilla -> carpeta de pokebw2 (res/field/actors/<carpeta>) y qué es.
NPCS = {
    "youngster": ("youngster", "Joven (OBJ_CODE_YOUNGSTER)"),
    "lass": ("lass", "Chica (OBJ_CODE_LASS)"),
    "ace_trainer_m": ("ace_trainer_m", "Entrenador Guay (OBJ_CODE_ACE_TRAINER_M; el líder del gimnasio de ejemplo)"),
    "hiker": ("hiker", "Montañero (OBJ_CODE_HIKER)"),
    "nurse": ("nurse", "Enfermera del Centro Pokémon (OBJ_CODE_NURSE)"),
    "clerk_m": ("clerk_m_67", "Dependiente (OBJ_CODE_CLERK_M_67)"),
    "clerk_f": ("clerk_f", "Dependienta (OBJ_CODE_CLERK_F)"),
    "scientist_m": ("scientist_m_52", "Científico, sirve de profesor genérico (OBJ_CODE_SCIENTIST_M_52)"),
    "rival": ("10", "El rival, Matís/Hugh (OBJ_CODE_10; identificado por la imagen y por salir en su casa "
                    "de Ciudad Hiún y en Pueblo Floccesy)"),
    "bianca": ("249", "Bel/Bianca (OBJ_CODE_249; identificada por la imagen; tiene 8 fotogramas más de "
                      "una animación especial que aquí no se usan)"),
}
# Jugador: hoja de Nova -> forma de PLAYER_SPRITE_MAP.
PLAYER_SHEETS = {"andar_correr": ("normal", "andar_correr"), "bici": ("bici", "andar"),
                 "bici_quieto": ("bici", "quieto"), "surf": ("surf", "direcciones"),
                 # Poses (la tira de pokebw2 tal cual, en el orden en que se ve; ver POSES).
                 "pose_mo": ("mo", "original"), "pose_objeto": ("objeto", "original")}
# Las poses del jugador: hoja -> (juego de animaciones, animación) de B2W2. El ritmo sale de ahí:
# la MO (juego 11, animación 0: 0-3 a 2 ticks; movimiento 162 de global_10000) y el objeto (juego 7,
# animación 1: el 0 cinco ticks y el 1 cuatro, y se queda; movimiento 154 de global_7000).
POSES = {"pose_mo": (11, 0, "usar una MO: saca la Poké Ball y la alza, antes del corte con el Pokémon"),
         "pose_objeto": (7, 1, "encontrar un objeto: lo alza mientras sale «¡X encontró Y!»")}

# Imágenes de las tablas de pokeemerald -> fotograma de la hoja (como RpgObjectGraphics.from_sheet_3x4).
WALK = [3, 0, 6, 4, 5, 1, 2, 7, 8]
WALK_EAST = {2: 9, 7: 10, 8: 11}
RUN = [f + 12 for f in WALK]
RUN_EAST = {11: 21, 16: 22, 17: 23}
# sAnimTable_Surfing: 0 S, 1 N, 2 O, 3-4 S, 5-6 N, 7-8 O, 9 S, 10 N, 11 O -> fila de la hoja 1×4.
SURF = [1, 0, 2, 1, 1, 0, 0, 2, 2, 1, 0, 2]
SURF_EAST = {2: 3, 7: 3, 8: 3, 11: 3}
ANIM_TABLE = {"STANDARD": 1, "BRENDAN_MAY_NORMAL": 2, "SURFING": 4}


def tres(path, texture, frame_map, east, table, _what):
    """RpgObjectGraphics (_what: qué es, solo para leer la llamada; el índice lo guarda)."""
    east_txt = "{\n" + ",\n".join(f"{k}: {v}" for k, v in sorted(east.items())) + "\n}"
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write('[gd_resource type="Resource" script_class="RpgObjectGraphics" format=3]\n\n'
                '[ext_resource type="Script" path="res://addons/nova_rpg/rpg_object_graphics.gd" id="1"]\n'
                f'[ext_resource type="Texture2D" path="{texture}" id="2"]\n\n'
                '[resource]\n'
                'script = ExtResource("1")\ntexture = ExtResource("2")\nframe_size = Vector2i(32, 32)\n'
                f'frame_map = PackedInt32Array({", ".join(map(str, frame_map))})\n'
                f'east_frame_map = {east_txt}\nanim_table = {ANIM_TABLE[table]}\n')


def main():
    nitro_2d, _ = bw2_overworld._pokebw2_modules(BW2)
    sets = bw2_overworld.read_anim_sets(BW2)
    forms = bw2_overworld.player_forms(BW2)
    by_code = {code: rel for code, _n, rel in bw2_overworld.actors(BW2)}
    actors = os.path.join(BW2, "res", "field", "actors")
    for d in (GFX, RES):
        if os.path.isdir(d):
            shutil.rmtree(d)
    tmp = os.path.join(GFX, "_tmp")
    index = {}
    for name, (rel, what) in NPCS.items():
        e = bw2_overworld.write_actor(nitro_2d, os.path.join(actors, rel), os.path.join(GFX, name), sets, original=False)
        assert "andar" in e["hojas"], name
        for k in list(e["hojas"]):
            if k != "andar":   # solo la hoja que usa Nova
                os.remove(os.path.join(GFX, name, e["hojas"].pop(k)["archivo"]))
        index[name] = {"pokebw2": rel, "que": what, **e}
        tres(os.path.join(RES, name + ".tres"), f"res://graphics/characters/bw2/{name}/andar.png", WALK, WALK_EAST,
             "STANDARD", what)
        print(f"{name}: {rel}")
    for who, fs in forms.items():
        entry = {"que": f"El jugador ({who.capitalize()}): PLAYER_SPRITE_MAP de src/ov036/field_player.c", "hojas": {}}
        for sheet, (form, src_sheet) in PLAYER_SHEETS.items():
            rel = by_code[fs[form]]
            e = bw2_overworld.write_actor(nitro_2d, os.path.join(actors, rel), tmp, sets,
                                          original=src_sheet == "original")
            h = e["hojas"][src_sheet]
            os.makedirs(os.path.join(GFX, who), exist_ok=True)
            shutil.move(os.path.join(tmp, h["archivo"]), os.path.join(GFX, who, sheet + ".png"))
            shutil.rmtree(tmp)
            entry["hojas"][sheet] = {**h, "archivo": sheet + ".png", "pokebw2": rel, "forma": form}
            print(f"{who}/{sheet}.png: {rel} ({form})")
        index[who] = entry
        g = f"res://graphics/characters/bw2/{who}/"
        tres(os.path.join(RES, who + ".tres"), g + "andar_correr.png", WALK + RUN, {**WALK_EAST, **RUN_EAST},
             "BRENDAN_MAY_NORMAL", f"{who.capitalize()}: andar y correr")
        tres(os.path.join(RES, who + "_bici.tres"), g + "bici.png", WALK, WALK_EAST, "STANDARD",
             f"{who.capitalize()} en bici")
        tres(os.path.join(RES, who + "_surf.tres"), g + "surf.png", SURF, SURF_EAST, "SURFING",
             f"{who.capitalize()} haciendo surf")
    poses = {}
    for sheet, (anim_set, anim, que) in POSES.items():
        pasos = [[int(f), int(t)] for f, _v, t in [x for x in sets[anim_set][anim] if x[0] != "END"]]
        poses[sheet.removeprefix("pose_")] = {"que": que, "hoja": sheet + ".png", "marco": [32, 32], "fps": 30,
                                              "fotogramas": pasos}
    with open(os.path.join(RES, "poses.json"), "w", encoding="utf-8") as f:
        json.dump({"nota": "Hojas graphics/characters/bw2/<jugador>/<hoja>: una tira de fotogramas de <marco> en "
                           "este orden; cada paso [fotograma, ticks a <fps>]. Se puede cambiar la hoja por otra "
                           "con el mismo orden.", "poses": poses}, f, indent=1, ensure_ascii=False)
        f.write("\n")
    with open(os.path.join(GFX, "indice.json"), "w", encoding="utf-8") as f:
        json.dump(index, f, indent=1, ensure_ascii=False)
        f.write("\n")


if __name__ == "__main__":
    main()
