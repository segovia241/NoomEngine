#!/usr/bin/env python3
"""Sonidos del Centro Pokémon de Black 2 / White 2 (pokebw2 res/sound) -> plantilla.

  audio/me/heal.ogg               SEQ_ME_ASA      fanfarria de curar (0x514: la que toca
                                                  ov033/event_pokemon_center.c, EventPokeCenHeal, al
                                                  empezar la animación de la máquina; también la de
                                                  curar en casa). En los scripts: playfanfare(MUS_HEAL)
  audio/sfx/field/pokecenter_ball.ogg  SEQ_SE_BOWA1  cada Poké Ball que se pone en la máquina
                                                  (0x568, EventPokeCenHeal_SpawnMonsBall)
  audio/sfx/field/pc_on.ogg       SEQ_SE_PC_ON    encender el PC del Centro
  audio/sfx/field/pc_login.ogg    SEQ_SE_PC_LOGIN entrar en el PC (las cajas)
  audio/sfx/field/pc_logoff.ogg   SEQ_SE_PC_LOGOFF apagar el PC

Los números de las secuencias salen de pokebw2/generated/sound.txt (SEQ_ME_ASA = 0x514 y los SE
seguidos desde SEQ_SE_DUMMY = 0x546). Los toca tools/rpg/nds_sseq.py con su banco (one_shot: enteros,
sin bucle). Los efectos de res://audio/sfx/field/ suenan con playse(SE_<NOMBRE>) en los scripts.

Uso: python3 tools/rpg/build_pokecenter_sounds.py     (necesita ffmpeg)
"""
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "tools", "rpg"))
from nds_sseq import render  # noqa: E402


def _pokebw2():
    """../pokebw2 al lado del repositorio (también desde un worktree de .claude/worktrees/)."""
    d = ROOT
    while os.path.dirname(d) != d:
        d = os.path.dirname(d)
        if os.path.isdir(os.path.join(d, "pokebw2")):
            return os.path.join(d, "pokebw2")
    return os.path.join(os.path.dirname(ROOT), "pokebw2")


SND = os.path.join(_pokebw2(), "res", "sound")
BASE = os.path.join(ROOT, "_templates", "project_base")

SOUNDS = [
    ("me", "asa", "audio/me/heal.ogg"),
    ("se", "bowa1", "audio/sfx/field/pokecenter_ball.ogg"),
    ("se", "pc_on", "audio/sfx/field/pc_on.ogg"),
    ("se", "pc_login", "audio/sfx/field/pc_login.ogg"),
    ("se", "pc_logoff", "audio/sfx/field/pc_logoff.ogg"),
]


def main():
    for group, name, out in SOUNDS:
        path = os.path.join(BASE, out)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        render(SND, name, path, group, one_shot=True)
        print(out, os.path.getsize(path), "bytes")


if __name__ == "__main__":
    main()
