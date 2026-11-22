#!/usr/bin/env python3
"""Sprites de combate e iconos de las especies de la plantilla, sacados de Black 2 / White 2 (pokebw2).

Borra lo que haya en graphics/pokemon/{animated,icons,front,back}/ de la plantilla (los sprites de
especie anteriores: los animados de PokemonGodotPersonal y los estáticos e iconos de Essentials) y
hornea ahí, con tools/extract/bw2_pokemon.py, las especies que usa la plantilla (SPECIES). Los del mapa
(graphics/pokemon/overworld/) no se tocan.

Para tener otras en un juego: `python3 tools/extract/extract_bw2.py pokemon --sprites id1,id2
--destino RUTA_DEL_PROYECTO` (o sin --sprites, todas: ~63 MB).

Uso:
  python3 tools/rpg/build_bw2_pokemon_sprites.py                 # las de SPECIES -> plantilla
  python3 tools/rpg/build_bw2_pokemon_sprites.py --dest PROYECTO [--todas]
Después, regenerar la plantilla (tools/battle/build_template.gd).
"""
import argparse
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, "tools", "extract"))
import bw2_pokemon  # noqa: E402
from extract_bw2 import default_pokebw2  # noqa: E402

DEFAULT_DEST = os.path.join(ROOT, "_templates", "project_base")

# Las que usa la plantilla: encuentros (route_1, pueblo_prueba) y sus Pokémon del mapa, entrenadores de
# prueba, presentación (eevee), vista previa de escenarios, mapa de prueba (lucario), las de
# muestra de las pruebas y los iniciales de Teselia.
SPECIES = [
    # encuentros y seguidores
    "audino", "azumarill", "azurill", "basculin", "basculinbluestriped", "dunsparce", "goldeen", "marill",
    "patrat", "pidove", "politoed", "poliwag", "poliwhirl", "purrloin", "seaking", "sewaddle", "sunkern",
    "venipede",
    # presentación, vista previa de escenarios y muestras
    "eevee", "vaporeon", "jolteon", "flareon", "espeon", "umbreon", "leafeon", "glaceon",
    "pikachu", "lucario", "charizard", "charmander", "garchomp", "gengar", "gyarados", "bulbasaur", "squirtle",
    # iniciales de Teselia
    "snivy", "tepig", "oshawott",
]

# Carpetas de sprites de especie que se rehacen (overworld/ se queda).
GENERATED = ["animated", "icons", "front", "back"]


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--dest", default=DEFAULT_DEST, help="proyecto de Nova (por defecto, la plantilla)")
    ap.add_argument("--pokebw2", default=default_pokebw2())
    ap.add_argument("--todas", action="store_true", help="todas las especies y formas de B2W2")
    ap.add_argument("-j", type=int, default=max(1, (os.cpu_count() or 2) - 1))
    a = ap.parse_args()
    out = os.path.join(a.dest, "graphics", "pokemon")
    for sub in GENERATED:
        d = os.path.join(out, sub)
        if os.path.isdir(d):
            shutil.rmtree(d)
    done = bw2_pokemon.extract(a.pokebw2, out, None if a.todas else set(SPECIES), a.j)
    print(f"{len(done)} especies -> {out}")


if __name__ == "__main__":
    main()
