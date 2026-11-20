#!/usr/bin/env python3
"""Sonidos de la presentación de nueva partida de Black 2 / White 2 (pokebw2 res/sound) -> plantilla.

Son los efectos genéricos que el guion de la presentación (src/ov294/intro_script.c, sScriptPokemon)
toca cuando el profesor lanza la Poké Ball y sale su Pokémon (INTRO_SOUNDS de src/ov294/intro.c):

  audio/sfx/ui/intro_throw.ogg    SEQ_SE_NAGERU        la Ball sale de la mano (52 fotogramas tras
                                                       empezar la animación de lanzar)
  audio/sfx/ui/intro_land.ogg     SEQ_SE_KON           la Ball toca el suelo (60 después)
  audio/sfx/ui/intro_burst.ogg    SEQ_SE_BOWA2         la Ball se abre: destello blanco y partículas
                                                       (26 después)
  audio/sfx/ui/intro_appear.ogg   SEQ_SE_TOUJOU_INTRO  el Pokémon cae a su sitio (IntroCmd_PokemonAppear);
                                                       cuando acaba, el grito

La música de la presentación (SEQ_BGM_STARTING2) es la del profesor de B2W2 y no se copia: la
plantilla usa una suya (`music` de los pasos de NewGameIntro). SEQ_SE_MESSAGE (pasar el mensaje)
es SEQ_SE_DUMMY (mudo) en B2W2. La apertura de la elección de chico o chica (SEQ_SE_OPEN2) y el
«decidir» (SEQ_SE_DECIDE2) los saca tools/rpg/build_gender_select.py.

Los toca tools/rpg/nds_sseq.py con su banco (one_shot: enteros, sin bucle).

Uso: python3 tools/rpg/build_intro_sounds.py [ruta/a/pokebw2]     (necesita ffmpeg)
"""
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "tools", "rpg"))
from nds_sseq import render  # noqa: E402

BW2 = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(ROOT), "pokebw2")
SND = os.path.join(BW2, "res", "sound")
BASE = os.path.join(ROOT, "_templates", "project_base")

SOUNDS = [
    ("se", "nageru", "audio/sfx/ui/intro_throw.ogg"),
    ("se", "kon", "audio/sfx/ui/intro_land.ogg"),
    ("se", "bowa2", "audio/sfx/ui/intro_burst.ogg"),
    ("se", "toujou_intro", "audio/sfx/ui/intro_appear.ogg"),
]


def main():
    for group, name, out in SOUNDS:
        path = os.path.join(BASE, out)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        render(SND, name, path, group, one_shot=True)
        print(out, os.path.getsize(path), "bytes")


if __name__ == "__main__":
    main()
