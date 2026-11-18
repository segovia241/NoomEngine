#!/usr/bin/env python3
"""Encuentros salvajes de la plantilla, desde pokebw2 (y pokeemerald para la pesca).

Tablas (res/field/encounters/<zona>.json de pokebw2 -> data/encounters/<nombre>.tres, EncounterTable):
  cada tipo con sus huecos [especie, nivel mínimo, máximo(, forma)] y la tasa de la zona ("rates"):
    grass 12, dark_grass 12, shaking_grass 12, surf 5, rippling_surf 5, fishing 5, rippling_fishing 5
  Las de White 2 son las mismas salvo algunas formas; se toman las de Black 2. Si la zona tiene
  estaciones, la primera.
  route_1.tres          la Ruta 20 de B2W2 (la primera ruta del juego: niveles 2-4; hierba oscura 9-11)
  pueblo_prueba.tres    hierba de la Ruta 19 y agua (surf y pesca) de Ciudad Aspertia

Recursos:
  audio/bgm/battle/wild_b2w2.ogg + data/music/battle_wild.tres   SEQ_BGM_VS_NORAPOKE (combate salvaje)
  audio/sfx/field/fishing_cast.ogg     SEQ_SE_FLD_19 (lanzar la caña, event_fishing.c)
  graphics/characters/brendan/fishing.png        hoja de pesca de pokeemerald (12 fotogramas de 32)
  graphics/field_effects/emotion_exclamation.png el «!» de la picada (FldeffEmotionBubble)
  Especies de las tablas: sprites animados, de mapa y gritos (import_animated_sprites.py,
  import_overworld_sprites.py y Audio/SE/Cries de Essentials).

Uso: python3 tools/rpg/build_encounters.py [--no-species]     (necesita ffmpeg)
"""
import json
import os
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from png_rgba import read_png_rgba, write_png_rgba  # noqa: E402
from nds_sseq import render as render_bgm  # noqa: E402
from nds_sequence import render as render_se  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
GH = os.path.dirname(ROOT)
BW2 = os.path.join(GH, "pokebw2")
EMERALD = os.path.join(GH, "pokeemerald")
ESSENTIALS = os.path.join(GH, "LA BASE DE SKY")
BASE = os.path.join(ROOT, "_templates", "project_base")
ZONES = os.path.join(BW2, "res", "field", "encounters")
TYPES = ["grass", "dark_grass", "shaking_grass", "surf", "rippling_surf", "fishing", "rippling_fishing"]
# Formas de B2W2 (4.º valor del hueco) con id propio en Showdown.
FORMS = {("basculin", 1): "basculinbluestriped"}
TABLES = {
    "route_1": {"title": "Ruta 1 (Ruta 20 de B2W2)", "from": {t: "route_20" for t in TYPES}},
    "pueblo_prueba": {"title": "Pueblo de Prueba (hierba de la Ruta 19, agua de Ciudad Aspertia)",
                      "from": {"grass": "route_19", "dark_grass": "route_19", "shaking_grass": "route_19",
                               "surf": "aspertia_city", "rippling_surf": "aspertia_city",
                               "fishing": "aspertia_city", "rippling_fishing": "aspertia_city"}},
}


def zone(name):
    d = json.load(open(os.path.join(ZONES, name + ".json"), encoding="utf-8"))
    return next(v for k, v in d.items() if not k.startswith("$"))


def slots(z, kind):
    v = z[kind]
    if isinstance(v, dict):
        v = v.get("black2", [])
    out = []
    for e in v:
        if not e or e[0] == "SPECIES_NONE":
            out.append(None)
            continue
        sp = e[0][len("SPECIES_"):].lower().replace("_", "")
        form = e[3] if len(e) > 3 else 0
        sp = FORMS.get((sp, form), sp)
        out.append({"species": sp, "min": e[1], "max": e[2]})
    return out


def gd_dict(d):
    return "{" + ", ".join('"%s": %s' % (k, json.dumps(v)) for k, v in d.items()) + "}"


