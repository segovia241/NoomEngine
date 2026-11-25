#!/usr/bin/env python3
"""Sonidos de aprender y olvidar movimientos de Black 2 / White 2 (pokebw2 res/sound) -> plantilla.

  audio/sfx/ui/olvidar_puf.ogg   SEQ_SE_KON   el «¡Puf!» de «1, 2 y... ... ... ¡Puf!» al olvidar un
                                              movimiento (BattleClient_ForgetMoveSECallback de
                                              ov167/btl_client.c, eventos 3 y 5 del mensaje)

La fanfarria de «¡X aprendió Y!» (SEQ_ME_LVUP) es la de la subida de nivel, que ya está en la plantilla
(audio/sfx/battle/level_up.ogg).

Los toca tools/rpg/nds_sseq.py con su banco (one_shot: enteros, sin bucle).

Uso: python3 tools/rpg/build_aprender_sonidos.py     (necesita ffmpeg)
"""
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "tools", "rpg"))
from nds_sseq import render  # noqa: E402



def _pokebw2():
    # Junto a NoomEngine (también si se corre desde un worktree, más adentro).
    d = ROOT
    while d != os.path.dirname(d):
        d = os.path.dirname(d)
        if os.path.isdir(os.path.join(d, "pokebw2")):
            return os.path.join(d, "pokebw2")
    return os.path.join(os.path.dirname(ROOT), "pokebw2")


SND = os.path.join(_pokebw2(), "res", "sound")
BASE = os.path.join(ROOT, "_templates", "project_base")

SOUNDS = [
    ("se", "kon", "audio/sfx/ui/olvidar_puf.ogg"),
]


def main():
    for group, name, out in SOUNDS:
        path = os.path.join(BASE, out)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        render(SND, name, path, group, one_shot=True)
        print(out, os.path.getsize(path), "bytes")


if __name__ == "__main__":
    main()
