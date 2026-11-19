#!/usr/bin/env python3
"""Sonidos de objetos y tienda de Black 2 / White 2 (pokebw2 res/sound) -> plantilla.

  audio/me/item.ogg            SEQ_ME_ITEM     fanfarria de «¡X encontró Y!» (objeto del suelo; la usa el
                                               comando finditem)
  audio/me/key_item.ogg        SEQ_ME_KEYITEM  fanfarria de un objeto clave
  audio/sfx/ui/shop_buy.ogg    SEQ_SE_SYS_22   al pagar una compra (ov036/scrcmd_shop.c, SHOP_UI_SEQ_BUY_ITEM)

El cursor, aceptar y cancelar de la tienda (SEQ_SE_SELECT1, DECIDE1 y CANCEL1 en B2W2) son los de
audio/sfx/ui/select.ogg, decide.ogg y cancel.ogg, que ya están en la plantilla. SEQ_SE_MESSAGE es
SEQ_SE_DUMMY (mudo) en B2W2.

Los toca tools/rpg/nds_sseq.py con su banco (one_shot: enteros, sin bucle).

Uso: python3 tools/rpg/build_shop_sounds.py     (necesita ffmpeg)
"""
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "tools", "rpg"))
from nds_sseq import render  # noqa: E402

SND = os.path.join(os.path.dirname(ROOT), "pokebw2", "res", "sound")
BASE = os.path.join(ROOT, "_templates", "project_base")

SOUNDS = [
    ("me", "item", "audio/me/item.ogg"),
    ("me", "keyitem", "audio/me/key_item.ogg"),
    ("se", "sys_22", "audio/sfx/ui/shop_buy.ogg"),
]


def main():
    for group, name, out in SOUNDS:
        path = os.path.join(BASE, out)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        render(SND, name, path, group, one_shot=True)
        print(out, os.path.getsize(path), "bytes")


if __name__ == "__main__":
    main()
