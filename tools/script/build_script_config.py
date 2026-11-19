#!/usr/bin/env python3
"""Datos de los scripts .pks desde pokeemerald -> addons/nova_script/config/.

  movements.json   comando de movimiento -> MOVEMENT_ACTION_* (asm/macros/movement.inc:
                   create_movement_action walk_left, MOVEMENT_ACTION_WALK_NORMAL_LEFT). Lo usa
                   applymovement / moves(); RpgConst tiene los valores.
  constants.json   constantes que los scripts usan como números: MSGBOX_*, YES/NO
                   (asm/macros/event.inc), B_OUTCOME_* (include/constants/battle.h), DIR_*,
                   MALE/FEMALE (include/constants/global.h), LOCALID_PLAYER/CAMERA y OBJ_EVENT_ID_*
                   (include/constants/event_objects.h), MULTI_B_PRESSED (include/constants/script_menu.h), FADE_* (include/constants/field_weather.h).
                   Las de cada juego se añaden con NovaScript.register_constant o con «const» en el .pks.

Los font_config.json y command_config.json del addon son los de Poryscript (../poryscript).

Uso: python3 tools/script/build_script_config.py
"""
import json
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
EMERALD = os.path.join(os.path.dirname(ROOT), "pokeemerald")
OUT = os.path.join(ROOT, "addons", "nova_script", "config")


def read(rel):
    with open(os.path.join(EMERALD, rel), encoding="utf-8") as f:
        return f.read()


def defines(rel, pattern):
    out = {}
    for name, value in re.findall(r"#define\s+(" + pattern + r")\s+(\S+)", read(rel)):
        out[name] = value
    return out


def main():
    os.makedirs(OUT, exist_ok=True)
    moves = dict(re.findall(r"create_movement_action\s+(\w+),\s*(MOVEMENT_ACTION_\w+)", read("asm/macros/movement.inc")))
    moves["step_end"] = "MOVEMENT_ACTION_STEP_END"
    with open(os.path.join(OUT, "movements.json"), "w", encoding="utf-8") as f:
        json.dump(moves, f, indent=1, sort_keys=True)

    consts = {}
    for name, value in re.findall(r"^\s*(MSGBOX_\w+|YES|NO)\s*=\s*(\d+)", read("asm/macros/event.inc"), re.M):
        consts[name] = int(value)
    for rel, pat in (("include/constants/battle.h", r"B_OUTCOME_\w+"),
                     ("include/constants/global.h", r"DIR_(?:NONE|SOUTH|NORTH|WEST|EAST|SOUTHWEST|SOUTHEAST|NORTHWEST|NORTHEAST)|MALE|FEMALE"),
                     ("include/constants/event_objects.h", r"LOCALID_(?:PLAYER|CAMERA)"),
                     ("include/constants/script_menu.h", r"MULTI_B_PRESSED"),
                     ("include/constants/field_weather.h", r"FADE_(?:FROM|TO)_(?:BLACK|WHITE)")):
        for name, value in defines(rel, pat).items():
            if re.fullmatch(r"-?(0x[0-9a-fA-F]+|\d+)", value):
                consts[name] = int(value, 0)
    consts["OBJ_EVENT_ID_PLAYER"] = consts["LOCALID_PLAYER"]
    consts["OBJ_EVENT_ID_CAMERA"] = consts["LOCALID_CAMERA"]
    consts["TRUE"] = 1
    consts["FALSE"] = 0
    with open(os.path.join(OUT, "constants.json"), "w", encoding="utf-8") as f:
        json.dump(consts, f, indent=1, sort_keys=True)
    print(f"{len(moves)} movimientos, {len(consts)} constantes")


if __name__ == "__main__":
    main()
