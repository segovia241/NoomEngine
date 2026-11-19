#!/usr/bin/env python3
"""Sonidos de la experiencia y la subida de nivel de Black 2 / White 2 (pokebw2 res/sound) -> plantilla.

  audio/me/level_up.ogg             SEQ_ME_LVUP     fanfarria «¡X subió al nivel N!» (btl_client.c,
                                                    BattleClient_ScExpGain: pausa la música y la toca)
  audio/sfx/battle/exp_gauge.ogg    SEQ_SE_EXP      la barra de experiencia mientras se llena (btlv_gauge.c;
                                                    el tono sube y se corta cuando la barra para)
  audio/sfx/battle/exp_full.ogg     SEQ_SE_EXPMAX   la barra llena (BtlvGauge_UpdateLevelUp)

La ventana de estadísticas suena con SEQ_SE_MESSAGE, que en B2W2 es SEQ_SE_DUMMY (mudo): no hay archivo.
Los toca tools/rpg/nds_sseq.py con su banco (one_shot: enteros, sin bucle).

Uso: python3 tools/battle/build_level_up_sounds.py     (necesita ffmpeg)
"""
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "tools", "rpg"))
from nds_sseq import render  # noqa: E402

SND = os.path.join(os.path.dirname(ROOT), "pokebw2", "res", "sound")
BASE = os.path.join(ROOT, "_templates", "project_base")

SOUNDS = [
    ("me", "lvup", "audio/me/level_up.ogg"),
    ("se", "exp", "audio/sfx/battle/exp_gauge.ogg"),
    ("se", "expmax", "audio/sfx/battle/exp_full.ogg"),
]


def main():
    for group, name, out in SOUNDS:
        render(SND, name, os.path.join(BASE, out), group, one_shot=True)


if __name__ == "__main__":
    main()
