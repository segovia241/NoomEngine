#!/usr/bin/env python3
"""Sprites animados de los Pokémon (frente y espalda, normales y variocolor), desde la carpeta
animatedPokemonSprites de PokemonGodotPersonal, a un proyecto de Nova (o a la plantilla).

Origen (una carpeta por especie, las formas en subcarpetas):
  <especie>/anim_front.png, anim_front_shiny.png, back.png, back_shiny.png,
  front_female.png, back_female.png, ..._shiny.png; <especie>/<forma>/... (mega_x, gigantamax, alola...)
Destino (una carpeta por id de Showdown; las formas con su id):
  graphics/pokemon/animated/<id>/front.png, back.png, front_shiny.png, back_shiny.png,
  front_female.png, back_female.png, front_female_shiny.png, back_female_shiny.png
  (charizard/mega_x -> charizardmegax, charizard/gigantamax -> charizardgmax, linoone/galarian -> linoonegalar)

Las hojas son fotogramas de 160×160 en fila o en cuadrícula (como sprite_animator.gd de ese
proyecto: hframes = ancho / 160, vframes = alto / 160); SpeciesSprites las anima en Nova.

Uso:
  python3 tools/rpg/import_animated_sprites.py                      # especies de muestra -> plantilla
  python3 tools/rpg/import_animated_sprites.py --all --dest RUTA_DEL_PROYECTO   # todas (~200 MB)
  python3 tools/rpg/import_animated_sprites.py --species pikachu,eevee --dest RUTA
  python3 tools/rpg/import_animated_sprites.py --species charizard/mega_x,lucario/mega   # solo esas formas
  [--src ruta/a/animatedPokemonSprites]

Con «especie/forma» solo se copia la forma (la especie base, p. ej. las hojas de B2W2 de la plantilla, no se
toca). Si la forma no tiene hoja animada en PokemonGodotPersonal (Mega Lucario: su carpeta solo trae el
icono), se usa su sprite fijo de Essentials (Pokemon_data_from_essentials/Front/<especie>/<especie>_N/,
96×96, un solo fotograma; ESSENTIALS_FORMS dice qué N es cada forma).
"""
import argparse
import os
import re
import shutil

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEFAULT_SRC = os.path.join(os.path.dirname(ROOT), "PokemonGodotPersonal-main", "assets", "graphics",
                           "animatedPokemonSprites")
DEFAULT_DEST = os.path.join(ROOT, "_templates", "project_base")
SAMPLES = ["charizard", "pikachu", "garchomp", "gengar", "lucario", "gyarados", "eevee", "vaporeon", "jolteon",
           "flareon", "espeon", "umbreon", "leafeon", "glaceon", "sylveon"]
FILES = {"anim_front.png": "front.png", "anim_front_shiny.png": "front_shiny.png", "back.png": "back.png",
         "back_shiny.png": "back_shiny.png", "front_female.png": "front_female.png",
         "front_female_shiny.png": "front_female_shiny.png", "back_female.png": "back_female.png",
         "back_female_shiny.png": "back_female_shiny.png"}
# Carpetas de forma -> sufijo del id de Showdown (Linoone-Galar = linoonegalar).
FORM_IDS = {"gigantamax": "gmax", "galarian": "galar", "alolan": "alola", "hisuian": "hisui", "paldean": "paldea",
            "female": "f"}


def sid(name):
    return re.sub(r"[^a-z0-9]", "", name.lower())


def form_id(sub):
    """Sufijo del id de Showdown para una carpeta de forma (world_cap -> world: Pikachu-World)."""
    if sub in FORM_IDS:
        return FORM_IDS[sub]
    if sub.endswith("_cap"):
        sub = sub[:-4]
    return sid(sub)


# Formas sin hoja animada -> número de forma de Essentials (LUCARIO_1 = Mega Lucario).
ESSENTIALS_FORMS = {("lucario", "mega"): 1, ("charizard", "mega_x"): 1, ("charizard", "mega_y"): 2}
ESSENTIALS_FILES = {("Front", "front.png"): "front.png", ("Front shiny", "front_shiny.png"): "front_shiny.png",
                    ("Back", "back.png"): "back.png", ("Back shiny", "back_shiny.png"): "back_shiny.png"}


def copy_essentials(src, species, form, dest_id, out):
    """El sprite fijo de Essentials de una forma (96×96) en lugar de la hoja animada."""
    n_form = ESSENTIALS_FORMS.get((species, form))
    if n_form is None:
        return 0
    ess = os.path.join(os.path.dirname(src), "Pokemon_data_from_essentials")
    n = 0
    for (folder, f), dst in ESSENTIALS_FILES.items():
        p = os.path.join(ess, folder, species, "%s_%d" % (species, n_form), f)
        if os.path.isfile(p):
            d = os.path.join(out, dest_id)
            os.makedirs(d, exist_ok=True)
            shutil.copyfile(p, os.path.join(d, dst))
            n += 1
    return n


def copy_folder(src, dest_id, out):
    n = 0
    for f, dst in FILES.items():
        p = os.path.join(src, f)
        if os.path.isfile(p):
            d = os.path.join(out, dest_id)
            os.makedirs(d, exist_ok=True)
            shutil.copyfile(p, os.path.join(d, dst))
            n += 1
    return n


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--src", default=DEFAULT_SRC)
    ap.add_argument("--dest", default=DEFAULT_DEST)
    ap.add_argument("--species", default="")
    ap.add_argument("--all", action="store_true")
    a = ap.parse_args()
    out = os.path.join(a.dest, "graphics", "pokemon", "animated")
    names = sorted(os.listdir(a.src)) if a.all else (a.species.split(",") if a.species else SAMPLES)
    files = species = 0
    for name in names:
        if "/" in name:
            # Solo una forma: charizard/mega_x -> charizardmegax.
            species_name, form = name.split("/", 1)
            dest_id = sid(species_name) + form_id(form)
            n = copy_folder(os.path.join(a.src, species_name, form), dest_id, out)
            if not any(os.path.isfile(os.path.join(a.src, species_name, form, f)) for f in ("anim_front.png", "back.png")):
                n += copy_essentials(a.src, species_name, form, dest_id, out)
            if n:
                species += 1
                files += n
            continue
        folder = os.path.join(a.src, name)
        if not os.path.isdir(folder):
            continue
        base = sid(name)
        n = copy_folder(folder, base, out)
        for sub in sorted(os.listdir(folder)):
            if os.path.isdir(os.path.join(folder, sub)):
                n += copy_folder(os.path.join(folder, sub), base + form_id(sub), out)
        if n:
            species += 1
            files += n
    print("%d especies, %d hojas -> %s" % (species, files, out))


if __name__ == "__main__":
    main()