def tables():
    out = os.path.join(BASE, "data", "encounters")
    os.makedirs(out, exist_ok=True)
    species = set()
    for name, spec in TABLES.items():
        lines = ['[gd_resource type="Resource" script_class="EncounterTable" format=3]', "",
                 '[ext_resource type="Script" path="res://addons/nova_rpg/encounters/encounter_table.gd" id="1"]', "",
                 "[resource]", 'script = ExtResource("1")', 'title = "%s"' % spec["title"]]
        rates = {}
        for kind in TYPES:
            z = zone(spec["from"][kind])
            rates[kind] = z["rates"][kind]
            s = [x if x is not None else {"species": "", "min": 0, "max": 0} for x in slots(z, kind)]
            species.update(x["species"] for x in s if x["species"])
            if not any(x["species"] for x in s):
                rates[kind] = 0
            lines.append("%s = Array[Dictionary]([%s])" % (kind, ", ".join(gd_dict(x) for x in s)))
        lines.append("rates = %s" % gd_dict(rates))
        lines.append('source = "%s"' % ", ".join(sorted(set(spec["from"].values()))))
        with open(os.path.join(out, name + ".tres"), "w", encoding="utf-8") as f:
            f.write("\n".join(lines) + "\n")
        print("%-16s %s" % (name + ".tres", rates))
    return sorted(species)


def index0_transparent(src, dst):
    """PNG de pokeemerald (con paleta, el índice 0 es el fondo) a RGBA con ese color transparente."""
    w, h, rows = read_png_rgba(src)
    bg = rows[0][0]
    out = [[(0, 0, 0, 0) if px == bg else px for px in r] for r in rows]
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    write_png_rgba(dst, w, h, out)


def resources():
    snd = os.path.join(BW2, "res", "sound")
    loop = render_bgm(snd, "vs_norapoke", os.path.join(BASE, "audio", "bgm", "battle", "wild_b2w2.ogg"))
    with open(os.path.join(BASE, "data", "music", "battle_wild.tres"), "w", encoding="utf-8") as f:
        f.write('[gd_resource type="Resource" script_class="RpgMusicTrack" format=3]\n\n'
                '[ext_resource type="Script" path="res://addons/nova_rpg/rpg_music_track.gd" id="1"]\n'
                '[ext_resource type="AudioStream" path="res://audio/bgm/battle/wild_b2w2.ogg" id="2"]\n\n'
                '[resource]\nscript = ExtResource("1")\nstream = ExtResource("2")\nloop_offset = %.4f\n'
                'title = "Combate salvaje (pokebw2 SEQ_BGM_VS_NORAPOKE)"\n' % loop)
    render_se(snd, "fld_19", os.path.join(BASE, "audio", "sfx", "field", "fishing_cast.ogg"))
    index0_transparent(os.path.join(EMERALD, "graphics", "object_events", "pics", "people", "brendan", "fishing.png"),
                       os.path.join(BASE, "graphics", "characters", "brendan", "fishing.png"))
    index0_transparent(os.path.join(EMERALD, "graphics", "field_effects", "pics", "emotion_exclamation.png"),
                       os.path.join(BASE, "graphics", "field_effects", "emotion_exclamation.png"))
    print("Recursos: música de combate salvaje, sonido de la caña, hoja de pesca y «!»")


def species_assets(species):
    py = sys.executable
    subprocess.run([py, os.path.join(HERE, "import_animated_sprites.py"), "--species", ",".join(species)], check=True)
    subprocess.run([py, os.path.join(HERE, "import_overworld_sprites.py")], check=True)
    cries = os.path.join(ESSENTIALS, "Audio", "SE", "Cries")
    dst = os.path.join(BASE, "audio", "cries")
    names = {f.lower(): f for f in os.listdir(cries)}
    n = 0
    for sp in species:
        base = sp.replace("bluestriped", "")
        for suffix in ("", "_faint"):
            src = names.get(("%s%s.ogg" % (base, suffix)).lower())
            if src:
                shutil.copy(os.path.join(cries, src), os.path.join(dst, "%s%s.ogg" % (sp, suffix)))
                n += 1
    print("Gritos:", n)


if __name__ == "__main__":
    sp = tables()
    print("Especies:", ", ".join(sp))
    resources()
    if "--no-species" not in sys.argv:
        species_assets(sp)
